---
title: "Connecting VPCs. Conexión de tres VPC con peering"
author: "Pau López Núñez (paulopnun@alu.edu.gva.es)"
date: "22 de diciembre de 2026"
lang: es-ES
---

El caso está montado en el Learner Lab de AWS Academy, en us-east-1, con recursos propios. No es el escenario guiado del SimuLearn de Skill Builder, pero trabaja lo mismo: conectar VPC que nacen aisladas y comprobar qué llega y qué no.

# Escenario

Una empresa tiene una VPC central con los servicios comunes y otras dos para los departamentos de ventas y finanzas. Los dos departamentos necesitan llegar a la central por la red privada, pero no tienen por qué verse entre ellos.

| VPC | CIDR | Instancia | IP privada |
|:--|:--|:--|:--|
| `vpc-central` | 10.10.0.0/16 | `ec2-central` | 10.10.1.10 |
| `vpc-ventas` | 10.20.0.0/16 | `ec2-ventas` | 10.20.1.10 |
| `vpc-finanzas` | 10.30.0.0/16 | `ec2-finanzas` | 10.30.1.10 |

Los rangos no se solapan, que es obligatorio para poder hacer peering.

# 1. Las tres VPC

Las creé con CloudFormation (`tres-vpc.yaml`). Cada una tiene una subred, su tabla de rutas y una instancia con un servidor web pequeño que responde con su nombre. El grupo de seguridad solo admite ICMP y el puerto 80 desde 10.0.0.0/8.

![Las tres VPC del ejercicio. LabVPC y la predeterminada son de otras prácticas](../capturas/01-tres-vpc.jpg)

# 2. Prueba antes de conectar

El script `probar.sh` entra en cada instancia con Systems Manager y hace ping y una petición HTTP a las otras dos. Sin peering no llega ninguna:

![Antes del peering todo falla. La captura es de cuando faltaba la prueba desde finanzas](../capturas/02-antes-sin-conexion.jpg)

Los grupos de seguridad ya permitían el tráfico, así que lo que falta es el camino.

# 3. Crear los peerings

Creé dos conexiones desde la central, una con ventas y otra con finanzas, y las acepté:

![Las dos interconexiones en estado Activo](../capturas/03-peerings-activos.jpg)

# 4. Añadir las rutas

Con el peering activo todavía no pasa nada, hacen falta rutas en los dos extremos. La central tiene una ruta hacia cada departamento y cada departamento tiene una hacia 10.10.0.0/16.

![Tabla rt-central con una ruta por cada peering](../capturas/04-rutas-central.jpg)

# 5. Prueba después de conectar

![La central llega a las dos y cada departamento solo a la central](../capturas/05-despues-del-peering.jpg)

| Origen | A central | A ventas | A finanzas |
|:--|:-:|:-:|:-:|
| central | - | OK | OK |
| ventas | OK | - | FALLO |
| finanzas | OK | FALLO | - |

Ventas y finanzas tienen las dos peering con la central, pero no pueden usarla de paso. El peering no es transitivo: aunque pusiera en ventas una ruta a 10.30.0.0/16 por su peering, la central no reenviaría ese tráfico.

# Conclusiones

Para que dos VPC se hablen hacen falta tres cosas: el peering aceptado, las rutas en los dos lados y un grupo de seguridad que lo permita. Si falta una, el síntoma es el mismo, que no responde.

Que no sea transitivo aquí viene bien, porque los departamentos quedan separados sin configurar nada más. Si todas las VPC tuvieran que verse, harían falta tres conexiones para tres VPC, seis para cuatro y diez para cinco, y a partir de ahí es más cómodo un Transit Gateway.

Al acabar borré los peerings y la pila.
