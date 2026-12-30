# Personalización de Edran · Encargo de Dexo para C

30/12/2026 · P0 de personalización. Entregar en rama propia desde 8b0cfc6f449fdda987c94cafda107ce1b4597e03, PR revisable por bloque y bitácora. Comprobar la fuente más reciente antes de tocar una ruta ya modificada. No publicar directamente en play/godot.

## C-AP1 · Datos y controles

- Añadir el selector «Sexo» con «Masculino» y «Femenino» en la personalización. Permitir cambiarlo al crear y al editar un héroe guardado desde el salón. Aplicar y cancelar deben afectar únicamente la apariencia del héroe elegido. Previsualización en vivo, rotación, conservación del nombre, clase, linaje, tono, pelo, colores y equipo compatible.
- Revisar scripts/character/appearance.gd, character_profile.gd, character_roster.gd, character_lobby/appearance_editor.gd, creation_panel.gd y character_lobby.gd. Conservar edran-look-1 y edran-look-2, incluidos sus contratos estrictos. Usar una versión nueva para el dato opcional y una representación normalizada y validada. Si no hay dato, reproducir exactamente el modelo previo. No escribir durante la lectura. En caso de fallo, dejar el punto de recuperación válido. Sin cambios en ID, clase, experiencia, campaña, inventario, materiales, habilidades ni estadísticas. Coordinar con A antes de editar title_router.gd.
- Confirmar con A un campo de apariencia compacto y validado para una revisión futura de la conexión. No enviar perfiles, rutas ni archivos elegidos por el cliente.

## C-AP2 · Modelos femeninos de las siete clases

| Identificador conservado | Variante visual solicitada | Verificación principal |
|---|---|---|
| guerrero | Guerrera | Hombros, armadura pesada, arma a dos manos |
| cazador | Cazadora | Arco, mano de cuerda y capa |
| arcanista | Arcanista | Túnica, bastón y gesto de lanzamiento |
| paladín | Paladina | Escudo, placas y brazo de apoyo |
| asesino | Asesina | Dagas, capucha y desplazamiento |
| nigromante | Nigromante | Túnica, ornamentos y canalización |
| monje | Monja | Puños, vendas, patada y postura |

- Crear los siete modelos 3D originales con siluetas claras y vestuario completo acorde a la dirección de Edran. Una base y esqueleto compartidos son válidos si las siete clases tienen sus propias piezas, ajuste y acabado. Evitar limitarse a escalar el cuerpo anterior o cambiar texturas. Respetar linajes y variantes de complexión. Mantener la misma colisión, alcance y posiciones de efectos entre sexos.
- Revisar hero_doll, encargo_hero_form, encargo_hero_motion y equipo visible. Probar cabello con casco oculto y visible, hombros, botas, guantes, capas, armas y accesorios. Preparar un recurso alternativo seguro ante pieza ausente. Conservar procedencia y licencia de cada recurso.
- Probar idle, caminar, correr, esquivar, básico, habilidades y derrota en el salón y partida normal. Revisar cámara real, manos y clipping. Entregar imágenes frontal, lateral y de combate de las siete variantes y registrar rendimiento, polígonos y materiales.

## C-AP3 · Pruebas y entrega

Cubrir las 14 combinaciones clase/sexo, alternar varias veces, cancelar, aplicar, guardar, cerrar y reabrir. Incluir dos héroes de la misma clase con distinto aspecto, perfiles viejos con y sin linaje, guardado bloqueado, 12 ranuras, selección con teclado y táctil, 960×540 y 1920×1080. Comparar todos los datos ajenos a la apariencia antes y después. Validar exportación Windows y recursos ausentes. Usar perfiles sintéticos aislados. Documentar limitaciones y las instrucciones para conectar la apariencia al modo en grupo posteriormente. Cerrar con PR, SHA, rutas, resultados reales y pendientes en la bitácora de C.