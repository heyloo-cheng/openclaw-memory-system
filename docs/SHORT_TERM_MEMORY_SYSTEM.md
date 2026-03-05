# 短期记忆系统设计 (基于学术研究和开源项目)

## 研究背景

### 参考项目

1. **Letta (原 MemGPT)** - https://github.com/letta-ai/letta
   - 分层记忆架构
   - 工作记忆 (Working Memory) + 长期记忆
   - 自动记忆管理和压缩

2. **AutoGPT** - https://github.com/Significant-Gravitas/AutoGPT
   - Agent 持久化状态
   - 任务队列和上下文管理
   - 工作流自动化

3. **LangChain Memory**
   - ConversationBufferMemory (对话缓冲)
   - ConversationSummaryMemory (对话摘要)
   - VectorStoreMemory (向量存储)

### 核心概念

**短期记忆 (Short-Term Memory / Working Memory)**
- 临时存储待处理信息
- 定期审查和清理
- 有价值内容转移到长期记忆
- 类似人类的工作记忆系统

## 系统架构

### 1. 三层记忆模型

```
┌─────────────────────────────────────────┐
│   Working Memory (工作记忆)              │
│   - 当前会话上下文                        │
│   - 200k tokens                         │
│   - 自动管理                             │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│   Short-Term Memory (短期记忆)           │
│   - Inbox (收件箱)                       │
│   - Processing (处理中)                  │
│   - Archive (归档区)                     │
│   - 保留 30-90 天                        │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│   Long-Term Memory (长期记忆)            │
│   - Facts (事实)                         │
│   - Decisions (决策)                     │
│   - Lessons (教训)                       │
│   - Projects (项目)                      │
│   - 永久存储                             │
└─────────────────────────────────────────┘
```

### 2. 目录结构

```
memory/
├── working/                    # 工作记忆 (自动管理)
│   └── session-{id}.json      # 会话状态
│
├── short-term/                 # 短期记忆
│   ├── inbox/                 # 收件箱 - 新信息暂存
│   │   ├── YYYY-MM-DD.md     # 每日收集
│   │   └── quick-notes.md    # 快速笔记
│   │
│   ├── processing/            # 处理中 - 正在整理
│   │   ├── tasks/            # 待办任务
│   │   ├── ideas/            # 想法和灵感
│   │   └── research/         # 研究笔记
│   │
│   └── archive/               # 归档区 - 待转移
│       ├── completed/        # 已完成
│       └── reviewed/         # 已审查
│
├── long-term/                  # 长期记忆
│   ├── facts/                 # 事实信息
│   ├── decisions/             # 决策记录
│   ├── lessons/               # 经验教训
│   └── projects/              # 项目信息
│
└── YYYY-MM-DD.md              # 每日日志 (保留)
```

### 3. 数据流

```
新信息 → inbox/ → processing/ → archive/ → long-term/
                                        ↓
                                     删除 (无价值)
```

## 文件格式

### Inbox 文件 (收件箱)

```markdown
# 短期记忆 - 2026-03-05

## 元数据
- **创建**: 2026-03-05 13:15
- **状态**: inbox
- **过期**: 2026-04-05 (30天后)
- **标签**: #idea #research #bug

## 快速笔记
- [ ] ToolBox 需要添加新功能 X
- [ ] 研究技术 Y 的可行性
- [ ] 用户反馈：Z 功能有问题

## 临时想法
- Cursor GUI 模式发现
- OpenClaw 改进想法
- 新的 agent 协作模式

## 待确认
- [ ] 是否需要实现功能 A？
- [ ] 技术方案 B 是否可行？
- [ ] 用户需求 C 的优先级？

## 参考链接
- https://github.com/example/project
- https://docs.example.com/guide

## 相关文件
- `/path/to/related/file.md`
- `memory/long-term/facts/related-fact.md`
```

### Processing 文件 (处理中)

