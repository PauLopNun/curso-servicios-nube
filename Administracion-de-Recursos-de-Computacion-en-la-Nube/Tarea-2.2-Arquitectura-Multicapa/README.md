<div align="center">

# Tarea 2.2 - Construcción de una arquitectura multicapa

![EC2](https://img.shields.io/badge/AWS-Auto%20Scaling-FF9900?style=for-the-badge&logoColor=white)
![Aurora](https://img.shields.io/badge/AWS-Aurora-527FFF?style=for-the-badge&logoColor=white)
![CloudFormation](https://img.shields.io/badge/AWS-CloudFormation-E7157B?style=for-the-badge&logoColor=white)
![WordPress](https://img.shields.io/badge/WordPress-21759B?style=for-the-badge&logo=wordpress&logoColor=white)
![Estado](https://img.shields.io/badge/Estado-Entregada-2ea44f?style=for-the-badge)

**WordPress en dos zonas con balanceador, Auto Scaling, Aurora y EFS**

<img src="https://skillicons.dev/icons?i=aws,wordpress,mysql,bash" />

</div>

## Qué se pide

Montar WordPress en alta disponibilidad, publicar una entrada con las iniciales, aportar las evidencias y contestar cinco cuestiones. Resumen en [`enunciado.md`](enunciado.md).

## Realización

Hecha el 22/12/2026 en el Learner Lab con plantillas propias. No está hecha en Skill Builder, así que falta la captura de laboratorio completado.

| Capa | Recursos |
|:--|:--|
| Red | VPC con seis subredes en us-east-1a y us-east-1b, una NAT y una tabla privada por zona |
| Entrada | `myWPAppALB` y `myWPTargetGroup`, con comprobación en `/wp-login.php` |
| Servidores | `WP-ASG` de 2 a 4 instancias, con seguimiento de CPU al 50 % |
| Datos | `mydbcluster` con escritor y lector, y `myWPEFS` para los archivos de WordPress |
| Claves | En Secrets Manager, los datos de usuario solo llevan el ARN |

## Reproducir

```bash
./scripts/desplegar.sh    # unos 20 minutos, casi todo Aurora
./scripts/borrar.sh
```

## Contenido de esta carpeta

| Ruta | Descripción |
|:--|:--|
| [`scripts/`](scripts) | Tres plantillas de CloudFormation y los scripts para desplegar y borrar |
| [`capturas/`](capturas) | Evidencias |
| [`entrega/`](entrega) | Documento de la Tarea 2.2 (fuente en Markdown, `.docx` y `.pdf`) |

---

[Volver a la asignatura](../README.md)
