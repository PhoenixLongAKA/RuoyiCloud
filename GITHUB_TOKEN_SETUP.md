# 🔐 GitHub Personal Access Token 配置指南

## 为什么需要 Token？

从 2021 年 8 月开始，GitHub 已停用密码认证，必须使用 Personal Access Token (PAT) 进行 HTTPS 推送。

---

## 快速配置步骤

### 第 1 步：生成 GitHub Token

1. **打开浏览器**，访问：https://github.com/settings/tokens

2. **点击右上角** "Generate new token" → 选择 "Generate new token (classic)"

3. **填写信息**：
   ```
   Note: RuoyiCloud Push Token
   Expiration: 90 days (或 No expiration)
   Select scopes: 
     ✅ repo (勾选这一项，会自动勾选所有子项)
   ```

4. **点击页面底部** "Generate token" 按钮

5. **复制 Token**：
   - Token 类似：`ghp_abcd1234EFGH5678ijkl9012MNOP3456qrst`
   - ⚠️ **重要**：立即复制保存，离开页面后无法再查看！

---

### 第 2 步：配置 Git 使用 Token

#### 方法 A：推送时输入（推荐，最安全）

直接推送，系统会提示输入凭证：

```bash
cd /Users/longhao/Projects/Java/RuoYi-Cloud
git push -u origin master
```

提示时输入：
```
Username for 'https://github.com': PhoenixLongAKA
Password for 'https://PhoenixLongAKA@github.com': [粘贴你的 token]
```

#### 方法 B：永久保存凭证

```bash
# 启用凭证存储（macOS 使用 keychain）
git config --global credential.helper osxkeychain

# 推送并保存凭证
git push -u origin master
# 输入用户名: PhoenixLongAKA
# 输入密码: [粘贴 token]
# 之后会自动保存在 macOS 钥匙串中
```

#### 方法 C：直接在 URL 中使用 Token

```bash
# 将 token 写入 remote URL (不推荐，因为会暴露在配置文件中)
git remote set-url origin https://ghp_YOUR_TOKEN@github.com/PhoenixLongAKA/RuoyiCloud.git

# 直接推送，无需输入密码
git push -u origin master
```

---

## 完整推送流程

### 1. 确认当前配置

```bash
cd /Users/longhao/Projects/Java/RuoYi-Cloud

# 查看远程仓库
git remote -v
# 应该显示：
# origin  https://github.com/PhoenixLongAKA/RuoyiCloud.git

# 查看当前分支
git branch
# 应该显示：* master

# 查看代理配置
git config --get http.proxy
git config --get https.proxy
# 应该显示：http://127.0.0.1:7890
```

### 2. 推送到 GitHub

```bash
# 推送 master 分支
git push -u origin master

# 推送所有标签
git push origin --tags

# 推送其他分支（如果需要）
git push origin springboot3
```

### 3. 验证推送成功

访问你的 GitHub 仓库查看：
https://github.com/PhoenixLongAKA/RuoyiCloud

---

## 常见问题

### Q1: Token 过期了怎么办？

重新生成新的 token，然后清除旧凭证：

```bash
# macOS 清除保存的凭证
git credential-osxkeychain erase
host=github.com
protocol=https
[按两次回车]

# 重新推送，输入新 token
git push -u origin master
```

### Q2: 忘记保存 Token 怎么办？

Token 只显示一次，如果忘记复制，需要重新生成：
1. 访问 https://github.com/settings/tokens
2. 删除旧 token（如果有）
3. 重新生成新 token

### Q3: 推送时提示 "Authentication failed"？

检查：
- Token 是否正确复制（没有多余空格）
- Token 是否已过期
- Token 权限是否包含 `repo`

### Q4: 代理设置在哪里？

```bash
# 查看代理配置
git config --global --get http.proxy
git config --global --get https.proxy

# 如果需要修改代理端口
git config --global http.proxy http://127.0.0.1:7890
git config --global https.proxy http://127.0.0.1:7890

# 取消代理
git config --global --unset http.proxy
git config --global --unset https.proxy
```

---

## 下一步操作

✅ **已完成**：
- Git 代理配置完成（端口 7890）
- 远程仓库已设置为 HTTPS
- 本地分支已切换到 master

⏳ **待完成**：
1. 生成 GitHub Personal Access Token
2. 配置 Git 凭证
3. 推送代码到 GitHub

**立即开始** → 访问：https://github.com/settings/tokens/new

