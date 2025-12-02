#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MySQL to PostgreSQL SQL 转换脚本
用于将 RuoYi-Cloud 的 MySQL 建表语句转换为 PostgreSQL 格式
"""

import re
import sys

def convert_mysql_to_postgresql(mysql_sql):
    """
    将 MySQL SQL 转换为 PostgreSQL SQL
    """
    postgresql_sql = mysql_sql

    # 1. 移除 SET NAMES
    postgresql_sql = re.sub(r'SET NAMES.*?;', '', postgresql_sql, flags=re.IGNORECASE)

    # 2. 转换数据类型
    # bigint(20) -> BIGINT
    postgresql_sql = re.sub(r'\bbigint\(\d+\)', 'BIGINT', postgresql_sql, flags=re.IGNORECASE)

    # int(n) -> INTEGER
    postgresql_sql = re.sub(r'\bint\(\d+\)', 'INTEGER', postgresql_sql, flags=re.IGNORECASE)

    # tinyint -> SMALLINT
    postgresql_sql = re.sub(r'\btinyint\b', 'SMALLINT', postgresql_sql, flags=re.IGNORECASE)

    # datetime -> TIMESTAMP
    postgresql_sql = re.sub(r'\bdatetime\b', 'TIMESTAMP', postgresql_sql, flags=re.IGNORECASE)

    # longtext -> TEXT
    postgresql_sql = re.sub(r'\blongtext\b', 'TEXT', postgresql_sql, flags=re.IGNORECASE)

    # mediumtext -> TEXT
    postgresql_sql = re.sub(r'\bmediumtext\b', 'TEXT', postgresql_sql, flags=re.IGNORECASE)

    # 3. 转换 auto_increment 为 SERIAL/BIGSERIAL
    # 先处理 bigint ... auto_increment
    postgresql_sql = re.sub(
        r'(\w+)\s+BIGINT\s+not null\s+auto_increment',
        r'\1           BIGSERIAL       NOT NULL',
        postgresql_sql,
        flags=re.IGNORECASE
    )

    # 处理 int ... auto_increment
    postgresql_sql = re.sub(
        r'(\w+)\s+INTEGER\s+not null\s+auto_increment',
        r'\1           SERIAL          NOT NULL',
        postgresql_sql,
        flags=re.IGNORECASE
    )

    # 4. 转换函数
    # sysdate() -> CURRENT_TIMESTAMP
    postgresql_sql = re.sub(r'\bsysdate\(\)', 'CURRENT_TIMESTAMP', postgresql_sql, flags=re.IGNORECASE)

    # now() -> CURRENT_TIMESTAMP
    postgresql_sql = re.sub(r'\bnow\(\)', 'CURRENT_TIMESTAMP', postgresql_sql, flags=re.IGNORECASE)

    # 5. 移除 engine 和字符集设置
    postgresql_sql = re.sub(r'\s*engine\s*=\s*innodb', '', postgresql_sql, flags=re.IGNORECASE)
    postgresql_sql = re.sub(r'\s*default\s+charset\s*=\s*\w+', '', postgresql_sql, flags=re.IGNORECASE)
    postgresql_sql = re.sub(r'\s*character\s+set\s*=\s*\w+', '', postgresql_sql, flags=re.IGNORECASE)
    postgresql_sql = re.sub(r'\s*collate\s*=\s*\w+', '', postgresql_sql, flags=re.IGNORECASE)

    # 6. 转换表注释语法
    # ) comment = '表注释'; -> );
    # 然后添加 COMMENT ON TABLE
    def replace_table_comment(match):
        table_pattern = r'create\s+table\s+(\w+)'
        table_match = re.search(table_pattern, match.group(0), flags=re.IGNORECASE)
        if table_match:
            table_name = table_match.group(1)
            comment = match.group(1)
            return f");\n\nCOMMENT ON TABLE {table_name} IS '{comment}';"
        return ");"

    postgresql_sql = re.sub(
        r'\)\s*comment\s*=\s*[\'"]([^\'"]+)[\'"]',
        replace_table_comment,
        postgresql_sql,
        flags=re.IGNORECASE
    )

    # 7. 转换列注释语法
    # 提取列注释并生成 COMMENT ON COLUMN 语句
    # 这部分比较复杂，需要解析整个 CREATE TABLE 语句

    def process_create_table(match):
        full_statement = match.group(0)
        table_name_match = re.search(r'create\s+table\s+(\w+)', full_statement, flags=re.IGNORECASE)
        if not table_name_match:
            return full_statement

        table_name = table_name_match.group(1)

        # 提取所有列定义
        column_comments = []

        # 查找列定义中的注释
        column_pattern = r'(\w+)\s+[^\n]+?comment\s+[\'"]([^\'"]+)[\'"]'
        for col_match in re.finditer(column_pattern, full_statement, flags=re.IGNORECASE):
            column_name = col_match.group(1)
            comment = col_match.group(2)
            # 过滤掉主键等关键字
            if column_name.upper() not in ['PRIMARY', 'KEY', 'INDEX', 'UNIQUE', 'CONSTRAINT']:
                column_comments.append(f"COMMENT ON COLUMN {table_name}.{column_name} IS '{comment}';")

        # 移除列定义中的 comment 子句
        processed = re.sub(
            r'\s+comment\s+[\'"][^\'"]+[\'"]',
            '',
            full_statement,
            flags=re.IGNORECASE
        )

        # 添加列注释
        if column_comments:
            processed += '\n\n' + '\n'.join(column_comments)

        return processed

    # 处理每个 CREATE TABLE 语句
    postgresql_sql = re.sub(
        r'create\s+table\s+\w+\s*\([^;]+;',
        process_create_table,
        postgresql_sql,
        flags=re.IGNORECASE | re.DOTALL
    )

    # 8. 统一关键字大小写（可选）
    # postgresql_sql = re.sub(r'\bcreate table\b', 'CREATE TABLE', postgresql_sql, flags=re.IGNORECASE)
    # postgresql_sql = re.sub(r'\bprimary key\b', 'PRIMARY KEY', postgresql_sql, flags=re.IGNORECASE)

    # 9. 清理多余的空行
    postgresql_sql = re.sub(r'\n{3,}', '\n\n', postgresql_sql)

    return postgresql_sql


def main():
    if len(sys.argv) < 2:
        print("Usage: python convert_sql.py <input_mysql_sql_file> [output_postgresql_sql_file]")
        print("Example: python convert_sql.py ry_20250523.sql ry_20250523_postgresql.sql")
        sys.exit(1)

    input_file = sys.argv[1]
    output_file = sys.argv[2] if len(sys.argv) > 2 else input_file.replace('.sql', '_postgresql.sql')

    try:
        # 读取 MySQL SQL 文件
        with open(input_file, 'r', encoding='utf-8') as f:
            mysql_sql = f.read()

        # 转换
        print(f"Converting {input_file} to PostgreSQL format...")
        postgresql_sql = convert_mysql_to_postgresql(mysql_sql)

        # 写入 PostgreSQL SQL 文件
        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(postgresql_sql)

        print(f"✅ Successfully converted to {output_file}")
        print(f"\n⚠️  Important: Please review the converted SQL file manually!")
        print(f"   - Check auto_increment columns")
        print(f"   - Check date/time functions")
        print(f"   - Check indexes and constraints")
        print(f"   - Check special MySQL functions (FIND_IN_SET, etc.)")

    except FileNotFoundError:
        print(f"❌ Error: File '{input_file}' not found!")
        sys.exit(1)
    except Exception as e:
        print(f"❌ Error: {str(e)}")
        sys.exit(1)


if __name__ == '__main__':
    main()

