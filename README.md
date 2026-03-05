# OpenClaw Memory System

> 完整的 OpenClaw 记忆系统实现方案

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

## 📋 简介

OpenClaw Memory System 是一个基于学术研究的完整记忆管理系统，为 AI 助手提供短期和长期记忆能力。

### 核心特性

- 🧠 **三层记忆模型**: Working Memory → Short-Term Memory → Long-Term Memory
- 🔄 **自动化工作流**: 每日收集、每周审查、每月清理
- 🎯 **智能分类**: 自动检测并分类记忆类型（facts, decisions, lessons, projects）
- 📊 **渐进式提炼**: Inbox → Processing → Archive → Long-Term
- 🔍 **混合检索**: Vector + BM25 + Reranking
- 💾 **LanceDB 集成**: 高性能向量数据库

## 🏗️ 架构设计

### 三层记忆模型

```
┌─────────────────────────────────────────────────────────┐
│                   Working Memory                         │
│              (200k tokens, auto-managed)                 │
│  - 当前对话上下文                                          │
│  - 临时计算结果                                            │
│  - 即时任务状态                                            │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│                 Short-Term Memory                        │
│                (30-90 days, semi-auto)                   │
│  - memory/short-term/inbox/     (新收集)                 │
│  - memory/short-term/processing/ (审查中)                │
│  - memory/short-term/archive/    (已归档)                │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│                  Long-Term Memory                        │
│                 (permanent, LanceDB)                     │
│  - memory/long-term/facts/       (事实知识)              │
│  - memory/long-term/decisions/   (决策记录)              │
│  - memory/long-term/lessons/     (经验教训)              │
│  - memory/long-term/projects/    (项目信息)              │
└─────────────────────────────────────────────────────────┘
```

## 📚 文档

- [记忆系统架构](docs/MEMORY_SYSTEM_ARCHITECTURE.md) - 7 层完整架构设计
- [短期记忆系统](docs/SHORT_TERM_MEMORY_SYSTEM.md) - 详细实现方案
- [短期记忆设计](docs/SHORT_TERM_MEMORY_DESIGN.md) - 设计理念
- [快速开始](docs/SHORT_TERM_MEMORY_QUICKSTART.md) - 使用指南
- [分阶段实现](docs/xmemory-phased-implementation.md) - 实施计划

## 🚀 快速开始

### 1. 初始化短期记忆系统

```bash
cd scripts
./create-short-term.sh
```

这会创建以下目录结构：

```
memory/
├── short-term/
│   ├── inbox/          # 新收集的记忆
│   ├── processing/     # 正在审查的记忆
│   └── archive/        # 已归档的记忆
└── long-term/
    ├── facts/          # 事实知识
    ├── decisions/      # 决策记录
    ├── lessons/        # 经验教训
    └── projects/       # 项目信息
```

### 2. 每日收集

```bash
./daily-collect.sh
```

自动创建今日收件箱文件：`memory/short-term/inbox/YYYY-MM-DD.md`

### 3. 每周审查

```bash
./weekly-review.sh
```

交互式审查本周的记忆，决定保留、归档或删除。

### 4. 每月清理

```bash
./monthly-cleanup.sh
```

自动清理过期记忆（超过 90 天）。

### 5. 智能转移

```bash
./smart-promote.sh
```

自动检测重要记忆并转移到长期记忆（LanceDB）。

## 🔧 自动化脚本

| 脚本 | 功能 | 频率 |
|------|------|------|
| `create-short-term.sh` | 初始化目录结构 | 一次性 |
| `daily-collect.sh` | 创建每日收件箱 | 每天 |
| `weekly-review.sh` | 交互式审查 | 每周 |
| `monthly-cleanup.sh` | 清理过期记忆 | 每月 |
| `smart-promote.sh` | 智能转移到长期记忆 | 每周 |

## 📊 工作流程

### 记忆生命周期

```
1. 收集 (Collect)
   ↓
   memory/short-term/inbox/YYYY-MM-DD.md
   
2. 审查 (Review)
   ↓
   memory/short-term/processing/YYYY-MM-DD.md
   
3. 归档 (Archive)
   ↓
   memory/short-term/archive/YYYY-MM-DD.md
   
4. 转移 (Promote)
   ↓
   memory/long-term/{facts,decisions,lessons,projects}/
   ↓
   LanceDB (向量数据库)
```

## 🎯 记忆分类

### 四种记忆类型

1. **Facts (事实知识)**
   - 客观信息
   - 技术文档
   - API 使用方法
   - 配置信息

2. **Decisions (决策记录)**
   - 重要决定
   - 架构选择
   - 技术方案
   - 优先级判断

3. **Lessons (经验教训)**
   - 踩坑记录
   - 解决方案
   - 最佳实践
   - 避免重复错误

4. **Projects (项目信息)**
   - 项目状态
   - 里程碑
   - 团队成员
   - 关键路径

## 🔍 检索机制

### 混合检索策略

1. **Vector Search** (向量搜索)
   - 语义相似度
   - 基于 embeddings
   - 适合模糊查询

2. **BM25** (关键词搜索)
   - 精确匹配
   - 基于词频
   - 适合精确查询

3. **Reranking** (重排序)
   - 结合两种结果
   - 优化排序
   - 提高准确率

## 📈 性能优化

### Token 节省

- **渐进式加载**: 只加载需要的记忆
- **摘要优先**: 先看摘要，需要时再展开
- **智能过滤**: 根据相关性过滤
- **缓存机制**: 缓存常用记忆

### 存储优化

- **自动过期**: 90 天自动清理
- **压缩归档**: 归档时压缩
- **增量备份**: 只备份变更
- **定期清理**: 删除无用记忆

## 🛠️ 技术栈

- **向量数据库**: LanceDB
- **嵌入模型**: OpenAI text-embedding-3-small
- **检索算法**: Vector + BM25 + Reranking
- **存储格式**: Markdown + JSON
- **自动化**: Bash Scripts + Cron

## 📖 学术参考

本系统设计参考了以下研究和项目：

1. **Letta (MemGPT)**
   - 分层记忆架构
   - 自动记忆管理
   - 记忆压缩机制

2. **AutoGPT**
   - 持久化状态管理
   - 任务队列
   - 上下文管理

3. **LangChain**
   - ConversationBufferMemory
   - ConversationSummaryMemory
   - 记忆缓冲机制

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 许可证

MIT License

## 🔗 相关链接

- [OpenClaw 官网](https://openclaw.ai)
- [OpenClaw GitHub](https://github.com/openclaw/openclaw)
- [Letta (MemGPT)](https://github.com/letta-ai/letta)
- [AutoGPT](https://github.com/Significant-Gravitas/AutoGPT)
- [LangChain](https://github.com/langchain-ai/langchain)

---

**创建时间**: 2026-03-05
**版本**: 1.0.0
**作者**: OpenClaw Community
