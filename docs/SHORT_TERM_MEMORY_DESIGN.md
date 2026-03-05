# 短期记忆系统设计

## 概念

**短期记忆 (Short-Term Memory)** = 临时暂存区，用于：
1. 暂存待处理的信息
2. 定期审查和清理
3. 有价值的内容转移到长期记忆
4. 无用内容定期删除

## 目录结构

```
memory/
├── short-term/              # 短期记忆目录
│   ├── inbox/              # 收件箱 - 新信息暂存
│   ├── processing/         # 处理中 - 正在整理的信息
│   └── archive/            # 归档 - 待转移到长期记忆
├── long-term/              # 长期记忆目录
│   ├── facts/              # 事实信息
│   ├── decisions/          # 决策记录
│   ├── lessons/            # 经验教训
│   └── projects/           # 项目信息
└── YYYY-MM-DD.md           # 每日日志（保留）
```

## 工作流程

### 1. 信息收集阶段
```
新信息 → memory/short-term/inbox/YYYY-MM-DD.md
```

### 2. 整理阶段（每周）
```
inbox/ → 审查 → processing/
```

### 3. 转移阶段（每月）
```
processing/ → 有价值 → long-term/
           → 无价值 → 删除
```

### 4. 清理阶段（每季度）
```
short-term/ → 超过3个月 → 自动清理
```

## 文件格式

### 短期记忆文件 (inbox)
```markdown
# 短期记忆 - 2026-03-05

## 待处理
- [ ] ToolBox 需要添加新功能 X
- [ ] 研究技术 Y 的可行性
- [ ] 用户反馈：Z 功能有问题

## 临时笔记
- Cursor GUI 模式发现
- OpenClaw 改进想法

## 待确认
- 是否需要实现功能 A？
- 技术方案 B 是否可行？

---
**创建**: 2026-03-05
**状态**: inbox
**过期**: 2026-04-05 (30天后)
```

### 长期记忆文件
```markdown
# 长期记忆 - Cursor 集成

## 核心事实
- Cursor GUI 模式可绕过 CLI 配额
- useGui: true 参数启用 GUI 模式
- 成功率: 100%

## 决策记录
- 2026-03-05: 采用 GUI 模式作为主要方案
- 原因: CLI 配额限制严重
- 影响: 提升开发效率 10x

## 经验教训
- 大任务优先使用 GUI 模式
- 简单任务可用 CLI
- 每天规划任务优先级

---
**创建**: 2026-03-05
**更新**: 2026-03-05
**重要性**: 高
```

## 自动化脚本

### 1. 创建短期记忆
```bash
#!/bin/bash
# scripts/memory/create-short-term.sh

DATE=$(date +%Y-%m-%d)
FILE="memory/short-term/inbox/$DATE.md"

cat > "$FILE" << EOF
# 短期记忆 - $DATE

## 待处理
- [ ] 

## 临时笔记


## 待确认


---
**创建**: $DATE
**状态**: inbox
**过期**: $(date -v+30d +%Y-%m-%d)
EOF

echo "✅ 创建短期记忆: $FILE"
```

### 2. 审查短期记忆
```bash
#!/bin/bash
# scripts/memory/review-short-term.sh

echo "=== 短期记忆审查 ==="
echo ""

# 列出所有 inbox 文件
echo "📥 收件箱:"
ls -lh memory/short-term/inbox/ | tail -n +2

echo ""
echo "🔄 处理中:"
ls -lh memory/short-term/processing/ 2>/dev/null | tail -n +2 || echo "  (空)"

echo ""
echo "📦 待归档:"
ls -lh memory/short-term/archive/ 2>/dev/null | tail -n +2 || echo "  (空)"

echo ""
echo "⏰ 过期文件 (>30天):"
find memory/short-term/inbox/ -name "*.md" -mtime +30 -ls
```

### 3. 转移到长期记忆
```bash
#!/bin/bash
# scripts/memory/promote-to-long-term.sh

SOURCE="$1"
CATEGORY="$2"  # facts/decisions/lessons/projects

if [ -z "$SOURCE" ] || [ -z "$CATEGORY" ]; then
  echo "用法: $0 <source-file> <category>"
  echo "类别: facts, decisions, lessons, projects"
  exit 1
fi

TARGET="memory/long-term/$CATEGORY/$(basename $SOURCE)"

echo "转移: $SOURCE → $TARGET"
mv "$SOURCE" "$TARGET"
echo "✅ 已转移到长期记忆"
```

### 4. 清理过期记忆
```bash
#!/bin/bash
# scripts/memory/cleanup-short-term.sh

echo "=== 清理过期短期记忆 ==="

# 删除超过90天的文件
find memory/short-term/inbox/ -name "*.md" -mtime +90 -delete
find memory/short-term/processing/ -name "*.md" -mtime +90 -delete

echo "✅ 清理完成"
```

## Heartbeat 集成

在 `HEARTBEAT.md` 中添加：

```markdown
## 短期记忆管理

### 每周检查 (周日)
- 审查 inbox/ 中的文件
- 将有价值的内容移到 processing/
- 删除无用内容

### 每月整理 (月初)
- 审查 processing/ 中的文件
- 转移到 long-term/ 或删除
- 更新长期记忆中的相关内容

### 每季度清理
- 自动删除超过90天的短期记忆
- 压缩归档旧的长期记忆
```

## 使用示例

### 场景 1: 记录临时想法
```bash
# 快速记录
echo "- [ ] 研究 AI agent 协作模式" >> memory/short-term/inbox/$(date +%Y-%m-%d).md
```

### 场景 2: 每周审查
```bash
# 运行审查脚本
./scripts/memory/review-short-term.sh

# 手动整理
# 1. 打开 inbox 文件
# 2. 标记有价值的内容
# 3. 移动到 processing/
```

### 场景 3: 转移到长期记忆
```bash
# 转移决策记录
./scripts/memory/promote-to-long-term.sh \
  memory/short-term/processing/2026-03-05.md \
  decisions
```

### 场景 4: 更新长期记忆
```bash
# 如果长期记忆已存在，直接更新
vim memory/long-term/facts/cursor-integration.md

# 添加新信息，不创建重复文件
```

## 优势

1. **清晰分离**: 短期 vs 长期记忆
2. **定期清理**: 避免信息过载
3. **渐进式**: 信息逐步提炼
4. **可追溯**: 保留转移历史
5. **自动化**: 脚本辅助管理

## 与 LanceDB 集成

- **短期记忆**: 不存入 LanceDB
- **长期记忆**: 转移时存入 LanceDB
- **好处**: 减少噪音，提高检索质量

---

**创建时间**: 2026-03-05
**版本**: 1.0
