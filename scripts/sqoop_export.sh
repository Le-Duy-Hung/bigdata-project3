#!/usr/bin/env bash
set -e

docker exec -e JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64 hadoop-master \
  sqoop export \
  --connect "jdbc:mysql://mysql:3306/bigdata_news?useUnicode=true&characterEncoding=UTF-8&useSSL=false&allowPublicKeyRetrieval=true" \
  --username bigdata_user \
  --password 'BigData@2026' \
  --table table_trending_words \
  --export-dir /work_zone/table_trending_words \
  --input-fields-terminated-by ',' \
  --num-mappers 1

echo "=== Kiem tra 20 dong dau trong MySQL ==="
docker exec mysql mysql -u bigdata_user -p'BigData@2026' bigdata_news \
  -e "SELECT * FROM table_trending_words LIMIT 20;"
