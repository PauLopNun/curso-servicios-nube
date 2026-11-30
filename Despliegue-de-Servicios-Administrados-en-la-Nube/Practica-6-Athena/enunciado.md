# Práctica 6: Athena

- Curso: Despliegue de servicios administrados en la nube
- Tarea en Aules: aws3 03 athena
- Documento original: `Materiales/aws3_03_athena.pdf` (local)

Consultar con SQL, desde Athena, ficheros CSV guardados en S3, y obtener esos CSV a partir de las métricas de Grafana y Prometheus.

## Pasos

1. Preparar un `data.csv` de cuatro líneas y subirlo a un bucket.
2. En Athena, crear una base de datos y una tabla sobre ese fichero y lanzar consultas.
3. En Grafana, pasar un panel a vista de tabla, inspeccionar los datos (Inspect > Data) y descargar el CSV.
4. Crear en Athena la tabla de ese CSV indicando los tipos de las columnas, el delimitador `,` y el salto de línea `\n`.

## Actividades

- Añadir al panel el uso promedio de CPU, el ancho de banda de entrada y de salida y el porcentaje de disco usado.
- Obtener un CSV de Grafana con `curl -X GET http://<grafana-server>/api/datasources/proxy/<data-source-id>/query?query=<your-query>` para el porcentaje de uso de CPU.
- Consultar Prometheus directamente con `http://<prometheus-server>/api/v1/query_range?query=<your-query>&start=<start-time>&end=<end-time>&step=60&format=csv`, primero con el uso de CPU y luego con el uso promedio de CPU.
