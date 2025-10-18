#!/bin/bash

# 树莓派5 小智AI助手部署脚本 - 基础环境准备
# 使用方法: bash setup-environment.sh

echo "=== 树莓派5 小智AI助手 - 基础环境准备 ==="
echo ""

# 检查是否为root用户
if [ "$EUID" -eq 0 ]; then
    echo "请不要使用root用户运行此脚本"
    exit 1
fi

echo "步骤1: 更新系统软件包..."
sudo apt update && sudo apt full-upgrade -y

if [ $? -ne 0 ]; then
    echo "系统更新失败，请检查网络连接"
    exit 1
fi

echo "步骤2: 安装核心编译工具..."
sudo apt install -y build-essential cmake git

if [ $? -ne 0 ]; then
    echo "编译工具安装失败"
    exit 1
fi

echo "步骤3: 安装Python环境依赖..."
sudo apt install -y python3-venv

if [ $? -ne 0 ]; then
    echo "Python环境依赖安装失败"
    exit 1
fi

echo "步骤4: 验证安装..."
echo "GCC版本: $(gcc --version | head -n1)"
echo "CMake版本: $(cmake --version | head -n1)"
echo "Git版本: $(git --version)"
echo "Python版本: $(python3 --version)"

echo ""
echo "=== 基础环境准备完成 ==="
echo ""
echo "下一步: 运行服务器部署脚本"
echo "bash deployment-scripts/setup-server.sh"
