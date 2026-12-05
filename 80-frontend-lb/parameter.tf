resource "aws_ssm_parameter" "frontend_lb_listener_http_arn" {
  
  name      = "/${var.project}/${var.environment}/frontend_lb_listener_http_arn"
  type      = "String"
  value     = aws_lb_listener.frontend-lb-listener.arn
  overwrite = true
}