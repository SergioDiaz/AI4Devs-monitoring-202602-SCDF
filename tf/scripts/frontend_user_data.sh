#!/bin/bash
set -euo pipefail

yum update -y
yum install -y aws-cli docker unzip

systemctl enable docker
systemctl start docker

DD_AGENT_MAJOR_VERSION=7 \
DD_API_KEY="${datadog_api_key}" \
DD_SITE="${datadog_site}" \
DD_TAGS="env:${datadog_env},project:${datadog_project},service:${datadog_service},role:frontend" \
bash -c "$(curl -L https://install.datadoghq.com/scripts/install_script_agent7.sh)"

usermod -a -G docker dd-agent || true
systemctl restart datadog-agent

aws s3 cp s3://${code_bucket_name}/frontend.zip /home/ec2-user/frontend.zip
rm -rf /home/ec2-user/frontend
mkdir -p /home/ec2-user/frontend
unzip -o /home/ec2-user/frontend.zip -d /home/ec2-user/frontend
chown -R ec2-user:ec2-user /home/ec2-user/frontend

cd /home/ec2-user/frontend
docker build -t lti-frontend .

docker rm -f lti-frontend || true
docker run -d \
  --restart unless-stopped \
  --name lti-frontend \
  --label com.datadoghq.tags.env="${datadog_env}" \
  --label com.datadoghq.tags.project="${datadog_project}" \
  --label com.datadoghq.tags.service="${datadog_service}" \
  -p 3000:3000 \
  lti-frontend

# Deployment hash to trace the package rendered by Terraform
echo "Deployment hash: ${deployment_hash}"
