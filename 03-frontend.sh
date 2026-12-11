#!/bin/bash

USERID=$(id -u)


if [ $USERID -ne 0 ]; then
    echo  " Please run this script with root access" 
    exit 1
fi

VALIDATE(){
    if [ $1 -ne 0 ]; then
        echo  "FAILURE"
        exit 1
    else
        echo  "SUCCESS" 
    fi
}

dnf module disable nginx -y 
dnf module enable nginx:1.24 -y 
dnf install nginx -y 
VALIDATE $? "Installing Nginx"

rm -rf /usr/share/nginx/html/* 
VALIDATE $? "Removed Default code"

curl -o /tmp/frontend.zip https://roboshop-artifacts.s3.amazonaws.com/frontend-v3.zip 
cd /usr/share/nginx/html 
unzip /tmp/frontend.zip 
VALIDATE $? "Downloaded and extracted frontend code"

rm -rf /etc/nginx/nginx.conf
VALIDATE $? "Removed Default conf"

cp /root/shell-practice/nginx.conf /etc/nginx/nginx.conf
VALIDATE $? "Copied roboshop nginx conf"

systemctl restart nginx
systemctl enable nginx 
VALIDATE $? "Enabled and restarted nginx"

# ganesh