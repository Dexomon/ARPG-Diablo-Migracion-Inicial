$ErrorActionPreference = "Stop"
$Project = $PSScriptRoot
$Repo = Split-Path -Parent $Project
$Destination = Join-Path $Project "assets/models"
$Warrior = Join-Path $Repo "assets/models-v3/warrior_reference.glb"
$Exporter = Join-Path $Repo "tools/models-v2/export.mjs"

if (!(Test-Path $Warrior) -or !(Test-Path $Exporter)) {
    throw "Ejecutá este archivo dentro de godot-prototype, en el repositorio completo actualizado."
}
if (!(Get-Command node -ErrorAction SilentlyContinue)) {
    throw "Node.js no está disponible en PATH."
}
New-Item -ItemType Directory -Force $Destination | Out-Null
Copy-Item $Warrior (Join-Path $Destination "warrior_reference.glb") -Force
Push-Location $Repo
try {
    & node $Exporter "creature:skeleton-crypt" (Join-Path $Destination "esqueleto.gltf")
    if ($LASTEXITCODE -ne 0) { throw "Error al exportar esqueleto." }
    & node $Exporter "creature:rey-esqueleto" (Join-Path $Destination "rey_esqueleto.gltf")
    if ($LASTEXITCODE -ne 0) { throw "Error al exportar jefe." }
} finally {
    Pop-Location
}
Write-Host "Modelos preparados. Abrí project.godot en Godot y esperá la importación."
