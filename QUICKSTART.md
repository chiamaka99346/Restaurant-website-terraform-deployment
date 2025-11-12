# 🚀 Quick Start - Restaurant Website Deployment

**Complete Jenkins CI/CD pipeline for deploying to AWS EC2 with HTTPS**

## ⚡ Fast Track (30 Minutes)

### 1️⃣ Prerequisites Setup (5 min)
```powershell
# Install required tools
choco install terraform awscli git -y

# Configure AWS
aws configure

# Generate SSH key
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""
```

### 2️⃣ Configure Project (2 min)
```powershell
cd "c:\Users\anumb\Downloads\restaurant-website"

# Create .env file
Copy-Item .env.example .env
notepad .env
```

**Update .env:**
```env
DOMAIN=amakacloud.online
EMAIL=your-email@example.com
DOCKER_USERNAME=your-dockerhub-username
EC2_HOST=will-be-filled-after-terraform
```

### 3️⃣ Deploy Infrastructure (5 min)
```powershell
cd terraform

# Configure Terraform
Copy-Item terraform.tfvars.example terraform.tfvars
notepad terraform.tfvars

# Deploy
terraform init
terraform apply -auto-approve

# Save the Elastic IP from output!
```

### 4️⃣ Configure Namecheap DNS (5 min)
1. Go to https://www.namecheap.com/
2. Domain List → Manage → Advanced DNS
3. Add A Records:
   - **@** → `<elastic-ip>`
   - **www** → `<elastic-ip>`
4. Save and wait 5-15 minutes

**Verify DNS:**
```powershell
nslookup amakacloud.online
```

### 5️⃣ Setup EC2 (3 min)
```bash
# SSH into EC2
ssh -i ~/.ssh/id_rsa ec2-user@<elastic-ip>

# Run setup script (copy from scripts/setup-jenkins.sh)
chmod +x setup-jenkins.sh
./setup-jenkins.sh

# Log out and back in
exit
ssh -i ~/.ssh/id_rsa ec2-user@<elastic-ip>
```

### 6️⃣ Setup Jenkins (5 min)
```bash
# Install Jenkins on EC2
sudo wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
sudo rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
sudo yum install -y java-11-openjdk jenkins
sudo systemctl start jenkins
sudo systemctl enable jenkins

# Get initial password
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

**Access Jenkins:** `http://<elastic-ip>:8080`

**Configure:**
1. Install plugins: Docker Pipeline, SSH Agent, Git
2. Add credentials:
   - `docker-hub-credentials` (Docker Hub)
   - `ec2-ssh-key` (SSH private key)
3. Set environment variables:
   - DOMAIN, EMAIL, DOCKER_USERNAME, EC2_HOST

### 7️⃣ Push to GitHub (2 min)
```powershell
cd "c:\Users\anumb\Downloads\restaurant-website"

git add .
git commit -m "Initial commit: Restaurant website with CI/CD"
git remote add origin https://github.com/<username>/restaurant-website.git
git push -u origin main
```

### 8️⃣ Create Jenkins Job (2 min)
1. New Item → "restaurant-website-deploy" → Pipeline
2. Pipeline from SCM → Git
3. Repository: `https://github.com/<username>/restaurant-website.git`
4. Script Path: `Jenkinsfile`
5. Save

### 9️⃣ Deploy! (1 min)
1. Click "Build Now"
2. Wait 3-5 minutes
3. Visit `https://amakacloud.online`

## 🎉 Done!

Your website is now:
- ✅ Live with HTTPS
- ✅ Auto-deploying via Jenkins
- ✅ SSL auto-renewing
- ✅ Running on AWS EC2

## 📁 What Was Created

```
restaurant-website/
├── terraform/              # AWS infrastructure
├── docker/                 # Docker & Nginx configs
├── scripts/                # Deployment scripts
├── Dockerfile              # Container definition
├── docker-compose.yml      # Container orchestration
├── Jenkinsfile            # CI/CD pipeline
├── .env.example           # Configuration template
└── README.md              # Full documentation
```

## 🔗 Important URLs

- **Website**: https://amakacloud.online
- **Jenkins**: http://<elastic-ip>:8080
- **Docker Hub**: https://hub.docker.com/
- **Namecheap**: https://www.namecheap.com/

## 📖 Full Documentation

For detailed instructions, see:
- **README.md** - Complete documentation
- **DEPLOYMENT-CHECKLIST.md** - Step-by-step checklist
- **NAMECHEAP-DNS-GUIDE.md** - DNS configuration
- **SETUP-COMMANDS.md** - Quick command reference

## 🆘 Troubleshooting

### DNS Not Working?
```powershell
# Clear DNS cache
ipconfig /flushdns

# Check propagation
nslookup amakacloud.online 8.8.8.8
```

### SSL Not Working?
```bash
ssh -i ~/.ssh/id_rsa ec2-user@<elastic-ip>
cd /home/ec2-user/restaurant-website
./scripts/health-check.sh
```

### Container Issues?
```bash
docker compose ps
docker compose logs
docker compose restart
```

## 💡 Next Steps

1. **Customize Website**: Edit files in `restaurantly-1.0.0/`
2. **Monitor**: Setup CloudWatch alarms
3. **Secure**: Enable fail2ban, configure backups
4. **Scale**: Consider CloudFront CDN, Auto Scaling

## 📞 Support

- Create issue on GitHub
- Check README.md for detailed guides
- Run health-check.sh for diagnostics

---

**Time to deployment: ~30 minutes**
**Cost: ~$8-10/month**
**SSL: Free (Let's Encrypt)**

Happy deploying! 🚀
