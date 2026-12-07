"""Isolated missing-cue fixture; never mutates the project or imported assets."""
from pathlib import Path
import shutil,subprocess,tempfile,sys
ROOT=Path(__file__).resolve().parents[2]
def main():
    godot=sys.argv[1] if len(sys.argv)>1 else "godot"
    paths=["scripts/ui_feedback_view/ui_feedback.gd","scripts/audio_feedback/combat_audio.gd",
           "assets/edran_audio/sfx/ui_confirm.wav","assets/edran_audio/sfx/ui_error.wav",
           "tools/ui_feedback_view/missing_resources_fixture.gd"]
    with tempfile.TemporaryDirectory(prefix="edran-ui-missing-") as name:
        dest=Path(name)
        for path in paths:
            target=dest/path
            target.parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(ROOT/path,target)
        (dest/"project.godot").write_text('config_version=5\n[application]\nconfig/name="EDRAN Missing UI QA"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n',encoding="utf-8")
        subprocess.run([godot,"--headless","--path",name,"--editor","--import","--quit"],check=True)
        subprocess.run([godot,"--headless","--path",name,"-s",paths[-1]],check=True)
if __name__=="__main__":main()
