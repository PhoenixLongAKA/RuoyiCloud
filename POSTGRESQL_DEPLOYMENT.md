# RuoYi-Cloud PostgreSQL 版本部署指南

## ✅ 已完成的修改

### 1. Maven 依赖修改
已将以下模块的数据库驱动从 MySQL 更改为 PostgreSQL：
- ✅ `ruoyi-modules-system`
- ✅ `ruoyi-modules-gen`
- ✅ `ruoyi-modules-job`

### 2. SQL 脚本转换
已自动转换以下 SQL 文件为 PostgreSQL 格式：
- ✅ `sql/ry_20250523_postgresql.sql` - 主数据库脚本
- ✅ `sql/quartz_postgresql.sql` - 定时任务脚本
- ✅ `sql/ry_config_20250224_postgresql.sql` - 配置中心脚本

### 3. 配置文件
- ✅ 创建了 PostgreSQL 配置示例：`ruoyi-modules/ruoyi-system/src/main/resources/application-postgresql.yml`
- ✅ 创建了 Docker Compose 配置：`docker/docker-compose-postgres.yml`
- ✅ 创建了 PostgreSQL 服务器配置：`docker/postgres/conf/postgresql.conf`
- ✅ 创建了初始化脚本：`docker/postgres/init/00_init.sh`

---

## 📋 部署步骤

### 方式一：使用 Docker Compose（推荐）

#### 步骤 1：复制 SQL 文件到初始化目录
```bash
# 进入项目根目录
cd /Users/longhao/Projects/Java/RuoYi-Cloud

# 复制转换后的 SQL 文件
cp sql/ry_20250523_postgresql.sql docker/postgres/init/01_ry_20250523_postgresql.sql
cp sql/quartz_postgresql.sql docker/postgres/init/02_quartz_postgresql.sql
cp sql/ry_config_20250224_postgresql.sql docker/postgres/init/03_ry_config_20250224_postgresql.sql
```

#### 步骤 2：启动 PostgreSQL 容器
```bash
cd docker
docker-compose -f docker-compose-postgres.yml up -d
```

#### 步骤 3：查看日志确认启动成功
```bash
docker-compose -f docker-compose-postgres.yml logs -f ruoyi-postgres
```

#### 步骤 4：验证数据库
```bash
# 连接到数据库
docker exec -it ruoyi-postgres psql -U postgres -d ry_cloud

# 查看所有表
\dt

# 查看表数量
SELECT count(*) FROM information_schema.tables WHERE table_schema = 'public';

# 退出
\q
```

### 方式二：手动安装 PostgreSQL

#### 步骤 1：安装 PostgreSQL 15
```bash
# macOS
brew install postgresql@15
brew services start postgresql@15

# 或者下载安装包
# https://www.postgresql.org/download/macosx/
```

#### 步骤 2：创建数据库
```bash
# 切换到 postgres 用户（Linux）或直接执行（macOS）
createdb -U postgres ry_cloud
```

#### 步骤 3：导入 SQL 脚本
```bash
cd /Users/longhao/Projects/Java/RuoYi-Cloud/sql

# 导入主数据库脚本
psql -U postgres -d ry_cloud -f ry_20250523_postgresql.sql

# 导入定时任务脚本
psql -U postgres -d ry_cloud -f quartz_postgresql.sql

# 导入配置中心脚本（如果使用）
psql -U postgres -d ry_cloud -f ry_config_20250224_postgresql.sql
```

---

## 🔧 配置 Nacos

### 修改数据源配置

登录 Nacos 控制台（默认：http://localhost:8848/nacos）

#### 1. 修改 `ruoyi-system-dev.yml`

在配置管理中找到 `ruoyi-system-dev.yml`，修改数据源配置：

```yaml
spring:
  datasource:
    druid:
      stat-view-servlet:
        enabled: true
        loginUsername: admin
        loginPassword: 123456
    dynamic:
      druid:
        initial-size: 5
        min-idle: 5
        maxActive: 20
        maxWait: 60000
        timeBetweenEvictionRunsMillis: 60000
        minEvictableIdleTimeMillis: 300000
        validationQuery: SELECT 1
        testWhileIdle: true
        testOnBorrow: false
        testOnReturn: false
      # 主库数据源
      master:
        driver-class-name: org.postgresql.Driver
        url: jdbc:postgresql://localhost:5432/ry_cloud?currentSchema=public
        username: postgres
        password: password
      # 从库（如果不使用，设置为 false）
      slave:
        enabled: false

mybatis-plus:
  configuration:
    map-underscore-to-camel-case: true
  global-config:
    db-config:
      id-type: AUTO
      db-type: POSTGRE_SQL
```

#### 2. 修改其他模块配置

对以下配置文件做同样的修改：
- `ruoyi-gen-dev.yml`
- `ruoyi-job-dev.yml`

---

## 🔍 需要手动检查的内容

### 1. MyBatis XML 文件

检查以下位置的 Mapper XML 文件：
- `ruoyi-modules/ruoyi-system/src/main/resources/mapper/**/*.xml`
- `ruoyi-modules/ruoyi-gen/src/main/resources/mapper/**/*.xml`
- `ruoyi-modules/ruoyi-job/src/main/resources/mapper/**/*.xml`

#### 需要修改的 SQL 语法：

