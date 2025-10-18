ACCOUNT_ID="912126037556"
REGION="ap-southeast-2"
ECR_BASE="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"

export AWS_PROFILE=iam-user

aws ecr get-login-password --region $REGION | docker login --username AWS --password-stdin $ECR_BASE
cd ..

# # smart-connect
# docker build -t smart-connect ./smart-connect/api
# docker tag smart-connect:latest $ECR_BASE/smart-connect:latest
# docker push $ECR_BASE/smart-connect:latest

# tia-website-backend
docker build -t tia-website-backend ./TIA-WEBSITE/Backend
docker tag tia-website-backend:latest $ECR_BASE/tia-website-backend:latest
docker push $ECR_BASE/tia-website-backend:latest

# tia-website-frontend
docker build -t tia-website-frontend ./TIA-WEBSITE/Frontend
docker tag tia-website-frontend:latest $ECR_BASE/tia-website-frontend:latest
docker push $ECR_BASE/tia-website-frontend:latest