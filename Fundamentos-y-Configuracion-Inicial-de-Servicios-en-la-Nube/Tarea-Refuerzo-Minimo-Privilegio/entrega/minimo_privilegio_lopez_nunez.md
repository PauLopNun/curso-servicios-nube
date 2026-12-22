---
title: "Tarea de refuerzo. Acceso con privilegio mínimo y roles de IAM"
author: "Pau López Núñez (paulopnun@alu.edu.gva.es)"
date: "22 de diciembre de 2026"
lang: es-ES
---

Está hecha en el Learner Lab de AWS Academy, en us-east-1, y no en el laboratorio de Skill Builder que enlaza la tarea. El Learner Lab no deja crear usuarios ni roles, así que cambia la forma de recortar los permisos, que explico en el primer apartado.

# 1. Planteamiento

El laboratorio original crea dos roles, uno que solo consulta y otro que además gestiona, y un usuario sin permisos que asume uno u otro según lo que necesite. Yo solo tengo `LabRole`, que puede hacer casi de todo. Lo que hice fue asumirlo añadiendo una **política de sesión**.

Una política de sesión no da permisos, solo los recorta: lo que se puede hacer es lo que permiten a la vez el rol y la política. Con un único rol se consiguen así dos sesiones con permisos distintos.

| Sesión | Puede hacer |
|:--|:--|
| `solo-lectura` | `ec2:Describe*` |
| `gestion` | `ec2:Describe*`, `rds:Describe*` y parar o terminar instancias que tengan la etiqueta `Entorno=pruebas` |

# 2. Las políticas

La de consulta (`solo-lectura.json`):

```json
{
  "Sid": "DescribeProd",
  "Effect": "Allow",
  "Action": "ec2:Describe*",
  "Resource": "*"
}
```

En la de gestión (`gestion.json`) añadí una condición. Sin ella, quien asume el rol podría terminar cualquier instancia de la cuenta:

```json
{
  "Sid": "ManageProd",
  "Effect": "Allow",
  "Action": ["ec2:StopInstances", "ec2:TerminateInstances"],
  "Resource": "arn:aws:ec2:*:*:instance/*",
  "Condition": {
    "StringEquals": { "aws:ResourceTag/Entorno": "pruebas" }
  }
}
```

# 3. Quién puede asumir el rol

Eso lo decide la política de confianza del rol. La de `LabRole` admite a varios servicios de AWS y al propio `LabRole`, pero no a mi usuario del laboratorio. Desde CloudShell, `sts:AssumeRole` da `AccessDenied` (es la primera línea de la segunda captura). Desde una instancia con `LabInstanceProfile`, que ya trabaja como `LabRole`, sí funciona.

# 4. Prueba con las dos sesiones

En una instancia ejecuté `asumir.sh`, que pide credenciales de 15 minutos con cada política e intenta cinco cosas:

```bash
aws sts assume-role \
  --role-arn "arn:aws:iam::<cuenta>:role/LabRole" \
  --role-session-name gestion \
  --duration-seconds 900 \
  --policy file://gestion.json
```

![Resultado con cada sesión](../capturas/01-permitido-denegado.jpg)

| Acción | `solo-lectura` | `gestion` |
|:--|:-:|:-:|
| Ver instancias | Sí | Sí |
| Ver bases de datos | No | Sí |
| Listar buckets de S3 | No | No |
| Terminar `Web Server` (con `--dry-run`) | No | No |
| Terminar `ec2-pruebas` | No | Sí |

Con la misma sesión se puede terminar una instancia y la otra no. La diferencia es solo la etiqueta. Después comprobé que `ec2-pruebas` había acabado en `terminated` y que las demás seguían en marcha:

![Arriba, el rechazo al asumir el rol desde CloudShell. Abajo, ec2-pruebas terminada](../capturas/02-instancia-terminada.jpg)

# 5. Cortar una sesión

Si se filtran unas credenciales temporales, en IAM se pueden revocar las sesiones activas del rol. Eso añade una política que deniega todo a las sesiones anteriores a esa hora (`AWSRevokeOlderSessions`). En el Learner Lab no se puede modificar `LabRole`, así que esta parte no la he podido probar. Lo que sí hice fue pedir la duración mínima, 900 segundos, para que caduquen pronto solas.

# Conclusiones

La ventaja de los roles es que los permisos altos no se tienen siempre, se piden cuando hacen falta y caducan. Además cada sesión lleva un nombre que aparece en el ARN (`LabRole/gestion`), y con eso se puede saber quién hizo cada cosa.

De las dos políticas, lo más útil me parece la condición por etiqueta. «Puede terminar instancias» suena a un permiso concreto, pero sin la condición incluye las de producción.
