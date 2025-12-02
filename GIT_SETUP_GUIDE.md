# 将 RuoYi-Cloud 提交到您的 Git 仓库

## 快速开始

### 方法一：使用自动化脚本（推荐）

我已经为您创建了一个自动化脚本 `setup-my-repo.sh`，使用方法：

```bash
# 1. 先在 GitHub/Gitee 上创建一个新的空仓库（不要初始化 README）

# 2. 执行脚本，将 <您的仓库地址> 替换为实际地址
bash setup-my-repo.sh <您的仓库地址>

# 示例：
# bash setup-my-repo.sh git@github.com:longhao/my-ruoyi-cloud.git
# 或
# bash setup-my-repo.sh git@gitee.com:longhao/my-ruoyi-cloud.git
```

脚本会自动：
- ✅ 将官方仓库重命名为 `upstream`（用于后续同步更新）
- ✅ 添加您的仓库为 `origin`（用于日常开发）
- ✅ 询问是否立即推送代码到您的仓库

---

## 方法二：手动配置

如果您想手动操作，可以按以下步骤执行：

### 步骤 1: 创建您的远程仓库
在 GitHub 或 Gitee 上创建一个新的空仓库，例如：
- `https://github.com/yourusername/RuoYi-Cloud.git`
- `https://gitee.com/yourusername/RuoYi-Cloud.git`

⚠️ **重要**：创建时不要勾选"初始化仓库"选项

### 步骤 2: 配置远程仓库

```bash
# 进入项目目录
cd /Users/longhao/Projects/Java/RuoYi-Cloud

# 方案A：完全替换远程仓库（如果不需要同步官方更新）
git remote set-url origin <您的仓库地址>

# 方案B：保留官方仓库用于同步更新（推荐）
git remote rename origin upstream
git remote add origin <您的仓库地址>
```

### 步骤 3: 推送代码

```bash
# 推送主分支
git push -u origin master

# 推送所有标签
git push origin --tags

# （可选）推送所有分支
git push origin --all
```

### 步骤 4: 验证

```bash
# 查看远程仓库配置
git remote -v

# 应该看到类似这样的输出：
# origin    git@github.com:yourusername/RuoYi-Cloud.git (fetch)
# origin    git@github.com:yourusername/RuoYi-Cloud.git (push)
# upstream  git@gitee.com:y_project/RuoYi-Cloud.git (fetch)
# upstream  git@gitee.com:y_project/RuoYi-Cloud.git (push)
```

---

## 后续开发工作流

### 日常提交到您的仓库

```bash
# 修改代码后
git add .
git commit -m "描述您的修改"
git push origin master
```

### 同步官方仓库的更新

如果您保留了 upstream（官方仓库），可以定期同步官方更新：

```bash
# 1. 获取官方最新代码
git fetch upstream

# 2. 查看官方更新
git log upstream/master --oneline -10

# 3. 合并到您的分支
git merge upstream/master

# 4. 推送到您的仓库
git push origin master
```

---

## 常见问题

### Q1: 推送时提示没有权限？
**答**: 确保您有该仓库的写入权限，并且配置了正确的 SSH 密钥或访问令牌。

```bash
# 测试 SSH 连接
ssh -T git@github.com
# 或
ssh -T git@gitee.com
```

### Q2: 如何切换使用 HTTPS 而不是 SSH？
**答**: 使用 HTTPS 格式的仓库地址：
```bash
# HTTPS 格式
bash setup-my-repo.sh https://github.com/yourusername/RuoYi-Cloud.git
```

### Q3: 推送时提示 "refusing to merge unrelated histories"？
**答**: 如果您的远程仓库已经有内容，可以使用：
```bash
git pull origin master --allow-unrelated-histories
git push origin master
```

### Q4: 如何恢复到官方仓库配置？
**答**: 如果需要恢复原始配置：
```bash
git remote remove origin
git remote rename upstream origin
```

---

## 项目信息

- **原始项目**: RuoYi-Cloud v3.6.6
- **官方仓库**: https://gitee.com/y_project/RuoYi-Cloud
- **官方文档**: http://doc.ruoyi.vip
- **当前分支**: master
- **最新提交**: 8aca11c2 (若依 3.6.6)

---

## 需要帮助？

如有问题，请检查：
1. Git 配置是否正确：`git config --list`
2. SSH 密钥是否配置：`ssh -T git@github.com`
3. 仓库地址是否正确：`git remote -v`

