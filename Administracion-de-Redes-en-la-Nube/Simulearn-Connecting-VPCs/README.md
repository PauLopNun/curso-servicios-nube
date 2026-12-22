<div align="center">

# Simulearn - Connecting VPCs

![VPC](https://img.shields.io/badge/AWS-VPC-8C4FFF?style=for-the-badge&logoColor=white)
![CloudFormation](https://img.shields.io/badge/AWS-CloudFormation-E7157B?style=for-the-badge&logoColor=white)
![Estado](https://img.shields.io/badge/Estado-Entregada-2ea44f?style=for-the-badge)

**Una VPC central conectada con ventas y finanzas, que no se ven entre ellas**

<img src="https://skillicons.dev/icons?i=aws,bash" />

</div>

## Qué se pide

Conectar VPC aisladas. La tarea enlaza un SimuLearn de Skill Builder y no trae más indicaciones. Resumen en [`enunciado.md`](enunciado.md).

## Realización

Hecha el 22/12/2026 en el Learner Lab con un escenario propio, no en el SimuLearn.

| Origen | A central | A ventas | A finanzas |
|:--|:-:|:-:|:-:|
| central | - | OK | OK |
| ventas | OK | - | FALLO |
| finanzas | OK | FALLO | - |

Antes del peering fallaba todo. Ventas y finanzas siguen sin verse porque el peering no es transitivo.

## Reproducir

```bash
aws cloudformation deploy --stack-name TresVPC --template-file scripts/tres-vpc.yaml
./scripts/probar.sh      # todo falla
./scripts/conectar.sh
./scripts/probar.sh
```

Para borrarlo hay que eliminar primero los dos peerings y después la pila.

## Contenido de esta carpeta

| Ruta | Descripción |
|:--|:--|
| [`scripts/`](scripts) | Plantilla con las tres VPC, conexión y prueba |
| [`capturas/`](capturas) | VPC, peerings, rutas y pruebas de antes y después |
| [`entrega/`](entrega) | Documento de la tarea (fuente en Markdown, `.docx` y `.pdf`) |

---

[Volver a la asignatura](../README.md)
