#Orange App Application Load Balancer

resource "aws_lb" "orange" {
  name               = "orange-app-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [aws_security_group.orange-app-alb.id]

  subnets = [
    aws_subnet.orange-public-subnet2a.id,
    aws_subnet.orange-public-subnet2b.id
  ]
  tags = {
    Name = "orange-app-alb"
  }
}
#Orange App Target Group

resource "aws_lb_target_group" "orange" {
  name        = "orange-tg"
  port        = 80
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = aws_vpc.orange.id

  health_check {
    enabled             = true
    path                = "/"
    protocol            = "HTTP"
    port                = "traffic-port"
    healthy_threshold   = 2
    unhealthy_threshold = 2
    interval            = 30
    timeout             = 5
    matcher             = "200"
  }

  tags = {
    Name = "Orange-App-Target-Group"
  }
}
#Create a Listener for the Application Load Balancer

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.orange.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.orange.arn
  }
}
