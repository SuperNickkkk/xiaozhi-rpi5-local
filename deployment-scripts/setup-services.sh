#!/bin/bash

# 树莓派5 小智AI助手部署脚本 - systemd服务配置
# 使用方法: sudo bash setup-services.sh

echo "=== 树莓派5 小智AI助手 - systemd服务配置 ==="
echo ""

# 检查是否为root用户
if [ "$EUID" -ne 0 ]; then
    echo "此脚本需要root权限，请使用sudo运行"
    echo "sudo bash setup-services.sh"
    exit 1
fi

# 获取当前用户名
CURRENT_USER=${SUDO_USER:-$USER}
CURRENT_HOME=$(eval echo ~$CURRENT_USER)

echo "配置用户: $CURRENT_USER"
echo "用户主目录: $CURRENT_HOME"

# 创建服务器服务文件
echo "步骤1: 创建xiaozhi-server服务..."
cat > /etc/systemd/system/xiaozhi-server.service << EOF
[Unit]
Description=Xiaozhi AI Backend Server
After=network.target

[Service]
Type=simple
User=$CURRENT_USER
Group=$CURRENT_USER
WorkingDirectory=$CURRENT_HOME/xiaozhi-esp32-server/main/xiaozhi-server
ExecStart=$CURRENT_HOME/miniforge3/bin/conda run -n xiaozhi-server python main.py
Restart=always
RestartSec=5s

[Install]
WantedBy=multi-user.target
EOF

# 创建控制中心服务文件
echo "步骤2: 创建xiaozhi-control-center服务..."
cat > /etc/systemd/system/xiaozhi-control-center.service << EOF
[Unit]
Description=Xiaozhi AI Linux Control Center
After=xiaozhi-server.service network.target

[Service]
Type=simple
User=$CURRENT_USER
Group=$CURRENT_USER
WorkingDirectory=$CURRENT_HOME/xiaozhi-linux
ExecStart=$CURRENT_HOME/xiaozhi-linux/control_center/control_center
Restart=always
RestartSec=5s

[Install]
WantedBy=multi-user.target
EOF

# 创建音频应用服务文件
echo "步骤3: 创建xiaozhi-sound-app服务..."
cat > /etc/systemd/system/xiaozhi-sound-app.service << EOF
[Unit]
Description=Xiaozhi AI Linux Sound Application
After=xiaozhi-control-center.service

[Service]
Type=simple
User=$CURRENT_USER
Group=$CURRENT_USER
WorkingDirectory=$CURRENT_HOME/xiaozhi-linux
ExecStart=$CURRENT_HOME/xiaozhi-linux/sound_app/sound_app
Restart=always
RestartSec=5s

[Install]
WantedBy=multi-user.target
EOF

echo "步骤4: 重新加载systemd配置..."
systemctl daemon-reload

echo "步骤5: 启用服务开机自启动..."
systemctl enable xiaozhi-server.service
systemctl enable xiaozhi-control-center.service
systemctl enable xiaozhi-sound-app.service

echo "步骤6: 启动服务..."
systemctl start xiaozhi-server.service
systemctl start xiaozhi-control-center.service
systemctl start xiaozhi-sound-app.service

echo "步骤7: 检查服务状态..."
echo "服务器状态:"
systemctl status xiaozhi-server.service --no-pager -l
echo ""
echo "控制中心状态:"
systemctl status xiaozhi-control-center.service --no-pager -l
echo ""
echo "音频应用状态:"
systemctl status xiaozhi-sound-app.service --no-pager -l

echo ""
echo "=== 服务配置完成 ==="
echo ""
echo "服务管理命令:"
echo "- 查看状态: systemctl status xiaozhi-server xiaozhi-control-center xiaozhi-sound-app"
echo "- 停止服务: sudo systemctl stop xiaozhi-server xiaozhi-control-center xiaozhi-sound-app"
echo "- 重启服务: sudo systemctl restart xiaozhi-server xiaozhi-control-center xiaozhi-sound-app"
echo "- 查看日志: journalctl -u xiaozhi-server -f"
echo "- 查看控制中心日志: journalctl -u xiaozhi-control-center -f"
echo "- 查看音频应用日志: journalctl -u xiaozhi-sound-app -f"
echo ""
echo "测试验证:"
echo "1. Web控制台: http://$(hostname).local:8000"
echo "2. 服务日志: journalctl -u xiaozhi-server -f"
echo "3. 快速测试: ./xiaozhi-linux/start_xiaozhi.sh"
echo "4. 重启测试: sudo reboot"
