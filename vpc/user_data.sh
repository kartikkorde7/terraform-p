#!/bin/bash
apt update -y
apt install nginx -y
systemctl enable nginx
systemctl start nginx
rm -rf /var/www/html/*
echo "<h1> hello $(hostname) </h1>" > /var/www/html/index.html