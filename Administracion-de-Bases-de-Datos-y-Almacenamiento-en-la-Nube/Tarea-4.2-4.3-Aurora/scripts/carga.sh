#!/bin/bash
# Lanza una carga de lecturas con mysqlslap contra el escritor de Aurora.
# Uso: DBHOST=<endpoint> DBUSER=admin MYSQL_PWD=<contraseña> ./carga.sh [iteraciones]
set -euo pipefail
: "${DBHOST:?Falta DBHOST}" "${DBUSER:?Falta DBUSER}" "${MYSQL_PWD:?Falta MYSQL_PWD}"
export MYSQL_PWD

mysqlslap -h "$DBHOST" -u "$DBUSER" \
  --concurrency=50 --iterations="${1:-10}" --number-of-queries=100000 \
  --create-schema=pruebas \
  --query="SELECT COUNT(*), AVG(edad), MAX(edad), MIN(edad) FROM alumnos;"
