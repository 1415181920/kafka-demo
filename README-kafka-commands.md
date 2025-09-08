# Kafka 命令行工具使用指南

本文档详细介绍 Kafka 各个命令行工具的用法和返回结果。

## 环境说明
- 容器名称: kafka1
- Kafka 端口: 9091 (映射到容器内 9092)
- ZooKeeper 端口: 2181
- 工具路径: `/opt/kafka/bin/`

## 核心服务管理

### 1. kafka-server-start.sh / kafka-server-stop.sh
**功能**: 启动/停止 Kafka broker 服务

```bash
# 启动 Kafka 服务
./kafka-server-start.sh /opt/kafka/config/server.properties

# 后台启动
./kafka-server-start.sh -daemon /opt/kafka/config/server.properties

# 停止 Kafka 服务
./kafka-server-stop.sh
```

**返回结果**:
- 启动成功: 显示启动日志，最后显示 "started (kafka.server.KafkaServer)"
- 停止成功: 显示 "Kafka Server stopped"

### 2. zookeeper-server-start.sh / zookeeper-server-stop.sh
**功能**: 启动/停止 ZooKeeper 服务

```bash
# 启动 ZooKeeper
./zookeeper-server-start.sh /opt/kafka/config/zookeeper.properties

# 后台启动
./zookeeper-server-start.sh -daemon /opt/kafka/config/zookeeper.properties

# 停止 ZooKeeper
./zookeeper-server-stop.sh
```

**返回结果**:
- 启动成功: 显示 "binding to port 0.0.0.0/0.0.0.0:2181"
- 停止成功: 进程终止

## Topic 管理

### 3. kafka-topics.sh
**功能**: 创建、删除、列出和修改 topics

```bash
# 创建 topic
./kafka-topics.sh --create --topic my-topic --bootstrap-server localhost:9092 --partitions 3 --replication-factor 1

# 列出所有 topics
./kafka-topics.sh --list --bootstrap-server localhost:9092

# 查看 topic 详情
./kafka-topics.sh --describe --topic my-topic --bootstrap-server localhost:9092

# 删除 topic
./kafka-topics.sh --delete --topic my-topic --bootstrap-server localhost:9092

# 修改 topic 分区数
./kafka-topics.sh --alter --topic my-topic --partitions 5 --bootstrap-server localhost:9092
```

**返回结果**:
- 创建成功: "Created topic my-topic."
- 列出 topics: 显示所有 topic 名称列表
- 查看详情: 显示分区、副本、leader 等详细信息
- 删除成功: "Topic my-topic is marked for deletion."

### 4. kafka-delete-records.sh
**功能**: 删除指定 topic 分区中的记录

```bash
# 创建删除配置文件 delete-records.json
echo '{"partitions": [{"topic": "my-topic", "partition": 0, "offset": 10}], "version": 1}' > delete-records.json

# 执行删除
./kafka-delete-records.sh --bootstrap-server localhost:9092 --offset-json-file delete-records.json
```

**返回结果**:
- 成功: 显示删除的分区和偏移量信息

## 生产者和消费者工具

### 5. kafka-console-producer.sh
**功能**: 命令行生产者，用于发送消息

```bash
# 启动生产者
./kafka-console-producer.sh --topic my-topic --bootstrap-server localhost:9092

# 带 key 的生产者
./kafka-console-producer.sh --topic my-topic --bootstrap-server localhost:9092 --property "parse.key=true" --property "key.separator=:"
```

**使用方式**:
- 启动后进入交互模式，输入消息后按回车发送
- 使用 Ctrl+C 退出

**返回结果**:
- 成功发送: 无输出（静默）
- 发送失败: 显示错误信息

### 6. kafka-console-consumer.sh
**功能**: 命令行消费者，用于接收消息

```bash
# 从最新消息开始消费
./kafka-console-consumer.sh --topic my-topic --bootstrap-server localhost:9092

# 从头开始消费
./kafka-console-consumer.sh --topic my-topic --bootstrap-server localhost:9092 --from-beginning

# 显示 key 和 value
./kafka-console-consumer.sh --topic my-topic --bootstrap-server localhost:9092 --property print.key=true --property key.separator=":"

# 指定消费者组
./kafka-console-consumer.sh --topic my-topic --bootstrap-server localhost:9092 --group my-group
```

**返回结果**:
- 实时显示接收到的消息
- 使用 Ctrl+C 退出

## 性能测试

