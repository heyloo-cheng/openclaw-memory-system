# MEMORY.md - Long-Term Memory

## 核心规则

### Rule 6 — 双层记忆存储（铁律）
每个教训必须存两条 LanceDB 记忆：
- 技术层 (fact, importance ≥ 0.8): `Pitfall: [症状]. Cause: [根因]. Fix: [方案]. Prevention: [预防]`
- 原则层 (decision, importance ≥ 0.85): `Decision principle ([tag]): [规则]. Trigger: [触发]. Action: [动作]`
- 存后立即 `memory_recall` 验证检索，两层都存完才能继续

### Rule 7 — LanceDB 卫生
条目短且原子化 (< 500 chars)，不存原始对话摘要、大块文本或重复内容。结构化格式 + 关键词便于检索。

### Rule 8 — Recall before retry
任何工具失败/重复错误/异常行为，先 `memory_recall` 搜索相关关键词。LanceDB 可能已有解决方案，盲目重试浪费时间。

### Rule 10 — 编辑前确认目标代码库
修改 memory 插件时，先确认是 `memory-lancedb-pro` 还是内置 `memory-lancedb`。

### Rule 20 — 插件代码变更必须清 jiti 缓存
修改 `plugins/` 下任何 `.ts` 文件后：`rm -rf /tmp/jiti/` → `openclaw gateway restart`。仅配置变更不需要。

---

## 文件索引

| 文件 | 内容 |
|------|------|
| `memory/user-profile.md` | 用户信息、设备、时区 |
| `memory/projects.md` | ToolBox / ClipMind / VaultMind 项目状态 |
| `memory/workflow.md` | 多agent并行、Cursor自动化工作流 |
| `memory/lessons.md` | 踩坑记录与关键教训 |
| `memory/services.md` | 飞书配置、新闻早晚报、API keys |

日志文件: `memory/YYYY-MM-DD.md`

## Multi-Agent 架构

| Agent | ID | 模型 | 飞书群 |
|-------|-----|------|--------|
| 🦞 主助手 | main | opus-4-6 | webchat + 私聊 |
| 🧠 深度推理 | thinker | opus-4-6 | oc_604277f1... |
| 📰 新闻 | news | haiku-4-5 | oc_0a4d0d0d... |
| 💻 开发 | coder | sonnet-4-6 | oc_47d44e80... |
| ✍️ 写作 | writer | sonnet-4-6 | oc_36f55d29... |
| 🍌 图像 | artist | gemini-3-pro | oc_ebe4cae9... |
| 🔧 Cursor | cursor-ops | sonnet-4-6 | oc_bfd2a380... |

## Cursor MCP 集成 (2026-03-04)

**方案 1 (反向 MCP) 已实现 ✅**

### 架构
```
OpenClaw → HTTP API → MCP Bridge (localhost:3000) → MCP Protocol → Cursor IDE
```

### 核心组件
- **MCP Client 库**: `plugins/mcp-client/src/cursor-client.ts`
- **OpenClaw 插件**: `plugins/cursor-mcp/index.ts`
- **MCP Bridge Server**: `mcp-servers/openclaw-cursor-bridge/`

### 可用工具
1. `cursor_execute` - 派发编程任务
2. `cursor_list_tasks` - 列出任务队列
3. `cursor_get_task` - 查询任务状态
4. `cursor_open_file` - 打开文件
5. `cursor_health` - 健康检查

### 使用方式
```
OpenClaw: "使用 cursor_execute 实现登录功能"
→ 任务入队 (task-xxx)
→ Cursor AI: "check_pending_tasks"
→ Cursor AI: "execute_task task-xxx"
→ Cursor 实现代码
→ Cursor AI: "report_result"
→ OpenClaw 收到通知
```

### 文档
- 实现报告: `plugins/cursor-mcp/IMPLEMENTATION_REPORT.md`
- 使用指南: `plugins/cursor-mcp/USAGE.md`
- README: `plugins/cursor-mcp/README.md`
