#!/usr/bin/env bash
# comprobar-malla.sh <ip-publica-EC2-A> <ip-publica-EC2-C>
# Desde cada EC2 hace ping a la IP privada de las otras tres (12 pings).
# A y C se alcanzan por SSH desde mi IP; B y D solo admiten SSH desde vpc-A, asi que se salta por A (-J).
# Necesita la clave en el agente: eval $(ssh-agent); ssh-add labsuser.pem
A_PUB=$1
C_PUB=$2
declare -A PRIV=([A]=192.168.0.202 [B]=10.0.0.233 [C]=172.16.0.133 [D]=172.20.0.38)
O="-o StrictHostKeyChecking=accept-new -o LogLevel=ERROR"

for ORIGEN in A B C D; do
  case $ORIGEN in
    A) DESTINO_SSH="ec2-user@$A_PUB"; SALTO="" ;;
    C) DESTINO_SSH="ec2-user@$C_PUB"; SALTO="" ;;
    *) DESTINO_SSH="ec2-user@${PRIV[$ORIGEN]}"; SALTO="-J ec2-user@$A_PUB" ;;
  esac
  OTRAS=""
  for D in A B C D; do [ $D != $ORIGEN ] && OTRAS="$OTRAS $D:${PRIV[$D]}"; done
  ssh $O $SALTO $DESTINO_SSH "for p in $OTRAS; do
      n=\${p%%:*}; ip=\${p#*:}
      r=\$(ping -c 3 -W 2 -q \$ip | awk -F'[ /,]+' '/packet loss/{l=\$0} /rtt/{a=\$7} END{split(l,x,\", \"); printf \"%s, media %s ms\", x[3], a}')
      echo \"EC2-$ORIGEN -> EC2-\$n (\$ip): \$r\"
    done"
done
