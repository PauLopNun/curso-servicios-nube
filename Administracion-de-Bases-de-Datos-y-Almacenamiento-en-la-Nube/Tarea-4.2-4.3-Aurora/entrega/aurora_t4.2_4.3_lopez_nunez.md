---
title: "Tareas 4.2 y 4.3. Aurora aprovisionado y serverless"
author: "Pau López Núñez (paulopnun@alu.edu.gva.es)"
date: "22 de diciembre de 2026"
lang: es-ES
---

Prácticas 4.2 y 4.3 de Administración de bases de datos y almacenamiento en la nube. La 4.2 está hecha en el Learner Lab y la 4.3 en el Project Lab, las dos en us-east-1.

# Introducción

En Aurora lo que se crea es un clúster: un volumen de almacenamiento compartido y una o varias instancias que trabajan sobre él. Una de ellas es la de escritura y el resto son lectores. En la 4.2 las instancias tienen un tamaño fijo que se elige al crearlas y en la 4.3 el tamaño lo va ajustando Aurora según la carga.

# Práctica 4.2. Clúster aprovisionado

## 1. Crear el clúster

En Aurora and RDS > Crear base de datos elegí Aurora compatible con MySQL, la plantilla *Desarrollo y pruebas* y el tipo *Aprovisionada* con una clase ampliable, `db.t3.medium`. El motor es Aurora MySQL 3.10.3, compatible con MySQL 8.0.42.

![Plantilla, tipo de clúster, clase db.t3.medium y versión del motor](../capturas/01-plantilla-clase-motor.jpg)

El clúster se llama `database-aurora` y el usuario maestro es `admin`. Aquí me aparté del guion: en lugar de *Autoadministrado* dejé las credenciales en Secrets Manager, así RDS genera la contraseña y no hay que escribirla en ningún sitio.

![Identificador del clúster y credenciales en Secrets Manager](../capturas/02-identificador-credenciales.jpg)

En disponibilidad marqué crear un nodo de lectura en otra zona:

![Réplica de Aurora en una zona de disponibilidad diferente](../capturas/03-replica-otra-zona.jpg)

En conectividad, acceso público en *Sí* y un grupo de seguridad nuevo, `grupo-seguridad-acceso-aurora`:

![Acceso público y grupo de seguridad nuevo](../capturas/04-acceso-publico-sg.jpg)

La monitorización mejorada viene marcada y hay que quitarla, porque necesita crear un rol de IAM.

![Monitorización mejorada desactivada](../capturas/05-sin-monitorizacion-mejorada.jpg)

Al crearlo aparece el clúster con sus dos instancias en estado *Creando*:

![Clúster database-aurora creándose](../capturas/06-cluster-creando.jpg)

Tardó varios minutos. Al terminar, el escritor quedó en us-east-1b y el lector en us-east-1c.

![Las dos instancias disponibles en zonas distintas](../capturas/07-cluster-disponible.jpg)

## 2. Probar el escritor y el lector

El clúster tiene dos puntos de enlace: el normal, que va siempre a la instancia de escritura, y el que lleva `-ro`, que va a los lectores. Me conecté desde CloudShell con el cliente `mysql`, para lo que añadí al grupo de seguridad una regla del puerto 3306 solo para la IP de CloudShell.

Desde el escritor creé la base de datos `pruebas`. `@@aurora_server_id` dice en qué instancia estoy e `@@innodb_read_only` vale 0, o sea que se puede escribir.

![Creación de la base de datos pruebas desde el escritor](../capturas/08-escritor-crea-pruebas.jpg)

En el lector la base `pruebas` ya aparece sin haber hecho nada, porque las dos instancias usan el mismo volumen. Al intentar crear otra base de datos da el error 1836, *Running in read-only mode*.

![El lector ve la base de datos pero no deja escribir](../capturas/09-lector-solo-lectura.jpg)

Una cosa que me pasó: la primera vez probé el punto de enlace de lectura cuando el lector todavía no estaba disponible y me conectó al escritor, así que sí me dejó crear la base `otra`. La borré y repetí la prueba cuando el lector ya estaba listo.

## 3. Añadir otro lector

Con el clúster seleccionado, en Acciones > Agregar lector. Lo llamé `database-aurora-lector-2`, con la misma clase que los otros. En este formulario la monitorización mejorada vuelve a venir marcada y también la quité.

![Formulario para agregar otro lector](../capturas/10-agregar-lector.jpg)

El clúster pasa a tener 3 instancias:

![El segundo lector creándose dentro del clúster](../capturas/11-segundo-lector-creando.jpg)

## 4. Borrar el clúster

Para borrar el clúster hay que eliminar antes sus instancias. Lo hice con la CLI, sin instantánea final porque solo había una base de datos vacía:

```bash
aws rds delete-db-instance --db-instance-identifier database-aurora-lector-2 --skip-final-snapshot
aws rds delete-db-instance --db-instance-identifier database-aurora-instance-1-reader --skip-final-snapshot
aws rds delete-db-instance --db-instance-identifier database-aurora-instance-1 --skip-final-snapshot
aws rds delete-db-cluster --db-cluster-identifier database-aurora --skip-final-snapshot
```

![El clúster y sus instancias eliminándose](../capturas/12-cluster-eliminando.jpg)

# Práctica 4.3. Clúster serverless v2

## 1. Crear el clúster

