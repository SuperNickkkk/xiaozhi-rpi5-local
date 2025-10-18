# 🚀 小智AI助手快速开始指南

## 📋 前置准备清单

### 硬件清单
- [ ] 树莓派5 (8GB RAM推荐)
- [ ] 官方27W USB-C电源
- [ ] A2级microSD卡 (32GB+)
- [ ] 官方主动散热器
- [ ] USB麦克风
- [ ] USB扬声器
- [ ] 以太网线 (推荐)

### 软件清单
- [ ] macOS系统 (用于烧录)
- [ ] Raspberry Pi Imager
- [ ] VS Code + Remote-SSH扩展

---

## 🔥 一键部署 (推荐新手)

### 1. 在Mac上准备系统镜像

1. **下载并打开Raspberry Pi Imager**
   ```bash
   # 从 https://www.raspberrypi.com/software/ 下载
   ```

2. **选择设备和系统**
   - 设备: `Raspberry Pi 5`
   - 系统: `Raspberry Pi OS (64-bit)`

3. **高级配置 (齿轮图标)**
   ```
   主机名: xiaozhi-pi
   用户名: pi
   密码: [设置强密码]
   Wi-Fi: [您的网络SSID和密码]
   服务: 启用SSH
   ```

4. **选择microSD卡并烧录**

### 2. 树莓派首次启动

```bash
# 插入microSD卡并通电启动
# 等待约1分钟后连接

ssh pi@xiaozhi-pi.local
```

### 3. 一键部署AI助手

```bash
# 更新系统
sudo apt update && sudo apt full-upgrade -y

# 下载部署项目
git clone <此仓库地址>
cd xiaozhi-rpi5-local

# 一键部署 (需要网络，可能需要1-2小时)
bash deployment-scripts/deploy-full.sh
```

### 4. 配置和验证

1. **配置服务器**
   ```bash
   # 编辑配置文件
   code xiaozhi-esp32-server/main/xiaozhi-server/data/.config.yaml

   # 关键配置:
   # - host: "0.0.0.0" (允许局域网访问)
   # - port: 8000
   # - LLM: "LLM: OllamaLLM" (本地模型)
   ```

2. **重启服务**
   ```bash
   sudo systemctl restart xiaozhi-server xiaozhi-client
   ```

3. **访问Web控制台**
   - 浏览器访问: `http://xiaozhi-pi.local:8000`
   - 应该能看到"智控台"界面

4. **测试语音交互**
   - 对麦克风说"你好"
   - 检查扬声器是否有响应

---

## 🔧 手动部署 (网络受限环境)

### 阶段1: 环境准备
```bash
# 设置代理 (如需要)
export https_proxy=http://127.0.0.1:7890
export http_proxy=http://127.0.0.1:7890
export all_proxy=socks5://127.0.0.1:7890

# 运行环境准备
bash deployment-scripts/setup-environment.sh
```

### 阶段2: 服务器部署
```bash
bash deployment-scripts/setup-server.sh

# 配置服务器
code xiaozhi-esp32-server/main/xiaozhi-server/data/.config.yaml
```

### 阶段3: 客户端编译
```bash
bash deployment-scripts/setup-client.sh

# 注意: 需要手动修改客户端源码中的服务器地址
# 将 wss://xiaozhi.me/... 改为 ws://127.0.0.1:8000/...
```

### 阶段4: 服务配置
```bash
sudo bash deployment-scripts/setup-services.sh
```

---

## ⚙️ 核心配置详解

### 服务器配置 (config.yaml)

```yaml
# 网络配置
server:
  host: "0.0.0.0"  # 0.0.0.0=允许所有网络访问
  port: 8000       # 默认端口

# 功能模块选择
selected_module:
  LLM: "LLM: OllamaLLM"      # 本地LLM (推荐)
  ASR: "ASR: SenseVoiceASR"  # 语音识别
  TTS: "TTS: SenseVoiceTTS"  # 语音合成

# 本地LLM配置
OllamaLLM:
  base_url: "http://127.0.0.1:11434"
  model_name: "qwen2:0.5b"    # 轻量级模型
```

