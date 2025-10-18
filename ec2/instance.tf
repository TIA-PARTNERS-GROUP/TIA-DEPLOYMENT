provider "aws" {
  region = "ap-southeast-2"
}

data "aws_subnet" "default" {
  vpc_id = "vpc-0facc765ddde2750f"
  default_for_az = true
  availability_zone = "ap-southeast-2a"
}

# IAM Role for ECR access
resource "aws_iam_role" "ec2_ecr_role" {
  name = "ec2-ecr-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

# Attach ECR read-only policy
resource "aws_iam_role_policy_attachment" "ecr_readonly" {
  role       = aws_iam_role.ec2_ecr_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

# Instance profile
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "ec2-ecr-profile"
  role = aws_iam_role.ec2_ecr_role.name
}

resource "aws_instance" "tia-quick-legs" {
  ami           = "ami-0279a86684f669718"
  instance_type = "c7i-flex.large"

  key_name = "tia/smart-connect"

  # Network settings
  vpc_security_group_ids = ["sg-0d18416cbe3fd0a62"]
  subnet_id              = data.aws_subnet.default.id
  associate_public_ip_address = true

  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

  root_block_device {
    volume_size = 16
    volume_type = "gp3"
  }

  user_data = <<-EOF
    #!/bin/bash
    # Update packages
    apt update -y

    # Install Docker
    apt install -y ca-certificates curl gnupg lsb-release
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
    apt update -y
    apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
    usermod -aG docker ubuntu

    # Install AWS CLI
    apt install -y unzip
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
    unzip awscliv2.zip
    ./aws/install
    rm -rf aws awscliv2.zip

    # ECR login using instance role
    ACCOUNT_ID="912126037556"
    REGION="ap-southeast-2"
    ECR_BASE="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"
    aws ecr get-login-password --region $REGION | docker login --username AWS --password-stdin $ECR_BASE
  EOF

  tags = {
    Name = "tia-website"
  }
}

resource "aws_security_group_rule" "allow_port_3000" {
  type              = "ingress"
  from_port         = 3000
  to_port           = 3000
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = "sg-0d18416cbe3fd0a62"
}