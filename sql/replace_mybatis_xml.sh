#!/bin/bash
# 批量替换 MyBatis XML 文件中的 MySQL 特定函数为 PostgreSQL 兼容函数

echo "======================================"
echo "开始替换 MyBatis XML 中的 MySQL 函数"
echo "======================================"

# 设置项目根目录
PROJECT_DIR="/Users/longhao/Projects/Java/RuoYi-Cloud"

# 备份原文件
echo "创建备份..."
BACKUP_DIR="$PROJECT_DIR/mybatis_xml_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

# 查找所有 Mapper XML 文件并备份
find "$PROJECT_DIR/ruoyi-modules" -name "*.xml" -path "*/mapper/*" -exec cp --parents {} "$BACKUP_DIR" \; 2>/dev/null || \
find "$PROJECT_DIR/ruoyi-modules" -name "*.xml" -path "*/mapper/*" | while read file; do
    mkdir -p "$BACKUP_DIR/$(dirname "$file")"
    cp "$file" "$BACKUP_DIR/$file"
done

echo "备份完成：$BACKUP_DIR"
echo ""

# 统计需要修改的文件
echo "扫描需要修改的文件..."
FILES_WITH_SYSDATE=$(grep -rl "sysdate()" --include="*.xml" "$PROJECT_DIR/ruoyi-modules" 2>/dev/null || echo "")

if [ -z "$FILES_WITH_SYSDATE" ]; then
    echo "✅ 没有发现需要修改的 sysdate() 函数"
else
    echo "发现以下文件包含 sysdate():"
    echo "$FILES_WITH_SYSDATE"
    echo ""

    # 替换 sysdate() 为 CURRENT_TIMESTAMP
    echo "开始替换..."
    echo "$FILES_WITH_SYSDATE" | while read file; do
        if [ -f "$file" ]; then
            echo "  处理: $file"
            # macOS 使用 sed -i '' , Linux 使用 sed -i
            sed -i '' 's/sysdate()/CURRENT_TIMESTAMP/g' "$file" 2>/dev/null || \
            sed -i 's/sysdate()/CURRENT_TIMESTAMP/g' "$file"
        fi
    done

    echo ""
    echo "✅ 替换完成!"
fi

echo ""
echo "======================================"
echo "检查其他可能需要修改的 SQL 语法"
echo "======================================"

# 检查 DATE_FORMAT
echo ""
echo "检查 DATE_FORMAT..."
DATE_FORMAT_FILES=$(grep -rl "DATE_FORMAT" --include="*.xml" "$PROJECT_DIR/ruoyi-modules" 2>/dev/null || echo "")
if [ -z "$DATE_FORMAT_FILES" ]; then
    echo "✅ 未发现 DATE_FORMAT 函数"
else
    echo "⚠️  发现以下文件使用 DATE_FORMAT (需要手动改为 TO_CHAR):"
    echo "$DATE_FORMAT_FILES"
fi

# 检查 FIND_IN_SET
echo ""
echo "检查 FIND_IN_SET..."
FIND_IN_SET_FILES=$(grep -rl "FIND_IN_SET" --include="*.xml" "$PROJECT_DIR/ruoyi-modules" 2>/dev/null || echo "")
if [ -z "$FIND_IN_SET_FILES" ]; then
    echo "✅ 未发现 FIND_IN_SET 函数"
else
    echo "⚠️  发现以下文件使用 FIND_IN_SET (需要手动改为 = ANY(STRING_TO_ARRAY(...))):"
    echo "$FIND_IN_SET_FILES"
fi

# 检查 IFNULL
echo ""
echo "检查 IFNULL..."
IFNULL_FILES=$(grep -rl "IFNULL" --include="*.xml" "$PROJECT_DIR/ruoyi-modules" 2>/dev/null || echo "")
if [ -z "$IFNULL_FILES" ]; then
    echo "✅ 未发现 IFNULL 函数"
else
    echo "⚠️  发现以下文件使用 IFNULL (需要手动改为 COALESCE):"
    echo "$IFNULL_FILES"
fi

# 检查 CONCAT_WS
echo ""
echo "检查 CONCAT_WS..."
CONCAT_WS_FILES=$(grep -rl "CONCAT_WS" --include="*.xml" "$PROJECT_DIR/ruoyi-modules" 2>/dev/null || echo "")
if [ -z "$CONCAT_WS_FILES" ]; then
    echo "✅ 未发现 CONCAT_WS 函数"
else
    echo "⚠️  发现以下文件使用 CONCAT_WS (需要手动检查):"
    echo "$CONCAT_WS_FILES"
fi

echo ""
echo "======================================"
echo "替换完成统计"
echo "======================================"
echo "备份位置: $BACKUP_DIR"
echo "修改的函数:"
echo "  - sysdate() → CURRENT_TIMESTAMP"
echo ""
echo "建议: 请验证修改后的文件，确认 SQL 语法正确"
echo "======================================"

