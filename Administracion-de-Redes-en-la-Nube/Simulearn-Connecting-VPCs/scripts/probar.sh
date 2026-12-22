#!/bin/bash
# Connecting VPCs: desde cada instancia hace ping y HTTP a las otras dos (por Systems Manager)
set -euo pipefail
export AWS_PAGER=""

orden='for ip in 10.10.1.10 10.20.1.10 10.30.1.10; do
  hostname -I | grep -q "$ip" && continue
  ping -c2 -W2 $ip > /dev/null && p=OK || p=FALLO
  w=$(curl -s -m3 http://$ip || echo FALLO)
  printf "  -> %-11s ping=%-6s http=%s\n" $ip $p "$w"
done'

for vpc in central ventas finanzas; do
  ec2=$(aws ec2 describe-instances --filters Name=tag:Name,Values=ec2-$vpc Name=instance-state-name,Values=running \
    --query 'Reservations[0].Instances[0].InstanceId' --output text)
  cmd=$(aws ssm send-command --instance-ids "$ec2" --document-name AWS-RunShellScript \
    --parameters "$(jq -n --arg o "$orden" '{commands:[$o]}')" --query Command.CommandId --output text)
  aws ssm wait command-executed --command-id "$cmd" --instance-id "$ec2" || true
  echo "Desde $vpc ($ec2)"
  aws ssm get-command-invocation --command-id "$cmd" --instance-id "$ec2" --query StandardOutputContent --output text
done
