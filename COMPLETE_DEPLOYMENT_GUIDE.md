# 🌟 树莓派5 小智AI助手完整部署指南

## 📋 项目概述

本指南提供完整的树莓派5本地化部署"虾哥小智"AI助手的技术方案，采用客户端-服务器架构，实现完全本地化的AI语音助手。

### 🏗️ 系统架构

```
┌─────────────────────────────────────┐
│         树莓派5 (ARM64)              │
├─────────────────────────────────────┤
│  xiaozhi-esp32-server (Python)       │ ◄─ 后端服务器
│  ├── AI模型集成 (Ollama/本地)       │
│  ├── 语音识别/合成 (SenseVoice)     │
│  ├── Web控制台 (端口8000)          │
│  └── WebSocket服务                 │
├─────────────────────────────────────┤
│  xiaozhi-linux (C/C++)             │ ◄─ Linux客户端
│  ├── control_center                │    ├── WebSocket客户端
│  │   └── 业务逻辑处理              │    └── UDP通信(sound_app)
│  ├── sound_app                     │    ├── ALSA音频处理
│  │   └── Opus编解码                │    └── UDP通信(control_center)
│  └── 双进程架构                    │
└─────────────────────────────────────┘
         │          │          │
         └──────────┼──────────┘
                    │
           WebSocket + UDP
                    │
         ┌─────────────────────┐
         │   音频设备          │
         │ • USB麦克风        │
         │ • USB扬声器        │
         └─────────────────────┘
```

## ✅ 部署准备清单

### 硬件清单
- [x] **树莓派5** (推荐8GB RAM)
- [x] **官方27W USB-C电源**
- [x] **A2级microSD卡** (32GB+)
- [x] **官方主动散热器**
- [x] **USB麦克风** (语音输入)
- [x] **USB扬声器** (语音输出)
- [x] **以太网线** (推荐，稳定网络)

### 软件清单
- [x] **Raspberry Pi Imager** (macOS)
- [x] **SSH客户端** (终端/Terminal)
- [x] **VS Code + Remote-SSH** (可选，开发环境)

## 🚀 部署执行步骤

### 阶段1: 系统准备 (在Mac上)

#### 步骤1: 烧录系统镜像
1. 下载并打开 **Raspberry Pi Imager**
2. 选择设备: `Raspberry Pi 5`
3. 选择系统: `Raspberry Pi OS (64-bit)`
4. 插入microSD卡，选择存储位置
5. 点击齿轮图标设置高级选项:
   ```
   ✅ 启用SSH
   🔐 用户名: pi
   🔑 密码: [设置强密码]
   📡 Wi-Fi:
      - SSID: [您的Wi-Fi名称]
      - 密码: [Wi-Fi密码]
   🏷️ 主机名: xiaozhi-pi
   ```
6. 开始烧录，等待完成

#### 步骤2: 首次启动
1. 将microSD卡插入树莓派5
2. 连接电源、散热器、以太网线
3. 等待约1-2分钟系统启动

#### 步骤3: SSH连接测试
```bash
# 在Mac终端中执行
ssh pi@xiaozhi-pi.local

# 成功后看到提示符:
pi@xiaozhi-pi:~ $
```

### 阶段2: 环境部署 (在树莓派上)

#### 步骤4: 系统环境准备
```bash
# 更新系统
sudo apt update && sudo apt full-upgrade -y

# 下载部署项目
git clone https://github.com/your-repo/xiaozhi-rpi5-local.git
cd xiaozhi-rpi5-local

# 检查部署状态
bash scripts/check-deployment-status.sh

# 运行环境准备
bash deployment-scripts/setup-environment.sh
```