### 7. kafka-producer-perf-test.sh
**功能**: 生产者性能测试工具

```bash
# 性能测试
./kafka-producer-perf-test.sh --topic my-topic --num-records 10000 --record-size 1024 --throughput 1000 --bootstrap-server localhost:9092
```

**返回结果**:
```
10000 records sent, 999.900010 records/sec (0.98 MB/sec), 1.2 ms avg latency, 156.0 ms max latency.
```

### 8. kafka-consumer-perf-test.sh
**功能**: 消费者性能测试工具

```bash
# 消费者性能测试
./kafka-consumer-perf-test.sh --topic my-topic --messages 10000 --bootstrap-server localhost:9092
```

**返回结果**:
```
start.time, end.time, data.consumed.in.MB, MB.sec, data.consumed.in.nMsg, nMsg.sec, rebalance.time.ms, fetch.time.ms, fetch.MB.sec, fetch.nMsg.sec
```

## 消费者组管理

### 9. kafka-consumer-groups.sh
**功能**: 管理消费者组

```bash
# 列出所有消费者组
./kafka-consumer-groups.sh --bootstrap-server localhost:9092 --list

# 查看消费者组详情
./kafka-consumer-groups.sh --bootstrap-server localhost:9092 --group my-group --describe

# 重置偏移量到最早
./kafka-consumer-groups.sh --bootstrap-server localhost:9092 --group my-group --topic my-topic --reset-offsets --to-earliest --execute

# 重置偏移量到最新
./kafka-consumer-groups.sh --bootstrap-server localhost:9092 --group my-group --topic my-topic --reset-offsets --to-latest --execute
```

**返回结果**:
- 列出消费者组: 显示所有活跃的消费者组名称
- 查看详情: 显示分区、当前偏移量、日志结束偏移量、滞后量等信息

## 配置管理

### 10. kafka-configs.sh
**功能**: 管理 Kafka 配置

```bash
# 查看 topic 配置
./kafka-configs.sh --bootstrap-server localhost:9092 --entity-type topics --entity-name my-topic --describe

# 修改 topic 配置
./kafka-configs.sh --bootstrap-server localhost:9092 --entity-type topics --entity-name my-topic --alter --add-config retention.ms=86400000

# 删除配置
./kafka-configs.sh --bootstrap-server localhost:9092 --entity-type topics --entity-name my-topic --alter --delete-config retention.ms
```

**返回结果**:
- 查看配置: 显示当前配置项和值
- 修改成功: "Completed updating config for topic my-topic."

## 使用示例

### 完整的消息收发示例

1. **启动服务**:
```bash
# 进入容器
docker exec -it kafka1 bash

# 启动 ZooKeeper
cd /opt/kafka/bin
./zookeeper-server-start.sh -daemon /opt/kafka/config/zookeeper.properties

# 启动 Kafka
./kafka-server-start.sh -daemon /opt/kafka/config/server.properties
```

2. **创建 topic**:
```bash
./kafka-topics.sh --create --topic test-topic --bootstrap-server localhost:9092 --partitions 3 --replication-factor 1
```

3. **发送消息**:
```bash
./kafka-console-producer.sh --topic test-topic --bootstrap-server localhost:9092
# 输入消息，如: Hello Kafka!
```

4. **接收消息**:
```bash
# 新开终端
./kafka-console-consumer.sh --topic test-topic --bootstrap-server localhost:9092 --from-beginning
```

## 注意事项

1. **端口映射**: 容器外访问使用端口 9091，容器内使用 9092
2. **数据持久化**: 数据和日志已映射到宿主机目录
3. **网络**: 使用自定义网络 kafka-net
4. **权限**: 脚本目录和配置目录具有读写权限

## 常见问题排查

### 查看服务状态
```bash
# 检查进程
ps aux | grep kafka
ps aux | grep zookeeper

# 查看端口
netstat -tlnp | grep :9092
netstat -tlnp | grep :2181
```

### 查看日志
```bash
# Kafka 日志
tail -f /opt/kafka/logs/server.log

# ZooKeeper 日志
tail -f /opt/zookeeper/logs/zookeeper.out
```

## 集群管理和维护

### 11. kafka-reassign-partitions.sh
**功能**: 重新分配分区到不同的 broker

