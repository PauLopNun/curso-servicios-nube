# Enunciado - Tareas 4.2 y 4.3. Aurora aprovisionado y serverless

**Fecha de entrega:** 22/12/2026

## 4.2 Clúster aprovisionado (Learner Lab)

1. Aurora compatible con MySQL, plantilla *Desarrollo y pruebas*, clúster `database-aurora`, credenciales autoadministradas
2. Clase ampliable `db.t3.medium` y un nodo de lectura en otra zona
3. Acceso público, grupo de seguridad nuevo `grupo-seguridad-acceso-aurora` y sin monitorización mejorada
4. Crear la base de datos `pruebas` desde el escritor, comprobar que se ve en el lector y que en el lector no se puede escribir
5. Añadir otra réplica de lectura y, al acabar, borrar el clúster

## 4.3 Clúster serverless v2 (Project Lab)

1. Clúster `database-aurora-nombre` con Serverless v2, rango de ACU y réplica de lectura
2. Panel de CloudWatch `panel-aurora-serverless` con `DatabaseConnections`, `Queries`, `ServerlessDatabaseCapacity`, `CPUUtilization`, `ReadIOPS` y `WriteIOPS`
3. Estresar la base de datos con `mysqlslap`, `sysbench` o el programa en Java y ver cómo cambian las métricas
4. Borrar el clúster

Hay que hacer capturas de la configuración, del panel y del panel tras la carga.
