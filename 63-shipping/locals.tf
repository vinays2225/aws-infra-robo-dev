locals {
  common_name = "${var.project}-${var.environment}"
  common_tags = {
    Project     = var.project
    Environment = var.environment
    Terraform   = "true"
  }

    shipping_sgid = data.aws_ssm_parameter.shipping_sg_id.value
    subnet_private_id = split(",", data.aws_ssm_parameter.subnet_private_id.value)
    local_ami = data.aws_ami.joindevops.id
    backend_arn = data.aws_ssm_parameter.backend_arn.value
    vpc_id = data.aws_ssm_parameter.vpc_id.value
}