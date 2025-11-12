# Quick Setup Commands

## 1. Create .env file
Copy-Item .env.example .env
# Edit .env with your actual values

## 2. Deploy Infrastructure with Terraform
cd terraform
Copy-Item terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your settings

terraform init
terraform plan
terraform apply -auto-approve

# Note the Elastic IP from output and update .env file

## 3. Configure DNS in Namecheap
# Add A records:
# @ -> <your-elastic-ip>
# www -> <your-elastic-ip>

## 4. Setup EC2 Instance
ssh -i ~/.ssh/id_rsa ec2-user@<your-elastic-ip>
# Copy and run setup-jenkins.sh script

## 5. Setup Jenkins
# Access Jenkins at http://<ec2-ip>:8080
# Install plugins: Docker Pipeline, SSH Agent, Git
# Add credentials: docker-hub-credentials, ec2-ssh-key
# Configure environment variables: DOMAIN, EMAIL, DOCKER_USERNAME, EC2_HOST

## 6. Push to GitHub
git add .
git commit -m "Initial commit: Restaurant website with CI/CD"
git remote add origin https://github.com/<your-username>/restaurant-website.git
git branch -M main
git push -u origin main

## 7. Create Jenkins Pipeline Job
# New Item -> Pipeline
# Pipeline from SCM -> Git
# Repository URL: <your-repo-url>
# Script Path: Jenkinsfile

## 8. Deploy
# Click "Build Now" in Jenkins
# Wait for SSL setup to complete

## 9. Verify
# Visit: https://amakacloud.online
