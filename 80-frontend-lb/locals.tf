locals {
    common_name = "${var.project}-${var.environment}-frontend-lb"
    common_tags = {
        Project     = var.project
        Environment = var.environment
        Terraform   = "true"
    }

    frontend_alb_sg_id = data.aws_ssm_parameter.frontend_alb_sg_id.value
    subnet_public_id   = split(",", data.aws_ssm_parameter.subnet_public_id.value)
    frontend_alb_certificate_arn = data.aws_ssm_parameter.frontend_alb_certificate_arn.value
    zone_id = data.aws_route53_zone.main.zone_id


}