data "aws_ssm_parameter" "frontend_alb_sg_id" {
    name = "/${var.project}/${var.environment}/frontend_alb_sg_id"
}

data "aws_ssm_parameter" "subnet_public_id" {
    name = "/${var.project}/${var.environment}/subnet_public_id"
}


data "aws_ssm_parameter" "frontend_alb_certificate_arn" {
    name = "/${var.project}/${var.environment}/frontend_alb_certificate_arn"
}

data "aws_route53_zone" "main" {
  name         = var.domain_name
  private_zone = false
}