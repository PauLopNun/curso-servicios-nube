<div align="center">

# Tareas 4.2 y 4.3 - Aurora aprovisionado y serverless

![Aurora](https://img.shields.io/badge/AWS-Aurora-527FFF?style=for-the-badge&logoColor=white)
![CloudWatch](https://img.shields.io/badge/AWS-CloudWatch-FF4F8B?style=for-the-badge&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Estado](https://img.shields.io/badge/Estado-Entregada-2ea44f?style=for-the-badge)

**Un clúster de Aurora con instancias fijas y otro que escala solo según la carga**

<img src="https://skillicons.dev/icons?i=aws,mysql,bash" />

</div>

## Qué se pide

Crear un clúster de Aurora MySQL aprovisionado, comprobar qué puede hacer el escritor y qué el lector y añadir otra réplica (4.2). Después, un clúster serverless v2 con un panel de CloudWatch y una prueba de carga para ver cómo escala (4.3). Resumen en [`enunciado.md`](enunciado.md).

## Realización

Hecho el 22/12/2026 en us-east-1: la 4.2 en el Learner Lab y la 4.3 en el Project Lab.

| Parte | Resultado |
|:--|:--|
| 4.2 Clúster | `database-aurora`, Aurora MySQL 3.10.3 en `db.t3.medium`, escritor en us-east-1b y lector en us-east-1c |
| 4.2 Escritor y lector | La base `pruebas` creada en el escritor se ve en el lector, que rechaza escribir con el error 1836 |
| 4.2 Otra réplica | `database-aurora-lector-2` añadida con *Agregar lector* |
| 4.3 Clúster | `database-aurora-pau`, serverless v2 de 0 a 16 ACU con un lector |
| 4.3 Panel | `panel-aurora-serverless` con seis métricas, separadas por instancia |
| 4.3 Carga | 15 millones de consultas en 4 min 34 s con `mysqlslap`: de 1,5 a 16 ACU y 88 % de CPU en el escritor |

Los dos clústeres se borraron al acabar.

## Reproducir la carga

Desde una máquina con acceso al puerto 3306 del clúster y el cliente de MySQL o MariaDB:

```bash
mysql -h "$DBHOST" -u admin -p --default-character-set=utf8mb4 < scripts/datos.sql
DBHOST=<endpoint> DBUSER=admin MYSQL_PWD=<contraseña> ./scripts/carga.sh 150
```

## Contenido de esta carpeta

| Ruta | Descripción |
|:--|:--|
| [`scripts/`](scripts) | `datos.sql` con la tabla de alumnos y `carga.sh` con la prueba de `mysqlslap` |
| [`capturas/`](capturas) | Capturas de la configuración, las pruebas y el panel |
| [`entrega/`](entrega) | Documento de las Tareas 4.2 y 4.3 (fuente en Markdown, `.docx` y `.pdf`) |

---

[Volver a la asignatura](../README.md)
