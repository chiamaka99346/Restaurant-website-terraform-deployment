#!/bin/bash
set -e

echo "====================================="
echo "Initial SSL Certificate Setup"
echo "====================================="

cd /home/ec2-user/restaurant-website

# Load environment variables
if [ -f .env ]; then
    export $(cat .env | xargs)
else
    echo "ERROR: .env file not found!"
    exit 1
fi

# Verify required variables
if [ -z "$DOMAIN" ] || [ -z "$EMAIL" ]; then
    echo "ERROR: Missing required environment variables (DOMAIN, EMAIL)"
    exit 1
fi

echo "Domain: $DOMAIN"
echo "Email: $EMAIL"

# Check if certificate already exists
if [ -d "/etc/letsencrypt/live/$DOMAIN" ]; then
    echo "Certificate already exists for $DOMAIN"
    exit 0
fi

echo "Obtaining SSL certificate for $DOMAIN..."

# Ensure containers are running
docker compose up -d web

# Wait for nginx to be ready
sleep 5

# Request certificate
docker compose run --rm certbot certonly \
    --webroot \
    --webroot-path=/var/www/certbot \
    --email $EMAIL \
    --agree-tos \
    --no-eff-email \
    --force-renewal \
    -d $DOMAIN \
    -d www.$DOMAIN

if [ $? -eq 0 ]; then
    echo "Certificate obtained successfully!"
    
    # Update nginx configuration to use SSL
    echo "Updating Nginx configuration..."
    envsubst '${DOMAIN}' < docker/nginx/default.conf.template > docker/nginx/default.conf
    
    # Restart containers with SSL configuration
    docker compose down
    docker compose up -d
    
    echo "SSL configuration applied. Website now accessible via HTTPS."
else
    echo "Failed to obtain certificate. Please check:"
    echo "1. DNS records are properly configured"
    echo "2. Domain $DOMAIN points to this server"
    echo "3. Ports 80 and 443 are open"
    exit 1
fi

echo "====================================="
echo "SSL Setup Complete!"
echo "====================================="
echo ""
echo "Your website is now accessible at:"
echo "  https://$DOMAIN"
echo "  https://www.$DOMAIN"
echo ""
