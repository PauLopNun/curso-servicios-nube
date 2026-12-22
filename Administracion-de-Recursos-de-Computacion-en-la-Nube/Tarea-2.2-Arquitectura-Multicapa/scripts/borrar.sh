#!/bin/bash
# Tarea 2.2: borra todo lo que crea desplegar.sh, en orden inverso
set -euo pipefail
export AWS_PAGER=""
aws autoscaling delete-auto-scaling-group --auto-scaling-group-name WP-ASG --force-delete
until [ "$(aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names WP-ASG \
  --query 'length(AutoScalingGroups)')" = 0 ]; do sleep 15; done
for pila in WPLaunchConfigStack WPDatosStack VPCStack; do
  aws cloudformation delete-stack --stack-name $pila
  aws cloudformation wait stack-delete-complete --stack-name $pila
  echo "$pila borrada"
done
