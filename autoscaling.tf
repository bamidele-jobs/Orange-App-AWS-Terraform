#Orange App Auto Scaling Group
resource "aws_autoscaling_group" "app" {
  name             = "Orange-App-ASG"
  min_size         = 2
  desired_capacity = 2
  max_size         = 3

  # Launch EC2 instances in both private subnets
  vpc_zone_identifier = [
    aws_subnet.orange-private-subnet2a.id,
    aws_subnet.orange-private-subnet2b.id
  ]
  # Associate the Orange App Instances with the Orange App Application Load Balancer Target Group
  target_group_arns = [
    aws_lb_target_group.orange.arn
  ]

  # Use ALB health checks
  health_check_type         = "ELB"
  health_check_grace_period = 300

  # Use the launch template to launch EC2 instances
  launch_template {
    id      = aws_launch_template.app.id
    version = aws_launch_template.app.latest_version
  }

  # Replace EC2 instances gradually when configuration changes
  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 50
      instance_warmup        = 180
    }
  }

  # Ensure private subnet routing is configured first
  depends_on = [
    aws_route_table_association.orange-private-subnet2a-association,
    aws_route_table_association.orange-private-subnet2b-association
  ]

  # EC2 instances launched by ASG
  tag {
    key                 = "Name"
    value               = "Orange-App-Server"
    propagate_at_launch = true
  }
}

resource "aws_autoscaling_policy" "orange_cpu" {
  name                   = "Orange-CPU-Scaling"
  autoscaling_group_name = aws_autoscaling_group.app.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 60.0
  }
}