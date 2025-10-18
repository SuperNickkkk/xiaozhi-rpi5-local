#!/bin/bash

# 树莓派5 小智AI助手部署脚本 - Linux客户端编译 (xiaozhi-linux适配)
# 使用方法: bash setup-client.sh

echo "=== 树莓派5 小智AI助手 - Linux客户端编译 (xiaozhi-linux) ==="
echo ""

# 检查是否为root用户
if [ "$EUID" -eq 0 ]; then
    echo "请不要使用root用户运行此脚本"
    exit 1
fi

# 检查代理设置
if [ -n "$https_proxy" ] || [ -n "$http_proxy" ]; then
    echo "检测到代理设置: $https_proxy"
fi

echo "步骤1: 克隆xiaozhi-linux客户端..."
git clone https://github.com/100askTeam/xiaozhi-linux.git
if [ $? -ne 0 ]; then
    echo "克隆失败，请检查网络或设置代理"
    exit 1
fi

cd xiaozhi-linux

echo "步骤2: 安装Pi5编译依赖..."
# Pi5需要ALSA音频库、Opus、SpeexDSP、Boost等依赖
sudo apt install -y libasound2-dev libopus-dev libspeexdsp-dev pkg-config
sudo apt install -y libboost-system-dev libssl-dev libcrypto++-dev libcurl4-openssl-dev

echo "步骤3: Pi5适配 - 修改服务器地址配置..."
echo "修改control_center.cpp中的服务器地址为本地地址..."

# 修改control_center.cpp中的服务器配置
if [ -f "control_center/control_center.cpp" ]; then
    # 备份原文件
    cp control_center/control_center.cpp control_center/control_center.cpp.backup

    # 替换服务器地址：从云端改为本地
    # 原配置：api.tenclass.net:443 -> 127.0.0.1:8000
    sed -i 's|ws_data\.hostname = "api\.tenclass\.net";|ws_data.hostname = "127.0.0.1";|g' control_center/control_center.cpp
    sed -i 's|ws_data\.port = "443";|ws_data.port = "8000";|g' control_center/control_center.cpp
    sed -i 's|ws_data\.path = "/xiaozhi/v1/";|ws_data.path = "/xiaozhi/v1/";|g' control_center/control_center.cpp

    echo "✅ 已修改服务器地址为本地地址 (127.0.0.1:8000)"
else
    echo "❌ 未找到control_center.cpp文件"
    exit 1
fi

echo "步骤4: Pi5适配 - 修改音频设备配置..."
# 修改sound_app中的音频设备配置（如果需要）
if [ -f "sound_app/record.cpp" ]; then
    cp sound_app/record.cpp sound_app/record.cpp.backup
    # 可以在这里添加Pi5特定的音频配置
    echo "✅ 音频配置文件已备份"
fi

echo "步骤5: Pi5适配 - 修改Makefile优化编译..."
# 为Pi5优化编译参数
if [ -f "sound_app/Makefile" ]; then
    cp sound_app/Makefile sound_app/Makefile.backup

    # 添加Pi5 ARM64优化
    cat >> sound_app/Makefile << 'EOF'

# Pi5 ARM64优化
CFLAGS += -march=armv8-a -mtune=cortex-a76 -O2
LDFLAGS += -lasound -lopus
EOF
    echo "✅ 已添加Pi5编译优化"
fi

if [ -f "control_center/Makefile" ]; then
    cp control_center/Makefile control_center/Makefile.backup

    cat >> control_center/Makefile << 'EOF'

# Pi5 ARM64优化
CFLAGS += -march=armv8-a -mtune=cortex-a76 -O2
EOF
    echo "✅ 已添加Pi5编译优化"
fi

echo "步骤6: 编译sound_app..."
cd sound_app
make clean && make

if [ $? -ne 0 ]; then
    echo "❌ sound_app编译失败"
    echo "请检查错误信息，可能需要安装额外的依赖"
    exit 1
fi

echo "✅ sound_app编译成功"

echo "步骤7: 编译control_center..."
cd ../control_center
make clean && make

if [ $? -ne 0 ]; then
    echo "❌ control_center编译失败"
    echo "请检查错误信息，可能需要安装额外的依赖"
    exit 1
fi

echo "✅ control_center编译成功"

echo "步骤8: 创建启动脚本..."
cd ..
cat > start_xiaozhi.sh << 'EOF'
#!/bin/bash
# 树莓派5 xiaozhi-linux启动脚本

echo "启动小智Linux客户端..."
echo "确保 xiaozhi-esp32-server 正在运行在 127.0.0.1:8000"

# 设置环境变量
export LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH

# 检查服务器是否可访问
echo "检查服务器连接..."
if curl -s --max-time 3 http://127.0.0.1:8000 >/dev/null 2>&1; then
    echo "✅ 服务器连接正常"
else
    echo "⚠️  服务器未响应，请确保 xiaozhi-esp32-server 已启动"
fi

# 启动控制中心（后台运行）
echo "启动控制中心..."
./control_center/control_center &
CONTROL_PID=$!

# 等待控制中心启动
sleep 5

# 检查控制中心是否运行
if kill -0 $CONTROL_PID 2>/dev/null; then
    echo "✅ 控制中心启动成功 (PID: $CONTROL_PID)"
else
    echo "❌ 控制中心启动失败"
    echo "检查日志："
    ps aux | grep control_center
    exit 1
fi

# 启动音频应用
echo "启动音频应用..."
./sound_app/sound_app &
SOUND_PID=$!

# 等待音频应用启动
sleep 3

# 检查音频应用是否运行
if kill -0 $SOUND_PID 2>/dev/null; then
    echo "✅ 音频应用启动成功 (PID: $SOUND_PID)"
else
    echo "❌ 音频应用启动失败"
    echo "检查日志："
    ps aux | grep sound_app
    exit 1
fi

echo ""
echo "🎉 小智Linux客户端启动完成！"
echo "控制中心PID: $CONTROL_PID"
echo "音频应用PID: $SOUND_PID"
echo ""
echo "现在可以测试语音交互了！"
echo "对着麦克风说 '你好' 试试"
echo ""
echo "按Ctrl+C停止所有服务"

# 显示进程状态
echo "进程状态："
ps aux | grep -E "(control_center|sound_app)" | grep -v grep

# 等待用户中断
trap 'echo ""; echo "正在停止服务..."; kill $CONTROL_PID $SOUND_PID 2>/dev/null; echo "服务已停止"; exit 0' INT
wait
EOF

chmod +x start_xiaozhi.sh

echo "步骤9: 验证编译结果..."
if [ -f "control_center/control_center" ] && [ -f "sound_app/sound_app" ]; then
    echo "✅ 客户端编译完全成功!"
    echo "  - control_center: $(pwd)/control_center/control_center"
    echo "  - sound_app: $(pwd)/sound_app/sound_app"
    echo "  - 启动脚本: $(pwd)/start_xiaozhi.sh"
    ls -la control_center/control_center sound_app/sound_app start_xiaozhi.sh
else
    echo "❌ 编译结果不完整，请检查编译输出"
    exit 1
fi

echo ""
echo "=== 客户端编译完成 ==="
echo ""
echo "测试方法:"
echo "1. 确保xiaozhi-esp32-server正在运行"
echo "2. 运行启动脚本: ./start_xiaozhi.sh"
echo "3. 检查WebSocket连接和音频功能"
echo ""
echo "快速测试:"
echo "./start_xiaozhi.sh  # 启动完整客户端"
echo ""
echo "下一步: 配置systemd服务"
echo "sudo bash ../deployment-scripts/setup-services.sh"
