# 🔧 Git 推送问题解决方案

## 问题诊断

您遇到了两个问题：
1. ❌ **分支名错误**：本地分支是 `main` 而不是 `master`（已自动修复）
2. ❌ **网络连接超时**：无法连接到 GitHub (20.205.243.166:443)

## 解决方案

### 方案 1：配置代理（推荐，如果您有代理）

如果您有 VPN 或代理（如 Clash、V2Ray 等），通常代理端口是 7890 或 1087：

```bash
# 设置 Git 代理（HTTP/HTTPS）
git config --global http.proxy http://127.0.0.1:7890
git config --global https.proxy http://127.0.0.1:7890

# 或者使用 socks5 代理
git config --global http.proxy socks5://127.0.0.1:7890
git config --global https.proxy socks5://127.0.0.1:7890

# 然后推送
git push -u origin main
git push origin --tags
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

