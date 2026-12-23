#!/usr/bin/env bash
set -e

echo "=== 1. Tien trinh Java tren Master ==="
docker exec hadoop-master jps

echo "=== 2. Bao cao HDFS DataNodes ==="
docker exec hadoop-master hdfs dfsadmin -report | grep -E "Live datanodes|Name:|Configured Capacity"

echo "=== 3. Danh sach YARN Nodes ==="
docker exec hadoop-master yarn node -list

echo "=== 4. Thu muc HDFS Project 3 ==="
docker exec hadoop-master hdfs dfs -ls /raw_zone

echo "=== 5. Kiem tra Sqoop -> MySQL (bang Java 8) ==="
docker exec -e JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64 hadoop-master \
  sqoop list-tables \
  --connect "jdbc:mysql://mysql:3306/bigdata_news?useSSL=false&allowPublicKeyRetrieval=true" \
  --username bigdata_user \
  --password 'BigData@2026'

echo "=== 6. Kiem tra vntokenizer4.1 ==="
docker exec hadoop-master ls -la /opt/vntokenizer4.1/vnTokenizer.sh
