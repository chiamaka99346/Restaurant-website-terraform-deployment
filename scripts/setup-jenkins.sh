#!/bin/bash
set -e

echo "====================================="
echo "Restaurant Website - EC2 Setup Script"
echo "====================================="

# Update system
echo "Updating system packages..."
sudo yum update -y

# Install Docker
echo "Installing Docker..."
sudo yum install -y docker
sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -a -G docker ec2-user

# Install Docker Compose plugin
echo "Installing Docker Compose..."
sudo mkdir -p /usr/local/lib/docker/cli-plugins
sudo curl -SL https://github.com/docker/compose/releases/download/v2.23.0/docker-compose-linux-x86_64 \
    -o /usr/local/lib/docker/cli-plugins/docker-compose
sudo chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

# Install Git
echo "Installing Git..."
sudo yum install -y git

# Create application directories
echo "Creating application directories..."
mkdir -p /home/ec2-user/restaurant-website
mkdir -p /var/www/certbot
sudo mkdir -p /etc/letsencrypt

# Set permissions
sudo chown -R ec2-user:ec2-user /home/ec2-user/restaurant-website
sudo chown -R ec2-user:ec2-user /var/www/certbot

# Create docker group if not exists and add user
sudo groupadd -f docker
sudo usermod -aG docker ec2-user

# Configure firewall (if firewalld is running)
if systemctl is-active --quiet firewalld; then
    echo "Configuring firewall..."
    sudo firewall-cmd --permanent --add-port=80/tcp
    sudo firewall-cmd --permanent --add-port=443/tcp
    sudo firewall-cmd --permanent --add-port=8080/tcp
    sudo firewall-cmd --reload
fi

# Install useful utilities
echo "Installing utilities..."
sudo yum install -y htop vim wget curl unzip

# Create log directory
mkdir -p /home/ec2-user/restaurant-website/logs

echo ""
echo "====================================="
echo "Setup completed successfully!"
echo "====================================="
echo ""
echo "IMPORTANT: You need to log out and log back in for Docker group changes to take effect."
echo ""
echo "After logging back in, verify Docker installation:"
echo "  docker --version"
echo "  docker compose version"
echo ""
echo "Next steps:"
echo "1. Copy your application files to /home/ec2-user/restaurant-website/"
echo "2. Create .env file with DOMAIN and EMAIL variables"
echo "3. Run: cd /home/ec2-user/restaurant-website && docker compose up -d"
echo ""
