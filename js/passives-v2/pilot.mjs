import {classes, createAtlas} from './atlas.mjs';

// Nombres de trabajo. Cada entrada designa una intención de diseño revisable.
const disciplines = [
  ['hierro','Dominio del hierro','Empuñadura firme|Paso de avance|Guardia alta|Golpe preciso|Aplomo|Ritmo pesado|Impacto frontal|Cambio de guardia|Tajo de respuesta|Montura de hierro|Escuela de impacto|Guardia recuperada'],
  ['rastreo','Rastreo','Huella fresca|Paso silencioso|Vista periférica|Ojo del rastreador|Distancia segura|Paso lateral|Marcar presa|Tiro de alcance|Arco de contención|Montura de acecho|Escuela de rastreo|Presa señalada'],
  ['canal','Canalización','Respiración|Pulso arcano|Reserva mental|Control del flujo|Concentración|Cadencia lenta|Canal estable|Pausa medida|Foco lento|Montura de foco|Escuela del canal|Inmovilidad elegida'],
  ['egida','Égida','Guardia baja|Escudo firme|Paso protector|Alzar escudo|Relevo|Cobertura|Respuesta medida|Amparo próximo|Defensa dirigida|Montura de escudo|Escuela de égida|Guardia comprometida'],
  ['sigilo','Sigilo','Pisada leve|Paso oblicuo|Distancia corta|Mirada lateral|Retirada|Preparación|Entrada precisa|Salida medida|Paso de aguja|Montura de sombra|Escuela de sigilo|Ventana de exposición'],
  ['vinculos','Vínculos','Llamada|Cuidado|Distancia de vínculo|Reagrupación|Aliento|Reserva vital|Custodia próxima|Orden precisa|Custodia vinculada|Montura de vínculo|Escuela de custodia|Juramento limitado'],
  ['cadencia','Cadencia','Primer paso|Segundo pulso|Compás|Apoyo|Pivote|Respiración medida|Alternancia|Paso enlazado|Secuencia breve|Montura de ritmo|Escuela de cadencia|Ritmo comprometido'],
  ['vitalidad','Vitalidad','Reserva|Aliento largo|Pulso firme|Recobro|Paso sostenido|Vigor|Recuperación breve|Curación recibida|Pausa vital|Montura vital|Escuela de vigor|Reserva protegida|Aguante|Segundo aire|Descanso|Recobro gradual|Sostén|Pulso estable'],
  ['resguardo','Resguardo','Cobertura física|Cobertura elemental|Guardia móvil|Afirmar posición|Distancia defensiva|Repliegue|Resguardo frontal|Paso seguro|Ventana defensiva|Montura de amparo|Escuela de resguardo|Cobertura elegida|Guardia sostenida|Recuperar posición|Defensa cercana|Defensa lejana|Vigilia|Cierre de guardia']
];
const kinds = ['menor','menor','menor','menor','menor','menor','notable','notable',
  'especialización','engarce','maestría','clave','menor','menor','menor','notable','menor','menor'];

export function pilotDefinition() {
  const nodes = [], edges = [];
  disciplines.forEach(([prefix, discipline, names], index) => {
    const key = slot => prefix+'-'+slot;
    names.split('|').forEach((label,i) => {
      const kind = kinds[i];
      nodes.push({id:key(i+1),region:index+1,discipline,label,kind,cost:kind==='clave'?2:1,
        requirements:kind==='maestría'?[key(7),key(8)]:[], options:kind==='maestría'?['precisión','continuidad']:[]});
      if(i) edges.push([key(i),key(i+1)]);
    });
    // Permite atravesar el territorio sin comprar la clave ni el engarce.
    edges.push([key(3),key(7)],[key(7),key(11)]);
    if(index<classes.length){
      const root=classes[index];
      nodes.push({id:'raiz-'+root,root,region:index+1,cost:0,kind:'raíz',label:root,discipline});
      edges.push(['raiz-'+root,key(1)], [key(7),'vitalidad-'+(index+1)],
        [key(8),'resguardo-'+(index+1)]);
    }
  });
  edges.push(['vitalidad-7','resguardo-7']);
  return {id:'atlas-piloto-2',nodes,edges};
}
export const pilotAtlas = () => createAtlas(pilotDefinition());