```markdown
# 处理中 - Cursor 集成研究

## 元数据
- **创建**: 2026-03-05
- **移入**: 2026-03-06
- **状态**: processing
- **优先级**: high
- **标签**: #cursor #integration #research

## 研究目标
探索 Cursor GUI 模式的可行性和实现方案

## 进展
- [x] 发现 useGui:true 参数
- [x] 验证 GUI 模式绕过配额
- [ ] 编写完整文档
- [ ] 创建示例代码

## 发现
1. GUI 模式使用独立配额池
2. 成功率 100%
3. 适合大型任务

## 下一步
- 整理成长期记忆
- 更新项目文档
- 分享给团队

## 转移计划
- → `long-term/facts/cursor-gui-mode.md`
- → `long-term/lessons/cursor-quota-bypass.md`
```

### Archive 文件 (归档区)

```markdown
# 归档 - 2026-03 完成项目

## 元数据
- **归档日期**: 2026-03-31
- **原始位置**: processing/
- **状态**: completed
- **待转移**: yes

## 已完成项目
1. OpenClaw 改进计划 (P0-P3)
   - 转移到: `long-term/projects/openclaw-improvements.md`
   
2. Cursor GUI 模式发现
   - 转移到: `long-term/facts/cursor-gui-mode.md`

3. ToolBox 代码审查
   - 转移到: `long-term/lessons/toolbox-review.md`

## 转移检查清单
- [ ] 提取关键事实
- [ ] 记录决策原因
- [ ] 总结经验教训
- [ ] 更新项目状态
- [ ] 删除临时信息
```

### Long-Term 文件 (长期记忆)

```markdown
# 长期记忆 - Cursor GUI 模式

## 元数据
- **类型**: fact
- **创建**: 2026-03-05
- **更新**: 2026-03-05
- **重要性**: 0.95
- **标签**: #cursor #gui #quota #bypass
- **来源**: short-term/archive/2026-03-05.md

## 核心事实
- Cursor GUI 模式可绕过 CLI 配额限制
- 参数: `useGui: true`
- 成功率: 100%
- 适用场景: 大型任务、复杂代码生成

## 技术细节
```json
{
  "type": "code",
  "payload": {
    "description": "任务描述",
    "useGui": true
  }
}
```

## 影响
- 提升开发效率 10x
- 解决配额限制问题
- 支持更复杂的任务

## 相关记忆
- `decisions/cursor-integration-strategy.md`
- `lessons/cursor-quota-management.md`
- `projects/openclaw-cursor-gui.md`

## 更新历史
- 2026-03-05: 初始发现和验证
```

## 自动化工作流

### 1. 每日收集 (Daily Collection)

```bash
#!/bin/bash
# scripts/memory/daily-collect.sh

DATE=$(date +%Y-%m-%d)
INBOX="memory/short-term/inbox/$DATE.md"

# 创建今日收件箱
if [ ! -f "$INBOX" ]; then
  cat > "$INBOX" << EOF
# 短期记忆 - $DATE

## 元数据
- **创建**: $DATE $(date +%H:%M)
- **状态**: inbox
- **过期**: $(date -d "+30 days" +%Y-%m-%d)
- **标签**: 

## 快速笔记


## 临时想法


## 待确认


## 参考链接


## 相关文件

EOF
  echo "✅ 创建今日收件箱: $INBOX"
fi
```

### 2. 每周审查 (Weekly Review)

```bash
#!/bin/bash
# scripts/memory/weekly-review.sh

echo "=== 每周短期记忆审查 ==="
echo ""

# 1. 列出 inbox 文件
echo "📥 收件箱 (inbox):"
find memory/short-term/inbox/ -name "*.md" -mtime -7 -exec ls -lh {} \;

echo ""
echo "🔄 处理中 (processing):"
find memory/short-term/processing/ -name "*.md" -exec ls -lh {} \;

echo ""
echo "📦 归档区 (archive):"
find memory/short-term/archive/ -name "*.md" -exec ls -lh {} \;

echo ""
echo "⏰ 即将过期 (>21天):"
find memory/short-term/inbox/ -name "*.md" -mtime +21 -ls

echo ""
echo "💡 建议操作:"
echo "  1. 审查 inbox 中的文件"
echo "  2. 将有价值的内容移到 processing"
echo "  3. 删除无用内容"
echo "  4. 更新标签和优先级"
```

