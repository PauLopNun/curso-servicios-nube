# Práctica 6: Peering Connection entre VPCs

- Curso: Administración de redes en la nube
- Tarea en Aules: Tarea 2 15 peering
- Documento original: `Materiales/aws2_15inter-vpc_Presentacion.pdf` (local)

Comunicar dos instancias EC2 de regiones distintas a través de una interconexión de VPC (VPC Peering), sin que sean accesibles desde fuera de las redes privadas. Sin datos de usuario: solo se configuran los grupos de seguridad.

## Escenario

| Región | VPC | CIDR |
|:--|:--|:--|
| A · N. Virginia (us-east-1) | `vpc-A` | `192.168.0.0/20` |
| B · Oregón (us-west-2) | `vpc-B` | `10.0.0.0/20` |

## Pasos

1. Crear una VPC con subred pública en cada región (asistente «VPC y más»). Los CIDR no pueden solaparse.
2. Desde la región A, crear la interconexión `intervpcA-B` hacia `vpc-B` en Oregón.
3. Desde Oregón, aceptar la solicitud.
4. Habilitar la resolución de DNS en la interconexión.
5. En cada tabla de rutas, ruta a la red remota con destino la interconexión (`pcx-…`).
6. En cada grupo de seguridad, «Todos los ICMP - IPv4» con origen el CIDR de la otra VPC.
7. Ping entre las dos EC2 por IP privada y por nombre DNS interno.

## Actividades

- Repetir el proceso entre cuentas de AWS diferentes (por parejas o tríos).
- Crear en VPC-B una subred privada con una tabla de rutas que apunte a VPC-A mediante el peering.
- Modificar la tabla de rutas de una región y comprobar que deja de funcionar.
- Comprobar que el peering entre regiones no es transitivo.
- Montar el escenario desde cero eligiendo solo «VPC» en lugar de «VPC y más».

## Ejercicios de ampliación

1. SSH privado entre regiones: entrar a EC2-B (Oregón) saltando desde EC2-A, sin abrir su puerto 22 a Internet ni copiar claves (resuelto en el guion).
2. Tercera VPC y SG referenciados: VPC-C (`172.16.0.0/20`) en N. Virginia con peering A-C; en su SG, ICMP con origen el ID del SG de VPC-A. ¿Se puede referenciar el SG de VPC-B (Oregón)? ¿Llega C a B? Justificarlo (solo enunciado).
3. Malla completa entre 4 VPC (A, B, C y VPC-D `172.20.0.0/20` en Oregón): cuántas interconexiones hacen falta y las 4 tablas de rutas (resuelto en el guion).