### 客户端配置

在 xiaozhi-linux 源码中找到服务器地址定义：
```c
// 修改前
#define SERVER_URL "wss://xiaozhi.me/xiaozhi/v1/"

// 修改后
#define SERVER_URL "ws://127.0.0.1:8000/xiaozhi/v1/"
```

---

## 🧪 测试验证

### 自动测试
```bash
bash scripts/test-system.sh
```

### 手动验证步骤

1. **✅ 服务状态**
   ```bash
   systemctl status xiaozhi-server xiaozhi-client
   # 应该显示 active (running)
   ```

2. **✅ Web控制台**
   - 访问: `http://xiaozhi-pi.local:8000`
   - 检查智控台界面加载正常

3. **✅ 语音测试**
   ```bash
   # 对麦克风说话测试
   # 检查日志
   journalctl -u xiaozhi-server -f
   journalctl -u xiaozhi-client -f
   ```

4. **✅ 重启测试**
   ```bash
   sudo reboot
   # 重新连接后检查服务自动启动
   systemctl status xiaozhi-server xiaozhi-client
   ```

---

## 🔍 故障排除

### 服务启动失败
```bash
# 检查详细错误
journalctl -u xiaozhi-server -n 20
journalctl -u xiaozhi-client -n 20

# 手动测试服务器
cd xiaozhi-esp32-server/main/xiaozhi-server
conda activate xiaozhi-server
python main.py

# 手动测试客户端
cd xiaozhi-linux/build
./xiaozhi-client
```

### 网络连接问题
```bash
# 检查端口监听
netstat -tlnp | grep :8000

# 测试本地访问
curl -I http://127.0.0.1:8000
```

### 音频问题
```bash
# 列出音频设备
arecord -l
aplay -l

# 测试录音和播放
arecord -d 3 -f cd test.wav
aplay test.wav
```

### 代理问题
```bash
# 设置代理
export https_proxy=http://127.0.0.1:7890
export http_proxy=http://127.0.0.1:7890
export all_proxy=socks5://127.0.0.1:7890

# 测试代理
curl -I https://github.com
```

---

## 📊 性能优化

### 模型选择建议

| 场景 | 推荐模型 | 说明 |
|------|----------|------|
| **轻量级** | `qwen2:0.5b` | 最快，资源占用少 |
| **平衡型** | `qwen2:1.5b-q4_K_M` | 性能与质量平衡 |
| **高质量** | `qwen2:7b-q4_K_M` | 质量最好，资源需求高 |

### 资源监控
```bash
# 实时监控
htop

# 服务资源使用
systemctl status xiaozhi-server --no-pager
```

---

## 🎯 成功标志

- [ ] SSH连接成功: `ssh pi@xiaozhi-pi.local`
- [ ] 系统更新完成: `lsb_release -a`
- [ ] Conda环境就绪: `conda activate xiaozhi-server`
- [ ] 服务器运行: `python main.py` 无错误
- [ ] Web控制台可访问: `http://xiaozhi-pi.local:8000`
- [ ] 客户端编译成功: `./xiaozhi-client`
- [ ] 服务自动启动: `systemctl status` 显示running
- [ ] 语音交互正常: 说话有AI响应
- [ ] 重启后仍工作: `sudo reboot` 后服务恢复

---

## 🎉 部署完成！

恭喜！您已经成功部署了本地化的小智AI助手！

### 现在可以：
- 🎤 通过语音与AI助手对话
- 🌐 访问Web控制台进行管理
- 🔧 自定义配置和扩展功能
- 📱 从局域网其他设备访问

### 下一步探索：
- 配置Ollama本地LLM
- 添加MCP插件扩展功能
- 集成智能家居设备
- 自定义语音交互逻辑

遇到问题？查看详细文档或提交Issue！ 🤖✨