#!/bin/bash
# Tarea 2.2: despliega la arquitectura completa. Uso: ./desplegar.sh
set -euo pipefail
cd "$(dirname "$0")"
export AWS_PAGER=""

exporta() { aws cloudformation list-exports --query "Exports[?Name=='$1'].Value" --output text; }

aws cloudformation deploy --stack-name VPCStack            --template-file 1-vpc.yaml
aws cloudformation deploy --stack-name WPDatosStack        --template-file 2-datos-balanceador.yaml
aws cloudformation deploy --stack-name WPLaunchConfigStack --template-file 3-plantilla-lanzamiento.yaml

aws autoscaling create-auto-scaling-group --auto-scaling-group-name WP-ASG \
  --launch-template 'LaunchTemplateName=LabLaunchTemplate,Version=$Latest' \
  --min-size 2 --desired-capacity 2 --max-size 4 \
  --vpc-zone-identifier "$(exporta t22-app-a),$(exporta t22-app-b)" \
  --target-group-arns "$(exporta t22-tg)" \
  --health-check-type ELB --health-check-grace-period 300

# La primera vez en una cuenta, el rol de servicio de Auto Scaling tarda un poco en estar listo
until aws autoscaling put-scaling-policy --auto-scaling-group-name WP-ASG \
  --policy-name cpu-50 --policy-type TargetTrackingScaling \
  --target-tracking-configuration \
  '{"PredefinedMetricSpecification":{"PredefinedMetricType":"ASGAverageCPUUtilization"},"TargetValue":50}' \
  --query PolicyARN --output text; do sleep 15; done

echo "WordPress: http://$(exporta t22-alb-dns)"
