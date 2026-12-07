# GODOT-015D · Salón de doce personajes y confirmación de eliminación
Base exacta #140 e7b5052c60cfad6a25b3eaf76d1b1f3c72d1198b, árbol 5e8e5486525b8a3686132fcd747a201be6b425ca, rama feat/godot-015d-lobby-roster. Sobre #135/#140; preservar armamento/texturas y demás entregas.
## Entrega
- Extensión compatible de la vista existente (sin reescribir salón/taller ni stage). Cap 12, contador, dos páginas 7/5, misma clase/nombre con ID independiente, bloquea nueva creación al cupo incluso en taller. 13 o cap inválido rechaza snapshot sin perder estado; blocked/unavailable ocupan cupo y no eliminar.
- Eliminar visible en select; sólo saved y canDelete=true. Confirmación de nombre/ID/revisión (foco Cancelar), Escape/Cancelar sin emitir, impide cambiar selección durante revisión, refresh distinto la invalida. Confirmación única emite delete_character con revision, characterId, name exactos. Pendiente sin retirada optimista. Mensajes de proveedor, nuevo roster refleja éxito. Sólo fixture en QA, nunca crea/copia/archiva/borra guardados ni hace operaciones de archivo. A 042A es dueño de transacción recuperable y validación de identidad.
- Contrato CHARACTER_LOBBY_VIEW_API v1.2 mantiene forma v1.1 y capacidades anteriores; maxCharacters default 12 y canDelete default false, multiplePerClass y creatableClassIds explícitos para repetición. A conserva el método Escape de #136.
- El método _unhandled_key_input permanece byte a byte idéntico al padre. El nuevo _input intercepta Escape de modal y LineEdit de creación (este último consume Escape antes de unhandled); consume viewport antes de señal, no lo toca después de salida síncrona. QA ensamble en copia descartable usando únicamente método exacto #136; no reemplazar arreglo A al copiar la vista.
## QA reproducible
Godot 4.7.2 Linux headless, copia aislada de recursos #135/#140, project.godot mínimo local no publicado. Sin errores import.
```sh
godot --headless --editor --import --quit
godot --headless -s tests/character_lobby/test_roster12.gd
godot --headless -s tests/character_lobby/test_lobby.gd
godot --headless -s tests/character_lobby/test_creation.gd
# sólo copia desechable sin class-monje.gltf, sin .godot ni .import, reimportar:
godot --headless -s tests/character_lobby/test_missing_model.gd
# sólo ensamble con _unhandled_key_input exacto #136, reimportado:
godot --headless -s tests/character_lobby/test_escape_provider_exit.gd
```
195/195 nueva suite (12/13, dos páginas, IDs/nombres iguales, rechazo atómico, cupo, modal 3 tamaños, foco, Escape físico, cancelación, revocación, revisión, pending/rechazo/recibo fixture, nombres/IDs largos, fallback de lista, clase repetida y teardown). 453/453 lobby y 438/438 creación regresiones, 13/13 retrato alternativo con GLTF ausente. 21/21 Escape e intención síncrona con método exacto 041A #136, incluida confirmación y retiro de vista, creación y modal; ningún error runtime. Total 1120/1120. Seis demos headless 960×540, 1280×720, 1920×1080 exit 0. No se afirma render físico, persistencia migrada ni archivo recuperable real: A valida con autoridad propia, GPU/Windows/guardados reales pendientes. No merge/play.
