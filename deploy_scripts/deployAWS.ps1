# deploy-aws.ps1
# Script para desplegar una instancia EC2 en AWS usando la AMI creada por Packer
# y mostrar la IP pública

# Leer el AMI_ID desde manifest.json
$manifest = Get-Content -Raw -Path "manifest.json" | ConvertFrom-Json
$amiArtifact = $manifest.builds | Where-Object { $_.builder_type -eq "amazon-ebs" }
$amiId = $amiArtifact.artifact_id.Split(":")[1]

Write-Host "Usando AMI_ID: $amiId"

# Crear la instancia EC2
$instanceId = aws ec2 run-instances `
  --image-id $amiId `
  --count 1 `
  --instance-type t2.nano `
  --key-name test-aws-ssh `
  --security-group-ids sg-01a41205a26ed4868 `
  --subnet-id subnet-0f8dee07af2378c7b `
  --query 'Instances[0].InstanceId' `
  --output text

Write-Host "Instancia creada con ID: $instanceId"

# Esperar a que la instancia esté en estado 'running'
aws ec2 wait instance-running --instance-ids $instanceId

# Obtener la IP pública
$publicIp = aws ec2 describe-instances `
  --instance-ids $instanceId `
  --query 'Reservations[0].Instances[0].PublicIpAddress' `
  --output text

Write-Host "La IP pública de la instancia AWS es: $publicIp"

$uri = "http://" + $publicIp + "/"

(Invoke-WebRequest $uri ).content
