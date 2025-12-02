#!/bin/bash
# PostgreSQL 数据库初始化脚本
# 此脚本会在容器首次启动时自动执行

set -e

echo "======================================"
echo "开始初始化 RuoYi-Cloud PostgreSQL 数据库"
echo "======================================"

# 等待 PostgreSQL 完全启动
sleep 5

echo "当前数据库: $POSTGRES_DB"
echo "当前用户: $POSTGRES_USER"

# 创建扩展（如果需要）
echo "创建必要的扩展..."
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    -- 创建 UUID 扩展（如果需要）
    CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

    -- 创建 pg_trgm 扩展（用于模糊搜索）
    CREATE EXTENSION IF NOT EXISTS pg_trgm;

    -- 显示当前扩展
    SELECT extname, extversion FROM pg_extension;
EOSQL

echo "======================================"
echo "扩展创建完成"
echo "======================================"

# SQL 文件会按字母顺序自动执行
# 确保文件命名如: 01_ry_20250523_postgresql.sql, 02_quartz_postgresql.sql 等

echo "======================================"
echo "初始化完成！"
echo "======================================"

