# Pueblos y caminos · verificación de 148A

## Contactos por pueblo

La comparación de `encargo_settlements.gd`, `encargo_districts.gd`, `encargo_villages.gd` y la interacción en Arena identifica 75 vecinos con diálogo y 25 referentes de oficio. Los 100 rótulos personales son distintos. En cada uno de los 25 pueblos, el contacto 3 presenta el diálogo del patio. Su presencia por sí sola no demuestra que se pueda comprar, fabricar o acceder a un interior. Las conversaciones no realizan una transacción comercial.

| Zona | Pueblo | Vecinos | Patio de oficio | Referente |
|---|---|---:|---|---|
| c0 | Umbría de Alderoc | 3 | Escuela del susurro | Sael, afinador |
| f0 | Saucebruma | 3 | Patio de las resinas | Irien, selladora |
| h0 | Saucedal de Cal | 3 | Portal del molino | Alda, pesadora |
| m0 | Corteza Hueca | 3 | Bancales de rebrote | Varel, injertador |
| r0 | Junco de Lúvara | 3 | Muelle de las sondas | Tessai, buza |
| c1 | Viento de Laja | 3 | Balcón de señales | Arvek, esmaltador |
| f1 | Calderroja | 3 | Hornos del agua | Iskar, alfarera |
| h1 | Posta del Tercer Pozo | 3 | Patio de los odres | Rogha, mediador |
| m1 | Sal de Cobre | 3 | Patio del vidrio | Tarek, soplador |
| r1 | Acequia Alta | 3 | Galería de las cuentas | Neralis, archivera |
| c2 | Techos de Lana | 3 | Desván de invierno | Ulla, tejedora |
| f2 | Nevaclara | 3 | Posta del deshielo | Vesna, guía |
| h2 | Patio de Oltar | 3 | Patio de las balanzas | Kelm, inspector |
| m2 | Torno de Durgal | 3 | Galería de los relevos | Korda, relojera |
| r2 | Paso del Doble Arco | 3 | Banco del segundo arco | Brin, maestra de juntas |
| c3 | Bajo de las Barcas | 3 | Escala del canal | Sethra, piloto |
| f3 | Broncealto | 3 | Pórtico de las huellas | Leris, mensajera |
| h3 | Patio de las Llaves | 3 | Casa de las dos llaves | Nek, depositario |
| m3 | Tregua de Hierro | 3 | Fragua del relevo | Daro, fundidor |
| r3 | Sello Partido | 3 | Patio de los calcos | Elen, restauradora |
| c4 | Cámara de la Vigilia | 3 | Sala de las fisuras | Ziri, auscultadora |
| f4 | Veloquieto | 3 | Patio de la última luz | Ruva, rastreadora |
| h4 | Umbral de los Huéspedes | 3 | Mesa de acogida | Eshai, testigo |
| m4 | Nudo de Escoria | 3 | Andén de la escoria | Ivarn, apuntalador |
| r4 | Baliza de Obsidiana | 3 | Patio de los cabos | Maira, balicera |

### Prueba de servicio por localidad

- Llegar por la piedra, desplazarse hasta la plaza y volver andando. Comprobar que se puede hablar con tres vecinos y el referente. Repetir desde la entrada de campo.
- Distinguir el rótulo de conversación del de servicio. Si el NPC promete una venta, receta o reparación, confirmar la acción y su precio antes de alterar el inventario. Si se trata de una conversación, conservar la información local.
- Verificar cancelación, mochila llena, objeto favorito y rechazo de una cotización antigua. Regresar por la piedra sin cambiar el perfil ni duplicar cobros.

## Historias de camino

El catálogo `roadside_c/events.gd` contiene tres historias por zona. Son 105 títulos distintos. Las siete acciones se reparten en 19 historias de indicios, 19 de guardia, 15 de recogida, 15 de reparación, 14 de encendido, 12 de señalización y 11 de rescate. Las tres columnas siguen el orden del catálogo. El planificador determina cuáles aparecen en cada visita.

| Zona | Acción 1 | Acción 2 | Acción 3 |
|---|---|---|---|
| f0 | indicio | encender | guardia |
| c0 | indicio | encender | recoger |
| h0 | reparar | señal | rescate |
| l0 | guardia | recoger | indicio |
| r0 | encender | rescate | reparar |
| m0 | señal | recoger | guardia |
| s0 | indicio | encender | reparar |
| f1 | señal | recoger | guardia |
| c1 | indicio | rescate | reparar |
| h1 | encender | recoger | guardia |
| l1 | indicio | señal | guardia |
| r1 | reparar | rescate | indicio |
| m1 | recoger | encender | guardia |
| s1 | reparar | indicio | rescate |
| f2 | encender | señal | guardia |
| c2 | indicio | rescate | recoger |
| h2 | guardia | reparar | señal |
| l2 | indicio | encender | guardia |
| r2 | recoger | reparar | rescate |
| m2 | reparar | encender | guardia |
| s2 | indicio | recoger | señal |
| f3 | guardia | indicio | encender |
| c3 | reparar | rescate | señal |
| h3 | recoger | guardia | indicio |
| l3 | encender | indicio | guardia |
| r3 | recoger | señal | reparar |
| m3 | encender | rescate | guardia |
| s3 | indicio | reparar | recoger |
| f4 | encender | guardia | indicio |
| c4 | señal | rescate | indicio |
| h4 | recoger | reparar | guardia |
| l4 | indicio | señal | guardia |
| r4 | reparar | recoger | rescate |
| m4 | guardia | indicio | encender |
| s4 | reparar | señal | recoger |

En `roadside_c/planner.gd` las patrullas de guardia provienen de grupos itinerantes. El desafío de sitio utiliza identificadores de aparición base y excluye acompañantes, jefes y élites reservadas para la campaña. Para auditar la coexistencia, activar un pedido de guardia y un reto de torre en la misma zona. Una baja de la patrulla no debe avanzar el contador de la torre.

La prueba `tests/integration_qa_v2/roadside.gd` cubre interlocutores neutrales, aceptación local, distancia, acción y cierre único. Para completar la aceptación manual, repetir los siete tipos en una partida normal, volver por una piedra y verificar la memoria del viaje. Los 105 textos revisados no equivalen a 105 partidas completas.
