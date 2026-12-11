#!/bin/bash
USERID=$(id -u)

if [ $USERID -ne 0 ]; then
    echo  "[ERROR]  Please run this script with root access"
    exit 1
fi

VALIDATE(){
    if [ $1 -ne 0 ]; then
        echo -e "[ERROR] ... FAILURE" 
        exit 1
    else
        echo -e "[INFO]  ...  SUCCESS" 
    fi
}

dnf module disable nodejs -y 
dnf module enable nodejs:20 -y  
dnf install nodejs -y 
VALIDATE $? "Installing NodeJS:20"

id roboshop 
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop 
    VALIDATE $? "Creating roboshop system user"
else
    echo -e "System user roboshop already created ...  SKIPPING"
fi

rm -rf /app
VALIDATE $? "Removing existing code"

rm -rf /tmp/catalogue.zip
VALIDATE $? "Removed catalogue zip"

mkdir -p /app 
VALIDATE $? "Creating app directory"

curl -o /tmp/catalogue.zip https://roboshop-artifacts.s3.amazonaws.com/catalogue-v3.zip 
cd /app 
unzip /tmp/catalogue.zip
VALIDATE $? "Downloaded and extracted catalogue code"

npm install 
VALIDATE $? "Installing dependencies"

cp /root/shell-practice/catalogue.service /etc/systemd/system/catalogue.service
VALIDATE $? "Created systemctl service"

cp /root/shell-practice/mongo.repo /etc/yum.repos.d/mongo.repo
VALIDATE $? "Added Mongo repo" 

dnf install mongodb-mongosh -y 
VALIDATE $? "Installed MongoDB client"

INDEX=$(mongosh --host mongodb.daws90s.shop --eval 'db.getMongo().getDBNames().indexOf("catalogue")')

if [ $INDEX -lt 0 ]; then
    mongosh --host mongodb.daws90s.shop </app/db/master-data.js 
    VALIDATE $? "Load Products"
else
    echo -e "Products already loaded ...  SKIPPING"
fi

systemctl enable catalogue 
systemctl restart catalogue 
VALIDATE $? "Restarting catalogue"

# ganesh