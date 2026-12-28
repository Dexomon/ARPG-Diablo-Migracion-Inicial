"""Plan editorial reproducible. Ejecutar sin argumentos para verificar los CSV."""
import argparse
import csv
import io
import re
from collections import Counter
from graphlib import TopologicalSorter
from pathlib import Path

ROOT = Path(__file__).resolve().parent
CAT = ROOT.parent / 'catalogos'
data = {}
sources = {}

# Se conserva la identidad de catálogo. Los prefijos locales sólo organizan el trabajo.
def read():
    for path in sorted(CAT.glob('0*.md')):
        book = int(path.name[:2])
        section = ''
        serial = Counter()
        for line_no, line in enumerate(path.read_text(encoding='utf8').splitlines(), 1):
            if not line.startswith('|'):
                continue
            key, *values = [part.strip() for part in line.strip('|').split('|')]
            if key.startswith('-'):
                continue
            ref = f'../catalogos/{path.name}#L{line_no}'
            match = re.match(r'^([A-Z]+-\d{3})(?: (.+))?$', key)
            if match:
                code, name = match.groups()
                if code == 'REG-001' and book == 3:
                    continue  # la ficha geográfica del 05 tiene posición y función
                if code in data:
                    if code.startswith('RAZ-') and book == 4:
                        data[code].extend(values)
                    elif code.startswith('NPC-') and book == 7:
                        data[code].append(values[-1])
                    else:
                        raise ValueError(code)
                    sources[code].append(ref)
                    continue
                if name:
                    values.insert(0, name)
                if code.startswith('EVE-'):
                    if len(values) == 3:
                        values[0], values[1] = values[1], values[0]
                    else:
                        values.insert(1, values[0])
                if code.startswith('LNG-'):
                    values.insert(0, values[-1])
            else:
                sections = {(1,'Acto'):'ACT', (7,'Clave técnica'):'ALI',
                            (8,'Nombre visible'):'SEC', (9,'Clase'):'CLS',
                            (9,'Territorio'):'ECO'}
                if (book, key) in sections:
                    section = sections[book, key]
                    continue
                if key in ('ID','Clave histórica','Familia','Clave histórica / técnica'):
                    section = ''
                if not section:
                    continue
                if section == 'SEC' and not values[-1].startswith(chr(96)):
                    section = ''
                    continue
                if section == 'CLS' and len(values) == 1:
                    code = next(k for k in data if k.startswith('CLS-') and data[k][0] == key)
                    data[code].extend(values)
                    sources[code].append(ref)
                    continue
                serial[section] += 1
                code = f'{section}-{serial[section]:03}'
                if section == 'ALI':
                    values.append(key)
                else:
                    values.insert(0, key)
            data[code] = values
            sources[code] = [ref]


# Campo de ficha, disciplina sugerida, entrega y evidencia de aceptación.
# La primera fila se revisa antes de producir. No asigna propietarios.
plans = {}
def plan(keys, spec):
    for key in keys.split():
        plans[key] = [line.split('|') for line in spec.strip().splitlines()]


