#!/bin/bash
docker run -itd --name mbeans-db2 --privileged=true -p 50000:50000 -v ./mbeansData:/database:z mbeans-db2