**日期函数：**
```xml
<!-- MySQL -->
<if test="params.beginTime != null">
    AND DATE_FORMAT(create_time,'%Y%m%d') >= DATE_FORMAT(#{params.beginTime},'%Y%m%d')
</if>

<!-- PostgreSQL -->
<if test="params.beginTime != null">
    AND TO_CHAR(create_time,'YYYYMMDD') >= TO_CHAR(CAST(#{params.beginTime} AS TIMESTAMP),'YYYYMMDD')
</if>
```

**字符串查找：**
```xml
<!-- MySQL -->
FIND_IN_SET(#{roleId}, roles)

<!-- PostgreSQL -->
#{roleId}::TEXT = ANY(STRING_TO_ARRAY(roles, ','))
```

**IFNULL：**
```xml
<!-- MySQL -->
IFNULL(column, 'default')

<!-- PostgreSQL -->
COALESCE(column, 'default')
```

### 2. Java 代码中的数据库特定代码

搜索项目中是否有硬编码的 MySQL 函数或语法：
```bash
cd /Users/longhao/Projects/Java/RuoYi-Cloud

# 搜索可能需要修改的 MySQL 特定函数
grep -r "FIND_IN_SET" --include="*.java" --include="*.xml" .
grep -r "DATE_FORMAT" --include="*.java" --include="*.xml" .
grep -r "IFNULL" --include="*.java" --include="*.xml" .
```

---

## 🧪 测试

### 1. 编译项目
```bash
cd /Users/longhao/Projects/Java/RuoYi-Cloud
mvn clean install -DskipTests
```

### 2. 启动服务

按以下顺序启动：
1. Nacos (8848)
2. Redis
3. PostgreSQL (5432)
4. ruoyi-auth (9200)
5. ruoyi-gateway (8080)
6. ruoyi-modules-system (9201)

### 3. 验证功能

访问 http://localhost/
- 登录功能
- 用户管理 CRUD
- 角色管理
- 菜单管理
- 字典管理
- 日志查询

---

## 📊 性能优化建议

### PostgreSQL 配置优化

根据服务器配置调整 `docker/postgres/conf/postgresql.conf`：

```conf
# 4GB 内存服务器建议配置
shared_buffers = 1GB
effective_cache_size = 3GB
maintenance_work_mem = 256MB
work_mem = 10MB

# 8GB 内存服务器建议配置
shared_buffers = 2GB
effective_cache_size = 6GB
maintenance_work_mem = 512MB
work_mem = 20MB
```

### 索引优化

```sql
-- 查看缺少索引的查询
SELECT schemaname, tablename, attname, n_distinct, correlation
FROM pg_stats
WHERE schemaname = 'public'
  AND n_distinct > 100
ORDER BY abs(correlation) DESC;

-- 创建索引示例
CREATE INDEX idx_sys_user_username ON sys_user(user_name);
CREATE INDEX idx_sys_user_dept ON sys_user(dept_id);
```

---

## ❓ 常见问题

### Q1: 连接超时
**问题**: `Connection refused` 或 `Connection timeout`

**解决方案**:
```bash
# 检查 PostgreSQL 是否启动
docker ps | grep postgres

# 查看日志
docker logs ruoyi-postgres

# 检查端口
netstat -an | grep 5432
```

### Q2: 认证失败
**问题**: `password authentication failed`

**解决方案**:
```bash
# 检查密码是否正确
docker exec -it ruoyi-postgres env | grep POSTGRES_PASSWORD

# 重置密码
docker exec -it ruoyi-postgres psql -U postgres -c "ALTER USER postgres WITH PASSWORD 'newpassword';"
```

### Q3: SQL 语法错误
**问题**: 运行时出现 SQL 语法错误

**解决方案**:
1. 检查 Mapper XML 文件中的 SQL 语句
2. 使用 PostgreSQL 客户端测试 SQL
3. 查看详细错误日志

### Q4: 自增主键不同步
**问题**: 插入数据时提示主键冲突

**解决方案**:
```sql
-- 同步序列
SELECT setval('sys_user_user_id_seq', (SELECT MAX(user_id) FROM sys_user));
SELECT setval('sys_role_role_id_seq', (SELECT MAX(role_id) FROM sys_role));
-- 对所有表执行类似操作
```

---

## 📝 检查清单

在部署前请确认：

- [ ] 所有模块的 pom.xml 已更新 PostgreSQL 驱动
- [ ] PostgreSQL 数据库已创建并导入数据
- [ ] Nacos 配置已更新为 PostgreSQL 连接信息
- [ ] MyBatis XML 中的 MySQL 特定语法已修改
- [ ] 代码中的数据库特定函数已替换
- [ ] 项目可以正常编译
- [ ] 能够正常登录系统
- [ ] CRUD 功能正常
- [ ] 分页查询正常
- [ ] 定时任务正常

---

## 🔄 回滚方案

如果迁移出现问题，可以快速回滚到 MySQL：

1. 停止所有服务
2. 修改 pom.xml，恢复 MySQL 驱动
3. 修改 Nacos 配置，恢复 MySQL 数据源
4. 重新编译并启动服务

---

## 📧 支持

如果遇到问题，请查看：
1. 项目日志
2. PostgreSQL 日志：`docker logs ruoyi-postgres`
3. 参考文档：`POSTGRESQL_MIGRATION_GUIDE.md`

---

**祝部署顺利！** 🚀

