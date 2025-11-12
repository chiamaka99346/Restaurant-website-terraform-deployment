# Deployment Checklist

## ✅ Pre-Deployment

### Local Setup
- [ ] AWS CLI installed and configured
- [ ] Terraform installed (>= 1.0)
- [ ] Docker installed (for local testing)
- [ ] SSH key pair generated (`ssh-keygen -t rsa -b 4096`)
- [ ] Docker Hub account created
- [ ] GitHub account ready
- [ ] Domain registered (amakacloud.online)

### Configuration Files
- [ ] Created `.env` from `.env.example`
- [ ] Updated `.env` with actual values:
  - [ ] DOMAIN=amakacloud.online
  - [ ] EMAIL=your-email@example.com
  - [ ] DOCKER_USERNAME=your-dockerhub-username
- [ ] Created `terraform/terraform.tfvars` from example
- [ ] Updated `terraform.tfvars` with your settings

## ✅ Infrastructure Deployment

### Terraform
- [ ] Navigate to terraform directory
- [ ] Run `terraform init`
- [ ] Run `terraform plan` (review changes)
- [ ] Run `terraform apply -auto-approve`
- [ ] Save Elastic IP from output
- [ ] Update `.env` with EC2_HOST=<elastic-ip>

### DNS Configuration (Namecheap)
- [ ] Log in to Namecheap dashboard
- [ ] Navigate to Domain List → Manage
- [ ] Go to Advanced DNS
- [ ] Add A Record: @ → <elastic-ip>
- [ ] Add A Record: www → <elastic-ip>
- [ ] Set TTL to Automatic
- [ ] Wait 5-15 minutes for propagation
- [ ] Verify with `nslookup amakacloud.online`

## ✅ EC2 Setup

### Initial Configuration
- [ ] SSH into EC2: `ssh -i ~/.ssh/id_rsa ec2-user@<elastic-ip>`
- [ ] Copy `setup-jenkins.sh` to EC2
- [ ] Make executable: `chmod +x setup-jenkins.sh`
- [ ] Run setup script: `./setup-jenkins.sh`
- [ ] Log out and log back in
- [ ] Verify Docker: `docker --version`
- [ ] Verify Docker Compose: `docker compose version`

### Directory Structure
- [ ] Verify `/home/ec2-user/restaurant-website` exists
- [ ] Verify `/var/www/certbot` exists
- [ ] Check permissions: `ls -la /home/ec2-user/`

## ✅ Jenkins Setup

### Installation
- [ ] Install Jenkins on EC2 or separate server
- [ ] Access Jenkins at `http://<ec2-ip>:8080`
- [ ] Complete initial setup wizard
- [ ] Install suggested plugins

### Required Plugins
- [ ] Docker Pipeline
- [ ] SSH Agent
- [ ] Git plugin
- [ ] Pipeline
- [ ] Credentials Binding Plugin

### Credentials Configuration
- [ ] Add Docker Hub credentials:
  - [ ] ID: `docker-hub-credentials`
  - [ ] Type: Username with password
  - [ ] Username: <docker-hub-username>
  - [ ] Password: <docker-hub-token>
- [ ] Add EC2 SSH Key:
  - [ ] ID: `ec2-ssh-key`
  - [ ] Type: SSH Username with private key
  - [ ] Username: ec2-user
  - [ ] Private Key: (paste ~/.ssh/id_rsa contents)

### Global Environment Variables
- [ ] Go to Manage Jenkins → Configure System
- [ ] Enable "Environment variables"
- [ ] Add variables:
  - [ ] DOMAIN = amakacloud.online
  - [ ] EMAIL = your-email@example.com
  - [ ] DOCKER_USERNAME = your-dockerhub-username
  - [ ] EC2_HOST = <your-elastic-ip>

## ✅ Repository Setup

### Git Configuration
- [ ] Initialize git repository: `git init`
- [ ] Stage all files: `git add .`
- [ ] Create initial commit: `git commit -m "Initial commit"`
- [ ] Create GitHub repository
- [ ] Add remote: `git remote add origin <repo-url>`
- [ ] Push to GitHub: `git push -u origin main`

