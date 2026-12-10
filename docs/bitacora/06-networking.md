# Avance 06 - Networking y seguridad

## Objetivo

Completar la infraestructura de red del sistema de inventario
en AWS mediante Terraform.

## Implementacion

- Internet Gateway.
- Seis subredes privadas.
- Dos NAT Gateway.
- Tablas de rutas publicas y privadas.
- Asociaciones de subredes.
- Security Groups para ALB, EC2, Lambda, RDS y Redis.
- Outputs de Terraform.

## Comandos utilizados

terraform fmt
terraform validate
terraform plan

## Resultado

Se completo la configuracion de la capa de red y seguridad
de acuerdo con el diagrama arquitectonico.

El despliegue queda sujeto a la validacion del plan,
los permisos de AWS y la disponibilidad de presupuesto.