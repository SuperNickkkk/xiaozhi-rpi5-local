#!/bin/bash

# 小智AI系统测试脚本
# 使用方法: bash scripts/test-system.sh

echo "=== 小智AI系统测试 ==="
echo ""

# 测试1: 系统信息
echo "1. 系统信息:"
echo "   主机名: $(hostname)"
echo "   IP地址: $(hostname -I | awk '{print $1}')"
echo "   操作系统: $(lsb_release -d | cut -f2)"
echo "   内核版本: $(uname -r)"
echo "   CPU信息: $(lscpu | grep 'Model name' | cut -d: -f2 | xargs)"
echo ""

# 测试2: 服务状态
echo "2. 服务状态:"
echo "   服务器服务:"
systemctl is-active xiaozhi-server.service >/dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "   ✅ xiaozhi-server: 运行中"
else
    echo "   ❌ xiaozhi-server: 未运行"
fi

echo "   客户端服务:"
systemctl is-active xiaozhi-client.service >/dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "   ✅ xiaozhi-client: 运行中"
else
    echo "   ❌ xiaozhi-client: 未运行"
fi
echo ""

# 测试3: 网络连接
echo "3. 网络连接测试:"
echo "   服务器端口 8000:"
if netstat -tln | grep :8000 >/dev/null; then
    echo "   ✅ 端口8000: 监听中"
else
    echo "   ❌ 端口8000: 未监听"
fi
echo ""

# 测试4: 进程检查
echo "4. 进程检查:"
echo "   Python进程 (服务器):"
if pgrep -f "python main.py" >/dev/null; then
    echo "   ✅ 服务器进程: 运行中 (PID: $(pgrep -f "python main.py"))"
else
    echo "   ❌ 服务器进程: 未运行"
fi

echo "   客户端进程:"
if pgrep -f "xiaozhi-client" >/dev/null; then
    echo "   ✅ 客户端进程: 运行中 (PID: $(pgrep -f "xiaozhi-client"))"
else
    echo "   ❌ 客户端进程: 未运行"
fi
echo ""

# 测试5: Web访问
echo "5. Web控制台访问测试:"
HOSTNAME=$(hostname)
if curl -s --max-time 5 http://127.0.0.1:8000 >/dev/null; then
    echo "   ✅ 本地访问: http://127.0.0.1:8000"
else
    echo "   ❌ 本地访问失败"
fi

if curl -s --max-time 5 http://$HOSTNAME.local:8000 >/dev/null; then
    echo "   ✅ mDNS访问: http://$HOSTNAME.local:8000"
else
    echo "   ❌ mDNS访问失败"
fi
echo ""

# 测试6: 日志检查
echo "6. 最近日志:"
echo "   服务器最近5行日志:"
journalctl -u xiaozhi-server -n 5 --no-pager -q 2>/dev/null || echo "   ⚠️  无法获取服务器日志"
echo ""

# 测试7: 资源使用情况
echo "7. 系统资源使用:"
echo "   CPU使用率: $(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1"%"}')"
echo "   内存使用: $(free | grep Mem | awk '{printf "%.1f%%", $3/$2 * 100.0}')"
echo "   磁盘使用 (根分区): $(df / | tail -1 | awk '{print $5}')"
echo ""

echo "=== 测试完成 ==="
echo ""
echo "故障排除提示:"
echo "- 如果服务未运行: sudo systemctl status xiaozhi-server/client"
echo "- 查看详细日志: journalctl -u xiaozhi-server/client -f"
echo "- 检查端口占用: sudo netstat -tlnp | grep :8000"
echo "- 重启服务: sudo systemctl restart xiaozhi-server/client"
