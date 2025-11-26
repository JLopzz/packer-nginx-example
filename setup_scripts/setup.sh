sleep 30
# Actualizacion del sistema
sudo apt update
sudo apt install nginx -y
sudo systemctl enable nginx

# Configuracion de firewall
sudo ufw allow ssh
sudo ufw allow http
sudo ufw allow https
sudo ufw enable

# se crean - copian los ficheros plantilla de configuracion del servidor web y aplicacion de node
sudo cp /tmp/template-example.com /etc/nginx/sites-available/default
sudo cp /tmp/template-index.js ~/hello.js
sudo systemctl restart nginx

# Insalacion de NodeJs y npm
curl -sL https://deb.nodesource.com/setup_14.x -o nodesource_setup.sh
sudo bash nodesource_setup.sh
sudo apt install nodejs npm build-essential -y

# Instalacion pm2 - servicio para el mantenimiento y monitoreo de aplicaciones de NodeJs
sudo npm install pm2@latest -g
pm2 start hello.js
sudo env PATH=$PATH:/usr/bin /usr/local/lib/node_modules/pm2/bin/pm2 startup systemd -u ubuntu --hp /home/ubuntu
pm2 save

sudo cp /tmp/template-pm2-service  /etc/systemd/system/pm2-ubuntu.service
sudo systemctl daemon-reload

# echo "lanzamiento de servicio de pm2-ubuntu"
sudo systemctl enable pm2-ubuntu
sudo systemctl start pm2-ubuntu

# echo "estatus de servicio de  pm2-ubuntu"
sleep 10
systemctl status pm2-ubuntu

# echo "listado de aplicaciones"
pm2 list
sudo nginx -t
sudo systemctl restart nginx
# 