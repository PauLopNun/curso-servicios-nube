# Enunciado - Tarea 2.2. Construcción de una arquitectura multicapa

**Fecha de entrega:** 31/12/2026

Laboratorio de AWS SkillBuilder **Architecting Highly Available Multi-Tier Applications on AWS**: WordPress en dos zonas con Aurora, EFS, balanceador y Auto Scaling. Hay que publicar una entrada cuyo título sean las iniciales.

## Entrega

Un único PDF, `CE_RSN-ARCN-UD02-Task2_2-Apellidos_Nombre.pdf`, con dos apartados.

### 1. Tabla de evidencias (número, evidencia, captura y comentario)

1. Pilas `VPCStack` y `WPLaunchConfigStack` en `CREATE_COMPLETE`
2. Clúster `MyDBCluster` con escritor y lector en zonas distintas
3. `myWPTargetGroup` con dos destinos en buen estado
4. `WP-ASG` con dos instancias `InService` en zonas distintas
5. Entrada de WordPress con el DNS del balanceador en la barra de direcciones
6. Laboratorio completado

### 2. Cuestiones (de dos a cinco líneas)

1. Por qué hay una NAT y una tabla de rutas privada por zona, y qué pasaría en la zona b si solo hubiera NAT en la a y esta cayera
2. Camino de una petición desde Internet hasta Aurora y EFS, con el grupo de seguridad y el puerto de cada salto
3. Por qué solo la primera instancia instala WordPress, y qué pasaría si cada servidor lo guardara en su EBS
4. Tiempo mínimo para marcar un servidor como no sano, y por qué se usan esos valores y 300 s de gracia
5. Quién puede ver la contraseña de los datos de usuario y con qué servicio evitarlo
