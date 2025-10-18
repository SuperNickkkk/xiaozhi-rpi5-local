#!/bin/bash

# 树莓派5 小智AI助手完整部署脚本
# 使用方法: bash deploy-full.sh

echo "=================================================="
echo "  树莓派5 小智AI助手完整部署脚本"
echo "  架构: xiaozhi-esp32-server + xiaozhi-linux"
echo "=================================================="
echo ""

# 检查是否为root用户
if [ "$EUID" -eq 0 ]; then
    echo "请不要使用root用户运行完整部署脚本"
    exit 1
fi

# 显示部署步骤
echo "部署包含以下阶段:"
echo "1. 基础环境准备 (系统更新、编译工具)"
echo "2. 后端服务器部署 (xiaozhi-esp32-server)"
echo "3. Linux客户端编译 (xiaozhi-linux)"
echo "4. systemd服务配置 (开机自启动)"
echo "5. 完整系统测试"
echo ""

read -p "是否继续部署？(y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "部署已取消"
    exit 1
fi

# 阶段1: 基础环境准备
echo ""
echo "=== 阶段1: 基础环境准备 ==="
echo "运行环境准备脚本..."
bash deployment-scripts/setup-environment.sh

if [ $? -ne 0 ]; then
    echo "❌ 基础环境准备失败"
    exit 1
fi

echo "✅ 基础环境准备完成"

# 阶段2: 服务器部署
echo ""
echo "=== 阶段2: 后端服务器部署 ==="
echo "运行服务器部署脚本..."
bash deployment-scripts/setup-server.sh

if [ $? -ne 0 ]; then
    echo "❌ 服务器部署失败"
    exit 1
fi

echo "✅ 服务器部署完成"

# 阶段3: 客户端编译
echo ""
echo "=== 阶段3: Linux客户端编译 ==="
echo "运行客户端编译脚本..."
bash deployment-scripts/setup-client.sh

if [ $? -ne 0 ]; then
    echo "❌ 客户端编译失败"
    exit 1
fi

echo "✅ 客户端编译完成"

# 阶段4: 服务配置
echo ""
echo "=== 阶段4: systemd服务配置 ==="
echo "运行服务配置脚本..."
sudo bash deployment-scripts/setup-services.sh

if [ $? -ne 0 ]; then
    echo "❌ 服务配置失败"
    exit 1
fi

echo "✅ 服务配置完成"

# 阶段5: 最终测试
echo ""
echo "=== 阶段5: 最终验证 ==="

echo "检查服务状态..."
echo "服务器状态:"
systemctl status xiaozhi-server.service --no-pager | head -10
echo ""
echo "客户端状态:"
systemctl status xiaozhi-client.service --no-pager | head -10

echo ""
echo "获取服务器IP地址..."
HOSTNAME=$(hostname)
IP_ADDR=$(hostname -I | awk '{print $1}')

echo "服务器访问地址:"
echo "- 本地: http://127.0.0.1:8000"
echo "- 局域网: http://$IP_ADDR:8000"
echo "- mDNS: http://$HOSTNAME.local:8000"

echo ""
echo "=================================================="
echo "  🎉 部署完成！"
echo "=================================================="
echo ""
echo "验证步骤:"
echo "1. 🌐 Web控制台: http://$HOSTNAME.local:8000"
echo "2. 📊 服务状态: systemctl status xiaozhi-server xiaozhi-client"
echo "3. 📝 实时日志: journalctl -u xiaozhi-server -f"
echo "4. 🔄 重启测试: sudo reboot"
echo ""
echo "故障排除:"
echo "- 服务启动失败: journalctl -u xiaozhi-server/client -n 50"
echo "- 网络连接问题: 检查防火墙和端口8000"
echo "- 音频问题: 确认USB麦克风和扬声器连接"
echo ""
echo "性能优化:"
echo "- 监控资源: htop"
echo "- 模型选择: 在config.yaml中选择合适的量化模型"
echo ""
echo "恭喜！您的本地AI助手已准备就绪！🤖"
