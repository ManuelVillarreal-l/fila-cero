#!/bin/bash
# Arranca MongoDB dentro del contenedor y luego la API de Fila Cero.
set -e
mongod --dbpath /data/db --bind_ip 127.0.0.1 --wiredTigerCacheSizeGB 0.25 \
  --quiet --logpath /tmp/mongod.log --fork
for i in $(seq 1 30); do
  mongosh --quiet --eval "db.runCommand({ ping: 1 })" >/dev/null 2>&1 && break
  sleep 1
done
export MONGODB_URI="${MONGODB_URI:-mongodb://127.0.0.1:27017/filacero}"
exec java -Xmx200m -Xss512k -XX:MaxMetaspaceSize=150m -XX:+UseSerialGC -XX:TieredStopAtLevel=1 -jar /app/app.jar
