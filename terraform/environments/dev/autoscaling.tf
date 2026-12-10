# Grupo de escalamiento automatico.
resource "aws_autoscaling_group" "inventario" {
  name = "inventario-asg-dev"

  min_size         = var.app_desired_capacity == 0 ? 0 : 1
  max_size         = 2
  desired_capacity = var.app_desired_capacity

  vpc_zone_identifier = [
    aws_subnet.compute_a.id,
    aws_subnet.compute_b.id
  ]

  target_group_arns = [
    aws_lb_target_group.inventario.arn
  ]

  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.inventario.id
    version = "$Latest"
  }

  depends_on = [
    aws_route_table_association.compute_a,
    aws_route_table_association.compute_b,
    aws_iam_role_policy.secrets,
    aws_iam_role_policy_attachment.ecr,
    aws_iam_role_policy_attachment.ssm,
    aws_secretsmanager_secret_version.app,
    aws_lb_listener_rule.demo
  ]

  tag {
    key                 = "Name"
    value               = "inventario-asg-dev"
    propagate_at_launch = true
  }
}

# Escalamiento basado en el uso del procesador.
resource "aws_autoscaling_policy" "cpu" {
  name                   = "inventario-cpu-policy"
  autoscaling_group_name = aws_autoscaling_group.inventario.name

  policy_type = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 60
  }
}