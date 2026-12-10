<div align="center">

# Actividad 2.6 - ALB: grupos de destino, reglas y seguridad encadenada

![ELB](https://img.shields.io/badge/AWS-ALB-8C4FFF?style=for-the-badge&logoColor=white)
![EC2](https://img.shields.io/badge/AWS-EC2-FF9900?style=for-the-badge&logoColor=white)
![CloudFormation](https://img.shields.io/badge/AWS-CloudFormation-E7157B?style=for-the-badge&logoColor=white)
![Estado](https://img.shields.io/badge/Estado-No%20entregable-6e7781?style=for-the-badge)

**UD02 - Monitorización y alta disponibilidad en máquinas virtuales**

<img src="https://skillicons.dev/icons?i=aws,ubuntu,linux,bash" />

</div>

## Qué se pide

Poner un balanceador de aplicaciones `alb-web` delante de dos servidores web (`web-a` y `web-b`) en dos zonas, comprobar el reparto y las comprobaciones de estado, cerrar el acceso directo a las instancias con seguridad encadenada y enviar `/api/*` a un segundo grupo de destino en el puerto 8080. Actividad guiada, sin entregable. El montaje se conserva para la actividad siguiente.

## Montaje

Learner Lab, us-east-1, VPC predeterminada. Pila `clo-pln-alb` creada con [`scripts/alb-web.yaml`](scripts/alb-web.yaml), que deja el estado final de la parte 7:

| Recurso | Configuración |
|:--|:--|
| `alb-sg` | HTTP 80 desde 0.0.0.0/0 |
| `web-sg` | SSH 22 desde 213.0.86.0/23; HTTP 80 y 8080 solo desde `alb-sg` (seguridad encadenada) |
| `web-a`, `web-b` | Ubuntu 26.04, t3.micro, `vockey`, `LabInstanceProfile`, IMDSv2 obligatorio; us-east-1a y us-east-1b |
| `tg-web` | HTTP 80, comprobación en `/health.html`, umbrales 2/2, tiempo de espera 5 s, intervalo 10 s |
| `tg-api` | HTTP 8080, comprobación en `/api/health.html`, mismos valores |
| `alb-web` | Expuesto a Internet, us-east-1a y us-east-1b, agente HTTP:80 con regla `/api/*` (prioridad 10) a `tg-api` y predeterminada a `tg-web` |

La plantilla de lanzamiento `lau-pln-web` solo sirve para fijar IMDSv2 en las dos instancias. Etiquetas: `Proyecto=UD02`, `Propietario=PLN`.

### Despliegue y borrado

```bash
aws cloudformation deploy --stack-name clo-pln-alb --template-file scripts/alb-web.yaml \
  --parameter-overrides VpcId=<vpc> SubnetA=<subred-1a> SubnetB=<subred-1b>
aws cloudformation delete-stack --stack-name clo-pln-alb
```

## Respuestas rápidas

- **Detección de un fallo**: intervalo x umbral de mal estado. Por defecto 30 s x 2 = 60 s para retirarlo y 30 s x 5 = 150 s para volver a usarlo; con 10 s y umbrales 2/2, unos 20 s en cada sentido.
- **Ejercicio de la parte 7**: `tg-api` acaba en unhealthy por tiempo de espera porque `web-sg` no admite el 8080 desde `alb-sg`. Se corrige con una regla TCP 8080 con origen `alb-sg`.
- **`/var/www/api/api/`**: el ALB no reescribe la ruta, así que `/api/info.json` llega tal cual al Apache del 8080, cuya raíz es `/var/www/api`.

---

[Volver a la asignatura](../README.md)
