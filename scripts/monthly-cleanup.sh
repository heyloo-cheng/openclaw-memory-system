#!/bin/bash
# 每月整理脚本 - 清理和转移短期记忆

echo "════════════════════════════════════════════════════════"
echo "           🗂️  每月短期记忆整理"
echo "════════════════════════════════════════════════════════"
echo ""

# 1. 审查 processing 文件
echo "🔍 审查处理中的文件..."
echo ""

PROC_FILES=$(find memory/short-term/processing/ -name "*.md" 2>/dev/null)

if [ -z "$PROC_FILES" ]; then
  echo "   ✅ processing/ 目录为空"
else
  for file in $PROC_FILES; do
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "📄 文件: $file"
    echo ""
    head -30 "$file"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "操作选项:"
    echo "  l - 转移到长期记忆 (long-term/)"
    echo "  a - 移动到归档区 (archive/)"
    echo "  d - 删除"
    echo "  s - 跳过"
    echo "  q - 退出整理"
    echo ""
    read -p "选择操作: " choice
    
    case $choice in
      l|L)
        echo ""
        echo "选择类别:"
        echo "  1 - facts (事实)"
        echo "  2 - decisions (决策)"
        echo "  3 - lessons (教训)"
        echo "  4 - projects (项目)"
        read -p "类别 (1-4): " category
        
        case $category in
          1) CATEGORY="facts" ;;
          2) CATEGORY="decisions" ;;
          3) CATEGORY="lessons" ;;
          4) CATEGORY="projects" ;;
          *) echo "❌ 无效类别，跳过"; continue ;;
        esac
        
        TARGET="memory/long-term/$CATEGORY/$(basename $file)"
        mv "$file" "$TARGET"
        echo "✅ 已转移到 $TARGET"
        echo "💡 建议: 使用 memory_store 存入 LanceDB"
        ;;
        
      a|A)
        TARGET="memory/short-term/archive/$(basename $file)"
        mv "$file" "$TARGET"
        echo "📦 已移动到归档区"
        ;;
        
      d|D)
        rm "$file"
        echo "🗑️  已删除"
        ;;
        
      q|Q)
        echo "退出整理"
        break
        ;;
        
      *)
        echo "⏭️  跳过"
        ;;
    esac
    echo ""
  done
fi

echo ""

# 2. 清理过期文件
echo "🗑️  清理过期文件 (>90天)..."
echo ""

EXPIRED_INBOX=$(find memory/short-term/inbox/ -name "*.md" -mtime +90 2>/dev/null)
EXPIRED_ARCHIVE=$(find memory/short-term/archive/ -name "*.md" -mtime +90 2>/dev/null)

if [ -z "$EXPIRED_INBOX" ] && [ -z "$EXPIRED_ARCHIVE" ]; then
  echo "   ✅ 无过期文件"
else
  echo "   过期文件列表:"
  
  if [ -n "$EXPIRED_INBOX" ]; then
    echo "$EXPIRED_INBOX" | while read file; do
      echo "     - $file"
    done
  fi
  
  if [ -n "$EXPIRED_ARCHIVE" ]; then
    echo "$EXPIRED_ARCHIVE" | while read file; do
      echo "     - $file"
    done
  fi
  
  echo ""
  read -p "   确认删除这些文件? (y/n): " confirm
  
  if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
    find memory/short-term/inbox/ -name "*.md" -mtime +90 -delete
    find memory/short-term/archive/ -name "*.md" -mtime +90 -delete
    echo "   ✅ 已删除过期文件"
  else
    echo "   ⏭️  跳过删除"
  fi
fi

echo ""

# 3. 统计报告
echo "════════════════════════════════════════════════════════"
echo "           📊 整理报告"
echo "════════════════════════════════════════════════════════"
echo ""

INBOX_COUNT=$(find memory/short-term/inbox/ -name "*.md" 2>/dev/null | wc -l)
PROC_COUNT=$(find memory/short-term/processing/ -name "*.md" 2>/dev/null | wc -l)
ARCH_COUNT=$(find memory/short-term/archive/ -name "*.md" 2>/dev/null | wc -l)
LONG_COUNT=$(find memory/long-term/ -name "*.md" 2>/dev/null | wc -l)

echo "📥 收件箱: $INBOX_COUNT 个文件"
echo "🔄 处理中: $PROC_COUNT 个文件"
echo "📦 归档区: $ARCH_COUNT 个文件"
echo "💾 长期记忆: $LONG_COUNT 个文件"

echo ""
echo "════════════════════════════════════════════════════════"
echo ""
echo "✅ 整理完成"
echo ""
echo "💡 下一步:"
echo "   - 更新长期记忆中的相关内容"
echo "   - 使用 memory_store 存入 LanceDB"
echo "   - 提交 git 变更"
