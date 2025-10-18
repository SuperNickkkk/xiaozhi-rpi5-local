#!/bin/bash

# 小智AI助手部署状态检查脚本
# 使用方法: bash scripts/check-deployment-status.sh

echo "=== 小智AI助手部署状态检查 ==="
echo ""

# 检查1: 系统信息
echo "1. 📊 系统信息:"
echo "   主机名: $(hostname)"
echo "   操作系统: $(lsb_release -d | cut -f2)"
echo "   内核版本: $(uname -r)"
echo "   架构: $(uname -m)"
echo ""

# 检查2: 用户权限
echo "2. 👤 用户权限:"
if [ "$EUID" -eq 0 ]; then
    echo "   ⚠️  正在以root用户运行，建议使用普通用户"
else
    echo "   ✅ 普通用户: $USER"
fi
echo ""

# 检查3: 网络连接
echo "3. 🌐 网络连接:"
if ping -c 1 -W 2 8.8.8.8 >/dev/null 2>&1; then
    echo "   ✅ 互联网连接正常"
else
    echo "   ❌ 无法访问互联网，请检查网络连接"
fi

# 检查本地网络
IP_ADDR=$(hostname -I | awk '{print $1}')
if [ -n "$IP_ADDR" ]; then
    echo "   ✅ 本地IP: $IP_ADDR"
else
    echo "   ❌ 无法获取本地IP"
fi
echo ""

# 检查4: 基本工具
echo "4. 🔧 基本工具检查:"
tools=("gcc" "make" "cmake" "git" "python3")
for tool in "${tools[@]}"; do
    if command -v $tool >/dev/null 2>&1; then
        version=$($tool --version | head -n1)
        echo "   ✅ $tool: $version"
    else
        echo "   ❌ $tool: 未安装"
    fi
done
echo ""

# 检查5: Python环境
echo "5. 🐍 Python环境:"
if command -v python3 >/dev/null 2>&1; then
    echo "   ✅ Python3: $(python3 --version)"
else
    echo "   ❌ Python3: 未安装"
fi

if command -v python3-venv >/dev/null 2>&1; then
    echo "   ✅ python3-venv: 已安装"
else
    echo "   ❌ python3-venv: 未安装"
fi
echo ""

# 检查6: Conda环境
echo "6. 📦 Conda环境:"
if command -v conda >/dev/null 2>&1; then
    echo "   ✅ Conda: $(conda --version)"
    echo "   环境列表:"
    conda env list | grep -E "(#|xiaozhi-server)" | sed 's/^/      /'
else
    echo "   ❌ Conda: 未安装"
fi
echo ""

# 检查7: 项目文件
echo "7. 📁 项目文件:"
if [ -d "xiaozhi-esp32-server" ]; then
    echo "   ✅ 服务器项目: 已克隆"
else
    echo "   ❌ 服务器项目: 未克隆"
fi

if [ -d "xiaozhi-linux" ]; then
    echo "   ✅ 客户端项目: 已克隆"
else
    echo "   ❌ 客户端项目: 未克隆"
fi

if [ -d "deployment-scripts" ]; then
    echo "   ✅ 部署脚本: 存在"
else
    echo "   ❌ 部署脚本: 不存在"
fi
echo ""

# 检查8: 服务状态
echo "8. ⚙️ 服务状态:"
services=("xiaozhi-server" "xiaozhi-client")
for service in "${services[@]}"; do
    if systemctl is-active --quiet $service; then
        echo "   ✅ $service: 运行中"
    else
        echo "   ❌ $service: 未运行"
    fi
done
echo ""

# 检查9: 端口监听
echo "9. 🔌 端口监听:"
ports=("8000" "11434")
for port in "${ports[@]}"; do
    if netstat -tln | grep ":$port " >/dev/null; then
        echo "   ✅ 端口 $port: 监听中"
    else
        echo "   ❌ 端口 $port: 未监听"
    fi
done
echo ""

# 检查10: 磁盘空间
echo "10. 💾 磁盘空间:"
df -h / | tail -1 | awk '{print "    根分区: "$4" 可用 ("$5" 已用)"}'
echo ""

# 总结
echo "=== 部署状态总结 ==="
echo "请根据上述检查结果执行相应步骤："
echo ""

# 根据状态给出建议
if ! command -v conda >/dev/null 2>&1; then
    echo "🚀 下一步: 运行环境准备脚本"
    echo "   bash deployment-scripts/setup-environment.sh"
elif [ ! -d "xiaozhi-esp32-server" ]; then
    echo "🚀 下一步: 运行服务器部署脚本"
    echo "   bash deployment-scripts/setup-server.sh"
elif ! systemctl is-active --quiet xiaozhi-server; then
    echo "🚀 下一步: 配置并启动服务器"
    echo "   1. 编辑配置文件: code xiaozhi-esp32-server/main/xiaozhi-server/data/.config.yaml"
    echo "   2. 启动服务器: python main.py"
elif [ ! -d "xiaozhi-linux/build" ]; then
    echo "🚀 下一步: 编译客户端"
    echo "   bash deployment-scripts/setup-client.sh"
elif ! systemctl is-active --quiet xiaozhi-client; then
    echo "🚀 下一步: 配置系统服务"
    echo "   sudo bash deployment-scripts/setup-services.sh"
else
    echo "🎉 恭喜！系统已完全部署"
    echo "   运行测试: bash scripts/test-system.sh"
fi

echo ""
echo "需要帮助？请提供上述检查结果！"