#### 步骤5: 服务器部署
```bash
# 部署xiaozhi-esp32-server
bash deployment-scripts/setup-server.sh

# 激活Conda环境
conda activate xiaozhi-server

# 配置服务器 (编辑config.yaml)
code xiaozhi-esp32-server/main/xiaozhi-server/data/.config.yaml

# 关键配置:
server:
  host: "0.0.0.0"    # 允许局域网访问
  port: 8000         # 服务端口

selected_module:
  LLM: "LLM: OllamaLLM"      # 本地LLM
  ASR: "ASR: SenseVoiceASR"  # 语音识别
  TTS: "TTS: SenseVoiceTTS"  # 语音合成

OllamaLLM:
  base_url: "http://127.0.0.1:11434"
  model_name: "qwen2:0.5b"
```

#### 步骤6: 客户端编译
```bash
# 编译xiaozhi-linux客户端
bash deployment-scripts/setup-client.sh

# 编译过程将自动:
# 1. 安装编译依赖 (ALSA, Opus, Boost等)
# 2. 修改服务器地址 (api.tenclass.net -> 127.0.0.1:8000)
# 3. 编译control_center和sound_app
# 4. 创建启动脚本
```

#### 步骤7: 服务配置
```bash
# 配置systemd服务
sudo bash deployment-scripts/setup-services.sh

# 此步骤将创建三个服务:
# - xiaozhi-server: Python后端服务器
# - xiaozhi-control-center: 控制中心
# - xiaozhi-sound-app: 音频应用
```

### 阶段3: 测试与验证

#### 步骤8: 启动测试
```bash
# 重启系统验证开机自启
sudo reboot

# 重新连接SSH后检查服务状态
systemctl status xiaozhi-server xiaozhi-control-center xiaozhi-sound-app
```

#### 步骤9: 功能测试
```bash
# 访问Web控制台
# 浏览器: http://xiaozhi-pi.local:8000

# 测试语音交互
cd xiaozhi-rpi5-local/xiaozhi-linux
./start_xiaozhi.sh

# 对着麦克风说"你好"测试
```

## 📚 技术详解

### 架构组件说明

#### xiaozhi-esp32-server (后端)
- **语言**: Python
- **框架**: FastAPI/WebSocket
- **功能**:
  - AI模型集成 (Ollama, ChatGLM等)
  - 语音识别/合成 (SenseVoice)
  - Web控制台
  - 配置管理

#### xiaozhi-linux (客户端)
- **语言**: C/C++
- **架构**: 双进程设计
- **组件**:

**control_center**:
- WebSocket客户端连接服务器
- 业务逻辑处理
- UDP接口与sound_app通信
- 依赖: Boost, OpenSSL, cURL, websocketpp

**sound_app**:
- ALSA音频录放处理
- Opus音频编解码
- UDP接口与control_center通信
- 依赖: ALSA, Opus, SpeexDSP

### 通信协议

#### WebSocket通信
```
control_center ↔ xiaozhi-server
协议: WebSocket (ws://127.0.0.1:8000)
数据: JSON消息 + Opus音频流
```

#### UDP进程间通信
```
control_center ↔ sound_app
端口:
- AUDIO_PORT_UP: 5676 (录音数据上传)
- AUDIO_PORT_DOWN: 5677 (播放数据下发)
- UI_PORT_UP: 5678 (UI信息上传)
- UI_PORT_DOWN: 5679 (UI信息下发)
```

### 编译依赖

#### 系统级依赖
```bash
# 基础编译工具
sudo apt install -y build-essential cmake git pkg-config

# Python环境
sudo apt install -y python3-venv

# Miniconda
wget安装脚本并执行
```

#### control_center依赖
```bash
sudo apt install -y \
    libboost-system-dev \
    libssl-dev \
    libcrypto++-dev \
    libcurl4-openssl-dev
```

#### sound_app依赖
```bash
sudo apt install -y \
    libasound2-dev \
    libopus-dev \
    libspeexdsp-dev
```

### 配置要点

#### 服务器配置 (config.yaml)
```yaml
# 网络配置
server:
  host: "0.0.0.0"
  port: 8000

# 模块选择
selected_module:
  LLM: "LLM: OllamaLLM"
  ASR: "ASR: SenseVoiceASR"
  TTS: "TTS: SenseVoiceTTS"

# 本地LLM配置
OllamaLLM:
  base_url: "http://127.0.0.1:11434"
  model_name: "qwen2:0.5b"
  temperature: 0.7
  max_tokens: 512
```

