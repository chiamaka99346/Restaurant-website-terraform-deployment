# Restaurant Website - AWS EC2 Deployment with Jenkins CI/CD

Complete CI/CD pipeline for deploying a static restaurant website to AWS EC2 with HTTPS via Let's Encrypt, using Jenkins, Terraform, Docker, and Nginx.

## 🏗️ Architecture Overview

- **Infrastructure**: AWS EC2 (t3.micro, Amazon Linux 2) provisioned via Terraform
- **Web Server**: Nginx running in Docker container
- **SSL/TLS**: Let's Encrypt certificates via Certbot
- **CI/CD**: Jenkins pipeline
- **DNS**: Namecheap (or Route53)
- **Container Registry**: Docker Hub

## 📋 Prerequisites

### Local Machine
- Terraform >= 1.0
- AWS CLI configured with credentials
- Git
- SSH key pair generated
- Docker Hub account
- Domain registered (amakacloud.online)

### AWS Account
- Active AWS account with appropriate permissions
- Access Key ID and Secret Access Key configured

### Domain Configuration
- Domain registered with Namecheap (or any DNS provider)
- Access to DNS management panel

## 🚀 Quick Start Guide

### Step 1: Clone and Configure

```bash
cd c:\Users\anumb\Downloads\restaurant-website

# Create .env file from example
copy .env.example .env

# Edit .env with your actual values
notepad .env
```

Update `.env` with:
```env
DOMAIN=amakacloud.online
EMAIL=your-email@example.com
DOCKER_USERNAME=your-dockerhub-username
EC2_HOST=your-ec2-ip  # Will be filled after Terraform deployment
```

### Step 2: Generate SSH Key Pair

```powershell
# Generate SSH key pair for EC2 access
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""
```

### Step 3: Deploy Infrastructure with Terraform

```bash
cd terraform

# Copy and configure terraform.tfvars
copy terraform.tfvars.example terraform.tfvars
notepad terraform.tfvars
```

Update `terraform.tfvars`:
```hcl
aws_region      = "us-east-1"
instance_type   = "t3.micro"
key_name        = "restaurant-website-key"
public_key_path = "~/.ssh/id_rsa.pub"
domain_name     = "amakacloud.online"
use_route53     = false  # Set to true if using Route53 for DNS
```

Deploy infrastructure:
```bash
# Initialize Terraform
terraform init

# Preview changes
terraform plan

# Deploy
terraform apply -auto-approve

# Note the output - you'll need the Elastic IP
```

**Save the Elastic IP from the output!** Update your `.env` file:
```env
EC2_HOST=<elastic-ip-from-terraform-output>
```

### Step 4: Configure DNS (Namecheap)

1. Log in to your Namecheap account
2. Go to Domain List → Manage → Advanced DNS
3. Add the following DNS records:

| Type | Host | Value | TTL |
|------|------|-------|-----|
| A Record | @ | `<your-ec2-elastic-ip>` | Automatic |
| A Record | www | `<your-ec2-elastic-ip>` | Automatic |

**Wait 5-15 minutes for DNS propagation**

Verify DNS:
```bash
nslookup amakacloud.online
ping amakacloud.online
```

### Step 5: Setup EC2 Instance

SSH into your EC2 instance:
```bash
ssh -i ~/.ssh/id_rsa ec2-user@<your-ec2-elastic-ip>
```

Run the setup script:
```bash
# Download setup script
curl -o setup-jenkins.sh https://raw.githubusercontent.com/<your-repo>/main/scripts/setup-jenkins.sh

# Make executable and run
chmod +x setup-jenkins.sh
./setup-jenkins.sh

# Log out and back in for Docker group changes
exit
ssh -i ~/.ssh/id_rsa ec2-user@<your-ec2-elastic-ip>

# Verify Docker
docker --version
docker compose version
```

### Step 6: Setup Jenkins

#### Install Jenkins on EC2 (or separate Jenkins server)

```bash
# Add Jenkins repository
sudo wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
sudo rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key

# Install Java and Jenkins
sudo yum install -y java-11-openjdk-devel
sudo yum install -y jenkins

# Start Jenkins
sudo systemctl start jenkins
sudo systemctl enable jenkins

# Get initial admin password
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

Access Jenkins at `http://<ec2-ip>:8080`

#### Configure Jenkins

