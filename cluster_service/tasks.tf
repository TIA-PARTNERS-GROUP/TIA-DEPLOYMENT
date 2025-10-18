# CloudWatch Log Group for ECS Tasks
resource "aws_cloudwatch_log_group" "ecs_log_group" {
  name              = "/ecs/tia-services"
  retention_in_days = 7
}

# Task Definition for TIA-WEBSITE Backend
resource "aws_ecs_task_definition" "tia_website_backend_task" {
  family                   = "tia-website-backend"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
  task_role_arn            = aws_iam_role.ecs_task_role.arn

  container_definitions = jsonencode([
    {
      name  = "tia-website-backend-container"
      image = var.tia_website_backend_image
      portMappings = [
        {
          containerPort = 3000
          protocol      = "tcp"
        }
      ]
      command = ["npm", "run", "start"]
      environment = [
        {
          name  = "NODE_ENV"
          value = "production"
        },
        {
          name  = "PORT"
          value = "3000"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs_log_group.name
          "awslogs-region"        = "ap-southeast-2"
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])
}

# Task Definition for TIA-WEBSITE Frontend
resource "aws_ecs_task_definition" "tia_website_frontend_task" {
  family                   = "tia-website-frontend"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"
  memory                   = "1024"
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
  task_role_arn            = aws_iam_role.ecs_task_role.arn

  container_definitions = jsonencode([
    {
      name  = "tia-website-frontend-container"
      image = var.tia_website_frontend_image
      portMappings = [
        {
          containerPort = 5000
          protocol      = "tcp"
        }
      ]
      command = ["sh", "-c", "npm run build && npm run preview"]
      environment = [
        {
          name  = "NODE_ENV"
          value = "production"
        },
        {
          name  = "PORT"
          value = "5000"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs_log_group.name
          "awslogs-region"        = "ap-southeast-2"
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])
}

# Task Definition for TIA-LLM
resource "aws_ecs_task_definition" "tia_llm_task" {
  family                   = "tia-llm"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
  task_role_arn            = aws_iam_role.ecs_task_role.arn

  container_definitions = jsonencode([
    {
      name  = "tia-llm-container"
      image = var.tia_llm_image
      portMappings = [
        {
          containerPort = 8080
          protocol      = "tcp"
        }
      ]
      command = ["uvicorn", "TIA_Smart_chat_v3.main:app", "--host", "0.0.0.0", "--port", "8080"]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs_log_group.name
          "awslogs-region"        = "ap-southeast-2"
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])
}