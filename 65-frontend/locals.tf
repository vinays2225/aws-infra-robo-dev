locals {
  common_name = "${var.project}-${var.environment}"
  common_tags = {
    Project     = var.project
    Environment = var.environment
    Terraform   = "true"
  }

    frontend_sg_id = data.aws_ssm_parameter.frontend_sg_id.value
    subnet_private_id = split(",", data.aws_ssm_parameter.subnet_private_id.value)
    private_subnet_id = split(",",data.aws_ssm_parameter.subnet_private_id.value)[0]
    local_ami = data.aws_ami.joindevops.id
    frontend_arn = data.aws_ssm_parameter.frontend_arn.value
    vpc_id = data.aws_ssm_parameter.vpc_id.value
}