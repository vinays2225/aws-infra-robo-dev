resource "aws_lb" "forntend_lb" {
  name               = "${local.common_name}"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.frontend_alb_sg.id]
  subnets            = local.subnet_public_id

  enable_deletion_protection = true

  

  tags = merge(local.common_tags, {
    Name = "${local.common_name}"
  })
}


resource "aws_lb_listener" "frontend-lb-listener" {
  load_balancer_arn = aws_lb.frontend-lb.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = local.frontend_alb_certificate_arn

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "Hello from the Frontend ALB"
      status_code  = "200"
    }
  }
}

resource "aws_route53_record" "frontend-alb" {
  zone_id = local.zone_id
  name    = "${var.project}-${var.environment}.${var.domain_name}"
  type    = "A"

  alias {
    name                   = aws_lb.frontend-alb.dns_name
    zone_id                = aws_lb.frontend-alb.zone_id
    evaluate_target_health = true
  }

  allow_overwrite = true
}