plan('AS', """
1|Continuidad|Contrastar población y acceso con el lugar existente|Inventario de habitantes, visitantes y restricciones con evidencia o huecos
2|Entorno|Bocetar la silueta del acceso desde el camino|La actividad local se reconoce sin leer el rótulo
2|Nivel|Distribuir puestos y recorridos de trabajo|La entrega de suministros cruza el sector de actividad sin tapar la llegada
1|Personajes|Componer una muestra de residentes y viajeros|Dos ocupaciones distinguibles y procedencia justificada en la ficha
1|Diálogo|Escribir la conversación del umbral|Distingue ingreso, visita y zona reservada cuando exista
2|Arte|Diseñar una herramienta o carga de oficio|Boceto a escala de cámara y comparación con el asentamiento vecino
3|Misiones|Desglosar un problema local en petición y desenlace|El problema se puede explicar sin introducir una nueva guerra
3|Diálogo|Preparar dos testimonios discrepantes en la plaza|Se reconoce qué interés defiende cada voz sin convertirla en portavoz racial
3|Entorno|Mostrar una consecuencia en la calle|Comparativa de dos estados del mismo rincón sin bloquear servicios
2|Audio|Trazar focos sonoros de actividad y descanso|Mapa de fuentes con una zona de diálogo inteligible
1|QA|Ensayar acceso, salida y retorno con un visitante|Acta con umbrales transitables y negativas explicables
3|QA|Revisar continuidad de servicios tras el conflicto|La ruta principal conserva una alternativa y se identifican los cambios previstos
""")
plan('REG DIM', """
1|Cartografía|Delimitar posición y naturaleza del lugar|Plano distingue territorio, enclave o dimensión y sus límites conocidos
2|Continuidad|Inventariar menciones en campaña y juego|Correspondencia entre nombre visible, referencias y función sin inventar equivalencias
1|Nivel|Dibujar una ruta de llegada compatible con el acceso|Se señalan origen, condición de entrada y salida de emergencia
2|Arte|Elegir un hito de orientación|Dos vistas de aproximación mantienen la misma orientación
1|Entorno|Diseñar el cambio de paisaje en el borde|Un corte de terreno o umbral explica la transición
2|Exploración|Ubicar una pista opcional del uso del lugar|Se puede ignorar y completar el trayecto
2|Diálogo|Preparar una indicación de viaje de un guía|Indica un hito visible sin anticipar revelaciones
1|Audio|Delimitar el ambiente antes y después del acceso|Dos muestras propuestas distinguen la frontera sin depender del texto
2|Interfaz|Definir la leyenda del lugar en el mapa|La leyenda revela sólo lo descubierto en cada etapa
1|QA|Validar atajos y retornos|Matriz de entradas impide saltar una condición de historia
2|QA|Recorrer la zona en orden inverso|Registro de objetivos, nombres y salidas al volver
""")
plan('RAZ', """
1|Continuidad|Cruzar anatomía y representación actual|Tabla de rasgos presentes, ausentes y conflictivos con ruta de activo
1|Arte|Establecer proporciones y referencias de escala|Comparativa frontal y lateral junto a humano y puerta
2|Personajes|Variar edad, oficio y procedencia de dos civiles|Las variantes comparten rasgos sin repetir uniforme
1|Animación|Estudiar apoyo y desplazamiento|Ciclo de marcha con apoyos y zancada coherentes con el cuerpo
1|Animación|Adaptar saludo y escucha|Prueba de contacto visual con interlocutor de otra altura
2|Vestuario|Separar ropa de viaje y trabajo|Las prendas respetan la silueta y no imponen una cultura única
3|Diálogo|Esbozar un desacuerdo entre representantes|Se identifica la autoridad implicada y se evita culpa hereditaria
4|Misiones|Trazar una colaboración entre comunidades|Se documenta qué aporta cada grupo y por qué coopera
5|Narrativa|Redactar posturas ante la propuesta del Arquitecto|Dos respuestas plausibles con intereses distintos tras la revelación
4|Entorno|Adaptar un puesto de intercambio o descanso|Medidas de mobiliario permiten su uso por las comunidades citadas
1|QA|Probar oclusión en puertas y conversaciones|Vistas de umbral y cámara de grupo sin recortes graves
2|QA|Auditar diversidad de reparto por localidad|Informe separa biología, procedencia, hostilidad y permiso de selección
""")
plan('FAC', """
1|Continuidad|Identificar alcance y mandato|Mapa de competencias con el límite de lo que puede ordenar
1|Personajes|Perfilar un delegado autorizado|Ficha de oficio, interlocutores y decisión que puede tomar
1|Arte|Estudiar marca de pertenencia|Comparativa con otras organizaciones del mismo espacio y lectura sin color
1|Entorno|Proponer punto de presencia pública|Una actividad observable explica su función sin crear una sede canónica
1|Diálogo|Escribir la solicitud de ayuda|Se entiende quién pide, por qué y a quién beneficia
-1|Narrativa|Identificar un coste político de actuar|Lista de afectados con inferencias separadas de hechos
-1|Misiones|Diseñar una alternativa a obedecer|Se puede declinar y seguir la campaña
-1|Diálogo|Redactar la reacción de una parte afectada|La respuesta reconoce la decisión concreta sin culpar a una raza
1|Interfaz|Preparar resumen de organización para diario|Incluye mandato y ubicación conocida sin revelar lealtades futuras
-1|QA|Comprobar versiones según conocimiento|Un visitante temprano y otro informado reciben sólo información permitida
""")
plan('PAC', """
1|Historia|Rastrear antecedentes y firmantes|Actores documentados separados de mediadores hipotéticos
2|Continuidad|Describir la regla vigente al empezar|Ejemplo permitido y ejemplo disputado con responsables
1|Cartografía|Delimitar el área afectada|Mapa de intereses sin convertir acuerdos en fronteras nuevas
1|Entorno|Proponer una huella material de la disputa|El objeto o desgaste tiene una causa identificable y época plausible
2|Diálogo|Preparar la explicación de quien aplica la norma|Escena breve muestra una obligación y a quién se exige
2|Misiones|Armar un caso cotidiano bajo el acuerdo|Se resuelve con condiciones civiles previas a la guerra
3|Narrativa|Describir la presión de la guerra|Diferencia explícita respecto de la vigencia inicial
3|Diálogo|Preparar una objeción de la contraparte|Se reconoce el interés de la otra parte y la consecuencia local
3|Interfaz|Redactar la actualización del diario|La entrada antigua sigue consultable y se distingue del cambio
3|QA|Contrastar visitas anterior y posterior a la crisis|Registro de estados con causas en orden y sin atribución retroactiva
""")
plan('NPC', """
0|Continuidad|Cruzar identidad, intervenciones y destino|Ficha de presencia por escena y última aparición posible
1|Personajes|Diseñar una señal visual de oficio o motivación|Referencia distinguible de otros miembros de su entorno
1|Animación|Plantear un gesto de trabajo o autoridad|Guion de entrada, acción y reposo con utilería indicada
1|Diálogo|Preparar la primera intervención|Se reconoce su interés sin resumir la biografía
2|Narrativa|Delimitar lo que sabe personalmente|Lista de hechos presenciados, oídos y desconocidos
2|Diálogo|Preparar respuesta ante una contradicción|La voz mantiene su postura incluso si no coopera
-1|Misiones|Definir continuidad si el personaje falta|Una alternativa mantiene la información necesaria sin resurrecciones
-1|Entorno|Diseñar una huella de su paso|El detalle aparece donde pudo estar y sólo después de su visita
-1|Interfaz|Redactar el último estado conocido|Diario distingue sospecha, desaparición y confirmación
-1|QA|Ensayar visita tardía y vuelta a una escena anterior|Sin duplicado físico ni diálogo posterior a una salida definitiva
""")
plan('EVE', """
1|Historia|Situar el suceso en la cronología autorizada|Intervalo o fecha pendiente explícita sin rellenar lagunas
2|Continuidad|Distinguir causa, participantes y resultado|Diagrama causal con autores conocidos y atribuciones descartadas
2|Cartografía|Acotar el alcance espacial|Lista de lugares confirmados y zonas sin localizar
2|Entorno|Diseñar un vestigio coherente con la época|Boceto de desgaste o reconstrucción con justificación temporal
2|Diálogo|Elegir quién puede contar la historia|Fuente oral o material identificada sin testigo imposible
2|Narrativa|Separar interpretación popular de hecho comprobable|Una afirmación verificable y una duda rotulada
1|Interfaz|Crear una referencia temporal para diario|Distingue año editorial, época y voz del personaje
2|Exploración|Especificar un punto de descubrimiento opcional|La pista no adelanta la revelación central ni añade libros
2|QA|Cruzar relato con acontecimientos posteriores|Lista de contradicciones resueltas o remitidas a continuidad
""")
plan('ACT', """
1|Campaña|Trazar la cadena de objetivos obligatorios|Entrada, acciones imprescindibles y salida sin exigir contenido opcional
1|Nivel|Delimitar la ruta mínima jugable|Cada transición tiene origen y retorno u obstáculo justificado
1|Personajes|Inventariar testigos disponibles|Ninguna intervención requiere presencia incompatible con otro lugar
1|Diálogo|Escribir el encargo de apertura|Se entiende el siguiente paso sin conocer el desenlace
1|Exploración|Proponer una desviación opcional|Se vuelve al recorrido sin saltar requisitos
1|Interfaz|Especificar recordatorio al reanudar|Objetivo y destino concuerdan con el último hecho presenciado
2|Narrativa|Escalonar qué información se revela|Comparativa de saber del protagonista, aliados y antagonista
2|Dirección|Preparar el guion visual del cierre|Plan de cámara respeta el punto de vista y marca decisiones abiertas
2|Audio|Definir cambio de ambiente tras el hito|La señal audible tiene alternativa visual y no adelanta el suceso
2|Campaña|Describir estado del mundo al finalizar|Lista de accesos y diálogos que cambian con su causa
2|QA|Ensayar derrota y vuelta en la transición crítica|Retoma una etapa válida sin repetir entrega
2|QA|Contrastar final de acto y entrada siguiente|La información coincide o queda como decisión pendiente en el acto final
""")
plan('LNG', """
1|Continuidad|Verificar condición y fuente del conocimiento|Registro de prueba suficiente y de una evidencia insuficiente
1|Misiones|Dibujar la condición de aprendizaje|La mera posesión del libro no salta el requisito
2|Diálogo|Redactar la interpretación conjunta|Se explica el alcance aprendido sin conceder facultades al lector
2|Interfaz|Actualizar la lectura de Veyr en diario|Sólo la nueva comprensión resulta legible
1|QA|Probar obtención fuera de orden|La evidencia se reconoce sin anticipar la conclusión
2|QA|Ensayar repetición del indicio y recarga|No se duplica aprendizaje ni se despierta por error a un custodio
""")
plan('CIV', """
1|Historia|Identificar composición de la sociedad|Mapa de comunidades sin equivalencia entre raza y autoridad
2|Política|Localizar el órgano de disputa|Dos intereses concretos y límite de representación
1|Arte|Comparar dos tradiciones de construcción|Rasgo común y variación local documentados
2|Diálogo|Redactar la petición de una parte|El interlocutor demuestra qué podría perder
3|Entorno|Proponer un rastro del legado material|El objeto tiene uso presente y procedencia justificada
3|Narrativa|Trazar la transmisión del legado|Se distingue continuidad, reinterpretación o ruptura
3|QA|Revisar anacronismos políticos|Ningún cargo actual se proyecta hacia atrás sin fuente
""")
plan('DIO', """
1|Continuidad|Deslindar identidad y título|Menciones válidas por etapa sin revelar el nombre antes de tiempo
2|Narrativa|Describir alcance y límites de la facultad|Una acción posible y una imposible con justificación
2|Arte|Dibujar una señal indirecta de su influencia|Imagen reconocible sin representar una aparición física gratuita
3|Diálogo|Proponer dos interpretaciones mortales|Diferencia explícita entre creencia y capacidad real
3|Campaña|Vincular decisión divina y consecuencia|Causa y efecto compatibles con custodia y voluntad
2|QA|Auditar transferencia de poder|Ningún mortal adquiere la facultad por tocar o leer el libro
""")
plan('BO', """
3|Continuidad|Separar enemigo efectivo y lectura narrativa|Ficha cotejada con índice histórico y evidencia propuesta
1|Nivel|Trazar la aproximación a la arena|La ruta distingue territorio jugable y localización de historia
3|Arte|Diseñar rasgo de silueta ligado a su origen|Miniatura reconocible sin revelar la pista final
2|Animación|Desglosar anticipación y recuperación del ataque|Vídeo de referencia identifica ventana y contacto sin cambiar tiempos
2|Audio|Proponer aviso de peligro|Aviso sincronizable con la pose y alternativa visual
2|Combate|Contrastar ataque con comportamiento existente|Lista de divergencias por fase sin cambiar daño ni tasas
3|Exploración|Definir evidencia accesible después del combate|Su lectura depende de victoria y contexto, sin página coleccionable
3|Diálogo|Redactar interpretación del vestigio|Se diferencia lo descubierto de la restitución posterior
3|QA|Repetir el encuentro y revisar registro|Una única acreditación de evidencia sin duplicar el avance
1|QA|Ensayar salida y entrada sin victoria|No aparece el vestigio definitivo ni se impide reintento
""")
plan('SEC', """
2|Combate|Contrastar nombre y patrón histórico|Tabla de clave original, equivalente actual y diferencias
1|Nivel|Localizar espacio compatible de encuentro|Ruta de retirada y límites del combate visibles
2|Arte|Distinguir su preparación de la tropa común|Dos siluetas comparadas desde la cámara normal
2|Animación|Especificar señal previa del patrón|Se puede anticipar la acción sin cambiar cadencia
2|Audio|Proponer aviso direccional|Se distingue del sonido de impacto y tiene señal visual
1|Exploración|Preparar un indicio anterior al encuentro|Pista ambiental opcional sin atribuir un nuevo origen canónico
2|QA|Ensayar interrupción durante el patrón|Registro de efectos residuales al derrotar o abandonar
1|QA|Comprobar regreso a la zona|La reaparición sigue las reglas vigentes del mapa
""")
plan('ALI', """
3|Continuidad|Conciliar clave técnica y nombre visible|Tabla de correspondencias sin asignar identidad definitiva
2|Arte|Estudiar silueta junto al héroe|Escala legible y categoría reconocible en grupo
1|Animación|Diseñar reacción de reposo|Pose compatible con anatomía y naturaleza del acompañante
1|Nivel|Examinar tránsito por pasos estrechos|Trayecto sin obstruir el paso del protagonista
2|Interfaz|Definir presentación en compañía|Nombre de catálogo y categoría sin inferir poderes nuevos
3|QA|Ensayar cambio de zona con acompañante|Registro de una única presencia y misma identidad al regresar
""")
plan('CLS', """
1|Continuidad|Contrastar tradición y presentación actual|La procedencia sigue siendo una posibilidad y permite otros linajes elegibles
2|Diálogo|Proponer respuesta de apertura propia|La motivación explica el viaje sin imponer un destino
1|Vestuario|Seleccionar un detalle de oficio|Boceto distinguible sin reemplazar equipo equipado
3|Arte|Contrastar arma de muestra y agarre|Ficha de referencia sin fijar restricciones nuevas
3|Animación|Revisar postura de descanso de la muestra|Silueta y apoyos naturales sin penetrar el suelo
1|Exploración|Proponer una observación de oficio|Pista contextual opcional sin ventaja estadística
2|Narrativa|Adaptar la reacción a la primera revelación|Justificación personal sin dominio anticipado de Veyr
2|QA|Cruzar elección de clase y ruta de campaña|Mismo acceso a objetivos y sin bloqueo de diálogo por profesión
""")
plan('ECO', """
1|Economía|Dibujar el circuito de trabajo local|Productor, transformación y entrega distinguidos sin fijar precios
2|Entorno|Preparar una carga típica del mercado|Contenido reconocible y destino comercial justificado
1|Animación|Definir actividad de un trabajador|Secuencia muestra herramienta y producto sin obstaculizar caminos
2|Diálogo|Escribir una consulta sobre procedencia|El vendedor explica la ruta sin inventar una mercancía de botín
2|Cartografía|Relacionar intercambio y nodo de transporte|Plano distingue trayecto conocido e hipótesis de comercio
3|Narrativa|Desglosar una interrupción del suministro|Causa, afectados y alternativa sin alterar la economía actual
3|Entorno|Proponer cambio de escaparate durante la crisis|Comparativa explica la escasez sin eliminar el servicio
3|QA|Revisar coherencia tras normalizar el tránsito|Se distinguen huellas duraderas y faltantes temporales
""")
plan('OBJ', """
1|Continuidad|Inventariar los cambios de custodia del original|Cada traslado tiene portador o incógnita explícita y una única localización
1|Arte|Proponer diferencias entre cerrado y legible|Sin hojas extraíbles, daños ni cambios del pacto
1|Campaña|Distinguir abrir, descifrar y restituir|Tres precondiciones distintas con responsable
1|QA|Probar intentos de rotura y duplicación|Ningún estado crea dos originales ni transfiere una facultad al lector
""")

