# Security group for the application instances.
# Lives at the root because both the database module and the application
# module need its ID. The ALB-to-app rule is a separate resource below.
resource "aws_security_group" "app_sg" {
  name        = "${var.project_name}-app-sg"
  description = "Allow HTTP from the ALB to the application instances"
  vpc_id      = module.vpc.vpc_id

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.project_name}-app-sg"
    Project = var.project_name
  }
}

# Allow HTTP from the ALB's security group to the app instances.
resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app_sg.id
  referenced_security_group_id = module.application.alb_security_group_id
  description                  = "HTTP from the ALB"
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}