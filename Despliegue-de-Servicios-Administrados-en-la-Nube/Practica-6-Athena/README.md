<div align="center">

# Práctica 6 - Athena

![Athena](https://img.shields.io/badge/AWS-Athena-8C4FFF?style=for-the-badge&logoColor=white)
![S3](https://img.shields.io/badge/AWS-S3-569A31?style=for-the-badge&logoColor=white)
![Grafana](https://img.shields.io/badge/Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white)
![Prometheus](https://img.shields.io/badge/Prometheus-E6522C?style=for-the-badge&logo=prometheus&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)

</div>

## Objetivo

Consultar con SQL desde Athena ficheros CSV guardados en S3, y sacar esos CSV de las métricas de Grafana y Prometheus.

## Entorno

| Recurso | Configuración |
|:--|:--|
| Bucket `s3b-pln-athena-992382802532` | `datos/data.csv` (cuatro líneas) y `resultados/` para las consultas de Athena |
| Pila `clo-pln-athena-grafana` | [`scripts/grafana-prometheus.yaml`](scripts/grafana-prometheus.yaml) |
| Instancia `ec2-pln-grafana` | `t3.small` con Node Exporter, Prometheus y Grafana, montada con el script de la [Tarea 3.2](../Tarea-3.2-Grafana) |
| Grupo `sec-pln-grafana` | 3000, 9090 y 22 desde mi IP |

## Resultado

| Tabla de Athena | Origen del CSV | Resultado |
|:--|:--|:--|
| `datos` | `data.csv` de cuatro líneas | `a` 1, `b` 1, `c` 2 |
| `cpu_grafana` | Inspect > Data > Download CSV | 101 muestras, media 9,38 %, máximo 39,1 % durante la carga |
| `prom_cpu` | `query_range` de Prometheus por núcleo | Núcleo 0: media 9,11 %; núcleo 1: media 11,89 % y máximo 50,87 % |
| `prom_cpu_media` | `query_range` con `avg(...)` | Coincide con la media de los núcleos minuto a minuto |

## Notas

- La ruta del enunciado `/api/datasources/proxy/<id>/...` da 404 en Grafana 13; funciona `/api/datasources/proxy/uid/prometheus/api/v1/...`.
- Prometheus no tiene `format=csv`: devuelve JSON siempre y se convierte con `jq`.
- El CSV de Grafana trae la CPU con `%`; se guarda como `string` y se convierte en la consulta.
- La carga para las gráficas se generó con `stress-ng` y descargas entre las 18:19 y las 18:25.

## Contenido

| Ruta | Descripción |
|:--|:--|
| [`scripts/grafana-prometheus.yaml`](scripts/grafana-prometheus.yaml) | Plantilla de CloudFormation de la instancia |
| [`scripts/dashboard-athena.json`](scripts/dashboard-athena.json) | Dashboard con las cuatro métricas de la actividad 1 |
| [`scripts/athena.sh`](scripts/athena.sh) | Lanza una consulta en Athena y muestra el resultado |
| [`scripts/exportar-csv.sh`](scripts/exportar-csv.sh) | Exporta la CPU a CSV desde Grafana y Prometheus |
| [`scripts/*.csv`](scripts) | Los CSV consultados en Athena |
| [`capturas/`](capturas) | Capturas de cada paso |
| [`entrega/athena_p6_lopez_nunez.pdf`](entrega/athena_p6_lopez_nunez.pdf) | Documento de entrega |
| [`enunciado.md`](enunciado.md) | Resumen del enunciado |

---

[Volver a la asignatura](../README.md)