#### 客户端适配
- **服务器地址**: `api.tenclass.net:443` → `127.0.0.1:8000`
- **编译优化**: ARM64优化 (`-march=armv8-a -mtune=cortex-a76`)
- **音频设备**: ALSA默认设备

## 🔧 故障排除

### 常见问题

#### 1. apt更新失败
```bash
# 清除代理设置
unset https_proxy http_proxy all_proxy

# 重新更新
sudo apt clean
sudo apt update --fix-missing
```

#### 2. 编译失败
```bash
# 检查依赖
pkg-config --list-all | grep -E "(alsa|opus|boost)"

# 重新安装依赖
sudo apt install --reinstall 依赖包名

# 清理重新编译
cd xiaozhi-linux/sound_app && make clean && make
cd ../control_center && make clean && make
```

#### 3. 服务启动失败
```bash
# 查看详细日志
journalctl -u xiaozhi-server -n 20
journalctl -u xiaozhi-control-center -n 20
journalctl -u xiaozhi-sound-app -n 20

# 手动测试
cd xiaozhi-esp32-server/main/xiaozhi-server
conda activate xiaozhi-server
python main.py

cd xiaozhi-linux
./control_center/control_center &
./sound_app/sound_app &
```

#### 4. 音频问题
```bash
# 检查音频设备
arecord -l
aplay -l

# 测试录音播放
arecord -d 3 -f cd test.wav
aplay test.wav
```

#### 5. 网络连接问题
```bash
# 检查端口监听
netstat -tlnp | grep :8000

# 测试WebSocket连接
curl -I http://127.0.0.1:8000
```

### 日志分析

#### 服务器日志
```bash
# 实时监控
journalctl -u xiaozhi-server -f

# 查看错误
journalctl -u xiaozhi-server -p err
```

#### 客户端日志
```bash
# control_center日志
journalctl -u xiaozhi-control-center -f

# sound_app日志
journalctl -u xiaozhi-sound-app -f
```

## 📊 性能优化

### 模型选择
```bash
# 轻量级 (推荐Pi5)
qwen2:0.5b

# 平衡型
qwen2:1.5b-q4_K_M

# 高质量
qwen2:7b-q4_K_M
```

### 系统监控
```bash
# 实时监控
htop

# 服务资源使用
systemctl status xiaozhi-server
systemctl status xiaozhi-control-center
systemctl status xiaozhi-sound-app

# 磁盘空间
df -h /
```

### 音频优化
```bash
# ALSA配置优化
sudo alsactl init

# 音频缓冲区调整 (如需要)
echo "options snd-usb-audio nrpacks=1" | sudo tee -a /etc/modprobe.d/alsa.conf
```

## 🎯 成功标准

- [x] SSH连接成功
- [x] 系统更新完成
- [x] Conda环境正常
- [x] 服务器编译成功
- [x] 客户端编译成功
- [x] 服务自动启动
- [x] Web控制台可访问
- [x] 语音交互正常
- [x] 重启后仍工作

## 🚀 高级功能

### MCP插件扩展
- 智能家居控制
- Web API集成
- 物联网设备管理
- 自定义技能开发

### 网络部署
- 局域网访问: `http://xiaozhi-pi.local:8000`
- 多设备支持
- 远程管理

### 自定义开发
- 添加新语音命令
- 集成其他AI模型
- 扩展硬件接口
- 自定义UI界面

## 📞 技术支持

- **项目文档**: https://github.com/xinnan-tech/xiaozhi-esp32-server
- **客户端项目**: https://github.com/100askTeam/xiaozhi-linux
- **社区支持**: QQ群 564992486

## 🎉 部署完成！

恭喜您成功部署了本地化AI助手！

### 现在您可以：
- 🎤 通过语音与AI对话
- 🌐 访问Web控制台管理
- 🔧 自定义配置和功能
- 📱 局域网多设备访问

**享受您的私人AI助手吧！** 🤖✨
