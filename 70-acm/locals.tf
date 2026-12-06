locals {
  common_name="${var.project}-${var.environment}"
   zone_id = data.aws_route53_zone.route53_rec.zone_id
 common_tags = {
    Project = var.project
    Environment = var.environment
    Terraform=true
 }   

}