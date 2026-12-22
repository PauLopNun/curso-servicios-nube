---
title: "Tarea 2.2. Construcción de una arquitectura multicapa"
author: "Pau López Núñez (paulopnun@alu.edu.gva.es)"
date: "22 de diciembre de 2026"
lang: es-ES
---

La arquitectura es la del laboratorio *Architecting Highly Available Multi-Tier Applications on AWS*, pero la desplegué en el Learner Lab de AWS Academy con mis propias plantillas de CloudFormation. Mantuve los nombres de los recursos que pide la tarea. Al no hacerla en Skill Builder no tengo la captura de laboratorio completado (evidencia 6).

Hay otros dos cambios:

- La contraseña de Aurora la genera RDS y se guarda en Secrets Manager, no va escrita en los datos de usuario.
- El clúster aparece como `mydbcluster` porque RDS pasa los identificadores a minúsculas.

# 1. Evidencias

| Nº | Evidencia | Captura | Comentario |
|:-:|:-----------------|:---------|:-----------------------|
| 1 | Pilas en `CREATE_COMPLETE` | Evidencia 1 | `VPCStack` y `WPLaunchConfigStack` creadas sin errores |
| 2 | Clúster de Aurora | Evidencia 2 | Escritor en us-east-1a y lector en us-east-1b |
| 3 | `myWPTargetGroup` | Evidencia 3 | Dos destinos en buen estado |
| 4 | `WP-ASG` | Evidencia 4 | Dos instancias `InService`, una por zona |
| 5 | Entrada de WordPress | Evidencia 5 | Título PLN, abierta con el DNS del balanceador |
| 6 | Laboratorio completado | No hay | Hecho en el Learner Lab, no en Skill Builder |

Las capturas van debajo a tamaño completo para que se puedan leer.

## Evidencia 1. Pilas en CREATE_COMPLETE

![VPCStack y WPLaunchConfigStack en CREATE_COMPLETE](../capturas/01-pilas.jpg)

`VPCStack` crea la red y los grupos de seguridad y `WPLaunchConfigStack` la plantilla de lanzamiento. Añadí `WPDatosStack` con Aurora, EFS y el balanceador. `AuditoriaStack` es de otra tarea.

## Evidencia 2. Clúster de Aurora en dos zonas

![Escritor en us-east-1a y lector en us-east-1b](../capturas/02-aurora.jpg)

El escritor está en us-east-1a y el lector en us-east-1b. Si cae la primera zona, el lector pasa a ser el escritor.

## Evidencia 3. Grupo de destino

![Los dos destinos de myWPTargetGroup en buen estado](../capturas/03-grupo-destino.jpg)

Los dos servidores responden bien a `/wp-login.php`. Esa página ejecuta PHP y WordPress, así que comprueba más que un archivo fijo.

## Evidencia 4. Grupo de Auto Scaling

![WP-ASG con dos instancias InService](../capturas/04-auto-scaling.jpg)

`WP-ASG` mantiene dos instancias, una por zona, y puede llegar a cuatro si la CPU media pasa del 50 %.

## Evidencia 5. Entrada publicada

![Entrada PLN abierta con el DNS del balanceador](../capturas/05-entrada-wordpress.jpg)

La entrada se titula con mis iniciales, PLN, y se abre con el DNS del balanceador. El texto está en Aurora y los archivos de WordPress en EFS, por eso da igual qué servidor conteste.

## Evidencia 6. Laboratorio completado

No la tengo, por lo que explico al principio.

# 2. Cuestiones

**1. ¿Por qué hay una NAT y una tabla de rutas privada por zona?**

Para que cada zona salga a Internet sin depender de la otra. Una tabla de rutas solo puede mandar 0.0.0.0/0 a una NAT, así que hace falta una tabla por zona. Si solo hubiera NAT en la zona a y esta cayera, los servidores de la b seguirían atendiendo a través del balanceador, pero no podrían descargar paquetes ni llamar a las API de AWS. Una instancia nueva ni siquiera terminaría de instalarse. Además, el tráfico de la b hacia la NAT de la a se paga como tráfico entre zonas.

**2. ¿Qué camino sigue una petición desde Internet?**

El navegador entra por la puerta de enlace de Internet y llega al balanceador en las subredes públicas, puerto 80, con el grupo de seguridad abierto a 0.0.0.0/0. El balanceador la pasa a un servidor en una subred privada, también al 80, que solo admite el grupo del balanceador. El servidor consulta Aurora por el 3306 (`RDSSecurityGroup`) y lee los archivos de EFS por el 2049 (`EFSMountTargetSecurityGroup`), y los dos solo admiten el grupo de los servidores.

**3. ¿Por qué solo instala WordPress la primera instancia?**

Porque los archivos y la base de datos son comunes. La primera coge un bloqueo en EFS, instala y deja una marca, y la segunda espera, ve la marca y solo arranca Apache. Si cada servidor lo guardara en su EBS, una imagen subida desde uno no estaría en el otro y saldría o no según a cuál mandara el balanceador. También se perdería al reemplazar la instancia.

**4. ¿Cuánto tarda en marcarse un servidor como no sano?**

Con 10 fallos seguidos y una comprobación cada 60 segundos, unos 10 minutos. Son valores tolerantes a propósito, porque la primera instalación es lenta y una instancia que aún está trabajando no debería descartarse. Los 300 segundos de gracia hacen lo mismo en Auto Scaling: durante ese tiempo no la reemplaza aunque falle. A cambio, un servidor que se rompa de verdad sigue recibiendo peticiones bastante tiempo, así que en producción los bajaría.

**5. ¿Quién puede ver la contraseña si va en los datos de usuario?**

Cualquiera que pueda leer la plantilla de lanzamiento o los atributos de la instancia (`ec2:DescribeLaunchTemplateVersions` y `ec2:DescribeInstanceAttribute`) y cualquiera que entre en el servidor, porque se leen desde los metadatos. Solo van en base64, que no es cifrado. Se evita con Secrets Manager. En mi despliegue los datos de usuario llevan solo el ARN del secreto y la instancia lo lee al arrancar con su rol.

# Problemas que tuve

- La primera vez que se usa Auto Scaling en una cuenta se crea su rol de servicio. Mi grupo se creó antes de que estuviera listo y se quedó sin lanzar instancias. Lo borré y lo volví a crear.
- WordPress no se instalaba y el balanceador devolvía un 403. En `/var/log/cloud-init-output.log` vi dos fallos seguidos: el paquete en español todavía no existe para la última versión y WP-CLI necesita la extensión zip de PHP para descomprimir. Lo resolví bajando el `.tar.gz` y usando WP-CLI solo para configurar.