# Vínculos entre entregas documentales, nunca orden obligatorio de misiones.
links = {'AS-002':['REG-003'], 'AS-001':['REG-002'], 'AS-037':['RAZ-013'],
         'ACT-001':['AS-002'], 'ACT-002':['AS-001'], 'ACT-003':['REG-001'],
         'ACT-005':['LNG-007'], 'LNG-007':[f'LNG-{i:03}' for i in range(3,7)],
         'EVE-003':['OBJ-001'], 'EVE-004':['REG-001','OBJ-001']}
packs = {'campana':'ACT OBJ DIO LNG EVE', 'lugares':'AS REG DIM',
         'pueblos':'RAZ NPC CIV', 'acuerdos':'FAC PAC', 'encuentros':'BO SEC ALI CLS ECO'}
audits = {'REG-003-01', 'AS-002-01', 'RAZ-013-01'}
first = {'AS-002','REG-003','AS-001','REG-002','ACT-001','RAZ-013','OBJ-001','REG-001'}
limits = {
    'REG-001':'Torre sumergida con aire interior. Luz visible sólo a corta distancia.',
    'REG-003':'Distinguir región de enlace y nombre del primer transporte sin renombrar town.',
    'AS-002':'Conservar auxilio, forja y paso incluso durante la llegada de desplazados.',
    'AS-001':'Distinguir entrada pública y custodia real restringida.',
    'AS-037':'El Valle de las Siete Gradas no representa a todos los Tharun.',
    'RAZ-013':'Sólo NPC y enemigos según la biblia. Resolver con Dexo el conflicto del editor.',
    'RAZ-001':'Sin virtud universal, privilegio mecánico o monopolio de la Corona.',
    'ACT-001':'La protección de registros no convierte al protagonista en elegido.',
    'ACT-003':'Evacuación fuera de la cámara. Sárevan no identifica al protagonista.',
    'ACT-005':'Cuatro restituciones con letargo. No hay transferencia de poder al lector.',
    'ACT-006':'Pendiente de WORLD-006. No fijar desenlace, despertares ni número de combates.',
    'DIO-001':'Imposición de un orden único, no destrucción del mundo como fin.',
    'EVE-003':'Año 0 de hallazgo, no de creación. No decidir el lugar.',
    'EVE-018':'La guerra de 664–683 precede a la liberación del año 700.',
    'LNG-003':'BO-003 y REG-011. Restitución de Odrava.',
    'LNG-004':'BO-002 y REG-012. Restitución de Mairen.',
    'LNG-007':'Verificar cuatro restituciones. No deducir el final.',
    'OBJ-001':'Original único e indestructible. Cerrado durante 700 años.',
}
headers = ['id','prioridad','estado','area_sugerida','entrega','referencia_de_diseno',
           'aceptacion','restriccion_local','depende_de','fuentes','revision']
