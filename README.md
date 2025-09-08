# Kafka 集群调试环境

这是一个用于调试的 Kafka 集群环境，包含 3 个 CentOS 7 容器节点。

## 目录结构

```
kafka-demo/
├── docker-compose.yml          # Docker Compose 配置文件
├── scripts/                    # 安装脚本目录
│   └── install-kafka.sh       # Kafka 安装脚本
├── config/                     # 配置文件目录（映射到容器内 /opt/config）
├── data/                       # 数据目录
│   ├── kafka1/                # Kafka1 数据目录
│   ├── kafka2/                # Kafka2 数据目录
│   ├── kafka3/                # Kafka3 数据目录
│   ├── zk1/                   # ZooKeeper1 数据目录
│   ├── zk2/                   # ZooKeeper2 数据目录
│   └── zk3/                   # ZooKeeper3 数据目录
└── logs/                       # 日志目录
    ├── kafka1/                # Kafka1 日志目录
    ├── kafka2/                # Kafka2 日志目录
    ├── kafka3/                # Kafka3 日志目录
    ├── zk1/                   # ZooKeeper1 日志目录
    ├── zk2/                   # ZooKeeper2 日志目录
    └── zk3/                   # ZooKeeper3 日志目录
```

## 使用方法

### 1. 启动容器

```bash
docker-compose up -d
```

### 2. 进入容器安装 Kafka

```bash
# 进入 kafka1 容器
docker exec -it kafka1 bash

# 执行安装脚本
bash /opt/scripts/install-kafka.sh
```

对其他两个容器重复相同操作：
```bash
docker exec -it kafka2 bash
bash /opt/scripts/install-kafka.sh

docker exec -it kafka3 bash
bash /opt/scripts/install-kafka.sh
```

### 3. 配置文件

安装完成后，你需要根据集群需求修改配置文件：

- **ZooKeeper 配置**: `/opt/kafka/config/zookeeper.properties`
- **Kafka 配置**: `/opt/kafka/config/server.properties`

### 4. 启动服务

在每个容器内：

```bash
# 启动 ZooKeeper
su - kafka -c '/opt/kafka/bin/zookeeper-server-start.sh -daemon /opt/kafka/config/zookeeper.properties'

# 启动 Kafka
su - kafka -c '/opt/kafka/bin/kafka-server-start.sh -daemon /opt/kafka/config/server.properties'
```

## 端口映射

| 服务 | 容器 | 宿主机端口 | 容器端口 | 说明 |
|------|------|------------|----------|------|
| Kafka | kafka1 | 9091 | 9092 | Kafka Broker |
| Kafka | kafka2 | 9092 | 9092 | Kafka Broker |
| Kafka | kafka3 | 9093 | 9092 | Kafka Broker |
| ZooKeeper | kafka1 | 2181 | 2181 | ZooKeeper Client |
| ZooKeeper | kafka2 | 2182 | 2181 | ZooKeeper Client |
| ZooKeeper | kafka3 | 2183 | 2181 | ZooKeeper Client |

## 目录映射说明

- `./scripts` → `/opt/scripts`: 安装脚本和工具脚本
- `./config` → `/opt/config`: 配置文件模板和自定义配置
- `./data/kafka*` → `/opt/kafka/data`: Kafka 数据持久化
- `./logs/kafka*` → `/opt/kafka/logs`: Kafka 日志文件
- `./data/zk*` → `/opt/zookeeper/data`: ZooKeeper 数据持久化
- `./logs/zk*` → `/opt/zookeeper/logs`: ZooKeeper 日志文件

## 常用命令

```bash
# 查看容器状态
docker-compose ps

# 查看容器日志
docker-compose logs kafka1

# 停止所有容器
docker-compose down

# 重启容器
docker-compose restart kafka1
```

## 注意事项

1. 这是调试环境，不适用于生产环境
2. 数据和日志通过目录映射持久化到宿主机
3. 可以在 `config/` 目录下放置自定义配置文件
4. 安装脚本会自动根据容器主机名设置节点 ID