1. **Install Required Plugins**:
   - Go to Manage Jenkins → Manage Plugins
   - Install:
     - Docker Pipeline
     - SSH Agent
     - Git plugin
     - Pipeline
     - Credentials Binding

2. **Add Credentials**:
   
   **Docker Hub Credentials** (`docker-hub-credentials`):
   - Go to Manage Jenkins → Manage Credentials
   - Add → Username with password
   - Username: Your Docker Hub username
   - Password: Your Docker Hub password/token
   - ID: `docker-hub-credentials`

   **EC2 SSH Key** (`ec2-ssh-key`):
   - Add → SSH Username with private key
   - ID: `ec2-ssh-key`
   - Username: `ec2-user`
   - Private Key: Paste contents of `~/.ssh/id_rsa`

3. **Configure Global Environment Variables**:
   - Go to Manage Jenkins → Configure System
   - Under "Global properties", check "Environment variables"
   - Add:
     - `DOMAIN`: `amakacloud.online`
     - `EMAIL`: `your-email@example.com`
     - `DOCKER_USERNAME`: `your-dockerhub-username`
     - `EC2_HOST`: `<your-ec2-elastic-ip>`

### Step 7: Create GitHub Repository

```bash
# Initialize git (if not already done)
git init
git add .
git commit -m "Initial commit: Restaurant website with Jenkins CI/CD"

# Create repo on GitHub, then:
git remote add origin https://github.com/<your-username>/restaurant-website.git
git branch -M main
git push -u origin main
```

### Step 8: Create Jenkins Pipeline Job

1. Go to Jenkins Dashboard → New Item
2. Enter name: `restaurant-website-deploy`
3. Select "Pipeline" → OK
4. Under Pipeline section:
   - Definition: "Pipeline script from SCM"
   - SCM: Git
   - Repository URL: `https://github.com/<your-username>/restaurant-website.git`
   - Branch: `*/main`
   - Script Path: `Jenkinsfile`
5. Save

### Step 9: Run Initial Deployment

1. Click "Build Now" in Jenkins
2. Monitor the pipeline stages:
   - Checkout
   - Build Docker Image
   - Push to Docker Hub
   - Deploy to EC2
   - Configure SSL
   - Setup Certbot Renewal

3. Wait for SSL certificate setup (may take 2-3 minutes)

### Step 10: Verify Deployment

Visit your website:
- http://amakacloud.online (should redirect to HTTPS)
- https://amakacloud.online (secure connection)
- https://www.amakacloud.online

Check SSL certificate:
```bash
ssh -i ~/.ssh/id_rsa ec2-user@<your-ec2-ip>
cd /home/ec2-user/restaurant-website
./scripts/health-check.sh
```

## 📁 Project Structure

```
restaurant-website/
├── restaurantly-1.0.0/          # Website static files
│   ├── index.html
│   ├── assets/
│   └── ...
├── terraform/                   # Infrastructure as Code
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
├── docker/                      # Docker configurations
│   └── nginx/
│       ├── nginx.conf
│       ├── default.conf
│       └── default.conf.template
├── scripts/                     # Deployment scripts
│   ├── setup-jenkins.sh
│   ├── deploy.sh
│   ├── setup-ssl.sh
│   ├── certbot-renew.sh
│   └── health-check.sh
├── Dockerfile                   # Docker image definition
├── docker-compose.yml           # Docker Compose configuration
├── Jenkinsfile                  # CI/CD pipeline definition
├── .env.example                 # Environment variables template
├── .gitignore
└── README.md
```

## 🔄 CI/CD Pipeline Workflow

1. **Checkout**: Pulls latest code from GitHub
2. **Build Docker Image**: Creates containerized application
3. **Push to Docker Hub**: Publishes image to registry
4. **Deploy to EC2**: 
   - Copies docker-compose.yml and configs
   - Pulls latest image
   - Restarts containers
5. **Configure SSL**: 
   - Obtains Let's Encrypt certificate (first time)
   - Configures HTTPS redirect
6. **Setup Renewal**: Configures automatic certificate renewal

## 🔐 SSL Certificate Management

### Initial Setup
SSL certificate is automatically obtained during first deployment.

### Manual SSL Setup
```bash
ssh -i ~/.ssh/id_rsa ec2-user@<your-ec2-ip>
cd /home/ec2-user/restaurant-website
./scripts/setup-ssl.sh
```