def build():
    graph = {}
    results = {}
    assert set(plans) == {k.split('-')[0] for k in data}
    for pack, groups in packs.items():
        stream = io.StringIO(newline='')
        writer = csv.writer(stream, delimiter=';', lineterminator='\n')
        writer.writerow(headers)
        count = 0
        for group in groups.split():
            for code, fields in sorted(data.items()):
                if not code.startswith(group + '-'):
                    continue
                dependencies = list(links.get(code, []))
                if group in ('LNG','AS'):
                    dependencies.extend(re.findall(r'(?:BO|REG)-\d{3}', ' '.join(fields[:2])))
                if group == 'NPC' and int(code[-3:]) >= 20:
                    dependencies.append('RAZ-013')
                for n, (column, area, task, test) in enumerate(plans[group], 1):
                    key = f'{code}-{n:02}'
                    assert key not in graph
                    deps = [f'{d}-01' for d in dict.fromkeys(dependencies)] if n == 1 else [code+'-01']
                    if area == 'QA' and n > 1:
                        deps.extend(f'{code}-{i:02}' for i in range(2,n)
                                    if plans[group][i-1][1] != 'QA')
                    graph[key] = deps
                    status = 'Diagnóstico documentado' if key in audits else 'Propuesta'
                    priority = 'P0' if n == 1 and code in first else (
                        'P1' if n == 1 or code in first or group in ('LNG','ACT') else 'P2')
                    if group == 'ACT' and code == 'ACT-006' and n > 1:
                        priority = 'P3'
                    source = fields[int(column)]
                    assert source and test and task
                    writer.writerow([key,priority,status,area,fields[0]+' · '+task,source,test,limits.get(code,''),
                                     ', '.join(deps),' '.join(sources[code]),
                                     'Ver README' if key in audits else 'A y Dexo antes de producir'])
                    count += 1
        results[pack] = stream.getvalue().encode('utf-8-sig')
        print(pack, count)
    ordered = list(TopologicalSorter(graph).static_order())
    assert set(ordered) == set(graph) and audits <= set(graph)
    print(len(data), 'fichas', len(graph), 'tareas', sum(map(len,graph.values())), 'dependencias')
    return results

if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--escribir', action='store_true')
    args = parser.parse_args()
    read()
    for name, payload in build().items():
        output = ROOT / (name + '.csv')
        if args.escribir:
            output.write_bytes(payload)
        if not output.exists() or payload != output.read_bytes():
            raise SystemExit(f'Revisar {output.name}')
