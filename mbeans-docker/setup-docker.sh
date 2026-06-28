#!/bin/bash
if [ -z $ACCESS_HOST ]; then
   echo 'Please set the "ACCESS_HOST" environment variable and try again.'
   exit 2
fi

# Setup for db2
docker build -t mbeans-db2 -f Dockerfile.db2 .
mkdir mbeansData
chown 1000:1000 mbeansData

# Setup for MQ
docker build -t mbeans-mq -f Dockerfile.mq .

# Setup for Liberty MBeans app
sed s/localhost/$ACCESS_HOST/g config/server.xml.org > config/server.xml
docker build -t mbeans -f Dockerfile .
rm config/server.xml
