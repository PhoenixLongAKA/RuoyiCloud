# PostgreSQL 迁移指南

## 概述

本指南将帮助你将 RuoYi-Cloud 项目从 MySQL 迁移到 PostgreSQL。

---

## 第一步：修改 POM 依赖

### 1. 修改 ruoyi-modules-system 的 pom.xml

需要替换 MySQL 驱动为 PostgreSQL 驱动。

**文件位置**: `/ruoyi-modules/ruoyi-system/pom.xml`

**修改内容**:
```xml
<!-- 删除或注释掉 MySQL Connector -->
<!--
<dependency>
    <groupId>com.mysql</groupId>
    <artifactId>mysql-connector-j</artifactId>
</dependency>
-->

<!-- 添加 PostgreSQL Connector -->
<dependency>
    <groupId>org.postgresql</groupId>
    <artifactId>postgresql</artifactId>
    <scope>runtime</scope>
</dependency>
```

### 2. 修改其他使用数据库的模块

如果其他模块也使用数据库（如 ruoyi-gen, ruoyi-job 等），也需要同样修改它们的 pom.xml。

---

## 第二步：修改数据源配置

### 1. Nacos 配置中心

需要修改 Nacos 中的数据源配置。通常在配置文件：
- `ruoyi-system-dev.yml` (开发环境)
- `ruoyi-system-prod.yml` (生产环境)
- `application-dev.yml` (共享配置)

**MySQL 配置（原来的）**:
```yaml
spring:
  datasource:
    druid:
      master:
        url: jdbc:mysql://localhost:3306/ry-cloud?useUnicode=true&characterEncoding=utf8&zeroDateTimeBehavior=convertToNull&useSSL=true&serverTimezone=GMT%2B8
        username: root
        password: password
        driver-class-name: com.mysql.cj.jdbc.Driver
```

**PostgreSQL 配置（修改后）**:
```yaml
spring:
  datasource:
    druid:
      master:
        url: jdbc:postgresql://localhost:5432/ry_cloud
        username: postgres
        password: password
        driver-class-name: org.postgresql.Driver
      # 如果有从库配置，也需要修改
      slave:
        enabled: false  # 如果不使用从库，可以禁用
```

### 2. MyBatis 配置调整

在 Nacos 配置中，可能需要调整 MyBatis 配置：

```yaml
mybatis-plus:
  configuration:
    # PostgreSQL 使用双引号标识符
    map-underscore-to-camel-case: true
  global-config:
    db-config:
      # PostgreSQL 主键类型
      id-type: auto
```

---

## 第三步：SQL 脚本迁移

### 1. 创建 PostgreSQL 版本的 SQL 脚本

主要差异：
- **数据类型转换**
  - `bigint(20)` → `BIGINT`
  - `int(4)` → `INTEGER`
  - `varchar(30)` → `VARCHAR(30)`
  - `char(1)` → `CHAR(1)`
  - `datetime` → `TIMESTAMP`
  - `longtext` → `TEXT`
  - `tinyint` → `SMALLINT`

- **自增主键**
  - MySQL: `auto_increment`
  - PostgreSQL: `SERIAL` 或 `BIGSERIAL` 或使用 `GENERATED ALWAYS AS IDENTITY`

- **函数差异**
  - `sysdate()` → `CURRENT_TIMESTAMP` 或 `NOW()`
  - `now()` → `CURRENT_TIMESTAMP`
  - `CONCAT()` → `||` 或 `CONCAT()`
  - `IFNULL()` → `COALESCE()`
  - `DATE_FORMAT()` → `TO_CHAR()`

- **引擎和字符集**
  - MySQL: `engine=innodb`
  - PostgreSQL: 不需要指定引擎

- **注释语法**
  - MySQL: 在列定义中使用 `comment`
  - PostgreSQL: 使用 `COMMENT ON` 语句

### 2. SQL 脚本示例转换

**MySQL 原版**:
```sql
create table sys_dept (
  dept_id           bigint(20)      not null auto_increment    comment '部门id',
  parent_id         bigint(20)      default 0                  comment '父部门id',
  dept_name         varchar(30)     default ''                 comment '部门名称',
  create_time       datetime                                   comment '创建时间',
  primary key (dept_id)
) engine=innodb comment = '部门表';
```

**PostgreSQL 版本**:
```sql
CREATE TABLE sys_dept (
  dept_id           BIGSERIAL       NOT NULL,
  parent_id         BIGINT          DEFAULT 0,
  dept_name         VARCHAR(30)     DEFAULT '',
  create_time       TIMESTAMP,
  PRIMARY KEY (dept_id)
);

COMMENT ON TABLE sys_dept IS '部门表';
COMMENT ON COLUMN sys_dept.dept_id IS '部门id';
COMMENT ON COLUMN sys_dept.parent_id IS '父部门id';
COMMENT ON COLUMN sys_dept.dept_name IS '部门名称';
COMMENT ON COLUMN sys_dept.create_time IS '创建时间';
```

---

## 第四步：修改 MyBatis XML 文件

需要检查并修改 Mapper XML 文件中的 SQL 语句。

### 常见需要修改的地方：

1. **日期函数**
```xml
<!-- MySQL -->
<if test="params.beginTime != null and params.beginTime != ''">
    AND date_format(create_time,'%y%m%d') &gt;= date_format(#{params.beginTime},'%y%m%d')
</if>

<!-- PostgreSQL -->
<if test="params.beginTime != null and params.beginTime != ''">
    AND TO_CHAR(create_time,'YYMMDD') &gt;= TO_CHAR(#{params.beginTime}::TIMESTAMP,'YYMMDD')
</if>
```

