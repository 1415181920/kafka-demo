#!/bin/bash

# Kafka 集群安装脚本
# 使用方法：在容器内执行 bash /opt/scripts/install-kafka.sh

set -e

# 停止现有服务的函数
stop_services() {
    echo_info "检查并停止现有的 Kafka 和 ZooKeeper 服务..."

    # 停止 Kafka
    if pgrep -f "kafka.Kafka" > /dev/null; then
        echo_info "停止 Kafka 服务..."
        pkill -f "kafka.Kafka" || true
        sleep 5
    fi

    # 停止 ZooKeeper
    if pgrep -f "zookeeper" > /dev/null; then
        echo_info "停止 ZooKeeper 服务..."
        pkill -f "zookeeper" || true
        sleep 5
    fi

    # 确认服务已停止
    if pgrep -f "kafka.Kafka\|zookeeper" > /dev/null; then
        echo_warn "强制停止残留进程..."
        pkill -9 -f "kafka.Kafka\|zookeeper" || true
        sleep 3
    fi

    echo_info "所有服务已停止"
}

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

echo_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

echo_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 获取容器主机名，用于区分不同的节点
HOSTNAME=$(hostname)
echo_info "当前节点: $HOSTNAME"

# 停止现有服务
stop_services


# 基础软件安装
echo_info "安装基础软件包..."
yum update -y
yum install -y wget curl java-11-openjdk java-11-openjdk-devel net-tools vim

# 设置 JAVA_HOME
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk
echo 'export JAVA_HOME=/usr/lib/jvm/java-11-openjdk' >> /etc/profile
echo 'export PATH=$PATH:$JAVA_HOME/bin' >> /etc/profile

# 跳过创建 kafka 用户，直接使用 root 用户
echo_info "使用 root 用户运行 Kafka 服务..."

# 获取 Kafka 安装包
KAFKA_VERSION="2.6.2"
SCALA_VERSION="2.13"
KAFKA_HOME="/opt/kafka"
KAFKA_PACKAGE="kafka_${SCALA_VERSION}-${KAFKA_VERSION}.tgz"

echo_info "获取 Kafka ${KAFKA_VERSION} 安装包..."
cd /opt

# 优先使用本地安装包
if [ -f "/opt/packages/${KAFKA_PACKAGE}" ]; then
    echo_info "使用本地安装包: /opt/packages/${KAFKA_PACKAGE}"
    cp "/opt/packages/${KAFKA_PACKAGE}" .
elif [ ! -f "${KAFKA_PACKAGE}" ]; then
    echo_info "本地安装包不存在，从网络下载..."
    wget https://archive.apache.org/dist/kafka/${KAFKA_VERSION}/${KAFKA_PACKAGE}
else
    echo_info "使用已存在的安装包: ${KAFKA_PACKAGE}"
fi

echo_info "解压 Kafka 到 /tmp 目录..."
tar -xzf ${KAFKA_PACKAGE} -C /tmp/

