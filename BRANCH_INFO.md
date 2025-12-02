# 🌿 分支说明

## 当前分支情况

你的GitHub仓库 https://github.com/PhoenixLongAKA/RuoyiCloud 目前有 **3个分支**：

### 1. `main` 分支（GitHub自动创建的空分支）
- **状态**: ⚠️ 几乎为空（只有一个README.md）
- **来源**: GitHub创建仓库时自动生成
- **当前设置**: 默认分支
- **提交数**: 1个提交

### 2. `master` 分支（实际的项目代码）✅
- **状态**: ✅ 包含完整的RuoYi-Cloud项目代码
- **来源**: 从Gitee克隆并推送
- **提交数**: 16,857个对象
- **版本标签**: v2.0 ~ v3.6.6 (19个标签)

### 3. `springboot3` 分支
- **状态**: ✅ Spring Boot 3版本分支
- **来源**: 从Gitee上游推送
- **提交数**: 1,513个对象

---

## 为什么会有 main 分支？

当你在GitHub上创建空仓库时，GitHub会自动创建一个 `main` 分支作为默认分支。但是我们从Gitee克隆的项目使用的是 `master` 分支，所以推送后就有了两个分支。

---

## 解决方案：统一为 master 分支

### 步骤 1：在GitHub网页上更改默认分支

1. **访问仓库设置**：
   https://github.com/PhoenixLongAKA/RuoyiCloud/settings

2. **找到 "Default branch" 部分**（在页面左侧）

3. **点击切换按钮**，选择 `master` 作为默认分支

4. **确认更改**

### 步骤 2：删除空的 main 分支

在GitHub网页上更改默认分支后，在本地运行：

```bash
cd /Users/longhao/Projects/Java/RuoYi-Cloud

# 删除远程的 main 分支
git push origin --delete main

# 删除本地的 main 跟踪分支
git branch -d -r origin/main
```

### 步骤 3：清理本地引用

```bash
# 更新本地的远程分支信息
git fetch --prune
```

---

## 或者：保留 main 分支并合并 master 内容

如果你想使用 `main` 作为主分支（符合GitHub新标准），可以这样做：

### 方案 A：将 master 合并到 main

```bash
# 切换到本地 main 分支
git checkout -b main origin/main

# 合并 master 分支的所有内容
git merge master --allow-unrelated-histories

# 推送到 GitHub
git push origin main

# 然后在GitHub上将 master 分支删除
git push origin --delete master
```

### 方案 B：强制用 master 覆盖 main

```bash
# 将本地 master 强制推送为 main
git push origin master:main --force

# 删除 master 分支（如果需要）
# 先在GitHub网页上确保 main 是默认分支
git push origin --delete master
```

---

## 推荐方案

**推荐使用方案1（保留 master）**，原因：
1. ✅ 与上游Gitee仓库保持一致
2. ✅ 已有完整的提交历史和标签
3. ✅ 不需要处理不相关历史的合并冲突
4. ✅ RuoYi项目官方使用的就是 master 分支

---

## 验证分支状态

```bash
# 查看所有分支
git branch -a

# 查看远程分支
git ls-remote --heads origin

# 查看默认分支
git remote show origin | grep "HEAD branch"
```

---

## 后续建议

### 选项1：使用 master 作为主分支
- 在GitHub设置中将默认分支改为 `master`
- 删除空的 `main` 分支
- 与上游保持一致

### 选项2：使用 main 作为主分支
- 将 `master` 内容合并或强制推送到 `main`
- 删除 `master` 分支
- 符合GitHub新规范（main取代master）

---

## 快速操作指南

### 我想保留 master，删除 main（推荐）

1. 访问 https://github.com/PhoenixLongAKA/RuoyiCloud/settings
2. �� "Default branch" 处点击切换按钮
3. 选择 `master` → 点击 "Update" → 输入确认
4. 运行命令：
   ```bash
   cd /Users/longhao/Projects/Java/RuoYi-Cloud
   git push origin --delete main
   git fetch --prune
   ```

### 我想使用 main，删除 master

1. 运行命令：
   ```bash
   cd /Users/longhao/Projects/Java/RuoYi-Cloud
   git checkout -b main origin/main
   git merge master --allow-unrelated-histories -m "合并master到main"
   git push origin main
   ```
2. 访问 https://github.com/PhoenixLongAKA/RuoyiCloud/settings
3. 确保 `main` 是默认分支（应该已经是）
4. 运行命令删除 master：
   ```bash
   git push origin --delete master
   git branch -d master
   ```

---

**需要帮助吗？** 告诉我你想选择哪个方案，我可以帮你执行命令。

