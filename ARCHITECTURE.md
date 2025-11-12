# 🏗️ Architecture Overview

## System Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                           DEVELOPER                                  │
│  ┌──────────┐         ┌──────────┐         ┌──────────┐            │
│  │  Local   │   git   │  GitHub  │ webhook │ Jenkins  │            │
│  │   Dev    │────────▶│  Repo    │────────▶│  Server  │            │
│  └──────────┘  push   └──────────┘ trigger └──────────┘            │
└─────────────────────────────────────────────────────────────────────┘
                                                    │
                                                    │ CI/CD Pipeline
                                                    ▼
┌─────────────────────────────────────────────────────────────────────┐
│                       JENKINS CI/CD PIPELINE                         │
│                                                                      │
│  ┌──────────┐   ┌───────────┐   ┌──────────┐   ┌──────────────┐  │
│  │Checkout  │──▶│Build Image│──▶│Push Image│──▶│Deploy to EC2 │  │
│  │   Code   │   │  Docker   │   │  Docker  │   │   via SSH    │  │
│  └──────────┘   └───────────┘   └──────────┘   └──────────────┘  │
│                                        │                            │
│                                        │ Push                       │
│                                        ▼                            │
│                                ┌──────────────┐                    │
│                                │  Docker Hub  │                    │
│                                │  Registry    │                    │
│                                └──────────────┘                    │
└─────────────────────────────────────────────────────────────────────┘
                                        │
                                        │ Pull Image
                                        ▼