### Jenkins Pipeline Job
- [ ] Create new item in Jenkins
- [ ] Name: `restaurant-website-deploy`
- [ ] Type: Pipeline
- [ ] Configure Pipeline:
  - [ ] Definition: Pipeline script from SCM
  - [ ] SCM: Git
  - [ ] Repository URL: <your-repo-url>
  - [ ] Branch: */main
  - [ ] Script Path: Jenkinsfile
- [ ] Save configuration

## ✅ Initial Deployment

### First Build
- [ ] Click "Build Now" in Jenkins
- [ ] Monitor console output
- [ ] Verify stages complete:
  - [ ] Checkout
  - [ ] Build Docker Image
  - [ ] Login to Docker Hub
  - [ ] Push to Docker Hub
  - [ ] Deploy to EC2
  - [ ] Configure SSL
  - [ ] Setup Certbot Renewal

### SSL Certificate
- [ ] Wait for Let's Encrypt certificate (2-5 minutes)
- [ ] Verify certificate obtained successfully
- [ ] Check HTTPS redirect works

## ✅ Verification

### Website Accessibility
- [ ] Visit http://amakacloud.online (should redirect to HTTPS)
- [ ] Visit https://amakacloud.online (should show secure connection)
- [ ] Visit https://www.amakacloud.online (should work)
- [ ] Check SSL certificate in browser (click padlock icon)

### Server Health Check
- [ ] SSH into EC2
- [ ] Navigate to `/home/ec2-user/restaurant-website`
- [ ] Run `./scripts/health-check.sh`
- [ ] Verify all containers running:
  - [ ] restaurant-nginx (Up)
  - [ ] restaurant-certbot (Up)
- [ ] Check logs: `docker compose logs`

### DNS Verification
```bash
nslookup amakacloud.online
dig amakacloud.online
ping amakacloud.online
```

### SSL Certificate Check
```bash
echo | openssl s_client -servername amakacloud.online -connect amakacloud.online:443 2>/dev/null | openssl x509 -noout -dates
```

### Container Status
```bash
docker compose ps
docker compose logs -f
```

## ✅ Post-Deployment

### Monitoring Setup
- [ ] Verify cron job for certificate renewal
- [ ] Test certificate renewal: `./scripts/certbot-renew.sh`
- [ ] Set up CloudWatch alarms (optional)
- [ ] Configure log rotation

### Security Hardening
- [ ] Verify only required ports open (22, 80, 443, 8080)
- [ ] Disable password authentication for SSH
- [ ] Enable fail2ban (optional)
- [ ] Set up automatic security updates

### Backup Configuration
- [ ] Create AMI of EC2 instance
- [ ] Backup SSL certificates
- [ ] Export Jenkins configuration
- [ ] Document recovery procedures

### Documentation
- [ ] Update README with actual values
- [ ] Document any custom configurations
- [ ] Create runbook for common operations
- [ ] Share credentials securely with team

## ✅ Testing

### Functionality Tests
- [ ] All pages load correctly
- [ ] Images display properly
- [ ] CSS and JavaScript work
- [ ] Forms submit successfully
- [ ] Mobile responsiveness works

### Performance Tests
- [ ] Page load time < 3 seconds
- [ ] Images optimized
- [ ] Gzip compression enabled
- [ ] Browser caching configured

### Security Tests
- [ ] SSL Labs test (https://www.ssllabs.com/ssltest/)
- [ ] Security headers present
- [ ] No mixed content warnings
- [ ] HTTPS redirect works

## ✅ CI/CD Pipeline Test

### Trigger Build
- [ ] Make small change to website
- [ ] Commit and push to GitHub
- [ ] Verify Jenkins auto-builds
- [ ] Check deployment completes
- [ ] Verify changes live on website

## 🎉 Deployment Complete!

Your restaurant website should now be:
- ✅ Live at https://amakacloud.online
- ✅ Secured with SSL/TLS
- ✅ Auto-deploying via Jenkins CI/CD
- ✅ Auto-renewing SSL certificates
- ✅ Running in Docker containers
- ✅ Backed by AWS infrastructure

## 📞 Support

If you encounter issues, refer to:
- README.md for detailed documentation
- scripts/health-check.sh for diagnostics
- Jenkins console output for deployment logs
- CloudWatch logs for infrastructure metrics

## 📝 Notes

Remember to:
- Keep credentials secure
- Regularly update system packages
- Monitor certificate expiration
- Review Jenkins build logs
- Backup data regularly