echo_info "复制 Kafka 到安装目录..."
mkdir -p ${KAFKA_HOME}
cp -r /tmp/kafka_${SCALA_VERSION}-${KAFKA_VERSION}/* ${KAFKA_HOME}/
rm -rf /tmp/kafka_${SCALA_VERSION}-${KAFKA_VERSION}

# 创建必要的目录
echo_info "创建数据和日志目录..."
mkdir -p /opt/kafka/data /opt/kafka/logs
mkdir -p /opt/zookeeper/data /opt/zookeeper/logs

# 根据主机名设置节点ID
case $HOSTNAME in
    kafka1)
        BROKER_ID=1
        ZK_ID=1
        ;;
    kafka2)
        BROKER_ID=2
        ZK_ID=2
        ;;
    kafka3)
        BROKER_ID=3
        ZK_ID=3
        ;;
    *)
        echo_error "未知的主机名: $HOSTNAME"
        exit 1
        ;;
esac

echo_info "配置节点 ID: Broker=$BROKER_ID, ZooKeeper=$ZK_ID"

# 设置 ZooKeeper myid
echo $ZK_ID > /opt/zookeeper/data/myid

# 更新 ZooKeeper 配置文件
echo_info "更新 ZooKeeper 配置文件..."
sed -i 's|dataDir=/tmp/zookeeper|dataDir=/opt/zookeeper/data|g' /opt/kafka/config/zookeeper.properties

# 更新 Kafka 配置文件
echo_info "更新 Kafka 配置文件..."
sed -i "s|broker.id=0|broker.id=$BROKER_ID|g" /opt/kafka/config/server.properties
sed -i 's|log.dirs=/tmp/kafka-logs|log.dirs=/opt/kafka/data|g' /opt/kafka/config/server.properties

echo_info "Kafka 安装完成！"
echo_info "配置文件位置："
echo_info "  - ZooKeeper 配置: /opt/kafka/config/zookeeper.properties"
echo_info "  - Kafka 配置: /opt/kafka/config/server.properties"
echo_info ""

# 自动启动服务
echo_info "启动 ZooKeeper 服务..."
/opt/kafka/bin/zookeeper-server-start.sh -daemon /opt/kafka/config/zookeeper.properties

# 等待 ZooKeeper 启动
echo_info "等待 ZooKeeper 启动完成..."
sleep 10

# 检查 ZooKeeper 是否启动成功
ZK_RETRY=0
while [ $ZK_RETRY -lt 6 ]; do
    if pgrep -f "zookeeper" > /dev/null; then
        echo_info "ZooKeeper 启动成功！"
        break
    else
        echo_info "等待 ZooKeeper 启动... (尝试 $((ZK_RETRY + 1))/6)"
        sleep 5
        ZK_RETRY=$((ZK_RETRY + 1))
    fi
done

if [ $ZK_RETRY -eq 6 ]; then
    echo_error "ZooKeeper 启动失败！"
    echo_error "请检查日志文件: /opt/kafka/logs/zookeeper.out"
    tail -20 /opt/kafka/logs/zookeeper.out 2>/dev/null || echo_error "无法读取 ZooKeeper 日志文件"
    exit 1
fi

echo_info "启动 Kafka 服务..."
/opt/kafka/bin/kafka-server-start.sh -daemon /opt/kafka/config/server.properties

# 等待 Kafka 启动
echo_info "等待 Kafka 启动完成..."
sleep 15

# 检查 Kafka 是否启动成功
KAFKA_RETRY=0
while [ $KAFKA_RETRY -lt 10 ]; do
    if netstat -tlnp 2>/dev/null | grep ":9092" > /dev/null; then
        echo_info "Kafka 启动成功！"
        break
    else
        echo_info "等待 Kafka 启动... (尝试 $((KAFKA_RETRY + 1))/10)"
        sleep 3
        KAFKA_RETRY=$((KAFKA_RETRY + 1))
    fi
done

if [ $KAFKA_RETRY -eq 10 ]; then
    echo_error "Kafka 启动失败！"
    echo_error "请检查日志文件:"
    echo_error "  ZooKeeper 日志: /opt/kafka/logs/zookeeper.out"
    echo_error "  Kafka 日志: /opt/kafka/logs/server.log"
    echo_error ""
    echo_error "最近的 Kafka 日志:"
    tail -20 /opt/kafka/logs/server.log 2>/dev/null || echo_error "无法读取 Kafka 日志文件"
    exit 1
fi

# 最终状态检查
echo_info ""
echo_info "=== 服务状态 ==="
echo_info "  ZooKeeper: $(pgrep -f zookeeper | wc -l) 个进程运行中"
echo_info "  Kafka: $(netstat -tlnp 2>/dev/null | grep ":9092" | wc -l) 个端口监听中"
echo_info ""
echo_info "=== 端口监听状态 ==="
netstat -tlnp 2>/dev/null | grep -E "(2181|9092)" || echo_warn "无法获取端口信息"
echo_info ""
echo_info "🎉 Kafka 集群节点 $HOSTNAME 已完全启动并运行！"
echo_info ""
echo_info "=== 测试命令 ==="
echo_info "创建主题: /opt/kafka/bin/kafka-topics.sh --create --topic test --bootstrap-server localhost:9092 --partitions 1 --replication-factor 1"
echo_info "列出主题: /opt/kafka/bin/kafka-topics.sh --list --bootstrap-server localhost:9092"