### 3. 每月整理 (Monthly Cleanup)

```bash
#!/bin/bash
# scripts/memory/monthly-cleanup.sh

echo "=== 每月短期记忆整理 ==="
echo ""

# 1. 审查 processing 文件
echo "🔍 审查处理中的文件..."
for file in memory/short-term/processing/**/*.md; do
  if [ -f "$file" ]; then
    echo "  - $file"
    # 提示用户决定
    read -p "    转移到长期记忆? (y/n/skip): " choice
    case $choice in
      y|Y)
        echo "    → 请手动转移到 long-term/"
        ;;
      n|N)
        echo "    → 移动到 archive/"
        mv "$file" memory/short-term/archive/
        ;;
      *)
        echo "    → 跳过"
        ;;
    esac
  fi
done

# 2. 清理过期文件
echo ""
echo "🗑️  清理过期文件 (>90天)..."
find memory/short-term/inbox/ -name "*.md" -mtime +90 -delete
find memory/short-term/archive/ -name "*.md" -mtime +90 -delete

echo ""
echo "✅ 整理完成"
```

### 4. 智能转移 (Smart Promotion)

```bash
#!/bin/bash
# scripts/memory/smart-promote.sh

SOURCE="$1"
AUTO_DETECT="${2:-yes}"

if [ -z "$SOURCE" ]; then
  echo "用法: $0 <source-file> [auto-detect]"
  exit 1
fi

if [ "$AUTO_DETECT" = "yes" ]; then
  # 自动检测类别
  if grep -q "#fact\|事实\|发现" "$SOURCE"; then
    CATEGORY="facts"
  elif grep -q "#decision\|决策\|选择" "$SOURCE"; then
    CATEGORY="decisions"
  elif grep -q "#lesson\|教训\|经验" "$SOURCE"; then
    CATEGORY="lessons"
  elif grep -q "#project\|项目" "$SOURCE"; then
    CATEGORY="projects"
  else
    echo "无法自动检测类别，请手动指定:"
    echo "  facts, decisions, lessons, projects"
    read -p "类别: " CATEGORY
  fi
else
  CATEGORY="$2"
fi

TARGET="memory/long-term/$CATEGORY/$(basename $SOURCE)"

echo "转移: $SOURCE → $TARGET"
mv "$SOURCE" "$TARGET"

# 同时存入 LanceDB
echo "存入 LanceDB..."
# TODO: 调用 memory_store API

echo "✅ 已转移到长期记忆"
```

## 集成到 OpenClaw

### 1. Heartbeat 集成

在 `HEARTBEAT.md` 中添加：

```markdown
## 短期记忆管理

### 每日 (自动)
- 创建今日收件箱
- 检查快速笔记

### 每周日 (提醒)
- 审查 inbox/ 中的文件
- 将有价值的内容移到 processing/
- 删除无用内容
- 更新标签和优先级

### 每月初 (提醒)
- 审查 processing/ 中的文件
- 转移到 long-term/ 或删除
- 更新长期记忆中的相关内容
- 清理过期文件 (>90天)

### 检查命令
```bash
./scripts/memory/weekly-review.sh
./scripts/memory/monthly-cleanup.sh
```
```

### 2. 快速命令

```bash
# 添加到 ~/.zshrc 或 ~/.bashrc

# 快速记录到今日收件箱
note() {
  DATE=$(date +%Y-%m-%d)
  INBOX="$HOME/.openclaw/workspace/memory/short-term/inbox/$DATE.md"
  echo "- [ ] $*" >> "$INBOX"
  echo "✅ 已添加到 $DATE 收件箱"
}

# 快速查看今日收件箱
inbox() {
  DATE=$(date +%Y-%m-%d)
  INBOX="$HOME/.openclaw/workspace/memory/short-term/inbox/$DATE.md"
  cat "$INBOX"
}

# 审查短期记忆
review-memory() {
  cd $HOME/.openclaw/workspace
  ./scripts/memory/weekly-review.sh
}
```

