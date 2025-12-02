# 🔧 Git 推送问题解决方案

## 当前状态

✅ **代理已配置**：端口 7890 (从系统设置检测)  
✅ **代理连接正常**：可以访问 GitHub  
✅ **远程仓库**：https://github.com/PhoenixLongAKA/RuoyiCloud.git  
⚠️ **需要配置**：GitHub Personal Access Token (密码认证已停用)

## 解决方案

### 🔑 配置 GitHub Personal Access Token（必需）

GitHub 已停用密码认证，需要使用 Personal Access Token (PAT)。

#### 步骤 1：生成 GitHub Token

1. 访问 GitHub Token 设置页面：https://github.com/settings/tokens
2. 点击 **"Generate new token"** → **"Generate new token (classic)"**
3. 设置：
   - **Note**: `RuoyiCloud Push`
   - **Expiration**: 选择有效期（建议 90 days 或 No expiration）
   - **Select scopes**: 勾选 `repo` (Full control of private repositories)
4. 点击底部 **"Generate token"**
5. **重要**：复制生成的 token（类似 `ghp_xxxxxxxxxxxx`），离开页面后无法再查看

#### 步骤 2：配置 Git 使用 Token

**方法 1：使用 Git Credential Manager（推荐）**
```bash
# macOS 已内置 Credential Manager
# 推送时会提示输入用户名和密码：
# Username: PhoenixLongAKA
# Password: 粘贴你的 token (ghp_xxxxxxxxxxxx)

git push -u origin master
```

**方法 2：在 URL 中包含 Token**
```bash
# 将 token 直接写入 remote URL
git remote set-url origin https://ghp_YOUR_TOKEN@github.com/PhoenixLongAKA/RuoyiCloud.git

# 推送
git push -u origin master
```

**方法 3：使用 Git Credential Store**
```bash
# 永久保存凭证（明文存储，注意安全）
git config --global credential.helper store

# 推送时输入 token，之后会自动保存
git push -u origin master
# Username: PhoenixLongAKA
# Password: ghp_YOUR_TOKEN
```

---

### 方案 1：配置代理（已完成 ✅）

✅ 已成功配置代理：
```bash
http.proxy=http://127.0.0.1:7890
https.proxy=http://127.0.0.1:7890
```

**取消代理配置：**
```bash
git config --global --unset http.proxy
git config --global --unset https.proxy
```

---

### 方案 2：使用 Gitee 镜像（推荐，国内网络）

如果 GitHub 访问困难，可以同时推送到 Gitee：

```bash
# 1. 在 Gitee 创建仓库：https://gitee.com/repo/create

# 2. 添加 Gitee 远程仓库
git remote add gitee https://gitee.com/<你的用户名>/RuoyiCloud.git

# 3. 推送到 Gitee
git push -u gitee main
git push gitee --tags

# 4. 以后可以同时推送到两个平台
git push origin main  # GitHub
git push gitee main   # Gitee
```

---

### 方案 3：修改 hosts 文件（无需代理）

```bash
# 1. 编辑 hosts 文件
sudo nano /etc/hosts

# 2. 添加以下内容（GitHub 的 IP 地址）
140.82.113.4 github.com
140.82.114.9 github.com
199.232.69.194 github.global.ssl.fastly.net
185.199.108.153 assets-cdn.github.com
185.199.109.153 assets-cdn.github.com
185.199.110.153 assets-cdn.github.com
185.199.111.153 assets-cdn.github.com

# 3. 保存后推送
git push -u origin main
```

---

### 方案 4：使用 SSH 方式（需要配置 SSH 密钥）

```bash
# 1. 生成 SSH 密钥（如果还没有）
ssh-keygen -t ed25519 -C "your_email@example.com"

# 2. 查看公钥并复制
cat ~/.ssh/id_ed25519.pub

# 3. 将公钥添加到 GitHub
# 访问：https://github.com/settings/ssh/new
# 粘贴公钥内容

# 4. 修改远程仓库地址为 SSH
git remote set-url origin git@github.com:PhoenixLongAKA/RuoyiCloud.git

# 5. 配置 SSH 代理（如果需要）
# 编辑 ~/.ssh/config
Host github.com
    HostName github.com
    User git
    ProxyCommand nc -X 5 -x 127.0.0.1:7890 %h %p

# 6. 推送
git push -u origin main
```

---

### 方案 5：使用 GitHub Desktop（图形界面）

1. 下载安装：https://desktop.github.com/
2. 登录 GitHub 账号
3. 添加本地仓库：`/Users/longhao/Projects/Java/RuoYi-Cloud`
4. 点击推送按钮

---

### 方案 6：手动打包上传（临时方案）

```bash
# 1. 创建仓库的压缩包
cd /Users/longhao/Projects/Java
tar -czf RuoYi-Cloud.tar.gz RuoYi-Cloud/

# 2. 访问 GitHub 仓库页面
# https://github.com/PhoenixLongAKA/RuoyiCloud

# 3. 使用 "Upload files" 功能上传
# 或者在另一台网络正常的电脑上解压并推送
```

---

## 快速检查网络

```bash
# 检查是否能访问 GitHub
curl -I https://github.com

# 检查 GitHub IP
ping github.com

# 检查代理是否运行
curl -I --proxy http://127.0.0.1:7890 https://github.com
```

---

## 当前状态

```bash
# 当前远程仓库
origin: https://github.com/PhoenixLongAKA/RuoyiCloud.git
upstream: git@gitee.com:y_project/RuoYi-Cloud.git

# 当前分支
main (本地)

# 需要推送的内容
- main 分支
- 所有标签（包括 v3.6.6）
```

---

## 推荐步骤

**如果您有代理：**
```bash
# 1. 配置代理（修改端口号为您的代理端口）
git config --global http.proxy http://127.0.0.1:7890

# 2. 推送
cd /Users/longhao/Projects/Java/RuoYi-Cloud
git push -u origin main
git push origin --tags
```

**如果没有代理但网络环境在国内：**
```bash
# 1. 在 Gitee 创建仓库
# 访问：https://gitee.com/repo/create

# 2. 推送到 Gitee
git remote add gitee https://gitee.com/<你的用户名>/RuoyiCloud.git
git push -u gitee main
git push gitee --tags
```

---

## 需要帮助？

1. 检查是否有代理软件运行（Clash、V2Ray、Shadowsocks 等）
2. 查看代理软件的端口号（通常是 7890、7891、1087 等）
3. 确认 GitHub 仓库已创建并且您有权限

**告诉我您的情况，我可以提供更具体的帮助！**

