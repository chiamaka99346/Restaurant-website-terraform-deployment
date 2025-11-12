#!/bin/bash
set -e

echo "====================================="
echo "Deploying Restaurant Website"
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
if [ -z "$DOMAIN" ] || [ -z "$EMAIL" ] || [ -z "$DOCKER_USERNAME" ]; then
    echo "ERROR: Missing required environment variables (DOMAIN, EMAIL, DOCKER_USERNAME)"
    exit 1
fi

echo "Domain: $DOMAIN"
echo "Email: $EMAIL"
echo "Docker Username: $DOCKER_USERNAME"

# Pull latest images
echo "Pulling latest Docker images..."
docker compose pull

# Stop existing containers
echo "Stopping existing containers..."
docker compose down

# Start containers
echo "Starting containers..."
docker compose up -d

# Wait for containers to be ready
echo "Waiting for services to start..."
sleep 10

# Check container status
echo "Checking container status..."
docker compose ps

# Check if nginx is running
if docker compose ps | grep -q "restaurant-nginx.*Up"; then
    echo "✓ Nginx is running"
else
    echo "✗ Nginx failed to start"
    docker compose logs web
    exit 1
fi

# Display logs
echo ""
echo "Recent logs:"
docker compose logs --tail=20

echo ""
echo "====================================="
echo "Deployment completed successfully!"
echo "====================================="
echo ""
echo "Your website is accessible at:"
echo "  http://$DOMAIN"
if [ -d "/etc/letsencrypt/live/$DOMAIN" ]; then
    echo "  https://$DOMAIN"
fi
echo ""
echo "To view logs: cd /home/ec2-user/restaurant-website && docker compose logs -f"
echo ""
