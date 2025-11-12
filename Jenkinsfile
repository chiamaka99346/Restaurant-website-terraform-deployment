pipeline {
    agent any
    
    environment {
        DOCKER_HUB_CREDENTIALS = credentials('docker-hub-credentials')
        EC2_SSH_KEY = credentials('ec2-ssh-key')
        DOCKER_USERNAME = "${env.DOCKER_USERNAME ?: 'your-dockerhub-username'}"
        DOMAIN = "${env.DOMAIN ?: 'amakacloud.online'}"
        EMAIL = "${env.EMAIL ?: 'your-email@example.com'}"
        EC2_HOST = "${env.EC2_HOST ?: 'your-ec2-ip'}"
        IMAGE_NAME = "${DOCKER_USERNAME}/restaurant-website"
        IMAGE_TAG = "${env.BUILD_NUMBER}"
    }
    
    stages {
        stage('Checkout') {
            steps {
                echo 'Checking out source code...'
                checkout scm
            }
        }
        
        stage('Build Docker Image') {
            steps {
                script {
                    echo "Building Docker image: ${IMAGE_NAME}:${IMAGE_TAG}"
                    sh """
                        docker build -t ${IMAGE_NAME}:${IMAGE_TAG} .
                        docker tag ${IMAGE_NAME}:${IMAGE_TAG} ${IMAGE_NAME}:latest
                    """
                }
            }
        }
        
        stage('Login to Docker Hub') {
            steps {
                script {
                    echo 'Logging in to Docker Hub...'
                    sh """
                        echo \$DOCKER_HUB_CREDENTIALS_PSW | docker login -u \$DOCKER_HUB_CREDENTIALS_USR --password-stdin
                    """
                }
            }
        }
        
        stage('Push to Docker Hub') {
            steps {
                script {
                    echo "Pushing image to Docker Hub..."
                    sh """
                        docker push ${IMAGE_NAME}:${IMAGE_TAG}
                        docker push ${IMAGE_NAME}:latest
                    """
                }
            }
        }
        
        stage('Deploy to EC2') {
            steps {
                script {
                    echo "Deploying to EC2 instance at ${EC2_HOST}..."
                    
                    // Create .env file content
                    def envContent = """
DOMAIN=${DOMAIN}
EMAIL=${EMAIL}
DOCKER_USERNAME=${DOCKER_USERNAME}
                    """.trim()
                    
                    sh """
                        # Copy files to EC2
                        scp -o StrictHostKeyChecking=no -i \$EC2_SSH_KEY \
                            docker-compose.yml ec2-user@${EC2_HOST}:/home/ec2-user/restaurant-website/
                        
                        scp -o StrictHostKeyChecking=no -i \$EC2_SSH_KEY -r \
                            docker/ ec2-user@${EC2_HOST}:/home/ec2-user/restaurant-website/
                        
                        scp -o StrictHostKeyChecking=no -i \$EC2_SSH_KEY \
                            scripts/deploy.sh ec2-user@${EC2_HOST}:/home/ec2-user/restaurant-website/
                        
                        # Create .env file on EC2
                        ssh -o StrictHostKeyChecking=no -i \$EC2_SSH_KEY ec2-user@${EC2_HOST} \
                            "echo '${envContent}' > /home/ec2-user/restaurant-website/.env"
                        
                        # Execute deployment script
                        ssh -o StrictHostKeyChecking=no -i \$EC2_SSH_KEY ec2-user@${EC2_HOST} \
                            'bash /home/ec2-user/restaurant-website/deploy.sh'
                    """
                }
            }
        }
        
        stage('Configure SSL') {
            steps {
                script {
                    echo 'Setting up SSL certificate with Let\'s Encrypt...'
                    sh """
                        ssh -o StrictHostKeyChecking=no -i \$EC2_SSH_KEY ec2-user@${EC2_HOST} << 'ENDSSH'
set -e
cd /home/ec2-user/restaurant-website

# Check if certificate already exists
if [ ! -d "/etc/letsencrypt/live/\$(grep DOMAIN .env | cut -d '=' -f2)" ]; then
    echo "Obtaining SSL certificate..."
    
    # Stop nginx temporarily
    docker compose down
    
    # Start only nginx without SSL for initial cert request
    docker compose up -d web
    sleep 5
    
    # Request certificate
    docker compose run --rm certbot certonly \
        --webroot \
        --webroot-path=/var/www/certbot \
        --email \${EMAIL} \
        --agree-tos \
        --no-eff-email \
        -d \${DOMAIN} \
        -d www.\${DOMAIN}
    
    # Update nginx config to use SSL
    envsubst '\${DOMAIN}' < docker/nginx/default.conf.template > docker/nginx/default.conf
    
    # Restart with SSL config
    docker compose down
    docker compose up -d
    
    echo "SSL certificate obtained and configured!"
else
    echo "SSL certificate already exists. Skipping initial setup."
fi
ENDSSH
                    """
                }
            }
        }
        
        stage('Setup Certbot Renewal') {
            steps {
                script {
                    echo 'Setting up automatic certificate renewal...'
                    sh """
                        ssh -o StrictHostKeyChecking=no -i \$EC2_SSH_KEY ec2-user@${EC2_HOST} << 'ENDSSH'
# Setup cron job for certificate renewal
(crontab -l 2>/dev/null | grep -v "certbot renew"; echo "0 0,12 * * * cd /home/ec2-user/restaurant-website && docker compose run --rm certbot renew && docker compose exec web nginx -s reload") | crontab -
echo "Certificate renewal cron job configured"
ENDSSH
                    """
                }
            }
        }
    }
    
    post {
        always {
            echo 'Cleaning up...'
            sh 'docker logout || true'
        }
        success {
            echo "Deployment successful! Website is now live at https://${DOMAIN}"
        }
        failure {
            echo 'Deployment failed. Please check the logs.'
        }
    }
}
