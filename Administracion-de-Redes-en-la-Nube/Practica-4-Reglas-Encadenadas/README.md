<div align="center">

# Práctica 4 - Reglas encadenadas

![VPC](https://img.shields.io/badge/AWS-VPC-8C4FFF?style=for-the-badge&logoColor=white)
![EC2](https://img.shields.io/badge/AWS-EC2-FF9900?style=for-the-badge&logoColor=white)
![SSH](https://img.shields.io/badge/SSH-Bastion-232F3E?style=for-the-badge&logoColor=white)
![CloudFormation](https://img.shields.io/badge/AWS-CloudFormation-FF4F8B?style=for-the-badge&logoColor=white)

</div>

## Objetivo

Acceder a un servidor de aplicación solo a través de un bastión, encadenando grupos de seguridad: la aplicación admite SSH únicamente cuando el origen es el grupo del bastión, y la clave privada de la aplicación nunca se copia al bastión (reenvío de agente con `ssh -A`).

| Recurso | Direccionamiento |
|:--|:--|
| VPC | `10.0.0.0/16` |
| Subred pública | `10.0.1.0/24` |
| Bastión | `10.0.1.20` |
| Aplicación | `10.0.1.30` |

## Resultado

| Comprobación | Resultado |
|:--|:--|
| `ssh -A` al bastión | Entra; en `~/.ssh` no hay ningún `.pem`, pero `ssh-add -l` ve las dos claves |
| Del bastión a `ubuntu@10.0.1.30` | Entra con `vockey2` a través del agente reenviado |
| SSH directo a la IP elástica de `mi_app` | Agota el tiempo de espera |
| Ping desde el bastión sin regla ICMP | 100 % de pérdida |
| Ping con ICMP cuyo origen es `gs_bastion` | Responde desde el bastión; desde mi equipo sigue sin responder |
| Encadenar grupos entre VPC | Sí, con VPC peering o Transit Gateway (misma región) |

## Notas

- El `labsuser.pem` local era de otro lab, así que se importó su clave pública como par `labsuser`.
- `vockey2` se generó en local con `ssh-keygen` y solo se subió la clave pública.
- El grupo de la aplicación se llama `miapp-lopez-pau` (el guion lo llama `miapp-ape-nombre`).

## Contenido

| Ruta | Descripción |
|:--|:--|
| [`scripts/reglas-encadenadas.yaml`](scripts/reglas-encadenadas.yaml) | Plantilla de CloudFormation del escenario |
| [`capturas/`](capturas) | Capturas de cada paso |
| [`entrega/LopezPau_ReglasEncadenadas.pdf`](entrega/LopezPau_ReglasEncadenadas.pdf) | Documento de entrega |
| [`enunciado.md`](enunciado.md) | Resumen del enunciado |

---

[Volver a la asignatura](../README.md)
