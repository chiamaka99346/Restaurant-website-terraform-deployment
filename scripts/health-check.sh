#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo "======================================="
echo "Restaurant Website - Health Check"
echo "======================================="

cd /home/ec2-user/restaurant-website

# Load environment variables
if [ -f .env ]; then
    export $(cat .env | xargs)
fi

# Check if containers are running
echo ""
echo "Container Status:"
docker compose ps

# Check nginx
if docker compose ps | grep -q "restaurant-nginx.*Up"; then
    echo -e "${GREEN}✓ Nginx is running${NC}"
else
    echo -e "${RED}✗ Nginx is not running${NC}"
fi

# Check certbot
if docker compose ps | grep -q "restaurant-certbot.*Up"; then
    echo -e "${GREEN}✓ Certbot is running${NC}"
else
    echo -e "${YELLOW}⚠ Certbot is not running${NC}"
fi

# Check SSL certificate
if [ -d "/etc/letsencrypt/live/$DOMAIN" ]; then
    echo -e "${GREEN}✓ SSL certificate exists${NC}"
    
    # Check certificate expiry
    cert_file="/etc/letsencrypt/live/$DOMAIN/cert.pem"
    if [ -f "$cert_file" ]; then
        expiry_date=$(openssl x509 -enddate -noout -in "$cert_file" | cut -d= -f2)
        echo "  Certificate expires: $expiry_date"
    fi
else
    echo -e "${YELLOW}⚠ SSL certificate not found${NC}"
fi

# Check website accessibility
echo ""
echo "Website Accessibility:"

# Check HTTP
if curl -s -o /dev/null -w "%{http_code}" http://localhost | grep -q "200\|301\|302"; then
    echo -e "${GREEN}✓ HTTP (port 80) is accessible${NC}"
else
    echo -e "${RED}✗ HTTP (port 80) is not accessible${NC}"
fi

# Check HTTPS
if [ -d "/etc/letsencrypt/live/$DOMAIN" ]; then
    if curl -s -k -o /dev/null -w "%{http_code}" https://localhost | grep -q "200"; then
        echo -e "${GREEN}✓ HTTPS (port 443) is accessible${NC}"
    else
        echo -e "${RED}✗ HTTPS (port 443) is not accessible${NC}"
    fi
fi

# Disk usage
echo ""
echo "Disk Usage:"
df -h / | tail -1

# Docker disk usage
echo ""
echo "Docker Disk Usage:"
docker system df

# Recent logs
echo ""
echo "Recent Nginx Logs (last 5 lines):"
docker compose logs --tail=5 web

echo ""
echo "======================================="
