#!/usr/bin/env bash
# athena.sh "<consulta SQL>" [base de datos]
# Lanza la consulta en el workgroup primary, espera a que termine y muestra el resultado como tabla.
set -euo pipefail
SQL="$1"
BD="${2:-ath_pln}"

ID=$(aws athena start-query-execution --work-group primary \
  --query-execution-context Database="$BD" \
  --query-string "$SQL" --query QueryExecutionId --output text)

while :; do
  ESTADO=$(aws athena get-query-execution --query-execution-id "$ID" \
    --query QueryExecution.Status.State --output text)
  case $ESTADO in
    SUCCEEDED) break ;;
    FAILED|CANCELLED)
      aws athena get-query-execution --query-execution-id "$ID" \
        --query QueryExecution.Status.StateChangeReason --output text
      exit 1 ;;
  esac
  sleep 1
done

aws athena get-query-results --query-execution-id "$ID" --output json |
  jq -r '.ResultSet.Rows[] | [.Data[].VarCharValue // ""] | @tsv' |
  column -t -s $'\t'
aws athena get-query-execution --query-execution-id "$ID" \
  --query 'QueryExecution.Statistics.[DataScannedInBytes,TotalExecutionTimeInMillis]' \
  --output text | awk '{printf "(%s bytes analizados, %s ms)\n", $1, $2}'
