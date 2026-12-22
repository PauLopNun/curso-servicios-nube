<div align="center">

# Tarea de refuerzo - Mínimo privilegio con roles

![IAM](https://img.shields.io/badge/AWS-IAM-DD344C?style=for-the-badge&logoColor=white)
![STS](https://img.shields.io/badge/AWS-STS-DD344C?style=for-the-badge&logoColor=white)
![Estado](https://img.shields.io/badge/Estado-Entregada-2ea44f?style=for-the-badge)

**Un mismo rol con dos sesiones: una solo mira y la otra solo termina lo que lleva la etiqueta**

<img src="https://skillicons.dev/icons?i=aws,bash" />

</div>

## Qué se pide

Practicar el acceso con privilegio mínimo usando roles de IAM que se asumen cuando hacen falta. Resumen en [`enunciado.md`](enunciado.md).

## Realización

Hecha el 22/12/2026 en el Learner Lab. Ahí no se pueden crear roles, así que asumí `LabRole` recortándolo con políticas de sesión.

| Acción | `solo-lectura` | `gestion` |
|:--|:-:|:-:|
| Ver instancias | Sí | Sí |
| Ver bases de datos | No | Sí |
| Listar buckets de S3 | No | No |
| Terminar una instancia cualquiera | No | No |
| Terminar una con `Entorno=pruebas` | No | Sí |

## Reproducir

Usa el entorno de la [Tarea 4.4](../Tarea-4.4-Auditoria-AWS). `asumir.sh` se ejecuta dentro de una instancia con `LabInstanceProfile`:

```bash
./scripts/instancia-pruebas.sh
./scripts/asumir.sh solo-lectura
./scripts/asumir.sh gestion      # termina ec2-pruebas
```

## Contenido de esta carpeta

| Ruta | Descripción |
|:--|:--|
| [`scripts/`](scripts) | Las dos políticas en JSON y los scripts de la prueba |
| [`capturas/`](capturas) | Resultado de cada sesión y estado final de las instancias |
| [`entrega/`](entrega) | Documento de la tarea (fuente en Markdown, `.docx` y `.pdf`) |

---

[Volver a la asignatura](../README.md)
