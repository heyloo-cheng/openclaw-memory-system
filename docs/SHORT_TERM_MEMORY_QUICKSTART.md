# 短期记忆系统 - 快速开始

## 5 分钟上手

### 1. 创建今日收件箱

```bash
cd ~/.openclaw/workspace
./scripts/memory/daily-collect.sh
```

### 2. 快速记录笔记

添加到 `~/.zshrc` 或 `~/.bashrc`:

```bash
# 快速记录
note() {
  DATE=$(date +%Y-%m-%d)
  INBOX="$HOME/.openclaw/workspace/memory/short-term/inbox/$DATE.md"
  echo "- [ ] $*" >> "$INBOX"
  echo "✅ 已添加到 $DATE 收件箱"
}

# 查看今日收件箱
inbox() {
  DATE=$(date +%Y-%m-%d)
  cat "$HOME/.openclaw/workspace/memory/short-term/inbox/$DATE.md"
}

# 审查记忆
review-memory() {
  cd $HOME/.openclaw/workspace
  ./scripts/memory/weekly-review.sh
}
```

重新加载配置:
```bash
source ~/.zshrc  # 或 source ~/.bashrc
```

### 3. 使用示例

```bash
# 快速记录想法
note "研究 AI agent 协作模式"
note "ToolBox 需要添加深色模式"
note "修复 Bug #123"

# 查看今日收件箱
inbox

# 每周审查
review-memory
```

## 工作流程

### 每日 (1 分钟)
```bash
# 早上创建收件箱
./scripts/memory/daily-collect.sh

# 工作中随时记录
note "你的想法"

# 晚上快速查看
inbox
```

### 每周日 (10-15 分钟)
```bash
# 运行审查脚本
./scripts/memory/weekly-review.sh

# 交互式整理
# - 移动有价值内容到 processing/
# - 删除无用内容
```

### 每月初 (30 分钟)
```bash
# 运行整理脚本
./scripts/memory/monthly-cleanup.sh

# 转移到长期记忆
./scripts/memory/smart-promote.sh \
  memory/short-term/processing/your-file.md
```

## 文件组织

```
memory/
├── short-term/
│   ├── inbox/           # 📥 新信息 (每日)
│   ├── processing/      # 🔄 整理中 (每周)
│   └── archive/         # 📦 待转移 (每月)
│
└── long-term/
    ├── facts/           # 💡 事实
    ├── decisions/       # 🎯 决策
    ├── lessons/         # 📚 教训
    └── projects/        # 🚀 项目
```

## 标签系统

在文件中使用标签:

```markdown
## 元数据
- **标签**: #urgent #idea #bug #research
```

- `#urgent`: 紧急事项
- `#idea`: 想法和灵感
- `#bug`: 问题和 Bug
- `#research`: 研究笔记
- `#decision`: 需要决策

## 常见问题

### Q: 什么时候应该记录到短期记忆？
A: 任何你想记住但还不确定是否重要的信息。

### Q: 多久清理一次？
A: 
- 每周审查 inbox
- 每月整理 processing
- 自动清理 >90 天的文件

### Q: 如何决定是否转移到长期记忆？
A: 问自己：
- 这个信息 3 个月后还有用吗？
- 这是重要的决策或教训吗？
- 这会影响未来的工作吗？

如果答案是"是"，就转移到长期记忆。

### Q: 短期记忆和长期记忆的区别？
A:
- **短期**: 临时暂存，定期清理，文件系统
- **长期**: 永久保存，LanceDB 索引，可搜索

## 完整文档

详细设计和实现请参考:
- `docs/SHORT_TERM_MEMORY_SYSTEM.md`

---

**开始使用**: `./scripts/memory/daily-collect.sh`