```bash
# 生成重分配计划
echo '{"topics": [{"topic": "my-topic"}], "version": 1}' > topics-to-move.json
./kafka-reassign-partitions.sh --bootstrap-server localhost:9092 --topics-to-move-json-file topics-to-move.json --broker-list "0,1,2" --generate

# 执行重分配
./kafka-reassign-partitions.sh --bootstrap-server localhost:9092 --reassignment-json-file reassignment.json --execute

# 验证重分配状态
./kafka-reassign-partitions.sh --bootstrap-server localhost:9092 --reassignment-json-file reassignment.json --verify
```

**返回结果**:
- 生成计划: 显示当前分配和建议的重分配方案
- 执行成功: "Successfully started reassignment of partitions"
- 验证结果: 显示每个分区的重分配状态

### 12. kafka-preferred-replica-election.sh
**功能**: 触发首选副本选举

```bash
# 触发所有分区的首选副本选举
./kafka-preferred-replica-election.sh --bootstrap-server localhost:9092

# 指定分区的首选副本选举
echo '{"partitions": [{"topic": "my-topic", "partition": 0}]}' > election.json
./kafka-preferred-replica-election.sh --bootstrap-server localhost:9092 --path-to-json-file election.json
```

**返回结果**:
- 成功: "Successfully completed preferred replica election"
- 失败: 显示具体错误信息

### 13. kafka-leader-election.sh
**功能**: 管理分区 leader 选举

```bash
# 触发 leader 选举
./kafka-leader-election.sh --bootstrap-server localhost:9092 --election-type preferred --all-topic-partitions

# 指定 topic 的 leader 选举
./kafka-leader-election.sh --bootstrap-server localhost:9092 --election-type preferred --topic my-topic
```

**返回结果**:
- 成功: 显示选举完成的分区信息
- 失败: 显示错误详情

### 14. kafka-replica-verification.sh
**功能**: 验证副本一致性

```bash
# 验证副本
./kafka-replica-verification.sh --broker-list localhost:9092 --topic-white-list "my-topic"
```

**返回结果**:
- 显示副本验证结果和不一致的记录数

## 监控和诊断

### 15. kafka-dump-log.sh
**功能**: 转储和分析日志文件内容

```bash
# 转储日志段文件
./kafka-dump-log.sh --files /opt/kafka/logs/my-topic-0/00000000000000000000.log

# 只显示索引信息
./kafka-dump-log.sh --files /opt/kafka/logs/my-topic-0/00000000000000000000.index --index-sanity-check

# 验证日志
./kafka-dump-log.sh --files /opt/kafka/logs/my-topic-0/00000000000000000000.log --verify-index-only
```

**返回结果**:
- 显示消息的偏移量、大小、时间戳等详细信息
- 索引验证结果

### 16. kafka-log-dirs.sh
**功能**: 查看日志目录信息

```bash
# 查看所有日志目录
./kafka-log-dirs.sh --bootstrap-server localhost:9092 --describe

# 查看指定 topic 的日志目录
./kafka-log-dirs.sh --bootstrap-server localhost:9092 --describe --topic-list my-topic
```

**返回结果**:
- JSON 格式的日志目录信息，包括大小、分区分布等

### 17. kafka-broker-api-versions.sh
**功能**: 查看 broker 支持的 API 版本

```bash
# 查看 API 版本
./kafka-broker-api-versions.sh --bootstrap-server localhost:9092
```

**返回结果**:
- 显示所有支持的 API 及其版本范围

## Connect 框架

### 18. connect-distributed.sh
**功能**: 启动分布式模式的 Kafka Connect

```bash
# 启动分布式 Connect
./connect-distributed.sh /opt/kafka/config/connect-distributed.properties
```

**返回结果**:
- 启动日志，显示 Connect 集群信息

### 19. connect-standalone.sh
**功能**: 启动独立模式的 Kafka Connect

```bash
# 启动独立 Connect
./connect-standalone.sh /opt/kafka/config/connect-standalone.properties connector1.properties
```

**返回结果**:
- 启动日志和连接器状态信息

### 20. connect-mirror-maker.sh
**功能**: Connect 版本的 MirrorMaker

```bash
# 启动 MirrorMaker
./connect-mirror-maker.sh /opt/kafka/config/connect-mirror-maker.properties
```

**返回结果**:
- 镜像任务的启动和运行状态

## 数据迁移和同步

### 21. kafka-mirror-maker.sh
**功能**: 在 Kafka 集群间镜像数据

```bash
# 启动 MirrorMaker
./kafka-mirror-maker.sh --consumer.config consumer.properties --producer.config producer.properties --whitelist "my-topic"
```

