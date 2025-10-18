# VPC
resource "aws_vpc" "tia_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "tia-vpc"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "tia_igw" {
  vpc_id = aws_vpc.tia_vpc.id

  tags = {
    Name = "tia-igw"
  }
}

# Route Table
resource "aws_route_table" "tia_rt" {
  vpc_id = aws_vpc.tia_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.tia_igw.id
  }

  tags = {
    Name = "tia-rt"
  }
}

# Subnets (at least 2 for load balancer)
resource "aws_subnet" "tia_subnet" {
  vpc_id                  = aws_vpc.tia_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-southeast-2a"
  map_public_ip_on_launch = true

  tags = {
    Name = "tia-subnet-1"
  }
}

resource "aws_subnet" "tia_subnet2" {
  vpc_id                  = aws_vpc.tia_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-southeast-2b"
  map_public_ip_on_launch = true

  tags = {
    Name = "tia-subnet-2"
  }
}

# Route Table Association
resource "aws_route_table_association" "tia_rta" {
  subnet_id      = aws_subnet.tia_subnet.id
  route_table_id = aws_route_table.tia_rt.id
}

resource "aws_route_table_association" "tia_rta2" {
  subnet_id      = aws_subnet.tia_subnet2.id
  route_table_id = aws_route_table.tia_rt.id
}

# Security Group
resource "aws_security_group" "tia_sg" {
  name   = "tia-sg"
  vpc_id = aws_vpc.tia_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8081
    to_port     = 8081
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "tia-sg"
  }
}

# Application Load Balancer
resource "aws_lb" "tia_lb" {
  name               = "tia-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.tia_sg.id]
  subnets            = [aws_subnet.tia_subnet.id, aws_subnet.tia_subnet2.id]

  enable_deletion_protection = false

  tags = {
    Name = "tia-alb"
  }
}

# Target Group for TIA Website Backend
resource "aws_lb_target_group" "tia_website_backend_tg" {
  name        = "tia-website-backend-tg"
  port        = 3000
  protocol    = "HTTP"
  vpc_id      = aws_vpc.tia_vpc.id
  target_type = "ip" # For Fargate

  # health_check {
  #   enabled             = true
  #   healthy_threshold   = 2
  #   interval            = 30
  #   matcher             = "200"
  #   path                = "/health"
  #   port                = "traffic-port"
  #   protocol            = "HTTP"
  #   timeout             = 5
  #   unhealthy_threshold = 2
  # }

  tags = {
    Name = "tia-website-backend-tg"
  }
}

# Target Group for TIA Website Frontend
resource "aws_lb_target_group" "tia_website_frontend_tg" {
  name        = "tia-website-frontend-tg"
  port        = 5000
  protocol    = "HTTP"
  vpc_id      = aws_vpc.tia_vpc.id
  target_type = "ip" # For Fargate

  # health_check {
  #   enabled             = true
  #   healthy_threshold   = 2
  #   interval            = 30
  #   matcher             = "200"
  #   path                = "/"
  #   port                = "traffic-port"
  #   protocol            = "HTTP"
  #   timeout             = 5
  #   unhealthy_threshold = 2
  # }

  tags = {
    Name = "tia-website-frontend-tg"
  }
}

# Target Group for TIA LLM
resource "aws_lb_target_group" "tia_llm_tg" {
  name        = "tia-llm-tg-new"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = aws_vpc.tia_vpc.id
  target_type = "ip" # For Fargate

  # health_check {
  #   enabled             = true
  #   healthy_threshold   = 2
  #   interval            = 30
  #   matcher             = "200"
  #   path                = "/health"
  #   port                = "traffic-port"
  #   protocol            = "HTTP"
  #   timeout             = 5
  #   unhealthy_threshold = 2
  # }

  tags = {
    Name = "tia-llm-tg"
  }
}

# Listener for Backend API (port 5000)
resource "aws_lb_listener" "tia_website_backend_listener" {
  load_balancer_arn = aws_lb.tia_lb.arn
  port              = "5000"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tia_website_backend_tg.arn
  }
}

# Listener for Frontend (port 5000)
resource "aws_lb_listener" "tia_website_frontend_listener" {
  load_balancer_arn = aws_lb.tia_lb.arn
  port              = "5000"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tia_website_frontend_tg.arn
  }
}

# Listener for TIA LLM (port 8081)
resource "aws_lb_listener" "tia_llm_listener" {
  load_balancer_arn = aws_lb.tia_lb.arn
  port              = "8081"
  protocol          = "HTTP"

  depends_on = [aws_lb_target_group.tia_llm_tg]

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tia_llm_tg.arn
  }
}