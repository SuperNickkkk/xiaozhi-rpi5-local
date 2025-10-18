# 📋 手把手部署指南：树莓派5 小智AI助手

## 🎯 当前状态检查

根据您的终端输出，您已经：
- ✅ SSH连接到树莓派成功
- ✅ 系统更新完成
- ❌ 还未下载部署项目

现在我们一步一步完成剩余的部署工作。

---

## 📥 步骤1：下载部署项目

### 在树莓派终端中执行：

```bash
# 确保在用户主目录
cd ~

# 下载部署项目 (使用GitHub地址)
git clone https://github.com/your-repo/xiaozhi-rpi5-local.git

# 如果上述地址无效，请使用临时下载方式
# wget -O xiaozhi-rpi5-local.zip [下载链接]
# unzip xiaozhi-rpi5-local.zip
# cd xiaozhi-rpi5-local

# 进入项目目录
cd xiaozhi-rpi5-local

# 确认文件下载成功
ls -la
```

### 预期输出：
```
drwxr-xr-x  8 pi pi 4096 Oct 17 16:38 .
drwxr-xr-x 12 pi pi 4096 Oct 17 16:38 ..
-rw-r--r--  1 pi pi  456 Oct 17 16:38 COMPLETE_DEPLOYMENT_GUIDE.md
-rw-r--r--  1 pi pi  157 Oct 17 16:38 DEPLOYMENT_GUIDE.md
drwxr-xr-x  2 pi pi 4096 Oct 17 16:38 config-templates
drwxr-xr-x  2 pi pi 4096 Oct 17 16:38 deployment-scripts
-rw-r--r--  1 pi pi  287 Oct 17 16:38 README.md
-rw-r--r--  1 pi pi  305 Oct 17 16:38 QUICKSTART.md
drwxr-xr-x  2 pi pi 4096 Oct 17 16:38 scripts
drwxr-xr-x  2 pi pi 4096 Oct 17 16:38 systemd-files
```

---

## 🔍 步骤2：检查部署状态

```bash
# 运行状态检查脚本
bash scripts/check-deployment-status.sh
```

### 预期输出示例：
```
=== 小智AI助手部署状态检查 ===

1. 📊 系统信息:
   主机名: xiaozhi-pi
   操作系统: Raspbian GNU/Linux 12 (bookworm)
   架构: aarch64

2. 👤 用户权限:
   ✅ 普通用户: pi

3. 🌐 网络连接:
   ✅ 互联网连接正常

4. 🔧 基本工具检查:
   ❌ gcc: 未安装
   ❌ git: 未安装
   ❌ python3: 未安装

5. 🐍 Python环境:
   ❌ Python3: 未安装

6. 📦 Conda环境:
   ❌ Conda: 未安装

7. 📁 项目文件:
   ✅ 服务器项目: 未克隆
   ✅ 客户端项目: 未克隆

8. ⚙️ 服务状态:
   ❌ xiaozhi-server: 未运行
   ❌ xiaozhi-client: 未运行
   ❌ xiaozhi-control-center: 未运行
   ❌ xiaozhi-sound-app: 未运行

=== 部署状态总结 ===
🚀 下一步: 运行环境准备脚本
   bash deployment-scripts/setup-environment.sh
```

---

## 🛠️ 步骤3：环境准备

```bash
# 运行环境准备脚本
bash deployment-scripts/setup-environment.sh
```

### 这个脚本会做：
1. 更新系统软件包
2. 安装编译工具（gcc, make, cmake, git）
3. 安装Python环境支持

### 预期输出：
```
=== 树莓派5 小智AI助手 - 基础环境准备 ===

步骤1: 更新系统软件包...
... (apt update && apt full-upgrade)

步骤2: 安装核心编译工具...
... (安装gcc, make, cmake, git)

步骤3: 安装Python环境依赖...
... (安装python3-venv)

=== 基础环境准备完成 ===
下一步: 运行服务器部署脚本
bash deployment-scripts/setup-server.sh
```

---

## 🖥️ 步骤4：服务器部署

```bash
# 运行服务器部署脚本
bash deployment-scripts/setup-server.sh
```

### 这个脚本会做：
1. 下载并安装Miniforge (Conda)
2. 创建xiaozhi-server环境
3. 克隆xiaozhi-esp32-server项目
4. 安装Python依赖
5. 下载SenseVoice语音模型
6. 创建配置文件

### 预期输出：
```
=== 树莓派5 小智AI助手 - 后端服务器部署 ===

步骤1: 下载并安装Miniforge...
步骤2: 创建xiaozhi-server环境...
步骤3: 克隆xiaozhi-esp32-server...
步骤4: 安装二进制依赖...
步骤5: 安装Python依赖...
步骤6: 下载语音模型...
步骤7: 配置服务器...

=== 服务器部署完成 ===
```

---

## ⚙️ 步骤5：服务器配置

