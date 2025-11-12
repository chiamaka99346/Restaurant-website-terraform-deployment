FROM nginx:alpine

# Copy website files
COPY restaurantly-1.0.0/ /usr/share/nginx/html/

# Copy nginx configuration
COPY docker/nginx/nginx.conf /etc/nginx/nginx.conf
COPY docker/nginx/default.conf /etc/nginx/conf.d/default.conf

# Create certbot webroot directory
RUN mkdir -p /var/www/certbot

# Set permissions
RUN chmod -R 755 /usr/share/nginx/html

EXPOSE 80 443

CMD ["nginx", "-g", "daemon off;"]
