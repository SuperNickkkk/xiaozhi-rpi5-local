# 📋 小智AI助手部署执行指南

## 🎯 当前状态

项目已完全准备就绪，现在开始实际部署执行！

## 📝 部署步骤总览

```
步骤1: 硬件准备 ✅ (用户完成)
步骤2: 系统烧录 ✅ (用户在Mac上完成)
步骤3: SSH连接 ✅ (用户完成)
步骤4: 环境准备 🔄 (正在执行)
步骤5: 服务器部署 ⏳ (等待中)
步骤6: 服务器配置 ⏳ (等待中)
步骤7: 客户端编译 ⏳ (等待中)
步骤8: 服务配置 ⏳ (等待中)
步骤9: 最终测试 ⏳ (等待中)
```

## 🚀 立即执行步骤

### 在您的Mac上：

#### 步骤2: 烧录系统镜像

1. **下载Raspberry Pi Imager**
   - 访问: https://www.raspberrypi.com/software/
   - 下载并安装macOS版本

2. **准备烧录**
   - 插入microSD卡到Mac读卡器
   - 打开Raspberry Pi Imager

3. **配置选项**
   ```
   设备: Raspberry Pi 5
   系统: Raspberry Pi OS (64-bit)
   存储: 您的microSD卡
   ```

4. **高级设置 (点击齿轮图标)**
   ```
   ✅ 启用SSH
   🔐 设置用户名: pi
   🔑 设置密码: [您的强密码]
   📡 配置Wi-Fi:
      - SSID: [您的Wi-Fi名称]
      - 密码: [您的Wi-Fi密码]
   🏷️ 主机名: xiaozhi-pi
   ```

5. **开始烧录**
   - 点击"写入"开始烧录过程
   - 等待烧录完成 (约5-10分钟)

### 在树莓派上：

#### 步骤3: 首次连接

烧录完成后：

1. **插入microSD卡到树莓派**
2. **连接电源和硬件**
   - 树莓派5主板
   - 官方27W USB-C电源
   - 主动散热器
   - (可选) 以太网线

3. **等待启动**
   - 通电后等待约1分钟
   - 系统会自动连接Wi-Fi

4. **SSH连接**
   ```bash
   # 在您的Mac终端中执行
   ssh pi@xiaozhi-pi.local

   # 提示输入密码时，输入您设置的密码
   ```

5. **验证连接**
   ```bash
   # 连接成功后，您应该看到：
   pi@xiaozhi-pi:~ $
   ```

## 🎯 下一步：环境准备

一旦您成功SSH连接到树莓派，请运行：

```bash
# 🔍 第一步：检查网络连接
ping -c 3 8.8.8.8

# 🌐 如果网络需要代理，配置代理（可选）
# 如果您需要使用代理，请先运行以下命令：
export https_proxy=http://127.0.0.1:7890
export http_proxy=http://127.0.0.1:7890
export all_proxy=socks5://127.0.0.1:7890

# 🔄 更新系统（重要！）
sudo apt update && sudo apt full-upgrade -y

# 📥 下载部署项目
git clone https://github.com/your-repo/xiaozhi-rpi5-local.git
cd xiaozhi-rpi5-local

# 📊 检查部署状态
bash scripts/check-deployment-status.sh

# 🚀 开始部署
bash deployment-scripts/setup-environment.sh
```

## 📋 部署流程详解

### 架构说明
```
xiaozhi-esp32-server (Python)     xiaozhi-linux (C/C++)
    ↓ WebSocket                        ↓
本地服务器: ws://127.0.0.1:8000    本地客户端
    ↓                                     ↓
AI处理逻辑                        音频I/O处理
```

### 关键技术点

1. **服务器架构**: xiaozhi-esp32-server + Python后端
2. **客户端架构**: xiaozhi-linux双进程架构
   - `control_center`: WebSocket通信 + 业务逻辑
   - `sound_app`: ALSA音频处理 + UDP进程间通信
3. **通信协议**: WebSocket (服务器↔客户端) + UDP (进程间)
4. **音频处理**: Opus编解码 + ALSA音频框架

### 编译依赖
- **control_center**: boost, openssl, curl, websocketpp
- **sound_app**: alsa, opus, speexdsp
- **系统**: gcc/g++, make, pkg-config

## 📞 状态报告

请在每一步完成后告诉我结果：

- ✅ 步骤2完成: "系统烧录成功"
- ✅ 步骤3完成: "SSH连接成功，看到命令提示符"
- 🔄 步骤4开始: "开始运行环境准备脚本"

## ⚠️ 注意事项

1. **电源重要性**: 必须使用官方27W电源，否则可能不稳定
2. **网络连接**: 确保Wi-Fi配置正确，SSH能连接
3. **耐心等待**: 每个步骤可能需要几分钟到几十分钟
4. **错误处理**: 如果遇到错误，请完整复制错误信息给我

准备好了吗？请开始步骤2（系统烧录），完成后告诉我结果！🔥
