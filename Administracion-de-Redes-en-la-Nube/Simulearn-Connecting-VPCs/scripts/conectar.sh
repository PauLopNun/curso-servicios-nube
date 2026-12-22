#!/bin/bash
# Connecting VPCs: peering central-ventas y central-finanzas, con rutas en los dos sentidos
set -euo pipefail
export AWS_PAGER=""

id() { aws cloudformation describe-stack-resource --stack-name TresVPC --logical-resource-id "$1" \
         --query StackResourceDetail.PhysicalResourceId --output text; }

conectar() {  # nombre, id logico, CIDR
  local pcx
  pcx=$(aws ec2 create-vpc-peering-connection --vpc-id "$(id VpcCentral)" --peer-vpc-id "$(id Vpc$2)" \
    --tag-specifications "ResourceType=vpc-peering-connection,Tags=[{Key=Name,Value=central-$1}]" \
    --query VpcPeeringConnection.VpcPeeringConnectionId --output text)
  aws ec2 wait vpc-peering-connection-exists --vpc-peering-connection-ids "$pcx"
  aws ec2 accept-vpc-peering-connection --vpc-peering-connection-id "$pcx" > /dev/null
  aws ec2 create-route --route-table-id "$(id RtCentral)" --destination-cidr-block "$3" \
    --vpc-peering-connection-id "$pcx" > /dev/null
  aws ec2 create-route --route-table-id "$(id Rt$2)" --destination-cidr-block 10.10.0.0/16 \
    --vpc-peering-connection-id "$pcx" > /dev/null
  echo "central <-> $1: $pcx"
}

conectar ventas   Ventas   10.20.0.0/16
conectar finanzas Finanzas 10.30.0.0/16
