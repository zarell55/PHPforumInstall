#!/bin/bash

sudo apt update && sudo apt install -y apache2 php php-mysqli php-gd php-xml unzip mariadb-server mariadb-client wget

sudo a2enmod php
sudo a2enmod rewrite

sudo systemctl start apache2
sudo systemctl start mariadb

sudo mysql_secure_installation

DBNAME="phpbb"
DBUSER="phpbbuser"
DBPASS="yourpassword"

sudo mysql -e "CREATE DATABASE $DBNAME;"
sudo mysql -e "CREATE USER '$DBUSER'@'localhost' IDENTIFIED BY '$DBPASS';"
sudo mysql -e "GRANT ALL PRIVILEGES ON $DBNAME.* TO '$DBUSER'@'localhost';"
sudo mysql -e "FLUSH PRIVILEGES;"

PHPBB_VERSION="3.3.15"
wget https://download.phpbb.com/pub/release/3.3/$PHPBB_VERSION/phpBB-$PHPBB_VERSION.zip
unzip phpBB-$PHPBB_VERSION.zip
sudo mv phpBB-$PHPBB_VERSION /var/www/html/forum
sudo chown -R www-data:www-data /var/www/html/forum

sudo bash -c 'cat > /etc/apache2/sites-available/phpbb.conf <<EOL
<VirtualHost *:80>
    DocumentRoot /var/www/html/forum
    <Directory /var/www/html/forum>
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>
EOL'

sudo a2ensite phpbb
sudo systemctl restart apache2

echo "phpBB setup complete."
echo "Open your browser to http://localhost/ to finish the installation."
echo "DB credentials: DB=$DBNAME, User=$DBUSER, Pass=$DBPASS"