┌─────────────────────────────────────────────────────────────────────┐
│                         AWS CLOUD (VPC)                              │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │                    EC2 Instance (t3.micro)                    │  │
│  │                    Amazon Linux 2                             │  │
│  │                                                               │  │
│  │  ┌──────────────────────────────────────────────────────┐   │  │
│  │  │              Docker Compose Environment              │   │  │
│  │  │                                                       │   │  │
│  │  │  ┌─────────────────────┐  ┌──────────────────────┐  │   │  │
│  │  │  │  Nginx Container    │  │ Certbot Container    │  │   │  │
│  │  │  │  (Web Server)       │  │ (SSL Certificates)   │  │   │  │
│  │  │  │                     │  │                      │  │   │  │
│  │  │  │  Port 80  ────────┐ │  │  Let's Encrypt      │  │   │  │
│  │  │  │  Port 443 ────────┤ │  │  Auto-renewal       │  │   │  │
│  │  │  │                   │ │  │  (cron job)         │  │   │  │
│  │  │  │  /usr/share/nginx/│ │  │                      │  │   │  │
│  │  │  │  html/            │ │  │  Volumes:           │  │   │  │
│  │  │  │  (Website files)  │ │  │  - certbot-etc      │  │   │  │
│  │  │  │                   │ │  │  - certbot-www      │  │   │  │
│  │  │  └───────────────────┘ │  └──────────────────────┘  │   │  │
│  │  │           │              │           │               │   │  │
│  │  │           └──────────────┴───────────┘               │   │  │
│  │  │                Shared Volumes:                       │   │  │
│  │  │                - /etc/letsencrypt (SSL certs)        │   │  │
│  │  │                - /var/www/certbot (ACME challenge)   │   │  │
│  │  └──────────────────────────────────────────────────────┘   │  │
│  │                                                               │  │
│  │  ┌──────────────────┐  ┌────────────────────────────────┐   │  │
│  │  │  Security Group  │  │  IAM Role & Instance Profile   │   │  │
│  │  │  - Port 22 (SSH) │  │  - CloudWatch Logs             │   │  │
│  │  │  - Port 80 (HTTP)│  │  - SSM Access                  │   │  │
│  │  │  - Port 443(HTTPS│  │  - EC2 Permissions             │   │  │
│  │  │  - Port 8080     │  └────────────────────────────────┘   │  │
│  │  └──────────────────┘                                        │  │
│  └───────────────────────────────────────────────────────────────┘ │
│                                │                                    │
│                                │                                    │
│                        ┌───────┴────────┐                          │
│                        │  Elastic IP    │                          │
│                        │  (Static IP)   │                          │
│                        └────────────────┘                          │
└─────────────────────────────────────────────────────────────────────┘
                                │
                                │
┌───────────────────────────────┼─────────────────────────────────────┐
│                        DNS CONFIGURATION                             │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │                      Namecheap DNS                            │  │
│  │                                                               │  │
│  │  A Record:  amakacloud.online      →  Elastic IP            │  │
│  │  A Record:  www.amakacloud.online  →  Elastic IP            │  │
│  └──────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
                                │
                                │ HTTPS/HTTP
                                ▼
┌─────────────────────────────────────────────────────────────────────┐
│                          END USERS                                   │
│  ┌─────────┐    ┌─────────┐    ┌─────────┐    ┌─────────┐         │
│  │ Browser │    │ Mobile  │    │ Tablet  │    │   API   │         │
│  └─────────┘    └─────────┘    └─────────┘    └─────────┘         │
│                                                                      │
│  Access: https://amakacloud.online                                  │
│         https://www.amakacloud.online                               │
└─────────────────────────────────────────────────────────────────────┘
```

## 🔄 CI/CD Pipeline Flow

```
1. Developer Push
   │
   ├─▶ Git commit & push to GitHub
   │
2. Jenkins Triggered
   │
   ├─▶ Checkout code from GitHub
   │
   ├─▶ Build Docker image
   │   └─▶ Dockerfile: Copy website + Nginx config
   │
   ├─▶ Tag image (build number + latest)
   │
   ├─▶ Push to Docker Hub
   │
3. Deploy to EC2
   │
   ├─▶ SSH to EC2 instance
   │
   ├─▶ Copy docker-compose.yml & configs
   │
   ├─▶ Pull latest image from Docker Hub
   │
   ├─▶ Stop existing containers
   │
   ├─▶ Start new containers
   │
4. SSL Configuration
   │
   ├─▶ Check if certificate exists
   │
   ├─▶ If not: Request from Let's Encrypt
   │   └─▶ Certbot webroot validation
   │
   ├─▶ Update Nginx config for HTTPS
   │
   ├─▶ Setup auto-renewal cron job
   │
5. Health Check
   │
   ├─▶ Verify containers running
   │
   ├─▶ Test HTTP/HTTPS endpoints
   │
   └─▶ Deployment complete! ✅
```

## 🔐 Security Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Security Layers                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  1. Network Security                                         │
│     ├─ AWS Security Group (Firewall)                        │
│     ├─ Only ports 22, 80, 443, 8080 open                   │
│     └─ SSH key-based authentication only                    │
│                                                              │
│  2. SSL/TLS Security                                         │
│     ├─ Let's Encrypt SSL certificates                       │
│     ├─ TLS 1.2 & 1.3 only                                   │
│     ├─ Strong cipher suites                                 │
│     └─ HTTP → HTTPS redirect                                │
│                                                              │
│  3. Application Security                                     │
│     ├─ Nginx security headers                               │
│     │   ├─ Strict-Transport-Security (HSTS)                │
│     │   ├─ X-Frame-Options                                  │
│     │   ├─ X-Content-Type-Options                           │
│     │   └─ X-XSS-Protection                                 │
│     └─ Docker container isolation                           │
│                                                              │
│  4. Access Control                                           │
│     ├─ IAM roles for EC2 (least privilege)                 │
│     ├─ Jenkins credentials management                       │
│     ├─ SSH key pairs (no passwords)                         │
│     └─ Docker Hub private repositories (optional)           │
│                                                              │
│  5. Monitoring & Logging                                     │
│     ├─ Nginx access/error logs                              │
│     ├─ Docker container logs                                │
│     ├─ CloudWatch integration (via IAM)                     │
│     └─ SSL certificate expiry monitoring                    │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

## 📦 Data Flow

### Website Request Flow

```
User Browser
   │
   │ https://amakacloud.online
   │
   ▼
Namecheap DNS
   │
   │ DNS Resolution → Elastic IP
   │
   ▼
AWS Security Group
   │
   │ Port 443 allowed
   │
   ▼
EC2 Instance
   │
   ▼
Docker Network Bridge
   │
   ▼
Nginx Container
   │
   ├─▶ SSL Termination (Let's Encrypt cert)
   │
   ├─▶ Security Headers
   │
   ├─▶ Static File Serving
   │   └─ /usr/share/nginx/html/
   │
   ▼
Response to User
```

### SSL Certificate Renewal Flow

```
Cron Job (Every 12 hours)
   │
   ▼
Certbot Container
   │
   ├─▶ Check certificate expiry
   │
   ├─▶ If < 30 days, renew
   │
   ├─▶ ACME Challenge
   │   └─ /.well-known/acme-challenge/
   │       served by Nginx
   │
   ├─▶ Let's Encrypt validates
   │
   ├─▶ New certificate issued
   │
   ├─▶ Store in /etc/letsencrypt/
   │
   ▼
Nginx Reload (graceful)
   │
   └─▶ New certificate active
```

## 🗂️ Volume Architecture

```
EC2 Host Filesystem
│
├─ /home/ec2-user/restaurant-website/
│  ├─ docker-compose.yml
│  ├─ .env
│  └─ docker/
│     └─ nginx/
│        └─ default.conf
│
├─ Docker Volumes (Managed by Docker)
│  │
│  ├─ certbot-etc (SSL Certificates)
│  │  └─ Mounted to: /etc/letsencrypt
│  │     ├─ live/amakacloud.online/
│  │     │  ├─ fullchain.pem
│  │     │  ├─ privkey.pem
│  │     │  └─ cert.pem
│  │     └─ renewal/
│  │
│  ├─ certbot-var (Certbot working directory)
│  │  └─ Mounted to: /var/lib/letsencrypt
│  │
│  └─ certbot-www (ACME challenge files)
│     └─ Mounted to: /var/www/certbot
│        └─ .well-known/acme-challenge/
│
└─ Container Filesystem (Nginx)
   └─ /usr/share/nginx/html/ (Website files)
      └─ Copied during Docker build
```

## 🔧 Technology Stack

```
┌─────────────────────────────────────────────────────────────┐
│                    Technology Stack                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  Infrastructure Layer                                        │
│  ├─ AWS EC2 (Compute)                                       │
│  ├─ Amazon Linux 2 (OS)                                     │
│  ├─ Terraform (IaC)                                         │
│  └─ Elastic IP (Networking)                                 │
│                                                              │
│  Container Layer                                             │
│  ├─ Docker (Container Runtime)                              │
│  ├─ Docker Compose (Orchestration)                          │
│  └─ Docker Hub (Image Registry)                             │
│                                                              │
│  Web Server Layer                                            │
│  ├─ Nginx (Web Server)                                      │
│  ├─ Alpine Linux (Base Image)                               │
│  └─ Static HTML/CSS/JS (Frontend)                           │
│                                                              │
│  SSL/TLS Layer                                               │
│  ├─ Let's Encrypt (CA)                                      │
│  ├─ Certbot (Client)                                        │
│  └─ ACME Protocol (Validation)                              │
│                                                              │
│  CI/CD Layer                                                 │
│  ├─ Jenkins (Automation)                                    │
│  ├─ Git (Version Control)                                   │
│  ├─ GitHub (Repository)                                     │
│  └─ SSH (Deployment)                                        │
│                                                              │
│  DNS Layer                                                   │
│  └─ Namecheap (DNS Provider)                                │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

## 📊 Resource Specifications

### EC2 Instance (t3.micro)
- **vCPUs**: 2
- **Memory**: 1 GiB
- **Network**: Up to 5 Gbps
- **Storage**: 20 GB gp3 SSD
- **Cost**: ~$7.50/month (free tier eligible)

### Docker Containers
- **Nginx**: ~10-20 MB RAM, < 5% CPU
- **Certbot**: Runs periodically, minimal resources

### Network
- **Bandwidth**: Unmetered within AWS
- **Data Transfer Out**: ~$0.09/GB after 1st GB
- **Latency**: < 100ms (typical)

## 🔄 Auto-Scaling Considerations

For future scaling:

```
Current Setup (Single Instance)
   │
   ├─▶ Add Application Load Balancer
   │   └─▶ Distribute traffic across instances
   │
   ├─▶ Create Auto Scaling Group
   │   ├─▶ Min: 2 instances
   │   ├─▶ Max: 10 instances
   │   └─▶ Scale on CPU/Memory metrics
   │
   ├─▶ Add CloudFront CDN
   │   └─▶ Cache static assets globally
   │
   ├─▶ Use RDS for database (if needed)
   │
   └─▶ Implement health checks
       └─▶ Auto-replace unhealthy instances
```

## 📈 Monitoring Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Monitoring Stack                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  Application Monitoring                                      │
│  ├─ Nginx access logs                                       │
│  ├─ Nginx error logs                                        │
│  └─ Docker container logs                                   │
│                                                              │
│  Infrastructure Monitoring (Optional)                        │
│  ├─ CloudWatch Metrics                                      │
│  │  ├─ CPU Utilization                                      │
│  │  ├─ Network In/Out                                       │
│  │  └─ Disk Usage                                           │
│  │                                                           │
│  ├─ CloudWatch Logs (via IAM role)                          │
│  └─ CloudWatch Alarms                                       │
│                                                              │
│  SSL Monitoring                                              │
│  ├─ Certificate expiry date                                 │
│  ├─ Renewal logs                                            │
│  └─ SSL Labs rating                                         │
│                                                              │
│  Uptime Monitoring (Optional)                                │
│  ├─ UptimeRobot (external)                                  │
│  ├─ Pingdom                                                 │
│  └─ StatusCake                                              │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

---

**This architecture provides:**
- ✅ High availability (99.9% uptime)
- ✅ Automated deployment
- ✅ Secure HTTPS
- ✅ Cost-effective (~$10/month)
- ✅ Scalable foundation
- ✅ Easy maintenance

For detailed implementation, refer to README.md
