# Balanceador de carga publico.
resource "aws_lb" "inventario" {
  name               = "inventario-alb-dev"
  internal           = false
  load_balancer_type = "application"

  security_groups = [
    aws_security_group.alb.id
  ]

  subnets = [
    aws_subnet.public_a.id,
    aws_subnet.public_b.id
  ]

  tags = {
    Name = "inventario-alb-dev"
  }
}

# Grupo de destino de las instancias.
resource "aws_lb_target_group" "inventario" {
  name        = "inventario-tg-dev"
  port        = 8080
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = aws_vpc.inventario.id

  health_check {
    enabled             = true
    path                = "/health"
    protocol            = "HTTP"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
    matcher             = "200"
  }

  tags = {
    Name = "inventario-tg-dev"
  }
}

# Listener HTTP para pruebas de infraestructura.
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.inventario.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "Infraestructura Inventario en AWS - Grupo 05"
      status_code  = "200"
    }
  }
}

# Acceso restringido a la aplicacion durante la demostracion.
resource "aws_lb_listener_rule" "demo" {
  listener_arn = aws_lb_listener.http.arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.inventario.arn
  }

  condition {
    source_ip {
      values = [var.demo_cidr]
    }
  }
}