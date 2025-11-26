# deploy.ps1
# Script para desplegar una VM en Azure usando la imagen creada por Packer
# y mostrar la IP pública

# Leer el IMAGE_ID desde manifest.json
$manifest = Get-Content -Raw -Path "manifest.json" | ConvertFrom-Json
$imageArtifact = $manifest.builds | Where-Object { $_.builder_type -eq "azure-arm" }
$imageId = $imageArtifact.artifact_id.Split(":")[1]

Write-Host "Usando IMAGE_ID: $imageId"

# Crear la VM en Azure
$vm = az vm create `
  --resource-group pruebasGratis `
  --name PackerVM `
  --image $imageId `
  --location eastus `
  --size Standard_B1ls `
  --admin-username azureuser `
  --generate-ssh-keys `
  --output json | ConvertFrom-Json

# Obtener la IP pública
$publicIp = $vm.publicIpAddress
Write-Host "La IP pública de la VM es: $publicIp"

$uri = "http://" + $publicIp + "/"

(Invoke-WebRequest $uri ).content