```bash
# 使用nano编辑配置文件 (树莓派没有code命令)
nano xiaozhi-esp32-server/main/xiaozhi-server/data/.config.yaml
```

### 关键配置修改：

```yaml
# 网络配置
server:
  host: "0.0.0.0"    # 允许局域网访问
  port: 8000         # 服务器端口

# 模块选择
selected_module:
  LLM: "LLM: OllamaLLM"      # 本地LLM (推荐)
  ASR: "ASR: SenseVoiceASR"  # 语音识别
  TTS: "TTS: SenseVoiceTTS"  # 语音合成

# 本地LLM配置
OllamaLLM:
  base_url: "http://127.0.0.1:11434"  # 本地Ollama地址
  model_name: "qwen2:0.5b"            # 适合Pi5的轻量级模型
```

### 编辑方法：
1. 使用方向键移动光标
2. 修改相应的配置值
3. `Ctrl+X` 保存，`Y` 确认，`Enter` 退出

---

## 🔧 步骤6：客户端编译

```bash
# 编译xiaozhi-linux客户端
bash deployment-scripts/setup-client.sh
```

### 这个脚本会做：
1. 安装编译依赖（ALSA, Opus, Boost等）
2. 修改服务器地址（从云端改为本地）
3. 编译control_center
4. 编译sound_app
5. 创建启动脚本

### 预期输出：
```
=== 树莓派5 小智AI助手 - Linux客户端编译 ===

步骤1: 克隆xiaozhi-linux客户端...
步骤2: 安装Pi5编译依赖...
步骤3: Pi5适配 - 修改服务器地址配置...
步骤4: Pi5适配 - 修改音频设备配置...
步骤5: Pi5适配 - 修改Makefile优化编译...
步骤6: 编译sound_app...
步骤7: 编译control_center...
步骤8: 创建启动脚本...
步骤9: 验证编译结果...

✅ control_center: ./control_center/control_center
✅ sound_app: ./sound_app/sound_app
✅ 启动脚本: ./start_xiaozhi.sh

=== 客户端编译完成 ===
```

---

## 🚀 步骤7：启动测试

```bash
# 激活Conda环境
conda activate xiaozhi-server

# 启动服务器进行测试
cd xiaozhi-esp32-server/main/xiaozhi-server
python main.py &
SERVER_PID=$!

# 回到项目目录
cd ~/xiaozhi-rpi5-local/xiaozhi-linux

# 启动客户端测试
./start_xiaozhi.sh
```

### 测试检查：
1. 服务器日志显示启动成功
2. WebSocket连接建立
3. 音频设备检测正常

---

## ⚙️ 步骤8：服务配置

```bash
# 配置systemd服务
sudo bash deployment-scripts/setup-services.sh
```

### 这个脚本会创建：
- `xiaozhi-server.service` - 后端服务器
- `xiaozhi-control-center.service` - 控制中心
- `xiaozhi-sound-app.service` - 音频应用

---

## 🔄 步骤9：重启验证

```bash
# 重启系统验证开机自启
sudo reboot
```

### 重启后验证：

```bash
# 重新连接SSH
ssh pi@xiaozhi-pi.local

# 检查服务状态
systemctl status xiaozhi-server xiaozhi-control-center xiaozhi-sound-app

# 访问Web控制台
# 在浏览器中访问: http://xiaozhi-pi.local:8000

# 测试语音交互
cd xiaozhi-rpi5-local/xiaozhi-linux
./start_xiaozhi.sh
```

---

## 🔧 故障排除命令

### 如果遇到问题：

```bash
# 1. 检查部署状态
bash scripts/check-deployment-status.sh

# 2. 查看服务日志
journalctl -u xiaozhi-server -f
journalctl -u xiaozhi-control-center -f
journalctl -u xiaozhi-sound-app -f

# 3. 手动测试服务器
conda activate xiaozhi-server
cd xiaozhi-esp32-server/main/xiaozhi-server
python main.py

# 4. 手动测试客户端
cd xiaozhi-rpi5-local/xiaozhi-linux
./control_center/control_center &
./sound_app/sound_app &

# 5. 检查音频设备
arecord -l
aplay -l

# 6. 测试网络
ping -c 3 8.8.8.8
curl -I http://127.0.0.1:8000
```

---

## ✅ 成功标志

- [x] SSH连接成功
- [x] 部署项目下载完成
- [x] 环境准备脚本运行成功
- [x] 服务器部署完成
- [x] 配置文件正确设置
- [x] 客户端编译成功
- [x] 服务自动启动
- [x] Web控制台可访问 (http://xiaozhi-pi.local:8000)
- [x] 语音交互正常工作

---

## 🎯 现在开始执行！

请按上述步骤**一步一步**执行，每完成一步告诉我结果。我会根据实际情况提供进一步指导。

**第一步：下载部署项目**

```bash
cd ~
git clone https://github.com/your-repo/xiaozhi-rpi5-local.git
cd xiaozhi-rpi5-local
ls -la
```

请执行上述命令并告诉我结果！🚀
