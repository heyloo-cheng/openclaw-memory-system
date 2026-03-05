#!/bin/bash
# 每周审查脚本 - 审查短期记忆

echo "════════════════════════════════════════════════════════"
echo "           📋 每周短期记忆审查"
echo "════════════════════════════════════════════════════════"
echo ""

# 1. 收件箱统计
echo "📥 收件箱 (inbox):"
INBOX_COUNT=$(find memory/short-term/inbox/ -name "*.md" 2>/dev/null | wc -l)
echo "   文件数: $INBOX_COUNT"
if [ $INBOX_COUNT -gt 0 ]; then
  echo "   最近 7 天:"
  find memory/short-term/inbox/ -name "*.md" -mtime -7 -exec ls -lh {} \; | \
    awk '{print "     -", $9, "(" $5 ")"}'
fi

echo ""

# 2. 处理中统计
echo "🔄 处理中 (processing):"
PROC_COUNT=$(find memory/short-term/processing/ -name "*.md" 2>/dev/null | wc -l)
echo "   文件数: $PROC_COUNT"
if [ $PROC_COUNT -gt 0 ]; then
  find memory/short-term/processing/ -name "*.md" -exec ls -lh {} \; | \
    awk '{print "     -", $9, "(" $5 ")"}'
fi

echo ""

# 3. 归档区统计
echo "📦 归档区 (archive):"
ARCH_COUNT=$(find memory/short-term/archive/ -name "*.md" 2>/dev/null | wc -l)
echo "   文件数: $ARCH_COUNT"
if [ $ARCH_COUNT -gt 0 ]; then
  find memory/short-term/archive/ -name "*.md" -exec ls -lh {} \; | \
    awk '{print "     -", $9, "(" $5 ")"}'
fi

echo ""

# 4. 即将过期文件
echo "⏰ 即将过期 (>21天):"
EXPIRE_COUNT=$(find memory/short-term/inbox/ -name "*.md" -mtime +21 2>/dev/null | wc -l)
if [ $EXPIRE_COUNT -gt 0 ]; then
  find memory/short-term/inbox/ -name "*.md" -mtime +21 -exec ls -lh {} \; | \
    awk '{print "     ⚠️ ", $9, "(" $5 ")"}'
else
  echo "   无即将过期文件"
fi

echo ""
echo "════════════════════════════════════════════════════════"
echo ""

# 5. 建议操作
echo "💡 建议操作:"
echo ""
echo "   1️⃣  审查 inbox 中的文件"
echo "      cd memory/short-term/inbox && ls -lt"
echo ""
echo "   2️⃣  将有价值的内容移到 processing"
echo "      mv memory/short-term/inbox/YYYY-MM-DD.md \\"
echo "         memory/short-term/processing/topic-name.md"
echo ""
echo "   3️⃣  删除无用内容"
echo "      rm memory/short-term/inbox/YYYY-MM-DD.md"
echo ""
echo "   4️⃣  更新标签和优先级"
echo "      vim memory/short-term/processing/topic-name.md"
echo ""

# 6. 交互式审查 (可选)
read -p "是否开始交互式审查? (y/n): " choice
if [ "$choice" = "y" ] || [ "$choice" = "Y" ]; then
  echo ""
  echo "开始交互式审查..."
  echo ""
  
  for file in memory/short-term/inbox/*.md; do
    if [ -f "$file" ]; then
      echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
      echo "📄 文件: $file"
      echo ""
      head -20 "$file"
      echo ""
      echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
      echo ""
      echo "操作选项:"
      echo "  p - 移动到 processing/"
      echo "  d - 删除"
      echo "  s - 跳过"
      echo "  q - 退出审查"
      echo ""
      read -p "选择操作: " action
      
      case $action in
        p|P)
          read -p "输入新文件名 (不含路径): " newname
          mv "$file" "memory/short-term/processing/$newname"
          echo "✅ 已移动到 processing/$newname"
          ;;
        d|D)
          rm "$file"
          echo "🗑️  已删除"
          ;;
        q|Q)
          echo "退出审查"
          break
          ;;
        *)
          echo "⏭️  跳过"
          ;;
      esac
      echo ""
    fi
  done
fi

echo ""
echo "✅ 审查完成"
