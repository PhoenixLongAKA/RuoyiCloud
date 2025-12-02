#!/bin/bash

# RuoYi-Cloud 仓库迁移脚本
# 用于将项目推送到您自己的git仓库

echo "================================================"
echo "  RuoYi-Cloud 仓库配置脚本"
echo "================================================"
echo ""

# 检查是否提供了仓库地址
if [ -z "$1" ]; then
    echo "❌ 请提供您的git仓库地址"
    echo ""
    echo "使用方法："
    echo "  bash setup-my-repo.sh <您的仓库地址>"
    echo ""
    echo "示例："
    echo "  bash setup-my-repo.sh git@github.com:yourusername/RuoYi-Cloud.git"
    echo "  bash setup-my-repo.sh https://github.com/yourusername/RuoYi-Cloud.git"
    echo "  bash setup-my-repo.sh git@gitee.com:yourusername/RuoYi-Cloud.git"
    echo ""
    exit 1
fi

YOUR_REPO=$1

echo "📋 当前远程仓库配置："
git remote -v
echo ""

echo "🔄 开始配置..."
echo ""

# 步骤1: 重命名原始remote为upstream
echo "1️⃣  将原始仓库重命名为 upstream..."
git remote rename origin upstream

# 步骤2: 添加您的仓库为新的origin
echo "2️⃣  添加您的仓库为 origin..."
git remote add origin "$YOUR_REPO"

# 步骤3: 显示新的配置
echo ""
echo "✅ 配置完成！新的远程仓库配置："
git remote -v
echo ""

# 步骤4: 询问是否立即推送
echo "================================================"
echo "接下来可以执行以下命令推送代码："
echo ""
echo "  # 推送主分支到您的仓库"
echo "  git push -u origin master"
echo ""
echo "  # 推送所有标签"
echo "  git push origin --tags"
echo ""
echo "  # 如果需要推送所有分支"
echo "  git push origin --all"
echo ""
echo "================================================"
echo ""

# 检测当前分支名
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
echo "📌 当前分支: $CURRENT_BRANCH"
echo ""

read -p "❓ 是否现在推送到您的仓库? (y/n): " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo "🚀 正在推送 $CURRENT_BRANCH 分支..."

    if git push -u origin "$CURRENT_BRANCH"; then
        echo ""
        echo "🏷️  正在推送标签..."
        git push origin --tags

        echo ""
        echo "✨ 推送完成！"
        echo ""
        echo "您的仓库地址: $YOUR_REPO"
        echo ""
        echo "💡 提示："
        echo "  - origin: 您的仓库 (用于日常开发)"
        echo "  - upstream: 官方仓库 (用于同步更新)"
        echo ""
        echo "如需同步官方更新，可以使用："
        echo "  git fetch upstream"
        echo "  git merge upstream/master"
    else
        echo ""
        echo "❌ 推送失败！可能的原因："
        echo "  1. 网络连接问题（无法访问 GitHub）"
        echo "  2. 需要配置代理"
        echo "  3. SSH 密钥未配置（如果使用 SSH 地址）"
        echo ""
        echo "📖 请查看 PUSH_SOLUTIONS.md 获取详细解决方案"
        echo ""
        echo "常见解决方法："
        echo "  # 配置代理（如果有）"
        echo "  git config --global http.proxy http://127.0.0.1:7890"
        echo ""
        echo "  # 或使用 Gitee（国内访问更快）"
        echo "  git remote add gitee https://gitee.com/你的用户名/仓库名.git"
        echo "  git push -u gitee $CURRENT_BRANCH"
    fi
else
    echo ""
    echo "⏭️  跳过推送。您可以稍后手动执行："
    echo "  git push -u origin $CURRENT_BRANCH"
    echo "  git push origin --tags"
fi

echo ""
echo "================================================"
echo "✅ 配置完成！"
echo "================================================"

