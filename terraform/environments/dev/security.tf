# Grupo de seguridad del balanceador.
resource "aws_security_group" "alb" {
  name        = "inventario-sg-alb-dev"
  description = "Acceso al balanceador de carga"
  vpc_id      = aws_vpc.inventario.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "inventario-sg-alb-dev"
  }
}

# Grupo de seguridad de las instancias EC2.
resource "aws_security_group" "ec2" {
  name        = "inventario-sg-ec2-dev"
  description = "Acceso a la aplicacion desde el ALB"
  vpc_id      = aws_vpc.inventario.id

  ingress {
    description     = "Aplicacion web"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "inventario-sg-ec2-dev"
  }
}

# Grupo de seguridad de Lambda.
resource "aws_security_group" "lambda" {
  name        = "inventario-sg-lambda-dev"
  description = "Comunicacion de las funciones Lambda"
  vpc_id      = aws_vpc.inventario.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "inventario-sg-lambda-dev"
  }
}

# Grupo de seguridad de PostgreSQL.
resource "aws_security_group" "rds" {
  name        = "inventario-sg-rds-dev"
  description = "Acceso privado a PostgreSQL"
  vpc_id      = aws_vpc.inventario.id

  ingress {
    description = "Conexion desde EC2 y Lambda"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"

    security_groups = [
      aws_security_group.ec2.id,
      aws_security_group.lambda.id
    ]
  }

  tags = {
    Name = "inventario-sg-rds-dev"
  }
}

# Grupo de seguridad de Redis.
resource "aws_security_group" "redis" {
  name        = "inventario-sg-redis-dev"
  description = "Acceso privado a Redis"
  vpc_id      = aws_vpc.inventario.id

  ingress {
    description     = "Conexion desde EC2"
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2.id]
  }

  tags = {
    Name = "inventario-sg-redis-dev"
  }
}