### Certificate Renewal
Automatic renewal is configured via cron job (runs twice daily):
```bash
0 0,12 * * * cd /home/ec2-user/restaurant-website && docker compose run --rm certbot renew && docker compose exec web nginx -s reload
```

Manual renewal:
```bash
./scripts/certbot-renew.sh
```

## 🛠️ Common Operations

### View Logs
```bash
ssh -i ~/.ssh/id_rsa ec2-user@<your-ec2-ip>
cd /home/ec2-user/restaurant-website

# All logs
docker compose logs -f

# Nginx logs only
docker compose logs -f web

# Certbot logs
docker compose logs -f certbot
```

### Restart Services
```bash
docker compose restart
```

### Update Website Content
1. Update files in `restaurantly-1.0.0/`
2. Commit and push to GitHub
3. Jenkins will automatically build and deploy

Or manually:
```bash
docker compose down
docker compose pull
docker compose up -d
```

### Health Check
```bash
./scripts/health-check.sh
```

### SSH into Container
```bash
docker compose exec web sh
```

## 🔧 Troubleshooting

### DNS Not Resolving
```bash
# Check DNS propagation
nslookup amakacloud.online
dig amakacloud.online

# Verify A record points to correct IP
host amakacloud.online
```

### SSL Certificate Issues
```bash
# Check certificate status
sudo ls -la /etc/letsencrypt/live/amakacloud.online/

# View certbot logs
docker compose logs certbot

# Manually obtain certificate
docker compose run --rm certbot certonly \
  --webroot \
  --webroot-path=/var/www/certbot \
  --email your-email@example.com \
  --agree-tos \
  -d amakacloud.online \
  -d www.amakacloud.online
```

### Container Not Starting
```bash
# Check container status
docker compose ps

# View detailed logs
docker compose logs

# Rebuild image
docker compose build --no-cache
docker compose up -d
```

### Port Already in Use
```bash
# Find process using port 80
sudo lsof -i :80

# Kill the process
sudo kill -9 <PID>

# Restart containers
docker compose up -d
```

## 📊 Monitoring

### System Resources
```bash
# CPU and Memory
htop

# Disk usage
df -h

# Docker resources
docker stats
```

### Application Health
```bash
# Check website response
curl -I https://amakacloud.online

# Check SSL certificate expiry
echo | openssl s_client -servername amakacloud.online -connect amakacloud.online:443 2>/dev/null | openssl x509 -noout -dates
```

## 🔒 Security Best Practices

1. **SSH Access**: Use key-based authentication only
2. **Firewall**: Only open required ports (22, 80, 443, 8080)
3. **Updates**: Regularly update system packages
4. **Credentials**: Store secrets in Jenkins credentials, not in code
5. **SSL**: Use strong cipher suites (configured in nginx.conf)
6. **Docker**: Run containers as non-root when possible

## 💰 Cost Estimate

- **EC2 t3.micro**: ~$7.50/month (free tier eligible)
- **Elastic IP**: Free when attached to running instance
- **Data Transfer**: ~$0.09/GB (first 1GB free)
- **Route53** (optional): $0.50/month per hosted zone
- **Total**: ~$8-10/month

## 📝 Additional Notes

### Using Route53 Instead of Namecheap

If you prefer to use Route53 for DNS:

1. Update `terraform/terraform.tfvars`:
   ```hcl
   use_route53 = true
   ```

2. Run `terraform apply`

3. Update domain registrar nameservers to Route53 nameservers (from Terraform output)

### Custom Domain Configuration

To use a different domain:

1. Update `.env`:
   ```env
   DOMAIN=yourdomain.com
   ```

2. Update `terraform/terraform.tfvars`:
   ```hcl
   domain_name = "yourdomain.com"
   ```

3. Configure DNS to point to EC2 Elastic IP

### Scaling Considerations

For higher traffic:
- Upgrade to larger EC2 instance (t3.small, t3.medium)
- Add CloudFront CDN
- Implement Auto Scaling Groups
- Use Application Load Balancer

## 🤝 Contributing

Feel free to submit issues and enhancement requests!

## 📄 License

This project is open source and available under the MIT License.

## 🙏 Acknowledgments

- Restaurant template by [BootstrapMade](https://bootstrapmade.com/)
- Let's Encrypt for free SSL certificates
- Docker and Nginx communities

## 📧 Support

For issues or questions:
- Create an issue on GitHub
- Email: your-email@example.com

---

**Made with ❤️ for restaurant website deployment**
