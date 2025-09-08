#!/bin/bash

# 清空 Kafka 集群的 config、data、logs 目录脚本
# 使用方法：bash scripts/clean-dirs.sh

set -e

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

# 确认操作
echo_warn "此操作将清空以下目录的所有内容："
echo "  - config/"
echo "  - data/"
echo "  - logs/"
echo ""
read -p "确认继续？(y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo_info "操作已取消"
    exit 0
fi

echo_info "开始清空目录..."

# 检查是否有 Kafka 或 Zookeeper 进程正在运行
echo_info "检查是否有 Kafka/Zookeeper 进程正在运行..."
if pgrep -f "kafka" > /dev/null || pgrep -f "zookeeper" > /dev/null; then
    echo_warn "检测到 Kafka 或 Zookeeper 进程正在运行"
    echo_warn "建议先停止所有服务再执行清空操作"
    echo_warn "可以运行: docker-compose down"
    echo ""
    read -p "是否继续清空操作？(y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo_info "操作已取消"
        exit 0
    fi
fi

# 清空 config 目录
if [ -d "config" ]; then
    echo_info "清空 config 目录..."
    rm -rf config/*
    echo_info "config 目录已清空"
else
    echo_warn "config 目录不存在"
fi

# 清空 data 目录
if [ -d "data" ]; then
    echo_info "清空 data 目录..."
    rm -rf data/*
    echo_info "data 目录已清空"
else
    echo_warn "data 目录不存在"
fi

# 清空 logs 目录
if [ -d "logs" ]; then
    echo_info "清空 logs 目录..."
    # 检查是否有正在运行的进程占用日志文件
    if lsof logs/ 2>/dev/null | grep -q logs; then
        echo_warn "检测到有进程正在使用 logs 目录中的文件，尝试强制删除..."
    fi

    # 尝试删除所有文件和子目录
    if rm -rf logs/* 2>/dev/null; then
        echo_info "logs 目录已清空"
    else
        echo_error "清空 logs 目录时遇到错误，尝试逐个删除..."
        # 逐个删除子目录
        for dir in logs/*/; do
            if [ -d "$dir" ]; then
                echo_info "删除 $dir"
                rm -rf "$dir" 2>/dev/null || echo_warn "无法删除 $dir，可能有文件正在使用"
            fi
        done
        # 删除根目录下的文件
        for file in logs/*; do
            if [ -f "$file" ]; then
                echo_info "删除 $file"
                rm -f "$file" 2>/dev/null || echo_warn "无法删除 $file，可能文件正在使用"
            fi
        done
    fi
else
    echo_warn "logs 目录不存在"
fi

# 重新创建必要的子目录
echo_info "重新创建必要的子目录..."
mkdir -p data/{kafka1,kafka2,kafka3,zk1,zk2,zk3}
mkdir -p logs/{kafka1,kafka2,kafka3,zk1,zk2,zk3}

echo_info "目录清空完成！"
echo_info "已重新创建以下目录结构："
echo "  data/"
echo "    ├── kafka1/"
echo "    ├── kafka2/"
echo "    ├── kafka3/"
echo "    ├── zk1/"
echo "    ├── zk2/"
echo "    └── zk3/"
echo "  logs/"
echo "    ├── kafka1/"
echo "    ├── kafka2/"
echo "    ├── kafka3/"
echo "    ├── zk1/"
echo "    ├── zk2/"
echo "    └── zk3/"
