aws_region         = "ap-southeast-2"
ecs_cluster_name   = "tia-ecs-cluster"
security_group_id  = "sg-0d18416cbe3fd0a62"
subnet_id          = "subnet-09e8a498f4dcfb194"
iam_role_name      = "ecs-instance-role"

tia_website_backend_image    = "912126037556.dkr.ecr.ap-southeast-2.amazonaws.com/tia-website-backend:latest"
tia_website_frontend_image   = "912126037556.dkr.ecr.ap-southeast-2.amazonaws.com/tia-website-frontend:latest"
tia_llm_image        = "912126037556.dkr.ecr.ap-southeast-2.amazonaws.com/tia-llm:latest"

instance_type_type1 = "c7i-flex.large"
instance_type_type2 = "c7i-flex.large"
instance_type_type3 = "c7i-flex.large"