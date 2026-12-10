# Imagen de Amazon Linux 2023.
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

# Plantilla de las instancias EC2.
resource "aws_launch_template" "inventario" {
  name_prefix   = "inventario_ido-ec2-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  vpc_security_group_ids = [
    aws_security_group.ec2.id
  ]

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2.name
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size = 20
      volume_type = "gp3"
      encrypted   = true
    }
  }

  user_data = base64encode(templatefile(
    "${path.module}/user_data.sh",
    {
      region     = var.aws_region
      repository = aws_ecr_repository.inventario.repository_url
      image_tag  = var.app_image_tag
      db_host    = aws_db_instance.inventario.address
      db_secret  = aws_db_instance.inventario.master_user_secret[0].secret_arn
      app_secret = aws_secretsmanager_secret.app.arn
      redis_host = aws_elasticache_replication_group.inventario.primary_endpoint_address
    }
  ))

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "inventario-ec2-dev"
    }
  }
}