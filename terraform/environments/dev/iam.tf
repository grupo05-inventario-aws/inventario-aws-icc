# Rol para las instancias EC2.
resource "aws_iam_role" "ec2" {
  name = "inventario-ec2-role-dev"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "ec2.amazonaws.com"
      }

      Action = "sts:AssumeRole"
    }]
  })
}

# Permisos de lectura de imagenes ECR.
resource "aws_iam_role_policy_attachment" "ecr" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

# Administracion de EC2 mediante Systems Manager.
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Permiso para consultar los secretos de la aplicacion.
resource "aws_iam_role_policy" "secrets" {
  name = "inventario-secrets-policy"
  role = aws_iam_role.ec2.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"
      Action = "secretsmanager:GetSecretValue"

      Resource = [
        aws_db_instance.inventario.master_user_secret[0].secret_arn,
        aws_secretsmanager_secret.app.arn
      ]
    }]
  })
}

# Perfil IAM asociado a EC2.
resource "aws_iam_instance_profile" "ec2" {
  name = "inventario-ec2-profile-dev"
  role = aws_iam_role.ec2.name
}

# Secreto compartido por las instancias Flask.
resource "aws_secretsmanager_secret" "app" {
  name = "inventario/dev/app"
}

resource "aws_secretsmanager_secret_version" "app" {
  secret_id = aws_secretsmanager_secret.app.id

  secret_string = jsonencode({
    SECRET_KEY = var.app_secret_key
  })
}