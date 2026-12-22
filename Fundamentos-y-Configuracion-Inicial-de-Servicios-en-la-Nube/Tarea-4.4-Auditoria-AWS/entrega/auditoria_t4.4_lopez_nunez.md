---
title: "Tarea 4.4. Auditoría de un entorno AWS"
author: "Pau López Núñez (paulopnun@alu.edu.gva.es)"
date: "22 de diciembre de 2026"
lang: es-ES
---

La auditoría está hecha en el Learner Lab de AWS Academy sobre un entorno que monté con CloudFormation, copiando la estructura del laboratorio *Performing a Basic Audit of your AWS Environment*: un servidor web, un host bastión y un servidor SQL con sus grupos de seguridad. Las tres instancias son Amazon Linux, porque lo que se revisa es la configuración y no el sistema. No está hecha en Skill Builder, así que no incluye la prueba de conocimientos ni la captura de laboratorio finalizado.

# 1. Permisos en IAM

En el simulador de políticas nuevo, en modo *Personalizado*, cargué el contenido de `IAMReadOnlyAccess` y probé `DeleteGroup` y `DeleteRolePolicy`. En el Learner Lab no se pueden crear usuarios ni grupos, por eso simulé la política directamente.

![Las dos acciones denegadas en el simulador](../capturas/01-simulador-iam.jpg)

Repetí la prueba por CLI con `ReadOnlyAccess`, que es la política que usa el laboratorio, y añadí dos acciones de consulta para comparar:

![Simulación de ReadOnlyAccess con la CLI](../capturas/02-simulador-cli.jpg)

**Punto 14. Por qué se denegaron las dos acciones.** Porque ninguna instrucción de la política las permite. `ReadOnlyAccess` solo tiene acciones de consulta, y en IAM lo que no está permitido se deniega. Es una denegación implícita (`implicitDeny`), no hay ningún `Deny` escrito.

# 2. Grupos de seguridad

![Reglas de los tres grupos de seguridad](../capturas/03-grupos-seguridad.jpg)

**Punto 21. Reglas de entrada del servidor web.** HTTP (80) y HTTPS (443) desde 10.10.10.0/24, y RDP (3389) solo desde el grupo de seguridad del bastión.

**Punto 24. Reglas del host bastión.** De entrada, SSH (22) y RDP (3389) desde 10.10.10.0/24. De salida, todo el tráfico a cualquier destino.

**Puntos 27 y 28. Reglas de SQL Server.** De entrada, SQL (1433) desde el grupo del servidor web y RDP (3389) desde el grupo del bastión. De salida, todo el tráfico. El origen es el identificador de otro grupo y no una IP, así que la regla sigue valiendo aunque cambien las instancias.

Ningún grupo está abierto a Internet. Lo que se podría ajustar es la salida, que está abierta en los tres.

# 3. Red, disco y registro

![ACL de red, volumen del servidor web y últimos eventos de CloudTrail](../capturas/04-acl-volumen-cloudtrail.jpg)

- La ACL es la predeterminada: la regla 100 deja pasar todo, de entrada y de salida. El filtrado depende solo de los grupos de seguridad.
- El volumen del servidor web es un gp3 de 8 GiB **sin cifrar**. En una auditoría real lo señalaría.
- En CloudTrail se ve quién hace qué. Casi todo son consultas (`Describe*`) y destaca `RunInstances`, que es la única que cambió algo.

# 4. Uso de CPU

Para tener las tres instancias juntas creé el panel `auditoria-cpu`. A cada una le puse una carga de distinta duración para que hubiera algo que ver.

![CPUUtilization de las tres instancias en un mismo panel](../capturas/05-panel-cpu.jpg)

# Conclusiones

| Revisión | Resultado |
|:--|:--|
| Permisos de solo lectura | Correcto, no pueden borrar |
| Entrada de los grupos de seguridad | Correcta, encadenada y sin 0.0.0.0/0 |
| Salida de los grupos de seguridad | Mejorable, abierta a todo |
| ACL de red | La predeterminada, no filtra |
| Cifrado del volumen | Falta |
| Registro en CloudTrail | Correcto |
