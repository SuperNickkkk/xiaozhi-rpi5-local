#!/bin/bash

# 代理配置脚本
# 使用方法: bash scripts/setup-proxy.sh

echo "=== 代理配置工具 ==="
echo ""

# 默认代理设置
DEFAULT_HTTP_PROXY="http://127.0.0.1:7890"
DEFAULT_HTTPS_PROXY="http://127.0.0.1:7890"
DEFAULT_SOCKS_PROXY="socks5://127.0.0.1:7890"

echo "当前代理配置:"
echo "HTTP_PROXY: ${http_proxy:-未设置}"
echo "HTTPS_PROXY: ${https_proxy:-未设置}"
echo "ALL_PROXY: ${all_proxy:-未设置}"
echo ""

# 检查网络连接
echo "🔍 测试网络连接..."
if ping -c 1 -W 2 8.8.8.8 >/dev/null 2>&1; then
    echo "✅ 无需代理：互联网连接正常"
    echo ""
    echo "如果后续步骤遇到网络问题，可以随时运行此脚本配置代理"
    exit 0
else
    echo "⚠️  检测到网络连接问题，建议配置代理"
fi

echo ""
echo "请选择代理类型:"
echo "1. HTTP/HTTPS代理 (推荐)"
echo "2. SOCKS5代理"
echo "3. 自定义代理"
echo "4. 清除代理设置"
echo ""

read -p "请选择 (1-4): " choice

case $choice in
    1)
        echo "配置HTTP/HTTPS代理..."
        export http_proxy="$DEFAULT_HTTP_PROXY"
        export https_proxy="$DEFAULT_HTTPS_PROXY"
        echo "✅ 已设置 HTTP/HTTPS 代理"
        ;;
    2)
        echo "配置SOCKS5代理..."
        export all_proxy="$DEFAULT_SOCKS_PROXY"
        echo "✅ 已设置 SOCKS5 代理"
        ;;
    3)
        echo "自定义代理配置..."
        read -p "HTTP代理地址: " custom_http
        read -p "HTTPS代理地址: " custom_https
        read -p "SOCKS5代理地址 (可选): " custom_socks

        if [ -n "$custom_http" ]; then
            export http_proxy="$custom_http"
        fi
        if [ -n "$custom_https" ]; then
            export https_proxy="$custom_https"
        fi
        if [ -n "$custom_socks" ]; then
            export all_proxy="$custom_socks"
        fi
        echo "✅ 已设置自定义代理"
        ;;
    4)
        echo "清除代理设置..."
        unset http_proxy
        unset https_proxy
        unset all_proxy
        echo "✅ 已清除代理设置"
        ;;
    *)
        echo "❌ 无效选择"
        exit 1
        ;;
esac

echo ""
echo "当前代理配置:"
echo "http_proxy: ${http_proxy:-未设置}"
echo "https_proxy: ${https_proxy:-未设置}"
echo "all_proxy: ${all_proxy:-未设置}"

echo ""
echo "🧪 测试代理连接..."
if curl -s --max-time 5 https://www.google.com >/dev/null 2>&1; then
    echo "✅ 代理工作正常"
else
    echo "❌ 代理可能有问题，请检查代理设置"
fi

echo ""
echo "💡 提示:"
echo "- 当前会话的代理设置将在终端关闭后失效"
echo "- 如需永久设置，请将export命令添加到 ~/.bashrc"
echo "- 运行 'source ~/.bashrc' 使永久设置生效"
