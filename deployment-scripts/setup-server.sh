#!/bin/bash

# 树莓派5 小智AI助手部署脚本 - 后端服务器部署
# 使用方法: bash setup-server.sh

echo "=== 树莓派5 小智AI助手 - 后端服务器部署 ==="
echo ""

# 检查是否为root用户
if [ "$EUID" -eq 0 ]; then
    echo "请不要使用root用户运行此脚本"
    exit 1
fi

# 检查代理设置
if [ -n "$https_proxy" ] || [ -n "$http_proxy" ]; then
    echo "检测到代理设置: $https_proxy"
    echo "如果下载失败，请检查代理配置"
fi

echo "步骤1: 下载并安装Miniforge..."
if [ ! -f "Miniforge3-Linux-aarch64.sh" ]; then
    echo "下载Miniforge..."
    curl -L -o Miniforge3-Linux-aarch64.sh "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-aarch64.sh"
    if [ $? -ne 0 ]; then
        echo "下载失败，请检查网络或代理设置"
        echo "或者手动下载: https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-aarch64.sh"
        exit 1
    fi
fi

echo "安装Miniforge..."
bash Miniforge3-Linux-aarch64.sh

echo "重新加载Shell配置..."
source ~/.bashrc

echo "步骤2: 创建xiaozhi-server环境..."
conda create -n xiaozhi-server python=3.10 -y

echo "激活环境..."
conda activate xiaozhi-server

echo "步骤3: 克隆xiaozhi-esp32-server..."
git clone https://github.com/xinnan-tech/xiaozhi-esp32-server.git
if [ $? -ne 0 ]; then
    echo "克隆失败，请检查网络或设置代理"
    exit 1
fi

cd xiaozhi-esp32-server

echo "步骤4: 安装二进制依赖..."
conda install libopus ffmpeg -y

echo "步骤5: 安装Python依赖..."
pip install -r requirements.txt

echo "步骤6: 下载语音模型..."
echo "下载SenseVoice模型..."
git clone https://www.modelscope.cn/iic/SenseVoiceSmall.git

echo "步骤7: 配置服务器..."
cd main/xiaozhi-server

# 创建data目录和配置文件
mkdir -p data
cp config.yaml data/.config.yaml

echo ""
echo "=== 服务器部署完成 ==="
echo ""
echo "下一步操作:"
echo "1. 编辑配置文件: code data/.config.yaml"
echo "2. 配置LLM、ASR、TTS模块"
echo "3. 测试服务器: python main.py"
echo ""
echo "常用配置:"
echo "- 服务器地址: 0.0.0.0:8000 (允许局域网访问)"
echo "- LLM模块: OllamaLLM (本地) 或 ChatGLM (云端)"
echo "- ASR模块: SenseVoiceASR"
echo "- TTS模块: SenseVoiceTTS"