**返回结果**:
- 显示镜像的消息数量和状态

## 安全和权限

### 22. kafka-acls.sh
**功能**: 管理访问控制列表（ACL）

```bash
# 添加 ACL
./kafka-acls.sh --bootstrap-server localhost:9092 --add --allow-principal User:alice --operation Read --topic my-topic

# 列出 ACL
./kafka-acls.sh --bootstrap-server localhost:9092 --list

# 删除 ACL
./kafka-acls.sh --bootstrap-server localhost:9092 --remove --allow-principal User:alice --operation Read --topic my-topic
```

**返回结果**:
- 添加成功: "Adding ACLs for resource..."
- 列出 ACL: 显示所有 ACL 规则
- 删除成功: "Removing ACLs for resource..."

### 23. kafka-delegation-tokens.sh
**功能**: 管理委托令牌

```bash
# 创建委托令牌
./kafka-delegation-tokens.sh --bootstrap-server localhost:9092 --create --max-life-time-period -1 --command-config client.properties

# 列出令牌
./kafka-delegation-tokens.sh --bootstrap-server localhost:9092 --describe --command-config client.properties

# 续期令牌
./kafka-delegation-tokens.sh --bootstrap-server localhost:9092 --renew --renew-time-period 86400000 --hmac HMACVALUE --command-config client.properties
```

**返回结果**:
- 创建成功: 显示令牌 ID 和 HMAC 值
- 列出令牌: 显示所有有效令牌信息

## 流处理

### 24. kafka-streams-application-reset.sh
**功能**: 重置 Kafka Streams 应用程序状态

```bash
# 重置应用状态
./kafka-streams-application-reset.sh --application-id my-streams-app --bootstrap-servers localhost:9092 --input-topics input-topic
```

**返回结果**:
- 显示重置的内部 topics 和消费者组信息

## 其他工具

### 25. kafka-run-class.sh
**功能**: 运行 Kafka 类的通用脚本

```bash
# 运行指定类
./kafka-run-class.sh kafka.tools.DumpLogSegments --files /path/to/log/file
```

**返回结果**:
- 根据运行的类返回相应结果

### 26. trogdor.sh
**功能**: Kafka 测试框架工具

```bash
# 启动 Trogdor coordinator
./trogdor.sh coordinator --config-file /opt/kafka/config/trogdor.conf

# 启动 Trogdor agent
./trogdor.sh agent --config-file /opt/kafka/config/trogdor.conf
```

**返回结果**:
- 显示测试框架的启动状态和测试结果

### 27. zookeeper-shell.sh
**功能**: ZooKeeper 交互式命令行工具

```bash
# 连接到 ZooKeeper
./zookeeper-shell.sh localhost:2181

# 在 shell 中执行命令
ls /
ls /brokers/ids
get /brokers/ids/0
```

**返回结果**:
- 进入交互式 shell，可以执行 ZooKeeper 命令
- 显示节点信息和数据

### 28. zookeeper-security-migration.sh
**功能**: ZooKeeper 安全迁移工具

```bash
# 安全迁移
./zookeeper-security-migration.sh --zookeeper.acl=secure --zookeeper.connect=localhost:2181
```

**返回结果**:
- 显示迁移进度和结果

## 验证测试工具

### 29. kafka-verifiable-producer.sh
**功能**: 可验证的生产者，用于测试

```bash
# 启动可验证生产者
./kafka-verifiable-producer.sh --topic my-topic --bootstrap-server localhost:9092 --max-messages 100
```

**返回结果**:
- JSON 格式的发送状态信息，包括成功/失败的消息数

### 30. kafka-verifiable-consumer.sh
**功能**: 可验证的消费者，用于测试

```bash
# 启动可验证消费者
./kafka-verifiable-consumer.sh --topic my-topic --bootstrap-server localhost:9092 --group-id test-group
```

**返回结果**:
- JSON 格式的消费状态信息，包括接收到的消息详情

---

## 总结

这些工具涵盖了 Kafka 的完整功能集：
- **服务管理**: 启动停止服务
- **Topic 管理**: 创建、删除、配置 topics
- **消息处理**: 生产、消费消息
- **性能测试**: 压力测试和性能评估
- **集群管理**: 分区重分配、副本管理
- **监控诊断**: 日志分析、状态检查
- **安全管理**: ACL、令牌管理
- **数据迁移**: 集群间数据同步

建议根据具体需求选择合适的工具，并在生产环境中谨慎使用管理类命令。
