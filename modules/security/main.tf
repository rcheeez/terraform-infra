resource "aws_security_group" "bastion" {
    name = "bastion-sg"
    vpc_id = var.vpc_id
    description = "Security group for Bastion Host"

    ingress {
        description = "SSH access from your IP"
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = [var.allowed_ssh_cidr]
    }

    egress {
        description = "Allow all outbound traffic"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
        Name = "bastion-sg"
    }
}

resource "aws_security_group" "alb" {
    name = "alb-sg"
    vpc_id = var.vpc_id
    description = "Security group for Application Load Balancer"

    ingress {
        description = "Allow inbound traffic on HTTP Port"
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    ingress {
        description = "Allow inbound traffic on HTTPS Port"
        from_port   = 443
        to_port     = 443
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
        description = "Allow all outbound traffic"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
        Name = "alb-sg"
    }
}

resource "aws_security_group" "ec2" {
    name = "ec2-sg"
    vpc_id = var.vpc_id
    description = "Security group for EC2 instances"

    ingress {
        description = "Allow inbound traffic from ALB"
        from_port   = var.app_port
        to_port     = var.app_port
        protocol    = "tcp"
        security_groups = [aws_security_group.alb.id]
    }

    ingress {
        description = "SSH access from bastion host"
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        security_groups = [aws_security_group.bastion.id]
    }

    egress {
        description = "Allow all outbound traffic"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
        Name = "ec2-sg"
    }
}

resource "aws_security_group" "rds" {
    name = "rds-sg"
    vpc_id = var.vpc_id
    description = "Security group for RDS instances"

    ingress {
        description = "Allow inbound traffic from EC2 instances"
        from_port   = var.db_port
        to_port     = var.db_port
        protocol    = "tcp"
        security_groups = [aws_security_group.ec2.id]
    }

    egress {
        description = "Allow all outbound traffic"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
        Name = "rds-sg"
    }
}
