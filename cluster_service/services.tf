# ECS Service for TIA-WEBSITE Backend
resource "aws_ecs_service" "tia_website_backend_service" {
  name            = "tia-website-backend-service"
  cluster         = aws_ecs_cluster.tia_cluster.id
  task_definition = aws_ecs_task_definition.tia_website_backend_task.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = [aws_subnet.tia_subnet.id, aws_subnet.tia_subnet2.id]
    security_groups  = [aws_security_group.tia_sg.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.tia_website_backend_tg.arn
    container_name   = "tia-website-backend-container"
    container_port   = 3000
  }

  enable_execute_command = true
}

# ECS Service for TIA-WEBSITE Frontend
resource "aws_ecs_service" "tia_website_frontend_service" {
  name            = "tia-website-frontend-service"
  cluster         = aws_ecs_cluster.tia_cluster.id
  task_definition = aws_ecs_task_definition.tia_website_frontend_task.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = [aws_subnet.tia_subnet.id, aws_subnet.tia_subnet2.id]
    security_groups  = [aws_security_group.tia_sg.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.tia_website_frontend_tg.arn
    container_name   = "tia-website-frontend-container"
    container_port   = 5000
  }

  enable_execute_command = true
}

# ECS Service for TIA-LLM
resource "aws_ecs_service" "tia_llm_service" {
  name            = "tia-llm-service"
  cluster         = aws_ecs_cluster.tia_cluster.id
  task_definition = aws_ecs_task_definition.tia_llm_task.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  depends_on = [aws_lb_target_group.tia_llm_tg]

  network_configuration {
    subnets          = [aws_subnet.tia_subnet.id, aws_subnet.tia_subnet2.id]
    security_groups  = [aws_security_group.tia_sg.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.tia_llm_tg.arn
    container_name   = "tia-llm-container"
    container_port   = 8080
  }

  enable_execute_command = true
}