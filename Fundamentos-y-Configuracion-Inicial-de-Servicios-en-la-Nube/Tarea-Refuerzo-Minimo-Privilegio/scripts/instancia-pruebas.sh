#!/bin/bash
# Refuerzo: lanza ec2-pruebas, la unica instancia que el rol de gestion puede terminar
set -euo pipefail
subred=$(aws ec2 describe-subnets --filters "Name=tag:Name,Values=Lab Subnet" --query 'Subnets[0].SubnetId' --output text)
aws ec2 run-instances --instance-type t3.micro --subnet-id "$subred" \
  --image-id resolve:ssm:/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64 \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=ec2-pruebas},{Key=Entorno,Value=pruebas}]' \
  --query 'Instances[0].InstanceId' --output text
