#!/bin/bash
# Tarea 4.4: auditoria por CLI. Uso: ./auditoria.sh [iam|sg|red|panel|trail]
set -euo pipefail
export AWS_PAGER=""

iam() {
  local arn=arn:aws:iam::aws:policy/IAMReadOnlyAccess   # ReadOnlyAccess no cabe en el simulador
  aws iam get-policy-version --policy-arn $arn --query PolicyVersion.Document --output json \
    --version-id "$(aws iam get-policy --policy-arn $arn --query Policy.DefaultVersionId --output text)" \
    | jq -c . > /tmp/iam-lectura.json
  aws iam simulate-custom-policy --policy-input-list file:///tmp/iam-lectura.json \
    --action-names iam:ListGroups iam:GetRolePolicy iam:DeleteGroup iam:DeleteRolePolicy \
    --query 'EvaluationResults[].{Accion:EvalActionName,Decision:EvalDecision,Coincidencias:length(MatchedStatements)}' \
    --output table
}

sg() {
  for g in WebServerSG BastionSG SQLSG; do
    id=$(aws ec2 describe-security-groups --filters Name=tag:Name,Values=$g --query 'SecurityGroups[0].GroupId' --output text)
    echo "== $g ($id)"
    aws ec2 describe-security-group-rules --filters Name=group-id,Values="$id" \
      --query 'sort_by(SecurityGroupRules,&to_string(IsEgress))[].{Salida:IsEgress,Proto:IpProtocol,Desde:FromPort,Hasta:ToPort,CIDR:CidrIpv4,SG:ReferencedGroupInfo.GroupId}' \
      --output table
  done
}

red() {
  vpc=$(aws ec2 describe-vpcs --filters "Name=tag:Name,Values=Lab VPC" --query 'Vpcs[0].VpcId' --output text)
  aws ec2 describe-network-acls --filters Name=vpc-id,Values="$vpc" \
    --query 'NetworkAcls[].Entries[].{Salida:Egress,Regla:RuleNumber,Proto:Protocol,CIDR:CidrBlock,Accion:RuleAction}' --output table
  aws ec2 describe-volumes --filters Name=attachment.instance-id,Values="$(instancia 'Web Server')" \
    --query 'Volumes[].{Volumen:VolumeId,GiB:Size,Tipo:VolumeType,Cifrado:Encrypted,Estado:State}' --output table
}

instancia() {
  aws ec2 describe-instances --filters "Name=tag:Name,Values=$1" Name=instance-state-name,Values=running \
    --query 'Reservations[0].Instances[0].InstanceId' --output text
}

panel() {
  jq -n --arg w "$(instancia 'Web Server')" --arg b "$(instancia 'Bastion Host')" --arg s "$(instancia 'SQL Server')" \
    '{widgets:[{type:"metric",width:24,height:10,properties:{title:"Uso de CPU de las tres instancias",region:"us-east-1",
      view:"timeSeries",period:60,stat:"Average",yAxis:{left:{min:0,max:100}},
      metrics:[["AWS/EC2","CPUUtilization","InstanceId",$w,{label:"Web Server"}],
               ["AWS/EC2","CPUUtilization","InstanceId",$b,{label:"Bastion Host"}],
               ["AWS/EC2","CPUUtilization","InstanceId",$s,{label:"SQL Server"}]]}}]}' > /tmp/panel.json
  aws cloudwatch put-dashboard --dashboard-name auditoria-cpu --dashboard-body file:///tmp/panel.json
}

trail() {
  aws cloudtrail lookup-events --max-results 12 --lookup-attributes AttributeKey=EventSource,AttributeValue=ec2.amazonaws.com \
    --query 'Events[].{Hora:EventTime,Evento:EventName,SoloLectura:ReadOnly}' --output table
}

for paso in "${@:-iam}"; do $paso; done
