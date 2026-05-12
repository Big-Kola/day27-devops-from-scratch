data "aws_ami" "ubuntu" {
  most_recent = true

  owners = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_launch_template" "app_launch_template" {
  name_prefix   = "${var.environment}-app-template-"
  image_id      = data.aws_ami.ubuntu.id
  instance_type = var.instance_type

  vpc_security_group_ids = [aws_security_group.app_sg.id]

  user_data = base64encode(file("../app/user_data.sh"))

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "${var.environment}-app-instance"
    }
  }
}

resource "aws_autoscaling_group" "app_asg" {
  name = "${var.environment}-app-asg"

  desired_capacity = var.desired_capacity
  min_size         = var.min_size
  max_size         = var.max_size

  vpc_zone_identifier = aws_subnet.private_subnet[*].id

  target_group_arns = [aws_lb_target_group.app_tg.arn]

  health_check_type = "ELB"

  launch_template {
    id      = aws_launch_template.app_launch_template.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.environment}-app-instance"
    propagate_at_launch = true
  }
}