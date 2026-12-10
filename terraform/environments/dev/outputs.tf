output "vpc_id" {
  description = "ID de la VPC principal"
  value       = aws_vpc.inventario.id
}

output "public_subnets" {
  description = "Subredes publicas"
  value = [
    aws_subnet.public_a.id,
    aws_subnet.public_b.id
  ]
}

output "compute_subnets" {
  description = "Subredes privadas de computo"
  value = [
    aws_subnet.compute_a.id,
    aws_subnet.compute_b.id
  ]
}

output "application_subnets" {
  description = "Subredes privadas de aplicaciones"
  value = [
    aws_subnet.app_a.id,
    aws_subnet.app_b.id
  ]
}

output "data_subnets" {
  description = "Subredes privadas de datos"
  value = [
    aws_subnet.data_a.id,
    aws_subnet.data_b.id
  ]
}

output "internet_gateway_id" {
  description = "ID del Internet Gateway"
  value       = aws_internet_gateway.inventario.id
}

output "s3_bucket" {
  description = "Bucket de almacenamiento"
  value       = aws_s3_bucket.inventario.bucket
}

output "alb_dns" {
  description = "Direccion DNS del balanceador"
  value       = aws_lb.inventario.dns_name
}

output "rds_endpoint" {
  description = "Endpoint de PostgreSQL"
  value       = aws_db_instance.inventario.endpoint
}

output "redis_endpoint" {
  description = "Endpoint de Redis"
  value       = aws_elasticache_replication_group.inventario.primary_endpoint_address
}

output "ecr_repository" {
  description = "Repositorio de imagenes Docker"
  value       = aws_ecr_repository.inventario.repository_url
}

output "autoscaling_group" {
  description = "Grupo de escalamiento"
  value       = aws_autoscaling_group.inventario.name
}