## 使用场景

### 场景 1: 快速记录想法

```bash
# 命令行
note "研究 AI agent 协作模式"
note "ToolBox 需要添加深色模式"

# 或直接编辑
vim memory/short-term/inbox/$(date +%Y-%m-%d).md
```

### 场景 2: 每周审查

```bash
# 运行审查脚本
./scripts/memory/weekly-review.sh

# 手动整理
# 1. 打开 inbox 文件
# 2. 标记有价值的内容
# 3. 移动到 processing/
mv memory/short-term/inbox/2026-03-05.md \
   memory/short-term/processing/cursor-research.md
```

### 场景 3: 转移到长期记忆

```bash
# 自动检测类别
./scripts/memory/smart-promote.sh \
  memory/short-term/processing/cursor-research.md

# 手动指定类别
./scripts/memory/smart-promote.sh \
  memory/short-term/processing/cursor-research.md \
  facts
```

### 场景 4: 更新长期记忆

```bash
# 如果长期记忆已存在，直接更新
vim memory/long-term/facts/cursor-integration.md

# 添加新信息，不创建重复文件
# 更新 "更新历史" 部分
```

## 优势

### 1. 清晰分离
- 短期 vs 长期记忆
- 不同阶段的信息处理
- 避免信息过载

### 2. 渐进式提炼
- inbox → processing → archive → long-term
- 逐步筛选和精炼
- 保留有价值的信息

### 3. 定期清理
- 自动过期机制
- 避免累积无用信息
- 保持系统整洁

### 4. 可追溯
- 保留转移历史
- 记录信息来源
- 便于回溯

### 5. 自动化
- 脚本辅助管理
- 减少手动工作
- 提高效率

### 6. 与 LanceDB 集成
- 短期记忆不存入 LanceDB
- 长期记忆转移时存入
- 减少噪音，提高检索质量

## 最佳实践

### 1. 每日习惯
- 早上: 查看今日收件箱
- 工作中: 随时记录想法
- 晚上: 快速整理今日笔记

### 2. 每周习惯
- 周日: 审查 inbox
- 移动有价值内容到 processing
- 删除无用内容

### 3. 每月习惯
- 月初: 审查 processing
- 转移到 long-term 或删除
- 更新长期记忆

### 4. 标签使用
- `#urgent`: 紧急事项
- `#idea`: 想法和灵感
- `#bug`: 问题和 Bug
- `#research`: 研究笔记
- `#decision`: 需要决策

### 5. 优先级
- `high`: 高优先级
- `medium`: 中优先级
- `low`: 低优先级

## 与现有系统对比

| 特性 | Working Memory | Short-Term Memory | Long-Term Memory |
|------|---------------|-------------------|------------------|
| 容量 | 200k tokens | 无限 (文件) | 无限 (LanceDB) |
| 持久性 | 会话期间 | 30-90 天 | 永久 |
| 管理 | 自动 | 半自动 | 手动 |
| 用途 | 当前对话 | 临时暂存 | 重要信息 |
| 检索 | 自动 | 文件浏览 | memory_recall |
| 清理 | 自动压缩 | 定期清理 | 手动更新 |

## 总结

这个短期记忆系统设计基于：
- **Letta (MemGPT)** 的分层记忆架构
- **AutoGPT** 的持久化状态管理
- **LangChain** 的记忆缓冲机制

提供了一个完整的、可操作的短期记忆解决方案，填补了 OpenClaw 在工作记忆和长期记忆之间的空白。

---

**创建时间**: 2026-03-05
**版本**: 2.0
**基于**: Letta, AutoGPT, LangChain 研究
