// PAS-03A: propuestas de diseño, no valores calibrados ni canon.
// Cada rama tiene contexto, compatibilidad, seis intenciones menores, dos
// notables con nombre propio y una ventana de especialización.
const b=(id,name,context,restricted,stats,notables,special,event)=>({
  id,name,context,restricted,stats:stats.split(' '),notables:notables.split('|'),special,event
});
const entries=[
  {
    id:'hierro',region:1,owner:'guerrero',name:'Dominio del hierro',
    key:['Yunque ambulante','arma_pesada','impacto','movilidad'],
    branches:[
      b('peso','Peso y alcance','arma_pesada',false,'impacto alcance_arma precision estabilidad coste_ataque cadencia_ataque','Centro de gravedad|Mango templado','Golpe asentado','golpe_directo'),
      b('guardia','Guardia de avance','escudo',false,'bloqueo armadura aguante reduccion_frontal recuperacion_guardia coste_guardia','Muro inclinado|Relevo del broquel','Vuelta del escudo','bloqueo_directo'),
      b('respuesta','Respuesta al impacto','contraataque',true,'dano_arma prob_crit crit_potencia recuperacion_vida defensa_cercana control','Devolver la presión|Círculo de hierro','Respuesta preparada','dano_recibido'),
      b('avance','Avance disciplinado','avance',false,'movilidad alcance_esquiva coste_esquiva recarga_esquiva defensa_cercana estabilidad','Paso entre filos|Pie de anclaje','Entrada medida','esquiva_completada'),
      b('doble','Oficio a dos manos','arma_dos_manos',false,'dano_arma impacto prob_crit alcance_arma penetracion cadencia_ataque','Palanca larga|Filo asentado','Cerco abierto','critico_directo'),
      b('aliento','Pulso de batalla','combate_sostenido',false,'vida regeneracion_vida reserva_recurso recuperacion_recurso coste_ataque reduccion_frontal','Segunda respiración|Fondo de marcha','Reserva en tensión','recurso_gastado')
    ]
  },
  {
    id:'rastreo',region:4,owner:'cazador',name:'Rastreo',
    key:['Ojo del horizonte','larga_distancia','dano_proyectil','defensa_cercana'],
    branches:[
      b('tiro','Tiro de distancia','larga_distancia',false,'dano_proyectil alcance_proyectil precision prob_crit penetracion cadencia_ataque','Línea de mira|Punta de vuelo','Disparo a contraluz','critico_directo'),
      b('huella','Lectura del objetivo','objetivo_marcado',true,'precision dano_marcado crit_potencia alcance_proyectil duracion_marca coste_habilidad','Rastro quebrado|Lectura de la presa','Señal de acecho','marca_aplicada'),
      b('retirada','Distancia ganada','retirada',false,'movilidad alcance_esquiva recarga_esquiva defensa_lejana recuperacion_guardia coste_esquiva','Retirada oblicua|Paso sin ruido','Ángulo de escape','esquiva_completada'),
      b('trampa','Colocación de trampas','trampa',true,'radio_zona control duracion_zona recarga_habilidad dano_zona coste_habilidad','Cable oculto|Terreno previsto','Trampa en espera','trampa_activada'),
      b('contencion','Tiro de contención','proyectil_control',false,'control penetracion alcance_proyectil precision dano_proyectil duracion_estado','Arco de contención|Flecha de aviso','Paso cerrado','golpe_directo'),
      b('fondo','Aliento del camino','marcha',false,'vida reserva_recurso recuperacion_recurso regeneracion_vida coste_ataque defensa_lejana','Aliento de legua|Reserva de viaje','Respirar en marcha','recurso_gastado')
    ]
  },
  {
    id:'canal',region:7,owner:'arcanista',name:'Canalización',
    key:['Foco inmóvil','canalizacion','dano_magico','movilidad'],
    keyRestricted:true,
    branches:[
      b('foco','Foco y postura','canalizacion',true,'dano_magico estabilidad reserva_recurso coste_habilidad cadencia_magica precision','Foco de piedra|Hilo sin quiebre','Canal profundo','habilidad_lanzada'),
      b('pulso','Pulsos de maná','hechizo_directo',false,'reserva_recurso recuperacion_recurso coste_habilidad recarga_habilidad precision dano_magico','Reserva escalonada|Pulso sereno','Pulso reservado','recurso_gastado'),
      b('ascua','Resonancia ígnea','fuego',false,'dano_elemental penetracion_elemental duracion_estado dano_persistente radio_zona coste_habilidad','Brasa persistente|Cámara térmica','Ascua contenida','golpe_directo'),
      b('escarcha','Resonancia fría','frio',false,'dano_elemental control duracion_estado defensa_elemental radio_zona recarga_habilidad','Hielo de borde|Silencio helado','Grieta de escarcha','habilidad_lanzada'),
      b('tormenta','Descarga medida','rayo',false,'dano_elemental precision prob_crit crit_potencia penetracion_elemental cadencia_magica','Ruta de descarga|Pulso bifurcado','Rayo concentrado','critico_directo'),
      b('sello','Sello de protección','barrera',true,'barrera duracion_barrera defensa_elemental recuperacion_guardia recarga_habilidad coste_habilidad','Sello estable|Velo de retorno','Sello replegado','dano_recibido')
    ]
  },
  {
    id:'egida',region:10,owner:'paladin',name:'Égida',
    key:['Escudo consagrado','escudo','bloqueo','cadencia_ataque'],
    branches:[
      b('escudo','Ángulo protector','escudo',false,'bloqueo reduccion_frontal armadura coste_guardia recuperacion_guardia estabilidad','Borde consagrado|Cierre de guardia','Égida alzada','bloqueo_directo'),
      b('juramento','Ventana de juramento','juramento',true,'dano_arma duracion_estado prob_crit coste_habilidad reserva_recurso recarga_habilidad','Voto de entrada|Promesa medida','Juramento cumplido','habilidad_lanzada'),
      b('amparo','Auxilio próximo','curacion',false,'curacion recibida_curacion regeneracion_vida vida coste_habilidad recarga_habilidad','Mano de sostén|Refugio interior','Amparo renovado','curacion_recibida'),
      b('sello','Consagración de terreno','zona_sagrada',true,'dano_zona radio_zona duracion_zona control coste_habilidad recuperacion_recurso','Círculo de amparo|Suelo jurado','Suelo firme','zona_creada'),
      b('respuesta','Filo de defensa','contraataque',false,'dano_arma impacto precision crit_potencia estabilidad penetracion','Filo del custodio|Respuesta del umbral','Contraataque solemne','dano_recibido'),
      b('vigilia','Vigilia del camino','guardia_sostenida',false,'defensa_elemental defensa_cercana defensa_lejana vida reserva_recurso recuperacion_recurso','Guardia de relevo|Vigilia constante','Relevo sereno','recurso_gastado')
    ]
  },
  {
    id:'sigilo',region:13,owner:'asesino',name:'Sigilo',
    key:['Filo sin retorno','flanco','crit_potencia','vida'],
    branches:[
      b('entrada','Apertura lateral','flanco',false,'precision prob_crit crit_potencia dano_arma penetracion movilidad','Ángulo ciego|Punta entre placas','Entrada preparada','critico_directo'),
      b('salida','Paso y salida','esquiva',false,'alcance_esquiva recarga_esquiva coste_esquiva movilidad defensa_cercana recuperacion_guardia','Paso de aguja|Salida medida','Velo de retirada','esquiva_completada'),
      b('filo','Filo alterno','arma_ligera',false,'cadencia_ataque dano_arma precision prob_crit coste_ataque recuperacion_recurso','Dos filos|Empuñadura de paso','Filo de continuación','golpe_directo'),
      b('veneno','Preparación tóxica','veneno',false,'dano_persistente duracion_estado dano_elemental penetracion_elemental coste_habilidad precision','Gota lenta|Mezcla estable','Dosis sellada','habilidad_lanzada'),
      b('sombra','Intervalo de sigilo','sigilo',true,'duracion_estado coste_habilidad recarga_habilidad movilidad defensa_lejana dano_arma','Intervalo sin huella|Pausa de sombra','Umbral de exposición','habilidad_lanzada'),
      b('pulso','Respiración corta','combate_rapido',false,'reserva_recurso recuperacion_recurso regeneracion_vida vida recibida_curacion coste_ataque','Respiración medida|Pulso de regreso','Reserva afilada','recurso_gastado')
    ]
  },
  {
    id:'vinculos',region:16,owner:'nigromante',name:'Vínculos',
    key:['Custodio de ceniza','invocacion','defensa_invocacion','dano_magico'],
    keyRestricted:true,
    branches:[
      b('custodia','Custodia vinculada','invocacion',true,'vida_invocacion defensa_invocacion dano_invocacion alcance_orden recarga_orden coste_habilidad','Vínculo firme|Relevo de custodia','Custodia ordenada','orden_invocacion'),
      b('mandato','Mandato de formación','orden_invocacion',true,'alcance_orden recarga_orden precision_invocacion cadencia_invocacion defensa_invocacion recuperacion_recurso','Voz de mando|Formación serena','Mandato preciso','orden_invocacion'),
      b('decadencia','Decadencia persistente','maldicion',true,'dano_persistente duracion_estado control dano_magico radio_zona coste_habilidad','Rastro de ceniza|Sello de decadencia','Marca de ceniza','habilidad_lanzada'),
      b('drenaje','Reserva y pulso','recurso',false,'reserva_recurso recuperacion_recurso coste_habilidad regeneracion_vida recibida_curacion vida','Reserva del custodio|Pulso recobrado','Reserva contenida','recurso_gastado'),
      b('custodio','Custodia personal','guardia_sostenida',false,'barrera armadura defensa_elemental defensa_cercana duracion_barrera recuperacion_guardia','Manto de custodia|Guardia quieta','Manto de respuesta','dano_recibido'),
      b('territorio','Territorio de ceniza','zona',false,'radio_zona dano_zona duracion_zona control recarga_habilidad coste_habilidad','Radio de ceniza|Borde de custodia','Umbral delimitado','zona_creada')
    ]
  },
  {
    id:'cadencia',region:19,owner:'monje',name:'Cadencia',
    key:['Compás quebrado','combo','dano_remate','recuperacion_recurso'],
    keyRestricted:true,
    branches:[
      b('secuencia','Secuencia intencional','combo',true,'dano_remate cadencia_ataque precision coste_ataque reserva_recurso duracion_combo','Primer compás|Remate medido','Compás completo','combo_completado'),
      b('paso','Paso enlazado','esquiva',false,'movilidad alcance_esquiva recarga_esquiva coste_esquiva estabilidad defensa_cercana','Pivote de paso|Paso enlazado','Salida de giro','esquiva_completada'),
      b('equilibrio','Equilibrio de recurso','recurso',false,'reserva_recurso recuperacion_recurso coste_habilidad coste_ataque recarga_habilidad regeneracion_vida','Pulso en equilibrio|Pausa de centro','Compás de reserva','recurso_gastado'),
      b('temple','Temple activo','guardia_sostenida',false,'armadura reduccion_frontal recuperacion_guardia defensa_elemental estabilidad vida','Cierre del centro|Temple flexible','Guardia del compás','dano_recibido'),
      b('palma','Palma precisa','arma_ligera',false,'dano_arma impacto precision prob_crit crit_potencia control','Palma de tensión|Golpe de centro','Presión del compás','golpe_directo'),
      b('aliento','Respiración y sostén','curacion',false,'vida curacion recibida_curacion regeneracion_vida defensa_lejana coste_habilidad','Aliento del centro|Recobro de pulso','Respirar y volver','curacion_recibida')
    ]
  }
];
// Evita que un consumidor modifique el catálogo antes de construir otra sesión.
function deepFreeze(value){
  if(value&&typeof value==='object'){for(const child of Object.values(value))deepFreeze(child);Object.freeze(value);}
  return value;
}
export const disciplines=deepFreeze(entries);
