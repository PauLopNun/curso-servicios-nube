#!/bin/bash
# Refuerzo: asume LabRole recortado con una politica de sesion y prueba lo que deja hacer.
# Se ejecuta DENTRO de una EC2 con LabInstanceProfile. Uso: ./asumir.sh solo-lectura|gestion
set -uo pipefail
cd "$(dirname "$0")"
export AWS_PAGER="" AWS_DEFAULT_REGION=us-east-1
nombre=$1

id() { aws ec2 describe-instances --filters "Name=tag:Name,Values=$1" Name=instance-state-name,Values=running \
         --query 'Reservations[0].Instances[0].InstanceId' --output text; }
prueba() { # texto, comando...
  local texto=$1 r; shift
  if r=$("$@" 2>&1) || grep -q DryRunOperation <<< "$r"; then echo "  PERMITIDO  $texto"
  else echo "  DENEGADO   $texto  [$(grep -oE '\((\w|\.)+\)' <<< "$r" | head -1)]"; fi
}
victima=$(id ec2-pruebas); web=$(id "Web Server")

cuenta=$(aws sts get-caller-identity --query Account --output text)
read -r AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN caduca < <(
  aws sts assume-role --role-arn "arn:aws:iam::$cuenta:role/LabRole" --role-session-name "$nombre" \
    --duration-seconds 900 --policy "file://$nombre.json" \
    --query 'Credentials.[AccessKeyId,SecretAccessKey,SessionToken,Expiration]' --output text)
export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN

echo "Sesion: $(aws sts get-caller-identity --query Arn --output text)"
echo "Caduca: $caduca"
prueba "ver instancias"                    aws ec2 describe-instances
prueba "ver bases de datos"                aws rds describe-db-instances
prueba "listar buckets de S3"              aws s3api list-buckets
prueba "terminar Web Server (simulado)"    aws ec2 terminate-instances --instance-ids "$web" --dry-run
prueba "terminar ec2-pruebas"              aws ec2 terminate-instances --instance-ids "$victima"
