#!/bin/bash
# 创建短期记忆文件

DATE=$(date +%Y-%m-%d)
FILE="memory/short-term/inbox/$DATE.md"

if [ -f "$FILE" ]; then
  echo "📝 短期记忆文件已存在: $FILE"
  exit 0
fi

cat > "$FILE" << EOF
# 短期记忆 - $DATE

## 待处理
- [ ] 

## 临时笔记


## 待确认


## 参考链接


---
**创建**: $DATE
**状态**: inbox
**过期**: $(date -v+30d +%Y-%m-%d 2>/dev/null || date -d "+30 days" +%Y-%m-%d)
EOF

echo "✅ 创建短期记忆: $FILE"
