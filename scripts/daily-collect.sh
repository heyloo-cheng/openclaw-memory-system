#!/bin/bash
# 每日收集脚本 - 创建今日短期记忆收件箱

DATE=$(date +%Y-%m-%d)
TIME=$(date +%H:%M)
INBOX="memory/short-term/inbox/$DATE.md"

# 确保目录存在
mkdir -p memory/short-term/inbox

# 如果文件已存在，不覆盖
if [ -f "$INBOX" ]; then
  echo "📝 今日收件箱已存在: $INBOX"
  exit 0
fi

# 计算过期日期 (30天后)
if [[ "$OSTYPE" == "darwin"* ]]; then
  # macOS
  EXPIRE=$(date -v+30d +%Y-%m-%d)
else
  # Linux
  EXPIRE=$(date -d "+30 days" +%Y-%m-%d)
fi

# 创建收件箱文件
cat > "$INBOX" << EOF
# 短期记忆 - $DATE

## 元数据
- **创建**: $DATE $TIME
- **状态**: inbox
- **过期**: $EXPIRE (30天后)
- **标签**: 

## 快速笔记


## 临时想法


## 待确认


## 参考链接


## 相关文件


---
**提示**: 
- 使用 \`note "内容"\` 快速添加笔记
- 每周日审查并移动到 processing/
- 30天后自动清理
EOF

echo "✅ 创建今日收件箱: $INBOX"
echo ""
echo "💡 快速添加笔记:"
echo "   note \"你的笔记内容\""
echo ""
echo "📖 查看收件箱:"
echo "   inbox"