2. **字符串连接**
```xml
<!-- MySQL -->
CONCAT('%', #{userName}, '%')

<!-- PostgreSQL (两种方式都可以) -->
'%' || #{userName} || '%'
或
CONCAT('%', #{userName}, '%')
```

3. **LIMIT 分页**
PostgreSQL 和 MySQL 语法相同，但注意：
```sql
-- 两者都支持
LIMIT #{pageSize} OFFSET #{offset}
```

4. **递归查询（如果有）**
```sql
-- MySQL 使用
WITH RECURSIVE ...

-- PostgreSQL 也支持，但语法可能略有不同
```

5. **查找字符串**
```sql
-- MySQL
FIND_IN_SET(value, list)

-- PostgreSQL
value = ANY(STRING_TO_ARRAY(list, ','))
```

---

## 第五步：Docker 配置修改（如果使用）

### docker-compose.yml

```yaml
services:
  # 删除或注释 MySQL 服务
  # ruoyi-mysql: ...

  # 添加 PostgreSQL 服务
  ruoyi-postgres:
    container_name: ruoyi-postgres
    image: postgres:15
    build:
      context: ./postgres
    environment:
      POSTGRES_DB: ry_cloud
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: password
    ports:
      - "5432:5432"
    volumes:
      - ./postgres/data:/var/lib/postgresql/data
      - ./postgres/init:/docker-entrypoint-initdb.d
    command:
      - "postgres"
      - "-c"
      - "max_connections=200"
```

---

## 第六步：代码调整

### 1. 分页插件配置

如果使用 MyBatis-Plus，需要配置 PostgreSQL 方言：

```java
@Configuration
public class MybatisPlusConfig {
    
    @Bean
    public MybatisPlusInterceptor mybatisPlusInterceptor() {
        MybatisPlusInterceptor interceptor = new MybatisPlusInterceptor();
        
        // PostgreSQL 分页插件
        PaginationInnerInterceptor paginationInterceptor = 
            new PaginationInnerInterceptor(DbType.POSTGRE_SQL);
        
        interceptor.addInnerInterceptor(paginationInterceptor);
        return interceptor;
    }
}
```

### 2. 主键生成策略

检查实体类的主键注解：

```java
@TableId(value = "user_id", type = IdType.AUTO)
private Long userId;
```

确保使用 `IdType.AUTO` 以支持 PostgreSQL 的 SERIAL 类型。

### 3. SQL 方言相关代码

搜索项目中是否有硬编码的 MySQL 特定语法，如：
- `IFNULL`
- `DATE_FORMAT`
- `FIND_IN_SET`
- `CONCAT_WS`

需要改为 PostgreSQL 兼容的语法。

---

## 第七步：数据迁移

### 方法 1：使用工具迁移

可以使用以下工具：
- **pgLoader**: 专门用于从 MySQL 迁移到 PostgreSQL
- **DBeaver**: 可视化数据迁移
- **Navicat**: 支持数据库之间的数据传输

### 方法 2：导出导入

1. 从 MySQL 导出数据（CSV 格式）
2. 使用 PostgreSQL 的 `COPY` 命令导入

```bash
# PostgreSQL 导入示例
COPY sys_user FROM '/path/to/sys_user.csv' 
WITH (FORMAT csv, HEADER true);
```

---

## 第八步：测试验证

### 1. 单元测试
运行所有单元测试，确保数据访问层正常工作。

### 2. 功能测试
- 用户登录
- CRUD 操作
- 分页查询
- 复杂查询
- 事务处理

### 3. 性能测试
PostgreSQL 和 MySQL 在某些查询上性能特征不同，需要验证。

---

## 常见问题

### Q1: PostgreSQL 字符串比较区分大小写
**解决方案**: 使用 `ILIKE` 代替 `LIKE`，或者使用 `LOWER()` 函数

```sql
-- 不区分大小写
WHERE user_name ILIKE '%admin%'
-- 或
WHERE LOWER(user_name) LIKE LOWER('%admin%')
```

### Q2: 自增序列同步问题
如果手动插入了ID，需要同步序列：
```sql
SELECT setval('sys_user_user_id_seq', 
  (SELECT MAX(user_id) FROM sys_user));
```

### Q3: 布尔类型处理
PostgreSQL 有真正的 BOOLEAN 类型，但若沿用 CHAR(1) ('0'/'1') 也可以。

### Q4: GROUP BY 严格模式
PostgreSQL 的 GROUP BY 比 MySQL 更严格，SELECT 的列必须在 GROUP BY 中或是聚合函数。

---

## 检查清单

- [ ] 修改所有模块的 pom.xml，替换数据库驱动
- [ ] 修改 Nacos 配置中心的数据源配置
- [ ] 转换所有 SQL 脚本（建表、初始数据）
- [ ] 检查并修改 MyBatis XML 中的 SQL 语句
- [ ] 修改分页插件配置为 PostgreSQL
- [ ] 修改 Docker 配置（如果使用）
- [ ] 迁移数据
- [ ] 运行测试验证
- [ ] 检查日志，确认无 SQL 错误

---

## 推荐的迁移顺序

1. ✅ 先在开发环境进行迁移测试
2. ✅ 使用测试数据验证功能
3. ✅ 完整测试所有功能模块
4. ✅ 准备回滚方案
5. ✅ 生产环境迁移

---

## 自动化工具

我可以帮你创建：
1. PostgreSQL 版本的完整 SQL 脚本
2. SQL 转换脚本
3. 配置文件模板
4. 迁移检查脚本

需要哪个，请告诉我！

