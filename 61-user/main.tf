resource "aws_instance" "main" {
  ami           = local.local_ami
  instance_type = "t3.micro"
    vpc_security_group_ids = [locals.user_sg_id]
    subnet_id              = locals.subnet_private_id[0]

  tags = merge(local.common_tags, {
    Name = "${local.common_name}-user"
  })
}

resource "terraform_data" "main" {

    triggers_replace = [
        aws_instance.main.id
    ]
    
    connection {
      host = aws_instance.main.private_ip
      user = "ec2-user"
      password = "DevOps321"
      port = 22
    }

    provisioner "file" {
      source      = "${path.module}/bootstrap.sh"
      destination = "/tmp/bootstrap.sh"
    }

    provisioner "remote-exec" {
      inline = [
        "chmod +x /tmp/bootstrap.sh",
        "sudo sh /tmp/bootstrap.sh user ${var.environment}"
      ]
    }   

}

resource "aws_ec2_instance_state" "main" {
  instance_id = aws_instance.main.id
  state       = "stopped"

  depends_on = [ terraform_data.main ]
}

resource "aws_ami_from_instance" "main" {
  name               = "${local.common_name}-user-${var.app_version}-${aws_instance.main.id}"
  source_instance_id = aws_instance.main.id
  depends_on = [ aws_ec2_instance_state.main ]

  tags = merge(local.common_tags, {
    Name = "${local.common_name}-user-${var.app_version}"
  })
}

resource "aws_lb_target_group" "main_alb_tg" {
  name        = "${local.common_name}-user-alb-tg"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = local.vpc_id
  target_type = "instance" # Options: "instance", "ip", or "lambda"

  health_check {
    path    = "/health"
    matcher = "200-299"
    enabled = true
    healthy_threshold = 2
    interval = 10
    port = 80
    protocol = "HTTP"
    timeout = 5
    unhealthy_threshold = 2
  }
}

resource "aws_launch_template" "launch_template" {
  name = "${local.common_name}-user-launch-template"
  image_id = aws_ami_from_instance.main.id
  instance_initiated_shutdown_behavior = "terminate"
  instance_type = "t3.micro"
  update_default_version = true
  vpc_security_group_ids = [local.user_sg_id]



  tag_specifications {
    resource_type = "instance"

    tags = merge(local.common_tags, {
      Name = "${local.common_name}-user"
    })
  }

  tag_specifications {
    resource_type = "volume"

    tags = merge(local.common_tags, {
      Name = "${local.common_name}-user"
    })
  }


}

resource "aws_autoscaling_group" "main" {
  name                      = "${local.common_name}-user-asg"
  max_size                  = 5
  min_size                  = 1
  health_check_grace_period = 180
  health_check_type         = "ELB"
  desired_capacity          = 1
  force_delete              = true
  vpc_zone_identifier       = local.subnet_private_id
  target_group_arns         = aws_lb_target_group.main_alb_tg.arn

   launch_template {
     id = aws_launch_template.launch_template.id
     version = "$Latest"
   } 

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 50
    }
    triggers = ["launch_template"]
  }

  timeouts {
    delete = "15m"
  }

  dynamic "tag" {
   for_each = merge(
      local.common_tags,
      {
        Name = "${local.common_name}-user"
      }
    )
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    } 
  }
}
resource "aws_autoscaling_policy" "main" {
  autoscaling_group_name = aws_autoscaling_group.main.name
  name                   = "${local.common_name}-user"
  policy_type            = "TargetTrackingScaling"

    target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 75.0 # Maintain ~75% average CPU
  }
   
}

resource "aws_lb_listener_rule" "main" {
  listener_arn = local.backend_arn
  priority     = 20

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main_alb_tg.arn
  }

  condition {
    host_header {
      values = ["user.backend-alb-${var.environment}.${var.domain_name}"]
    }
  }
}

resource "terraform_data" "calatogue-delete-instance" {
  
  triggers_replace = [
    aws_instance.main.id
  ]

    provisioner "local-exec" {
      command = "aws ec2 terminate-instances --instance-ids ${aws_instance.main.id}"
    }

    depends_on = [ aws_autoscaling_policy.main ]

}