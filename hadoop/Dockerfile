FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# 1. Cài công cụ hệ thống, OpenJDK 11 (Hadoop/Spark) và OpenJDK 8 (Sqoop 1.4.7)
RUN apt-get update && apt-get install -y --no-install-recommends \
    openjdk-11-jdk openjdk-8-jdk openssh-server wget curl git \
    python3 python3-pip net-tools iputils-ping mysql-client procps ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# 2. Cấu hình SSH không mật khẩu giữa master và slaves
RUN mkdir -p /run/sshd /root/.ssh \
    && ssh-keygen -t rsa -f /root/.ssh/id_rsa -P "" \
    && cat /root/.ssh/id_rsa.pub >> /root/.ssh/authorized_keys \
    && chmod 600 /root/.ssh/authorized_keys \
    && printf "Host *\n  StrictHostKeyChecking no\n  UserKnownHostsFile=/dev/null\n" > /root/.ssh/config \
    && chmod 600 /root/.ssh/config

# 3. Cài Hadoop 3.4.0, ZooKeeper 3.8.4, Spark 3.4.3, Sqoop 1.4.7
RUN wget -q https://archive.apache.org/dist/hadoop/common/hadoop-3.4.0/hadoop-3.4.0.tar.gz -O /tmp/hadoop.tar.gz \
    && tar -xzf /tmp/hadoop.tar.gz -C /usr/local \
    && mv /usr/local/hadoop-3.4.0 /usr/local/hadoop \
    && rm -f /tmp/hadoop.tar.gz \
    && wget -q https://archive.apache.org/dist/zookeeper/zookeeper-3.8.4/apache-zookeeper-3.8.4-bin.tar.gz -O /tmp/zk.tar.gz \
    && tar -xzf /tmp/zk.tar.gz -C /usr/local \
    && mv /usr/local/apache-zookeeper-3.8.4-bin /usr/local/zookeeper \
    && mkdir -p /usr/local/zookeeper/dataDir \
    && rm -f /tmp/zk.tar.gz \
    && wget -q https://archive.apache.org/dist/spark/spark-3.4.3/spark-3.4.3-bin-hadoop3.tgz -O /tmp/spark.tgz \
    && tar -xzf /tmp/spark.tgz -C /usr/local \
    && mv /usr/local/spark-3.4.3-bin-hadoop3 /usr/local/spark \
    && mkdir -p /usr/local/spark/spark-events \
    && rm -f /tmp/spark.tgz \
    && wget -q https://archive.apache.org/dist/sqoop/1.4.7/sqoop-1.4.7.bin__hadoop-2.6.0.tar.gz -O /tmp/sqoop.tar.gz \
    && tar -xzf /tmp/sqoop.tar.gz -C /usr/local \
    && mv /usr/local/sqoop-1.4.7.bin__hadoop-2.6.0 /usr/local/sqoop \
    && rm -f /tmp/sqoop.tar.gz \
    && wget -q -P /usr/local/sqoop/lib https://repo1.maven.org/maven2/commons-lang/commons-lang/2.6/commons-lang-2.6.jar \
    && wget -q -P /usr/local/sqoop/lib https://repo1.maven.org/maven2/mysql/mysql-connector-java/8.0.23/mysql-connector-java-8.0.23.jar

# 4. Tải vntokenizer4.1 cho Project 3
RUN git clone https://github.com/vuthaihoc/vntokenizer4.1.git /opt/vntokenizer4.1 \
    && chmod +x /opt/vntokenizer4.1/vnTokenizer.sh

# 5. Khai báo biến môi trường
ENV JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
ENV HADOOP_HOME=/usr/local/hadoop
ENV HADOOP_CONF_DIR=/usr/local/hadoop/etc/hadoop
ENV HADOOP_COMMON_HOME=/usr/local/hadoop
ENV HADOOP_MAPRED_HOME=/usr/local/hadoop
ENV ZOOKEEPER_HOME=/usr/local/zookeeper
ENV SPARK_HOME=/usr/local/spark
ENV SPARK_MASTER="spark://hadoop-master:7077"
ENV SPARK_MASTER_HOST=hadoop-master
ENV SPARK_MASTER_PORT=7077
ENV SQOOP_HOME=/usr/local/sqoop
ENV PATH=$PATH:$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$SPARK_HOME/bin:$SPARK_HOME/sbin:$ZOOKEEPER_HOME/bin:$SQOOP_HOME/bin
ENV PYSPARK_PYTHON=python3
ENV PYTHONPATH=$SPARK_HOME/python

RUN cp /usr/local/sqoop/conf/sqoop-env-template.sh /usr/local/sqoop/conf/sqoop-env.sh \
    && printf "\nexport HADOOP_COMMON_HOME=/usr/local/hadoop\nexport HADOOP_MAPRED_HOME=/usr/local/hadoop\n" >> /usr/local/sqoop/conf/sqoop-env.sh \
    && cat <<'EOF' >> /root/.bashrc
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
export HADOOP_HOME=/usr/local/hadoop
export HADOOP_CONF_DIR=/usr/local/hadoop/etc/hadoop
export SPARK_HOME=/usr/local/spark
export SQOOP_HOME=/usr/local/sqoop
export PATH=$PATH:$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$SPARK_HOME/bin:$SPARK_HOME/sbin:/usr/local/zookeeper/bin:$SQOOP_HOME/bin
EOF

# 6. Chép file cấu hình (giữ nguyên các file mặc định khác trong etc/hadoop)
COPY conf/core-site.xml conf/hdfs-site.xml conf/yarn-site.xml conf/mapred-site.xml conf/workers conf/hadoop-env.sh /usr/local/hadoop/etc/hadoop/
COPY conf/spark-defaults.conf conf/spark-ha.conf /usr/local/spark/conf/
COPY conf/zoo.cfg /usr/local/zookeeper/conf/
RUN mkdir -p /root/hdfs/namenode /root/hdfs/datanode /root/hdfs/tmp /usr/local/hadoop/logs/yarn/logs \
    && chmod +x /usr/local/hadoop/etc/hadoop/hadoop-env.sh

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
