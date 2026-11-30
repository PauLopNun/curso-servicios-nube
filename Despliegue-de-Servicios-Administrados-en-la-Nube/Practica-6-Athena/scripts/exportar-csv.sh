#!/usr/bin/env bash
# Exporta a CSV el uso de CPU desde la API de Grafana y desde Prometheus, para cargarlo en Athena.
# Uso: ./exportar-csv.sh <ip-publica> [inicio HH:MM] [fin HH:MM]
set -euo pipefail
IP=$1
G=http://$IP:3000
P=http://$IP:9090
S=$(date -d "${2:-30 min ago}" +%s)
E=$(date -d "${3:-now}" +%s)
F='localtime | strftime("%Y-%m-%d %H:%M:%S")'
CPU='100 - (avg(rate(node_cpu_seconds_total{mode="idle"}[1m])) * 100)'

# Grafana: la ruta del enunciado (/api/datasources/proxy/<id>/...) da 404 en Grafana 13; se usa el uid
curl -s -u admin:admin -G "$G/api/datasources/proxy/uid/prometheus/api/v1/query_range" \
  --data-urlencode "query=$CPU" -d start=$S -d end=$E -d step=60 |
  jq -r '"tiempo,cpu", (.data.result[0].values[] | "\(.[0] | '"$F"'),\(.[1])")' > grafana-api-cpu.csv

# Prometheus: format=csv no existe, la respuesta siempre es JSON y se convierte con jq
curl -s -G "$P/api/v1/query_range" \
  --data-urlencode 'query=100 - rate(node_cpu_seconds_total{mode="idle"}[1m]) * 100' \
  -d start=$S -d end=$E -d step=60 |
  jq -r '"tiempo,nucleo,cpu", (.data.result[] | .metric.cpu as $n | .values[] | "\(.[0] | '"$F"'),\($n),\(.[1])")' > prom-cpu.csv

curl -s -G "$P/api/v1/query_range" \
  --data-urlencode 'query=avg(100 - rate(node_cpu_seconds_total{mode="idle"}[1m]) * 100)' \
  -d start=$S -d end=$E -d step=60 |
  jq -r '"tiempo,cpu_media", (.data.result[0].values[] | "\(.[0] | '"$F"'),\(.[1])")' > prom-cpu-media.csv

wc -l grafana-api-cpu.csv prom-cpu.csv prom-cpu-media.csv
