data "aws_route53_zone" "route53_rec" {
  name         = var.domine_name
  private_zone = false
}