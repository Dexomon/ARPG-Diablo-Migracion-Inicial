// Presentation only: no writes to character, map, economy or combat state.
export const STARTUP_TIMEOUT = 15_000;
export function rendererStatus({diagnostic, state, ready, elapsed}) {
  if (diagnostic) return 'diagnostic';
  if (state === 'error' || (state === 'ready' && !ready)) return 'error';
  if (state === 'ready' && ready) return 'ready';
  return state === 'timeout' || elapsed >= STARTUP_TIMEOUT ? 'timeout' : 'loading';
}
export function locationSnapshot(zone, quest) {
  const world = !!quest?.zone;
  return {
    key: world ? 'world:' + zone + ':' + (quest.zn || '') : quest,
    title: quest?.zn || quest?.txt || 'Aventura',
    subtitle: world ? (zone === 'town' ? 'Zona segura' : 'Exploración') : 'Encuentro',
  };
}
// Nested synchronous calls (startWorld → runQ → loadZone) count as one actual
// destination change. Exceptions propagate without reporting a successful arrival.
export function createTransitionDirector(snapshot, arrive) {
  let depth = 0;
  return function wrap(fn) {
    return function (...args) {
      const outer = depth === 0;
      const before = outer ? snapshot() : null;
      depth++;
      let result;
      try { result = fn.apply(this, args); }
      finally { depth--; }
      if (outer) {
        const after = snapshot();
        if (after.key !== before.key) arrive(after);
      }
      return result;
    };
  };
}
export function portalColors(destination) {
  if (destination === 'town') return {metal:'#635a49', glow:'#f4c987'};
  if (destination?.startsWith('l')) return {metal:'#543138', glow:'#d96750'};
  return {metal:'#58626a', glow:'#9ec4d6'};
}
