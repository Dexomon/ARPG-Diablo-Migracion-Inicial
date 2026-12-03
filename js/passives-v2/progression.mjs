// Fixtures de hitos finitos; ningún motor del juego entrega estos recibos.
export const limits = Object.freeze({nivel:70,campaña:30,endgame:20});
const known = new Set(Object.entries(limits).flatMap(([type,count]) =>
  Array.from({length:count},(_,i)=>type+'/'+(i+1))));

export function receipts(ids) {
  if (!Array.isArray(ids) || ids.length > known.size || new Set(ids).size !== ids.length ||
      Array.from(ids).some(id=>!known.has(id))) throw new RangeError('Recibos inválidos o repetidos');
  return Object.freeze([...ids].sort());
}
