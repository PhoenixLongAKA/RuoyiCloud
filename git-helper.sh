#!/bin/bash

# Git 代理配置脚本
# 用于快速配置 Git 代理以访问 GitHub

echo "================================================"
echo "  Git 代理配置工具"
echo "================================================"
echo ""

# 常见代理端口
COMMON_PORTS=("7890" "7891" "1087" "1080")

echo "选择操作："
echo "  1) 配置代理（HTTP/HTTPS）"
echo "  2) 配置代理（SOCKS5）"
echo "  3) 测试代理连接"
echo "  4) 移除代理配置"
echo "  5) 查看当前配置"
echo "  6) 推送到 GitHub"
echo "  7) 推送到 Gitee"
echo ""
read -p "请选择 (1-7): " choice

case $choice in
    1)
        echo ""
        echo "常见代理端口: ${COMMON_PORTS[@]}"
        read -p "请输入代理端口 (默认: 7890): " port
        port=${port:-7890}

        git config --global http.proxy http://127.0.0.1:$port
        git config --global https.proxy http://127.0.0.1:$port

        echo ""
        echo "✅ 已配置 HTTP/HTTPS 代理: http://127.0.0.1:$port"
        echo ""
        echo "测试连接..."
        if curl -I --proxy http://127.0.0.1:$port https://github.com --max-time 10 > /dev/null 2>&1; then
            echo "✅ 代理连接成功！"
        else
            echo "❌ 代理连接失败，请检查："
            echo "  - 代理软件是否运行"
            echo "  - 端口号是否正确"
        fi
        ;;

    2)
        echo ""
        echo "常见代理端口: ${COMMON_PORTS[@]}"
        read -p "请输入代理端口 (默认: 7890): " port
        port=${port:-7890}

        git config --global http.proxy socks5://127.0.0.1:$port
        git config --global https.proxy socks5://127.0.0.1:$port

        echo ""
        echo "✅ 已配置 SOCKS5 代理: socks5://127.0.0.1:$port"
        ;;

    3)
        echo ""
        echo "测试 GitHub 连接..."

        # 测试直连
        echo "1. 测试直连..."
        if curl -I https://github.com --max-time 10 > /dev/null 2>&1; then
            echo "   ✅ 直连成功"
        else
            echo "   ❌ 直连失败"
        fi

        # 测试常见代理端口
        for port in "${COMMON_PORTS[@]}"; do
            echo "2. 测试代理端口 $port..."
            if curl -I --proxy http://127.0.0.1:$port https://github.com --max-time 5 > /dev/null 2>&1; then
                echo "   ✅ 端口 $port 可用"
                echo ""
                read -p "   是否使用此端口配置代理? (y/n): " -n 1 -r
                echo ""
                if [[ $REPLY =~ ^[Yy]$ ]]; then
                    git config --global http.proxy http://127.0.0.1:$port
                    git config --global https.proxy http://127.0.0.1:$port
                    echo "   ✅ 已配置代理"
                    break
                fi
            else
                echo "   ❌ 端口 $port 不可用"
            fi
        done
        ;;

    4)
        git config --global --unset http.proxy
        git config --global --unset https.proxy
        echo ""
        echo "✅ 已移除代理配置"
        ;;

    5)
        echo ""
        echo "当前 Git 配置："
        echo "----------------------------------------"
        echo "HTTP 代理:  $(git config --global --get http.proxy || echo '未配置')"
        echo "HTTPS 代理: $(git config --global --get https.proxy || echo '未配置')"
        echo ""
        echo "远程仓库："
        git remote -v
        echo ""
        echo "当前分支："
        git branch
        ;;

    6)
        echo ""
        BRANCH=$(git rev-parse --abbrev-ref HEAD)
        echo "🚀 正在推送到 GitHub..."
        echo "分支: $BRANCH"
        echo ""

        if git push -u origin "$BRANCH"; then
            echo ""
            echo "🏷️  推送标签..."
            git push origin --tags
            echo ""
            echo "✅ 推送成功！"
        else
            echo ""
            echo "❌ 推送失败！请尝试："
            echo "  1. 配置代理（选项 1 或 2）"
            echo "  2. 测试连接（选项 3）"
            echo "  3. 查看 PUSH_SOLUTIONS.md"
        fi
        ;;

    7)
        echo ""
        read -p "请输入您的 Gitee 仓库地址: " gitee_url

        if [ -z "$gitee_url" ]; then
            echo "❌ 未输入仓库地址"
            exit 1
        fi

        # 检查是否已有 gitee remote
        if git remote | grep -q "^gitee$"; then
            echo "已存在 gitee 远程仓库，更新地址..."
            git remote set-url gitee "$gitee_url"
        else
            echo "添加 gitee 远程仓库..."
            git remote add gitee "$gitee_url"
        fi

        echo ""
        BRANCH=$(git rev-parse --abbrev-ref HEAD)
        echo "🚀 正在推送到 Gitee..."
        echo "分支: $BRANCH"
        echo ""

        if git push -u gitee "$BRANCH"; then
            echo ""
            echo "🏷️  推送标签..."
            git push gitee --tags
            echo ""
            echo "✅ 推送成功！"
            echo ""
            echo "Gitee 仓库: $gitee_url"
        else
            echo ""
            echo "❌ 推送失败！"
        fi
        ;;

    *)
        echo ""
        echo "❌ 无效选择"
        exit 1
        ;;
esac

echo ""
echo "================================================"

