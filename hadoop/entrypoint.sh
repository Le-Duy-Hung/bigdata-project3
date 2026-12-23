#!/usr/bin/env bash
set -e

service ssh start

if [ "${NODE_ROLE}" = "master" ]; then
  if [ ! -d /root/hdfs/namenode/current ]; then
    hdfs namenode -format -force -nonInteractive
  fi

  hdfs --daemon start namenode
  hdfs --daemon start secondarynamenode
  yarn --daemon start resourcemanager
  /usr/local/zookeeper/bin/zkServer.sh start

  # Chờ 2 worker kết nối rồi tự thoát safemode và tạo thư mục Project 3
  (
    sleep 12
    hdfs dfsadmin -safemode wait || true
    hdfs dfs -mkdir -p /raw_zone/giai_tri /raw_zone/cong_nghe /raw_zone/suc_khoe /work_zone
    hdfs dfs -chmod -R 777 /raw_zone /work_zone
  ) &

  /usr/local/spark/sbin/start-master.sh \
    -h 0.0.0.0 -p 7077 --webui-port 18080 \
    --properties-file /usr/local/spark/conf/spark-ha.conf

elif [ "${NODE_ROLE}" = "worker" ]; then
  echo "Đang chờ hadoop-master mở cổng 9000 và 7077..."
  for port in 9000 7077; do
    until bash -c "</dev/tcp/hadoop-master/${port}" 2>/dev/null; do
      sleep 2
    done
  done

  hdfs --daemon start datanode
  yarn --daemon start nodemanager
  SPARK_WORKER_CORES=2 SPARK_WORKER_MEMORY=2g \
    /usr/local/spark/sbin/start-worker.sh spark://hadoop-master:7077
fi

exec tail -f /dev/null
