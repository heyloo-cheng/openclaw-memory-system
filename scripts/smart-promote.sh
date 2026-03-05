#!/bin/bash
# 智能转移脚本 - 将短期记忆转移到长期记忆

SOURCE="$1"
AUTO_DETECT="${2:-yes}"

if [ -z "$SOURCE" ]; then
  echo "用法: $0 <source-file> [auto-detect|category]"
  echo ""
  echo "示例:"
  echo "  $0 memory/short-term/processing/cursor-research.md"
  echo "  $0 memory/short-term/processing/cursor-research.md facts"
  echo ""
  echo "类别: facts, decisions, lessons, projects"
  exit 1
fi

if [ ! -f "$SOURCE" ]; then
  echo "❌ 文件不存在: $SOURCE"
  exit 1
fi

echo "════════════════════════════════════════════════════════"
echo "           🚀 智能转移到长期记忆"
echo "════════════════════════════════════════════════════════"
echo ""
echo "源文件: $SOURCE"
echo ""

# 显示文件预览
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
head -20 "$SOURCE"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 自动检测类别
if [ "$AUTO_DETECT" = "yes" ]; then
  echo "🔍 自动检测类别..."
  
  if grep -qi "#fact\|事实\|发现\|核心事实" "$SOURCE"; then
    CATEGORY="facts"
    echo "   检测到: facts (事实)"
  elif grep -qi "#decision\|决策\|选择\|决定" "$SOURCE"; then
    CATEGORY="decisions"
    echo "   检测到: decisions (决策)"
  elif grep -qi "#lesson\|教训\|经验\|踩坑" "$SOURCE"; then
    CATEGORY="lessons"
    echo "   检测到: lessons (教训)"
  elif grep -qi "#project\|项目\|工程" "$SOURCE"; then
    CATEGORY="projects"
    echo "   检测到: projects (项目)"
  else
    echo "   ⚠️  无法自动检测类别"
    echo ""
    echo "请选择类别:"
    echo "  1 - facts (事实)"
    echo "  2 - decisions (决策)"
    echo "  3 - lessons (教训)"
    echo "  4 - projects (项目)"
    read -p "类别 (1-4): " choice
    
    case $choice in
      1) CATEGORY="facts" ;;
      2) CATEGORY="decisions" ;;
      3) CATEGORY="lessons" ;;
      4) CATEGORY="projects" ;;
      *) echo "❌ 无效类别"; exit 1 ;;
    esac
  fi
else
  CATEGORY="$2"
  if [[ ! "$CATEGORY" =~ ^(facts|decisions|lessons|projects)$ ]]; then
    echo "❌ 无效类别: $CATEGORY"
    echo "   有效类别: facts, decisions, lessons, projects"
    exit 1
  fi
fi

echo ""

# 确保目标目录存在
mkdir -p "memory/long-term/$CATEGORY"

# 生成目标文件名
BASENAME=$(basename "$SOURCE")
TARGET="memory/long-term/$CATEGORY/$BASENAME"

# 检查目标文件是否已存在
if [ -f "$TARGET" ]; then
  echo "⚠️  目标文件已存在: $TARGET"
  read -p "   覆盖? (y/n): " overwrite
  if [ "$overwrite" != "y" ] && [ "$overwrite" != "Y" ]; then
    echo "❌ 取消转移"
    exit 1
  fi
fi

# 移动文件
echo "📦 转移文件..."
mv "$SOURCE" "$TARGET"
echo "   ✅ $SOURCE"
echo "   → $TARGET"

echo ""

# 提取关键信息用于 LanceDB
echo "💾 准备存入 LanceDB..."
echo ""

# 提取标题和内容
TITLE=$(grep -m 1 "^# " "$TARGET" | sed 's/^# //')
CONTENT=$(head -50 "$TARGET" | grep -v "^#" | grep -v "^-" | grep -v "^\*\*" | tr '\n' ' ')

# 计算重要性
IMPORTANCE=0.7
if grep -qi "重要\|critical\|urgent" "$TARGET"; then
  IMPORTANCE=0.9
fi

echo "   标题: $TITLE"
echo "   类别: $CATEGORY"
echo "   重要性: $IMPORTANCE"
echo ""

# 生成 memory_store 命令
echo "💡 建议执行以下命令存入 LanceDB:"
echo ""
echo "memory_store({"
echo "  category: \"$CATEGORY\","
echo "  importance: $IMPORTANCE,"
echo "  text: \"$TITLE. $(echo $CONTENT | cut -c1-200)...\""
echo "})"

echo ""
echo "════════════════════════════════════════════════════════"
echo "✅ 转移完成"
echo ""
echo "📝 后续步骤:"
echo "   1. 在 OpenClaw 中执行上述 memory_store 命令"
echo "   2. 验证记忆已存入: memory_recall({query: \"$TITLE\"})"
echo "   3. 提交 git 变更: git add $TARGET && git commit"
