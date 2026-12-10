# Subredes privadas de aplicaciones.
resource "aws_elasticache_subnet_group" "inventario" {
  name = "inventario-cache-subnets"

  subnet_ids = [
    aws_subnet.app_a.id,
    aws_subnet.app_b.id
  ]
}

# Redis con replica y failover automatico.
resource "aws_elasticache_replication_group" "inventario" {
  replication_group_id = "inventario-redis-dev"
  description          = "Cache del sistema de inventario"

  engine         = "redis"
  engine_version = "7.1"
  node_type      = "cache.t3.micro"
  port           = 6379

  num_cache_clusters         = 2
  automatic_failover_enabled = true
  multi_az_enabled           = true

  subnet_group_name  = aws_elasticache_subnet_group.inventario.name
  security_group_ids = [aws_security_group.redis.id]

  at_rest_encryption_enabled = true
  transit_encryption_enabled = true

  tags = {
    Name = "inventario-redis-dev"
  }
}