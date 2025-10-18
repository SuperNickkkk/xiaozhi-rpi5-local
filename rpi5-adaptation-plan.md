# 树莓派5 xiaozhi-linux适配计划

## 📋 项目分析

### xiaozhi-linux架构
- **sound_app**: 音频处理模块（录音、播放、Opus编解码）
- **control_center**: 控制中心（WebSocket客户端、业务逻辑）
- **gui**: 图形界面（可选）
- **构建系统**: Makefile + C/C++源码

### 树莓派5优势
- ✅ ARM64架构，完全兼容
- ✅ Debian系统，标准Linux环境
- ✅ ALSA音频框架，开箱即用
- ✅ 完整网络栈，WebSocket支持
- ✅ 强大的计算资源（8GB RAM）

### 适配挑战
- ❌ 无官方Pi5支持，需要自主适配
- ❌ 嵌入式优化 vs 完整Linux环境的差异
- ❌ 音频设备配置需要调整

## 🎯 适配策略

### 1. 环境准备
```bash
# 安装编译依赖
sudo apt install -y build-essential libasound2-dev libopus-dev

# 安装开发工具
sudo apt install -y cmake git pkg-config
```

### 2. 源码获取与分析
```bash
# 克隆主仓库
git clone https://github.com/100askTeam/xiaozhi-linux.git
cd xiaozhi-linux

# 查看项目结构
find . -name "Makefile" -o -name "*.cpp" -o -name "*.h" | head -20
```

### 3. 编译适配

#### 分析现有Makefile
- sound_app/Makefile: 音频应用编译
- control_center/Makefile: 控制中心编译

#### Pi5特定修改
```makefile
# 修改编译参数
CFLAGS += -march=armv8-a  # Pi5的ARM64优化
LDFLAGS += -lasound       # ALSA音频库
```

### 4. 音频设备配置

#### ALSA配置检查
```bash
# 查看音频设备
aplay -l
arecord -l

# 测试音频
aplay -d 3 test.wav
arecord -d 3 -f cd test.wav
```

#### 设备映射
```c
// 修改sound_app中的设备配置
#define AUDIO_DEVICE "default"  // 或 "hw:0,0"
#define SAMPLE_RATE 16000
#define CHANNELS 1
```

### 5. 网络配置

#### WebSocket配置
```cpp
// 修改control_center中的服务器地址
const char* SERVER_URL = "ws://127.0.0.1:8000/xiaozhi/v1/";
```

### 6. 进程间通信

#### UDP socket配置
- 检查ipc_udp.cpp中的本地通信设置
- 确保sound_app与control_center能正常通信

## 🛠️ 实施步骤

### 步骤1: 环境验证
```bash
# 验证编译环境
gcc --version
pkg-config --list-all | grep alsa

# 验证音频
aplay -L | head -5
```

### 步骤2: 源码适配
```bash
# 创建Pi5适配分支
cd xiaozhi-linux
git checkout -b rpi5-adaptation

# 修改Makefile添加Pi5支持
vim sound_app/Makefile
vim control_center/Makefile
```

### 步骤3: 编译测试
```bash
# 编译sound_app
cd sound_app
make clean && make

# 编译control_center
cd ../control_center
make clean && make
```

### 步骤4: 集成测试
```bash
# 测试音频功能
./sound_app/sound_app

# 测试控制中心
./control_center/control_center
```

### 步骤5: 系统集成
```bash
# 创建启动脚本
cat > start_xiaozhi.sh << 'EOF'
#!/bin/bash
# 启动小智Linux客户端

# 启动控制中心（后台）
./control_center/control_center &

# 等待一下
sleep 2

# 启动音频应用
./sound_app/sound_app
EOF

chmod +x start_xiaozhi.sh
```

## 📁 文件结构适配

```
xiaozhi-linux/
├── sound_app/           # 音频处理 - 需要Pi5音频适配
│   ├── Makefile        # 添加ALSA依赖
│   ├── *.cpp/h        # 可能需要设备配置修改
│   └── ...
├── control_center/     # 控制中心 - 基本无需修改
│   ├── Makefile       # 标准编译
│   ├── *.cpp/h       # WebSocket配置
│   └── ...
├── gui/               # 图形界面 - 可选
└── config/            # Pi5配置文件 (新增)
    ├── audio.conf     # 音频设备配置
    └── network.conf   # 网络配置
```

## 🔧 关键修改点

### 1. sound_app适配
```cpp
// record.cpp - 修改音频设备
snd_pcm_open(&handle, "default", SND_PCM_STREAM_CAPTURE, 0);

// aplay.cpp - 修改播放设备
snd_pcm_open(&handle, "default", SND_PCM_STREAM_PLAYBACK, 0);
```

### 2. 编译优化
```makefile
# Makefile添加Pi5优化
CFLAGS += -O2 -march=armv8-a -mtune=cortex-a76
LIBS += -lasound -lopus
```

### 3. 错误处理
```cpp
// 添加Pi5特定的错误处理
if (alsa_error) {
    fprintf(stderr, "Pi5 ALSA error: %s\n", snd_strerror(alsa_error));
}
```

## 🧪 测试计划

### 单元测试
1. **音频测试**: 录音/播放功能
2. **网络测试**: WebSocket连接
3. **进程通信**: sound_app与control_center通信

### 集成测试
1. **单机测试**: 本地服务器+客户端
2. **语音交互**: 完整对话流程
3. **稳定性测试**: 长时间运行

### 性能测试
1. **CPU使用率**: 音频处理开销
2. **内存使用**: 运行时内存占用
3. **延迟测试**: 语音响应时间

## 📋 成功标准

- ✅ 编译成功，无错误
- ✅ 音频录放正常
- ✅ WebSocket连接建立
- ✅ 与xiaozhi-esp32-server通信正常
- ✅ 语音交互流畅
- ✅ 系统资源使用合理

## 🎯 下一步行动

1. **立即开始**: 下载源码，开始编译测试
2. **记录问题**: 遇到的问题和解决方案
3. **提交贡献**: 成功适配后可贡献给社区

## 📞 技术支持

- 项目QQ群: 564992486
- GitHub Issues: 提交问题和建议
- 社区文档: 参考其他平台的适配经验

---

*此适配计划基于对xiaozhi-linux项目的深入分析，旨在为树莓派5提供完整的AI小智支持。*
