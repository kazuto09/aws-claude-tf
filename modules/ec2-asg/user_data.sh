#!/bin/bash
set -e

# Update system
dnf update -y

# Install Apache, PHP, and MySQL client
dnf install -y httpd php php-mysqlnd php-fpm php-json php-gd php-mbstring php-xml wget

# Start and enable Apache
systemctl start httpd
systemctl enable httpd

# Download WordPress
cd /var/www/html
wget https://wordpress.org/latest.tar.gz
tar -xzf latest.tar.gz
cp -r wordpress/* .
rm -rf wordpress latest.tar.gz

# Create WordPress configuration
cp wp-config-sample.php wp-config.php

# Configure WordPress database connection
sed -i "s/database_name_here/${db_name}/" wp-config.php
sed -i "s/username_here/${db_user}/" wp-config.php
sed -i "s/password_here/${db_password}/" wp-config.php
sed -i "s/localhost/${db_host}/" wp-config.php

# Generate unique keys and salts
SALT=$(curl -s https://api.wordpress.org/secret-key/1.1/salt/)
STRING='put your unique phrase here'
printf '%s\n' "g/$STRING/d" a "$SALT" . w | ed -s wp-config.php

# Set proper permissions
chown -R apache:apache /var/www/html
chmod -R 755 /var/www/html

# Configure PHP
sed -i 's/upload_max_filesize = 2M/upload_max_filesize = 64M/' /etc/php.ini
sed -i 's/post_max_size = 8M/post_max_size = 64M/' /etc/php.ini
sed -i 's/max_execution_time = 30/max_execution_time = 300/' /etc/php.ini

# Restart Apache to apply changes
systemctl restart httpd

echo "WordPress installation completed!"
