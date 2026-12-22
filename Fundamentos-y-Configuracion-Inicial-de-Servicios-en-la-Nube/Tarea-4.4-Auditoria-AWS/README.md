<div align="center">

# Tarea 4.4 - Auditoría de un entorno AWS

![IAM](https://img.shields.io/badge/AWS-IAM-DD344C?style=for-the-badge&logoColor=white)
![CloudWatch](https://img.shields.io/badge/AWS-CloudWatch-FF4F8B?style=for-the-badge&logoColor=white)
![CloudTrail](https://img.shields.io/badge/AWS-CloudTrail-E7157B?style=for-the-badge&logoColor=white)
![Estado](https://img.shields.io/badge/Estado-Realizada-0366d6?style=for-the-badge)

**Permisos, grupos de seguridad, red, disco, CPU y registro de tres servidores**

<img src="https://skillicons.dev/icons?i=aws,bash" />

</div>

## Qué se pide

Revisar los permisos de un usuario de solo lectura con el simulador de IAM, las reglas de los grupos de seguridad y el uso de CPU de las instancias. Resumen en [`enunciado.md`](enunciado.md).

## Realización

Hecha el 22/12/2026 en el Learner Lab, sobre un entorno propio con la misma estructura que el laboratorio de Skill Builder. Falta la prueba de conocimientos, que solo está en Skill Builder.

| Revisión | Resultado |
|:--|:--|
| `DeleteGroup` y `DeleteRolePolicy` | Denegación implícita con `ReadOnlyAccess` |
| Grupos de seguridad | Entrada encadenada y sin 0.0.0.0/0, salida abierta |
| Volumen del servidor web | gp3 de 8 GiB sin cifrar |
| CPU | Panel `auditoria-cpu` con las tres instancias |

## Reproducir

```bash
aws cloudformation deploy --stack-name AuditoriaStack --template-file scripts/entorno.yaml
./scripts/auditoria.sh iam sg red panel trail
```

## Contenido de esta carpeta

| Ruta | Descripción |
|:--|:--|
| [`scripts/`](scripts) | `entorno.yaml` con las tres instancias y `auditoria.sh` con las revisiones |
| [`capturas/`](capturas) | Simulador, grupos de seguridad, red, registro y panel |
| [`entrega/`](entrega) | Documento de la Tarea 4.4 (fuente en Markdown, `.docx` y `.pdf`) |

---

[Volver a la asignatura](../README.md)
