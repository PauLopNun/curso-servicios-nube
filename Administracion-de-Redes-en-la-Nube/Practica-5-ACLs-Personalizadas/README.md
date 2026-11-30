<div align="center">

# Práctica 5 - ACLs personalizadas

![VPC](https://img.shields.io/badge/AWS-VPC-8C4FFF?style=for-the-badge&logoColor=white)
![NACL](https://img.shields.io/badge/Network-ACL-8C4FFF?style=for-the-badge&logoColor=white)
![EC2](https://img.shields.io/badge/AWS-EC2-FF9900?style=for-the-badge&logoColor=white)
![CloudFormation](https://img.shields.io/badge/AWS-CloudFormation-FF4F8B?style=for-the-badge&logoColor=white)

</div>

## Objetivo

Demostrar con `ping` que los grupos de seguridad tienen estado (la respuesta vuelve sola) y las ACL de red no (hace falta una regla de salida explícita).

| Prueba | Esperado | Resultado |
|:--|:--|:--|
| Grupo de seguridad con ICMP solo de entrada | El ping responde | 4 de 4 |
| NACL con ICMP solo de entrada | El ping no responde | 100 % de pérdida |
| NACL con ICMP de entrada y de salida | El ping responde | 4 de 4 |

## Escenario

| Recurso | Configuración |
|:--|:--|
| VPC `vpc-pln-nacl` | `10.1.0.0/16` con Internet Gateway |
| `sub-pln-sg` | `10.1.1.0/24` (1a), ACL por defecto, instancia `ec2-pln-sg` |
| `sub-pln-nacl` | `10.1.2.0/24` (1b), ACL `acl-pln`, instancia `ec2-pln-nacl` |
| `sec-pln-ping` | Entrada ICMP desde mi IP; sin regla de salida útil (solo `127.0.0.1/32`) |

Las dos instancias comparten el grupo, así que en la segunda subred lo único que cambia es la ACL.

## Contenido

| Ruta | Descripción |
|:--|:--|
| [`scripts/acls-personalizadas.yaml`](scripts/acls-personalizadas.yaml) | Plantilla de CloudFormation del escenario |
| [`capturas/`](capturas) | Capturas de cada prueba |
| [`entrega/LopezPau_NACL.pdf`](entrega/LopezPau_NACL.pdf) | Documento de entrega |
| [`enunciado.md`](enunciado.md) | Resumen del enunciado |

---

[Volver a la asignatura](../README.md)
