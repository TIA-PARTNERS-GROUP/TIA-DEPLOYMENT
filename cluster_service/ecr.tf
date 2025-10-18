# ECR Repository for TIA-WEBSITE Backend
resource "aws_ecr_repository" "tia_website_backend" {
  name                 = "tia-website-backend"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "tia-website-backend"
  }
}

# ECR Repository for TIA-WEBSITE Frontend
resource "aws_ecr_repository" "tia_website_frontend" {
  name                 = "tia-website-frontend"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "tia-website-frontend"
  }
}

# ECR Repository for TIA-LLM
resource "aws_ecr_repository" "tia_llm" {
  name                 = "tia-llm"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "tia-llm"
  }
}