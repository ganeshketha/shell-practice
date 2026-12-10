#!/bin/bash
userid=($id -u)

if [ $userid ne 0 ]; then
   
   echo "Please run this script with root access"
   exit 1
fi

VALIDATE(){
if [ $1 -ne 0 ]; then
        echo  "[ERROR]  ... FAILURE" 
        exit 1
    else
        echo  " [INFO]  ... SUCCESS"
    fi
}

cp mongo.repo /etc/yum.repos.d/mongo.repo
VALIDATE $? "Adding Mongo repo"

dnf install mongodb-org -y 
VALIDATE $? "Installing MongoDB"

systemctl enable --now mongod
VALIDATE $? "Starting and enabling MongoDB"

sed -i 's/127.0.0.1/0.0.0.0/g' /etc/mongod.conf
VALIDATE $? "Allowing remote connections to MongoDB"

systemctl restart mongod
VALIDATE $? "Restarting MongoDB"