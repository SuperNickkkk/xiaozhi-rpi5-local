# 树莓派5 小智AI助手本地化部署项目

这是一个完整的树莓派5本地化部署"虾哥小智"AI助手的技术方案，采用客户端-服务器架构，实现完全本地化的AI语音助手。

## 🏗️ 系统架构

```
┌─────────────────┐    WebSocket    ┌─────────────────┐
│   Linux客户端   │◄──────────────►│   Python服务器  │
│ (xiaozhi-linux) │                │(xiaozhi-esp32-  │
│                 │                │   server)       │
│ • 音频采集      │                │ • 业务逻辑      │
│ • 语音识别      │                │ • AI模型集成    │
│ • 语音合成      │                │ • Web控制台     │
│ • 本地通信      │                │ • 配置管理      │
└─────────────────┘                └─────────────────┘
         │                                   │
         └────────────► 麦克风/扬声器 ◄────────────┘
```

### 核心组件

- **后端服务器**: `xinnan-tech/xiaozhi-esp32-server` - Python服务器，处理AI逻辑
- **Linux客户端**: `100askTeam/xiaozhi-linux` - C语言客户端，处理音频I/O
- **本地通信**: WebSocket协议，客户端与服务器本地通信
- **AI能力**: 支持本地LLM（Ollama）、云端LLM、语音识别/合成

## 📋 硬件要求

| 组件 | 规格 | 说明 |
|------|------|------|
| **核心板** | 树莓派5 (8GB RAM推荐) | 提供计算资源 |
| **电源** | 官方27W USB-C电源 | 确保稳定供电 |
| **存储** | A2级microSD卡 (32GB+) | 系统和数据存储 |
| **散热** | 官方主动散热器 | 防止AI推理过热 |
| **音频输入** | USB麦克风 | 语音指令输入 |
| **音频输出** | USB扬声器 | AI语音输出 |
| **网络** | 有线以太网 (推荐) | 稳定网络连接 |

## 🚀 快速开始

### 在macOS上准备

1. **下载Raspberry Pi Imager**
   ```bash
   # 从 https://www.raspberrypi.com/software/ 下载并安装
   ```

2. **烧录系统镜像**
   - 选择: Raspberry Pi OS (64-bit)
   - 设置主机名: `xiaozhi-pi`
   - 启用SSH，设置用户名密码
   - 配置Wi-Fi网络

3. **首次连接**
   ```bash
   ssh pi@xiaozhi-pi.local
   ```

### 在树莓派上部署

#### 方法一：一键部署
```bash
# 克隆部署项目
git clone <此仓库地址>
cd xiaozhi-rpi5-local

# 运行完整部署
bash deployment-scripts/deploy-full.sh
```

#### 方法二：分步部署
```bash
# 1. 基础环境
bash deployment-scripts/setup-environment.sh

# 2. 服务器部署
bash deployment-scripts/setup-server.sh

# 3. 客户端编译
bash deployment-scripts/setup-client.sh

# 4. 服务配置
sudo bash deployment-scripts/setup-services.sh
```

## ⚙️ 配置说明

### 服务器配置 (config.yaml)

复制 `config-templates/config.yaml.template` 到服务器目录并修改：

```yaml
server:
  host: "0.0.0.0"    # 允许局域网访问
  port: 8000         # 服务端口

selected_module:
  LLM: "LLM: OllamaLLM"      # 本地LLM
  ASR: "ASR: SenseVoiceASR"  # 语音识别
  TTS: "TTS: SenseVoiceTTS"  # 语音合成
```

### 客户端配置

修改xiaozhi-linux源码中的服务器地址：
```c
// 将公网地址改为本地
#define SERVER_URL "ws://127.0.0.1:8000/xiaozhi/v1/"
```

## 🛠️ 服务管理

```bash
# 查看状态
systemctl status xiaozhi-server xiaozhi-client

# 重启服务
sudo systemctl restart xiaozhi-server xiaozhi-client

# 查看日志
journalctl -u xiaozhi-server -f
journalctl -u xiaozhi-client -f

# 停止服务
sudo systemctl stop xiaozhi-server xiaozhi-client
```

## 🧪 测试验证

### 自动测试
```bash
bash scripts/test-system.sh
```

### 手动验证

1. **Web控制台**
   - 访问: `http://xiaozhi-pi.local:8000`
   - 检查智控台界面

2. **语音测试**
   - 对麦克风说话
   - 检查客户端/服务器日志
   - 验证扬声器输出

3. **重启测试**
   ```bash
   sudo reboot
   # 重新连接后检查服务自动启动
   ```

## 📊 性能优化

### 资源监控
```bash
# CPU/内存监控
htop

# 服务资源使用
systemctl status xiaozhi-server --no-pager
```

### 模型选择

**本地LLM (推荐)**:
- `qwen2:0.5b` - 轻量级，适合树莓派5
- `llama3:8b-instruct-q4_K_M` - 平衡性能和质量

**云端LLM (备用)**:
- ChatGLM - 国内服务，稳定快速
- OpenAI API - 功能全面，但需要网络

### 音频优化
```bash
# 检查音频设备
arecord -l
aplay -l

# 测试音频
arecord -d 3 -f cd test.wav && aplay test.wav
```

## 🔧 故障排除

### 服务启动失败
```bash
# 检查详细错误
journalctl -u xiaozhi-server -n 20
journalctl -u xiaozhi-client -n 20

# 手动测试
cd xiaozhi-esp32-server/main/xiaozhi-server
conda activate xiaozhi-server
python main.py

cd xiaozhi-linux/build
./xiaozhi-client
```

### 网络连接问题
```bash
# 检查端口
netstat -tlnp | grep :8000

# 测试WebSocket连接
curl -I http://127.0.0.1:8000
```

### 音频问题
```bash
# 重新配置音频
sudo alsactl init

# 测试麦克风
arecord -d 5 -f cd -t wav test.wav

# 测试扬声器
aplay test.wav
```

## 📁 项目结构

```
xiaozhi-rpi5-local/
├── deployment-scripts/     # 部署脚本
│   ├── deploy-full.sh     # 一键部署
│   ├── setup-environment.sh  # 环境准备
│   ├── setup-server.sh    # 服务器部署
│   ├── setup-client.sh    # 客户端编译
│   └── setup-services.sh  # 服务配置
├── systemd-files/         # 服务文件模板
├── config-templates/      # 配置文件模板
├── scripts/               # 实用脚本
│   └── test-system.sh     # 系统测试
└── README.md             # 本文档
```

## 🌟 高级功能

### MCP插件扩展
小智支持MCP（Model Context Protocol）插件：
- 智能家居控制
- Web API集成
- 物联网设备管理
- 自定义技能开发

### 多语言支持
- 服务器: Python (多语言友好)
- 客户端: C语言 (高性能)
- 配置: YAML (人类可读)

### 生态集成
- **Home Assistant**: 通过MCP协议集成
- **外部API**: 天气、新闻、控制等
- **自定义硬件**: GPIO控制、传感器读取

## 📈 升级与维护

### 系统更新
```bash
# 更新系统
sudo apt update && sudo apt full-upgrade

# 更新AI组件
cd xiaozhi-esp32-server
git pull
pip install -r requirements.txt

cd ../xiaozhi-linux
git pull
# 重新编译...
```

### 备份配置
```bash
# 备份配置文件
cp xiaozhi-esp32-server/main/xiaozhi-server/data/.config.yaml config-backup.yaml
```

## 🤝 贡献

欢迎提交问题、建议和改进！

## 📄 许可证

本项目遵循相应开源许可证。