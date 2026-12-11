#!/usr/bin/env python3
"""Assemble a release from exact Git blobs. Never modify the checkout or push."""
import argparse, hashlib, json, os, pathlib, re, subprocess, tempfile

def git(*args, data=None, env=None):
    return subprocess.run(["git", *args], input=data, stdout=subprocess.PIPE,
                          stderr=subprocess.PIPE, check=True, env=env).stdout

def obj(ref, path):
    return git("show", f"{ref}:{path}")

def tree(ref):
    result = {}
    for row in git("ls-tree", "-r", "-z", "--full-tree", ref).split(b"\0"):
        if not row:
            continue
        info, path = row.split(b"\t", 1)
        mode, kind, sha = info.decode().split()
        name = path.decode("utf-8")
        if kind != "blob" or mode not in ("100644", "100755"):
            raise ValueError(f"Unsupported entry {name}: {mode} {kind}")
        result[name] = (mode, sha)
    return result

def digest(data):
    return hashlib.sha256(data).hexdigest()

def safe(path):
    p = pathlib.PurePosixPath(path)
    return (not p.is_absolute() and bool(p.parts) and
            all(x not in ("..", ".", ".git", ".godot") for x in p.parts) and
            "\\" not in path and "\n" not in path and "\r" not in path)

def blob(data):
    return git("hash-object", "-w", "--stdin", data=data).decode().strip()

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("plan")
    parser.add_argument("--output")
    args = parser.parse_args()
    plan = json.loads(pathlib.Path(args.plan).read_text(encoding="utf-8"))
    base, source = plan["distributionBase"], plan["sourceCommit"]
    for sha in (base, source):
        if not re.fullmatch("[0-9a-f]{40}", sha):
            raise ValueError("Use exact commit SHAs")
        git("cat-file", "-e", sha + "^{commit}")
    old = json.loads(obj(base, "INSTALL_MANIFEST.json"))
    previous_source = old["gameplayCommit"]
    if previous_source != plan["sourceBase"]:
        raise ValueError("Unexpected source base in distribution manifest")
    git("merge-base", "--is-ancestor", previous_source, source)
    prior, original, latest = tree(base), tree(previous_source), tree(source)
    if old["schema"] != "edran-assembly-1" or not isinstance(old["files"], dict):
        raise ValueError("Unsupported manifest")
    roots = {"assets", "scripts", "scenes", "tests", "docs", "contracts", "tools"}
    omitted = set(old.get("omittedGeneratedFixtures", []))
    prefix = "godot-prototype/"
    def path_of(name):
        if not name.startswith(prefix):
            return None
        path = name[len(prefix):]
        if not safe(path):
            raise ValueError(f"Unsafe path {path}")
        if path.split("/",1)[0] not in roots or path in omitted:
            return None
        return path
    manifest = dict(old)
    files = dict(old["files"])
    # Validate exact bytes of the existing release before accepting it as a base.
    # Cache repeated blobs (identical resources).
    cache = {}
    def sha256_blob(sha):
        if sha not in cache:
            cache[sha] = digest(git("cat-file", "blob", sha))
        return cache[sha]
    for path, expected in files.items():
        if not safe(path) or path not in prior or sha256_blob(prior[path][1]) != expected:
            raise ValueError(f"Base manifest mismatch: {path}")
    for name in original:
        path = path_of(name)
        if path and path in prior and name not in latest:
            raise ValueError(f"Source deletes existing release file: {path}")
    entries = {}
    for name, entry in sorted(latest.items()):
        path = path_of(name)
        if not path:
            continue
        if path not in prior or original.get(name) != entry:
            entries[path] = entry
            files[path] = sha256_blob(entry[1])
    if "project.godot" in entries or not entries:
        raise ValueError("Empty or invalid overlay")
    note_path = "docs/PLAYTEST_" + plan["release"] + ".md"
    if not re.fullmatch("GODOT-[0-9]+A(?:\.[0-9]+)?", plan["release"]):
        raise ValueError("Invalid release name")
    note = (f"# {plan['release']} — distribución incremental\n\n"
            f"Fuente exacta: {source}. Base de distribución: {base}.\n"
            "Publicación automática condicionada al gate headless de Godot 4.7.2; "
            "la comprobación visual, GPU y Windows permanece pendiente. "
            "Mismo proyecto y user://. Respaldar partidas antes de actualizar. "
            "No volver a una versión anterior sobre un checkpoint con alijo; "
            "podría seleccionar un checkpoint antiguo. Los módulos candidatos "
            "no se consideran activos por existir en el árbol. "
            "Los flags --pooled-feedback, --service-skin-v2 y --profile-actions "
            "se mantienen opt-in.\n").encode()
    entries[note_path] = ("100644", blob(note))
    files[note_path] = digest(note)
    manifest.update(gameplayCommit=source, gameplayRelease=plan["release"],
                    previousDistribution=base, releaseValidation="headless_gate_required_before_promotion",
                    files=dict(sorted(files.items())))
    raw = (json.dumps(manifest, ensure_ascii=False, indent=2) + "\n").encode()
    entries["INSTALL_MANIFEST.json"] = ("100644", blob(raw))
    with tempfile.TemporaryDirectory(prefix="edran-index-") as temp:
        env = dict(os.environ, GIT_INDEX_FILE=str(pathlib.Path(temp)/"index"))
        git("read-tree", base, env=env)
        batch = b"".join(f"{mode} {sha}\t{path}\0".encode() for path,(mode,sha) in sorted(entries.items()))
        git("update-index", "-z", "--index-info", data=batch, env=env)
        candidate_tree = git("write-tree", env=env).decode().strip()
    timestamp = git("show", "-s", "--format=%cI", source).decode().strip()
    env = dict(os.environ, GIT_AUTHOR_NAME="Edran Release Gate",
               GIT_AUTHOR_EMAIL="edran-release@users.noreply.github.com",
               GIT_COMMITTER_NAME="Edran Release Gate",
               GIT_COMMITTER_EMAIL="edran-release@users.noreply.github.com",
               GIT_AUTHOR_DATE=timestamp, GIT_COMMITTER_DATE=timestamp)
    commit = git("commit-tree", candidate_tree, "-p", base,
                 "-m", f"play/godot: {plan['release']} gated release from {source}", env=env).decode().strip()
    final = tree(commit)
    if final["project.godot"] != prior["project.godot"]:
        raise ValueError("Project identity changed")
    for path in prior:
        if path not in final:
            raise ValueError(f"Distribution lost file: {path}")
    for path, expected in files.items():
        if path not in final or sha256_blob(final[path][1]) != expected:
            raise ValueError(f"Candidate manifest mismatch: {path}")
    if args.output:
        output = pathlib.Path(args.output).resolve()
        output.mkdir(parents=True, exist_ok=True)
        if any(output.iterdir()):
            raise ValueError("QA output must be empty")
        with subprocess.Popen(["git", "archive", commit], stdout=subprocess.PIPE) as proc:
            subprocess.run(["tar", "-xf", "-", "-C", str(output)], stdin=proc.stdout, check=True)
            proc.stdout.close()
            if proc.wait():
                raise RuntimeError("git archive failed")
    print(json.dumps({"commit":commit,"tree":candidate_tree,"base":base,"source":source,
                      "changed":len(entries),"manifestFiles":len(files)}))

if __name__ == "__main__":
    main()
