#!/bin/bash
set -e

echo "====================================="
echo "Certificate Renewal Check"
echo "====================================="

cd /home/ec2-user/restaurant-website

# Load environment variables
if [ -f .env ]; then
    export $(cat .env | xargs)
fi

# Attempt certificate renewal
echo "Checking for certificate renewal..."
docker compose run --rm certbot renew --quiet

# Reload nginx if certificates were renewed
if [ $? -eq 0 ]; then
    echo "Reloading Nginx configuration..."
    docker compose exec web nginx -s reload
    echo "Certificate renewal completed successfully"
else
    echo "No certificates were renewed"
fi

echo "====================================="