Los pasos son los mismos, pero en el tipo de escalabilidad elegí *Aurora sin servidor*. En lugar de una clase de instancia se pone un rango de capacidad en ACU (cada ACU son unos 2 GiB de memoria con su parte de CPU y red). Puse un mínimo de 0 y un máximo de 16. Con el mínimo a 0 el clúster se puede pausar si pasa 5 minutos sin actividad.

![Aurora sin servidor con un rango de 0 a 16 ACU](../capturas/13-serverless-rango-acu.jpg)

El identificador es `database-aurora-pau`, otra vez con la contraseña en Secrets Manager:

![Identificador del clúster serverless](../capturas/14-serverless-identificador.jpg)

También con un nodo de lectura en otra zona, sin conectarlo a ninguna EC2:

![Réplica en otra zona y sin conexión a EC2](../capturas/15-serverless-replica.jpg)

Acceso público en *Sí*, grupo de seguridad nuevo y sin monitorización mejorada:

![Acceso público y grupo de seguridad](../capturas/16-serverless-acceso-publico-sg.jpg)

![Clúster database-aurora-pau creándose](../capturas/17-serverless-creando.jpg)

Aquí hubo un problema: aunque en el formulario pedí un grupo de seguridad nuevo, el clúster acabó con el `default` de la VPC y el mío no existía. Lo creé con la CLI y se lo asigné al clúster cuando las instancias estuvieron disponibles, porque antes no deja modificarlo.

## 2. Conexión y datos de prueba

En el Project Lab el rol no tiene permiso para usar CloudShell, así que lancé una instancia `t3.micro` llamada `cliente-aurora` en la misma VPC, con el perfil `LabInstanceProfile`, y entré por Session Manager. En el grupo de seguridad de Aurora abrí el puerto 3306 solo para el grupo de esa instancia.

Con el script `datos.sql` creé la base `pruebas` y la tabla `alumnos` con los 35 registros:

![Los 35 alumnos cargados y consulta de los primeros](../capturas/18-datos-alumnos.jpg)

## 3. Panel de CloudWatch

El panel se llama `panel-aurora-serverless` y tiene seis gráficos de líneas: `DatabaseConnections`, `Queries`, `ServerlessDatabaseCapacity`, `CPUUtilization`, `ReadIOPS` y `WriteIOPS`. Lo creé con `aws cloudwatch put-dashboard`, con una línea para el escritor (azul) y otra para el lector (naranja), y un periodo de 1 minuto.

Antes de la prueba no hay conexiones y la capacidad del escritor va bajando poco a poco:

![Panel antes de la prueba de carga](../capturas/19-panel-reposo.jpg)

## 4. Prueba de carga

Usé `mysqlslap` con 50 clientes a la vez, 100.000 consultas por iteración y 10 iteraciones:

```bash
mysqlslap -h $W -u admin --concurrency=50 --iterations=10 \
  --number-of-queries=100000 --create-schema=pruebas \
  --query='SELECT COUNT(*), AVG(edad), MAX(edad), MIN(edad) FROM alumnos;'
```

![Primera prueba, 10 iteraciones](../capturas/20-mysqlslap-10-iteraciones.jpg)

Terminó en 21 segundos, muy poco para verlo bien en unas métricas que van minuto a minuto. La repetí con 150 iteraciones, que son 15 millones de consultas, y duró 4 minutos y 34 segundos.

![Segunda prueba, 150 iteraciones](../capturas/22-mysqlslap-150-iteraciones.jpg)

Este es el panel durante la segunda prueba:

![Panel durante la carga](../capturas/21-panel-con-carga.jpg)

Y este un par de minutos después de terminar:

![Panel después de la carga](../capturas/23-panel-tras-carga.jpg)

| Métrica | Antes | Durante la carga |
|:--|:-:|:-:|
| `DatabaseConnections` | 0 | 51 |
| `Queries` | unas 10 por segundo | unas 55.000 por segundo |
| `ServerlessDatabaseCapacity` (escritor) | 1,5 ACU | 16 ACU |
| `CPUUtilization` (escritor) | 3 % | 88 % |

- La capacidad del escritor subió de 1,5 a 16 ACU, que es el máximo que había puesto, y al acabar la carga volvió a bajar a unas 2 ACU en un par de minutos.
- El lector no recibió ninguna consulta, pero su capacidad subió a la vez que la del escritor. Es lo que hace Aurora con los lectores de prioridad 0 y 1, para que puedan sustituir al escritor si falla.
- `ReadIOPS` casi no se mueve. La tabla es muy pequeña y cabe en memoria, así que las consultas no llegan a leer del disco.
- `WriteIOPS` tampoco cambia mucho, porque la prueba solo hace lecturas.

## 5. Borrar el clúster

Igual que en la 4.2, primero las instancias y después el clúster. La instancia `cliente-aurora` la dejé parada.

![Clúster serverless eliminándose](../capturas/24-serverless-eliminando.jpg)

# Conclusiones

En el clúster aprovisionado se elige el tamaño de las instancias y se paga ese tamaño aunque no se use. En el serverless solo se pone un mínimo y un máximo. En la prueba tardó pocos minutos en llegar a 16 ACU y otros pocos en bajar, así que tiene sentido para cargas que van a ratos. Para una carga constante el aprovisionado es más fácil de prever.

También hay que tener en cuenta que el lector no sirve de nada si la aplicación no se conecta a su punto de enlace. En la prueba lancé todo contra el escritor y el lector se quedó sin trabajo, aunque gastando capacidad.
