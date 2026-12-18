
# Get the default VPC in aws account
data "aws_vpc" "default" {
    default = true
}

resource "aws_security_group" "sg" {
    name = "sg"
    description = "my_sg"
    vpc_id = data.aws_vpc.default.id

    ingress {
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks =["0.0.0.0/0"]
    }
     tags = {
        name = "sg"
     }
}

resource "aws_lb_target_group" "tg" {
    name = "tg"
    port = 80
    protocol = "HTTP"
    vpc_id = data.aws_vpc.default.id
    health_check {
        path = "/"
    }
}

resource "aws_lb" "alb" {
    name = "alb"
    load_balancer_type = "application"
    internal = false
    security_groups = [aws_security_group.sg.id]
    subnets = [
        "subnet-0f18a32179734210e",
        "subnet-047d46171d941ee34"
    ]
    tags = {
        Name = "alb"
    }
}

resource "aws_lb_listener" "lb_listener" {
    port = 80
    protocol = "HTTP"
    load_balancer_arn = aws_lb.alb.arn
    default_action {
        type = "forward"
        target_group_arn = aws_lb_target_group.tg.arn
    }
}

resource "aws_launch_template" "lt" {
    name_prefix = "webtemplate"
    image_id = "ami-051e7e5ff9c53105f"
    instance_type = "t3.micro"
    key_name = "kartik"
    vpc_security_group_ids = [aws_security_group.sg.id]
    user_data = filebase64("/root/terraform-p/vpc/user_data.sh")
}

resource "aws_autoscaling_group" "asg" {
    name = "asg"
    desired_capacity = 2
    max_size = 5
    min_size = 1
    health_check_type = "ELB"
    target_group_arns = [aws_lb_target_group.tg.arn]
    vpc_zone_identifier = [
        "subnet-0f18a32179734210e",
        "subnet-047d46171d941ee34"
    ]

    launch_template {
        id = aws_launch_template.lt.id
        version = "$Latest"
    }
}
