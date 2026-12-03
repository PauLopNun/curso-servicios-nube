<div align="center">

# Práctica 6 - Peering Connection entre VPCs

![VPC](https://img.shields.io/badge/AWS-VPC%20Peering-8C4FFF?style=for-the-badge&logoColor=white)
![EC2](https://img.shields.io/badge/AWS-EC2-FF9900?style=for-the-badge&logoColor=white)
![CloudFormation](https://img.shields.io/badge/AWS-CloudFormation-FF4F8B?style=for-the-badge&logoColor=white)
![SSH](https://img.shields.io/badge/SSH-Agent%20Forwarding-232F3E?style=for-the-badge&logoColor=white)

</div>

## Objetivo

Comunicar dos instancias EC2 de regiones distintas (N. Virginia y Oregón) por una interconexión de VPC, sin exponerlas a Internet, y comprobar los límites del peering: no es transitivo y no admite grupos de seguridad referenciados entre regiones.

| Región | VPC | Instancia |
|:--|:--|:--|
| us-east-1 | `vpc-A` `192.168.0.0/20` y `vpc-C` `172.16.0.0/20` | `EC2-A`, `EC2-C` |
| us-west-2 | `vpc-B` `10.0.0.0/20` y `vpc-D` `172.20.0.0/20` | `EC2-B`, `EC2-B-privada`, `EC2-D` |

## Resultado

| Comprobación | Resultado |
|:--|:--|
| Ping A ↔ B por IP y por nombre DNS | 0 % de pérdida, unos 55-64 ms |
| SSH a B saltando desde A con `ssh -A` | Funciona; desde Internet, timeout |
| Sin la ruta de vuelta en vpc-B | 100 % de pérdida |
| C → B con solo `pcx-AB` y `pcx-AC` | No llega: el peering no es transitivo |
| SG de C referenciando el SG de A (misma región) | Funciona |
| SG de C referenciando el SG de B (Oregón) | `InvalidGroup.NotFound` |
| Subred privada en vpc-B | Llega a vpc-A por el peering, sin salida a Internet |
| Malla de 4 VPC con 6 interconexiones | 12 de 12 pings correctos |

## Notas

- Las VPC se crean con CloudFormation, recurso a recurso (lo mismo que «Solo VPC» completado a mano). Las capturas 1 a 4 son de la consola y el resto, de terminal con la AWS CLI y SSH, porque la extensión del navegador se desconectaba.
- Los pasos 1-7, el ejercicio 1 y la ruta rota se hicieron en el lab de Recursos de computación. Al pasar de 9 instancias el lab terminó EC2-B, así que los ejercicios 2 y 3 y el resto de actividades se hicieron en el Learner Lab, con los mismos CIDR.
- La actividad entre cuentas diferentes queda explicada, no probada.

## Contenido

| Ruta | Descripción |
|:--|:--|
| [`scripts/vpc-region.yaml`](scripts/vpc-region.yaml) | Plantilla de una VPC con subred pública y EC2 |
| [`scripts/comprobar-malla.sh`](scripts/comprobar-malla.sh) | Los 12 pings de la malla del ejercicio 3 |
| [`capturas/`](capturas) | Capturas de cada paso |
| [`entrega/LopezPau_Peering.pdf`](entrega/LopezPau_Peering.pdf) | Documento de entrega |
| [`enunciado.md`](enunciado.md) | Resumen del enunciado |

---

[Volver a la asignatura](../README.md)
