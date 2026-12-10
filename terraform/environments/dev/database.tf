# Grupo de subredes privadas para RDS.
resource "aws_db_subnet_group" "inventario" {
  name = "inventario-db-subnets"

  subnet_ids = [
    aws_subnet.data_a.id,
    aws_subnet.data_b.id
  ]

  tags = {
    Name = "inventario-db-subnets-dev"
  }
}

# Base de datos PostgreSQL.
resource "aws_db_instance" "inventario" {
  identifier = "inventario-postgres-dev"

  engine         = "postgres"
  engine_version = "16"
  instance_class = "db.t3.micro"

  allocated_storage     = 20
  max_allocated_storage = 0
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = "inventario"
  username = "inventario"
  port     = 5432

  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.inventario.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  multi_az            = false
  publicly_accessible = false

  backup_retention_period = 1
  backup_window           = "03:00-04:00"

  skip_final_snapshot = true
  deletion_protection = false

  tags = {
    Name = "inventario-postgres-dev"
  }
}