# xMemory 4 层架构分阶段实现计划

> 从混合检索 → Episode 聚合 → 完整 4 层结构，2026-03-02

## 📊 成本-收益分析

| 阶段 | 实现内容 | 工作量 | 收益 | 风险 | 优先级 |
|------|---------|--------|------|------|--------|
| **现状** | 混合检索（向量+BM25） | 0 | 基础 | 低 | - |
| **Phase 1** | Episode 层（对话分组） | 2-3d | 20% | 低 | 🔴 |
| **Phase 2** | Semantic 层（语义聚类） | 3-5d | 30% | 中 | 🟡 |
| **Phase 3** | Theme 层（主题提取） | 5-7d | 25% | 中 | 🟢 |
| **完整** | 4 层 + 两阶段检索 | 10-15d | 75% | 中 | 🔵 |

---

## 🎯 现状分析

### 当前架构（LanceDB 混合检索）
```
User Query
    ↓
[BM25 + Vector Search]
    ↓
Top-K Results (混合排序)
    ↓
Response
```

**优点**：
- ✅ 快速（~100ms）
- ✅ 准确（向量 + 关键词）
- ✅ 简单（单表）

**缺点**：
- ❌ 无高层组织（所有记忆平等）
- ❌ 无语义聚类（相关记忆分散）
- ❌ 无主题追踪（难以发现知识模式）
- ❌ 无对话上下文（孤立的记忆点）

---

## 📈 Phase 1：Episode 层（对话分组）

### 目标
将单个记忆点组织成**对话片段**，保留上下文。

### 实现成本
- **工作量**: 2-3 天
- **表结构**: +1 个表（episodes）
- **代码**: ~500 行

### 数据模型

```sql
-- 新增表
CREATE TABLE episodes (
  id TEXT PRIMARY KEY,
  session_id TEXT,
  start_time TIMESTAMP,
  end_time TIMESTAMP,
  title TEXT,
  summary TEXT,
  keywords TEXT[],
  memory_ids TEXT[],  -- 关联的 memory IDs
  embedding VECTOR(384),
  created_at TIMESTAMP
);

-- 修改 memories 表
ALTER TABLE memories ADD COLUMN episode_id TEXT;
ALTER TABLE memories ADD COLUMN position_in_episode INT;
```

### 实现步骤

#### Step 1：自动 Episode 分组（1 天）

**plugins/memory-lancedb-pro/src/episode-aggregator.ts**:
```typescript
import { Database } from '@lancedb/lancedb';

interface Message {
  id: string;
  text: string;
  timestamp: number;
  category: string;
}

interface Episode {
  id: string;
  sessionId: string;
  startTime: number;
  endTime: number;
  title: string;
  summary: string;
  keywords: string[];
  memoryIds: string[];
}

export class EpisodeAggregator {
  private db: Database;
  private episodeTable: any;

  constructor(db: Database) {
    this.db = db;
    this.episodeTable = db.openTable('episodes');
  }

  // 自动分组逻辑：基于时间 + 语义相似度
  async groupMessagesIntoEpisodes(
    messages: Message[],
    timeGapThreshold = 5 * 60 * 1000, // 5 分钟
    similarityThreshold = 0.7
  ): Promise<Episode[]> {
    if (messages.length === 0) return [];

    const episodes: Episode[] = [];
    let currentEpisode: Message[] = [messages[0]];

    for (let i = 1; i < messages.length; i++) {
      const prev = messages[i - 1];
      const curr = messages[i];
      const timeDiff = curr.timestamp - prev.timestamp;

      // 条件 1：时间间隔过大 → 新 Episode
      if (timeDiff > timeGapThreshold) {
        episodes.push(await this.createEpisode(currentEpisode));
        currentEpisode = [curr];
        continue;
      }

      // 条件 2：语义相似度低 → 新 Episode
      const similarity = await this.computeSimilarity(prev.text, curr.text);
      if (similarity < similarityThreshold) {
        episodes.push(await this.createEpisode(currentEpisode));
        currentEpisode = [curr];
        continue;
      }

      // 条件 3：Episode 长度过长 → 新 Episode
      if (currentEpisode.length > 20) {
        episodes.push(await this.createEpisode(currentEpisode));
        currentEpisode = [curr];
        continue;
      }

      currentEpisode.push(curr);
    }

    // 处理最后一个 Episode
    if (currentEpisode.length > 0) {
      episodes.push(await this.createEpisode(currentEpisode));
    }

    return episodes;
  }

  private async createEpisode(messages: Message[]): Promise<Episode> {
    const id = `ep_${Date.now()}_${Math.random().toString(36).slice(2)}`;
    const startTime = messages[0].timestamp;
    const endTime = messages[messages.length - 1].timestamp;

    // 生成标题和摘要
    const title = await this.generateTitle(messages);
    const summary = await this.generateSummary(messages);
    const keywords = await this.extractKeywords(messages);

    // 获取 memory IDs
    const memoryIds = messages.map(m => m.id);

    // 生成 embedding
    const embedding = await this.generateEmbedding(summary);

    const episode: Episode = {
      id,
      sessionId: messages[0].category, // 简化：用 category 作为 session
      startTime,
      endTime,
      title,
      summary,
      keywords,
      memoryIds
    };

    // 保存到数据库
    await this.episodeTable.add([{
      ...episode,
      embedding,
      created_at: new Date()
    }]);

    return episode;
  }

  private async computeSimilarity(text1: string, text2: string): Promise<number> {
    // 使用向量相似度
    const [emb1, emb2] = await Promise.all([
      this.generateEmbedding(text1),
      this.generateEmbedding(text2)
    ]);

    return this.cosineSimilarity(emb1, emb2);
  }

  private async generateTitle(messages: Message[]): Promise<string> {
    // 简单实现：取第一条消息的前 50 字
    return messages[0].text.slice(0, 50) + '...';
  }

  private async generateSummary(messages: Message[]): Promise<string> {
    // 简单实现：连接所有消息
    return messages.map(m => m.text).join(' ');
  }

  private async extractKeywords(messages: Message[]): Promise<string[]> {
    // 简单实现：提取常见词
    const text = messages.map(m => m.text).join(' ');
    return text.split(/\s+/).slice(0, 10);
  }

  private async generateEmbedding(text: string): Promise<number[]> {
    // 使用 LanceDB 内置 embedding
    // 实际实现需要调用 embedding 模型
    return new Array(384).fill(0); // 占位符
  }

  private cosineSimilarity(a: number[], b: number[]): number {
    const dotProduct = a.reduce((sum, val, i) => sum + val * b[i], 0);
    const normA = Math.sqrt(a.reduce((sum, val) => sum + val * val, 0));
    const normB = Math.sqrt(b.reduce((sum, val) => sum + val * val, 0));
    return dotProduct / (normA * normB);
  }
}
```

#### Step 2：集成到 memory-lancedb-pro（1 天）

修改 `plugins/memory-lancedb-pro/index.ts`：

```typescript
import { EpisodeAggregator } from './src/episode-aggregator';

export class MemoryLanceDBPro {
  private episodeAggregator: EpisodeAggregator;

  async storeMemory(text: string, category: string, importance: number) {
    // 1. 存储到 memories 表
    const memoryId = await this.storeToMemories(text, category, importance);

    // 2. 检查是否需要创建新 Episode
    const recentMessages = await this.getRecentMessages(category, 20);
    const episodes = await this.episodeAggregator.groupMessagesIntoEpisodes(
      recentMessages
    );

    // 3. 更新 memories 表中的 episode_id
    for (const episode of episodes) {
      for (const memId of episode.memoryIds) {
        await this.updateMemoryEpisodeId(memId, episode.id);
      }
    }

    return memoryId;
  }

  async recallMemory(query: string) {
    // 1. 先搜索 Episodes（高层）
    const relevantEpisodes = await this.searchEpisodes(query, 3);

    // 2. 再搜索 Memories（低层）
    const relevantMemories = await this.searchMemories(query, 5);

    // 3. 合并结果：Episode 优先
    return this.mergeResults(relevantEpisodes, relevantMemories);
  }

  private async searchEpisodes(query: string, limit: number) {
    const embedding = await this.generateEmbedding(query);
    return this.episodeTable
      .search(embedding)
      .limit(limit)
      .toArray();
  }
}
```

#### Step 3：测试（0.5 天）

```bash
# 测试 Episode 分组
npm test -- episode-aggregator.test.ts

# 测试集成
npm test -- memory-lancedb-pro.test.ts
```

### Phase 1 收益

```
检索流程改进：

Before:
  Query → [BM25 + Vector] → Top-K Memories → Response

After:
  Query → [Episode Search] → [Memory Search] → Merged Results → Response
  
性能提升：
  - 相关性: +15-20%（Episode 上下文）
  - 速度: -5%（多表查询）
  - 可理解性: +30%（对话分组）
```

---

## 📈 Phase 2：Semantic 层（语义聚类）

### 目标
将相关的 Episodes 聚类成**语义主题**。

### 实现成本
- **工作量**: 3-5 天
- **表结构**: +1 个表（semantics）
- **代码**: ~800 行

### 数据模型

```sql
CREATE TABLE semantics (
  id TEXT PRIMARY KEY,
  title TEXT,
  description TEXT,
  episode_ids TEXT[],
  keywords TEXT[],
  embedding VECTOR(384),
  confidence FLOAT,
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);
```

### 实现步骤

#### Step 1：自动语义聚类（2 天）

**plugins/memory-lancedb-pro/src/semantic-clusterer.ts**:
```typescript
export class SemanticClusterer {
  // 使用 K-means 聚类 Episodes
  async clusterEpisodes(episodes: Episode[], k: number = 5): Promise<Semantic[]> {
    // 1. 提取 Episode embeddings
    const embeddings = episodes.map(e => e.embedding);

    // 2. K-means 聚类
    const clusters = this.kMeans(embeddings, k);

    // 3. 为每个聚类生成语义标签
    const semantics: Semantic[] = [];
    for (const cluster of clusters) {
      const clusterEpisodes = cluster.indices.map(i => episodes[i]);
      const semantic = await this.generateSemantic(clusterEpisodes);
      semantics.push(semantic);
    }

    return semantics;
  }

  private async generateSemantic(episodes: Episode[]): Promise<Semantic> {
    // 1. 合并 Episode 摘要
    const combinedText = episodes.map(e => e.summary).join('\n');

    // 2. 用 LLM 生成语义标题和描述
    const { title, description } = await this.generateSemanticLabel(combinedText);

    // 3. 提取关键词
    const keywords = await this.extractKeywords(combinedText);

    // 4. 生成 embedding
    const embedding = await this.generateEmbedding(description);

    return {
      id: `sem_${Date.now()}`,
      title,
      description,
      episodeIds: episodes.map(e => e.id),
      keywords,
      embedding,
      confidence: this.computeConfidence(episodes)
    };
  }

  private async generateSemanticLabel(text: string) {
    // 调用 Claude 生成标签
    const response = await fetch('http://localhost:11434/api/generate', {
      method: 'POST',
      body: JSON.stringify({
        model: 'claude',
        prompt: `总结以下文本的主要语义主题，返回 JSON: {"title": "...", "description": "..."}
        
${text}`
      })
    });

    const result = await response.json();
    return JSON.parse(result.response);
  }

  private computeConfidence(episodes: Episode[]): number {
    // 基于 Episode 数量和相似度计算置信度
    return Math.min(1, episodes.length / 10);
  }
}
```

#### Step 2：集成到检索流程（1.5 天）

```typescript
async recallMemory(query: string) {
  // 1. 搜索 Semantics（最高层）
  const relevantSemantics = await this.searchSemantics(query, 2);

  // 2. 搜索 Episodes（中层）
  const relevantEpisodes = await this.searchEpisodes(query, 3);

  // 3. 搜索 Memories（低层）
  const relevantMemories = await this.searchMemories(query, 5);

  // 4. 合并：Semantic → Episode → Memory
  return this.mergeResults(
    relevantSemantics,
    relevantEpisodes,
    relevantMemories
  );
}
```

#### Step 3：自动更新（1.5 天）

```typescript
// 定期重新聚类（每 100 条新 Episode）
async autoUpdateSemantics() {
  const episodes = await this.getRecentEpisodes(100);
  if (episodes.length >= 100) {
    const semantics = await this.clusterEpisodes(episodes);
    await this.updateSemantics(semantics);
  }
}
```

### Phase 2 收益

```
检索流程改进：

Before:
  Query → [Episode Search] → [Memory Search] → Results

After:
  Query → [Semantic Search] → [Episode Search] → [Memory Search] → Results
  
性能提升：
  - 相关性: +20-25%（语义聚类）
  - 速度: -10%（三层查询）
  - 知识发现: +40%（主题追踪）
```

---

## 📈 Phase 3：Theme 层（主题提取）

### 目标
从 Semantics 中提取**长期主题**，追踪知识演化。

### 实现成本
- **工作量**: 5-7 天
- **表结构**: +1 个表（themes）
- **代码**: ~1000 行

### 数据模型

```sql
CREATE TABLE themes (
  id TEXT PRIMARY KEY,
  name TEXT,
  description TEXT,
  semantic_ids TEXT[],
  lifecycle_stage TEXT,  -- emerging, growing, stable, declining
  confidence FLOAT,
  created_at TIMESTAMP,
  last_updated TIMESTAMP,
  split_history TEXT[],  -- 记录 split/merge 历史
  embedding VECTOR(384)
);
```

### 实现步骤

#### Step 1：主题提取（2 天）

```typescript
export class ThemeExtractor {
  async extractThemes(semantics: Semantic[]): Promise<Theme[]> {
    // 1. 聚类 Semantics（更粗粒度）
    const clusters = this.hierarchicalCluster(semantics, threshold = 0.6);

    // 2. 为每个聚类生成主题
    const themes: Theme[] = [];
    for (const cluster of clusters) {
      const theme = await this.generateTheme(cluster);
      themes.push(theme);
    }

    return themes;
  }

  private async generateTheme(semantics: Semantic[]): Promise<Theme> {
    // 1. 合并语义描述
    const combinedText = semantics.map(s => s.description).join('\n');

    // 2. 用 LLM 生成主题名称
    const name = await this.generateThemeName(combinedText);

    // 3. 计算生命周期阶段
    const stage = this.computeLifecycleStage(semantics);

    return {
      id: `theme_${Date.now()}`,
      name,
      description: combinedText,
      semanticIds: semantics.map(s => s.id),
      lifecycleStage: stage,
      confidence: this.computeConfidence(semantics)
    };
  }

  private computeLifecycleStage(semantics: Semantic[]): string {
    // 基于 Semantic 的时间分布判断阶段
    const ages = semantics.map(s => Date.now() - s.createdAt);
    const avgAge = ages.reduce((a, b) => a + b) / ages.length;
    const variance = ages.reduce((sum, age) => sum + (age - avgAge) ** 2) / ages.length;

    if (avgAge < 1 * 24 * 60 * 60 * 1000) return 'emerging';
    if (variance > avgAge * 0.5) return 'growing';
    if (variance < avgAge * 0.2) return 'stable';
    return 'declining';
  }
}
```

#### Step 2：主题演化追踪（2 天）

```typescript
export class ThemeEvolutionTracker {
  async trackThemeEvolution(oldThemes: Theme[], newThemes: Theme[]) {
    // 1. 匹配旧主题和新主题
    const matches = this.matchThemes(oldThemes, newThemes);

    // 2. 记录变化
    for (const [oldTheme, newTheme] of matches) {
      if (oldTheme.id !== newTheme.id) {
        // 主题合并或分裂
        await this.recordThemeChange(oldTheme, newTheme);
      }
    }
  }

  private matchThemes(oldThemes: Theme[], newThemes: Theme[]): Array<[Theme, Theme]> {
    // 基于 embedding 相似度匹配
    const matches: Array<[Theme, Theme]> = [];

    for (const oldTheme of oldThemes) {
      let bestMatch = newThemes[0];
      let bestSimilarity = 0;

      for (const newTheme of newThemes) {
        const similarity = this.cosineSimilarity(oldTheme.embedding, newTheme.embedding);
        if (similarity > bestSimilarity) {
          bestSimilarity = similarity;
          bestMatch = newTheme;
        }
      }

      if (bestSimilarity > 0.7) {
        matches.push([oldTheme, bestMatch]);
      }
    }

    return matches;
  }
}
```

#### Step 3：两阶段检索（1 day）

```typescript
async recallMemory(query: string) {
  // Stage I：广度搜索（Theme + Semantic）
  const relevantThemes = await this.searchThemes(query, 2);
  const relevantSemantics = await this.searchSemantics(query, 3);

  // Stage II：深度搜索（Episode + Memory）
  const themeEpisodes = await this.getEpisodesFromThemes(relevantThemes);
  const semanticEpisodes = await this.getEpisodesFromSemantics(relevantSemantics);
  const relevantMemories = await this.searchMemories(query, 5);

  // 合并结果
  return this.mergeResults(
    relevantThemes,
    relevantSemantics,
    themeEpisodes,
    semanticEpisodes,
    relevantMemories
  );
}
```

### Phase 3 收益

```
完整 4 层架构：

Query
  ↓
[Theme Search] (广度)
  ↓
[Semantic Search] (聚类)
  ↓
[Episode Search] (对话)
  ↓
[Memory Search] (细节)
  ↓
Response

性能提升：
  - 相关性: +25-30%（完整上下文）
  - 知识发现: +50%（主题演化）
  - 可解释性: +60%（清晰的知识结构）
```

---

## 🎯 完整 4 层架构

### 数据结构

```
Theme (主题)
  ├─ Semantic (语义)
  │   ├─ Episode (对话)
  │   │   ├─ Memory (记忆点)
  │   │   ├─ Memory
  │   │   └─ Memory
  │   ├─ Episode
  │   └─ Episode
  ├─ Semantic
  └─ Semantic
```

### 检索流程

```
User Query
  ↓
[Embedding]
  ↓
┌─────────────────────────────────────┐
│ Stage I: 广度搜索                    │
├─────────────────────────────────────┤
│ 1. Theme Search (top-2)             │
│ 2. Semantic Search (top-3)          │
└─────────────────────────────────────┘
  ↓
┌─────────────────────────────────────┐
│ Stage II: 深度搜索                   │
├─────────────────────────────────────┤
│ 1. Episode Search (from themes)     │
│ 2. Episode Search (from semantics)  │
│ 3. Memory Search (top-5)            │
└─────────────────────────────────────┘
  ↓
[Merge & Rank]
  ↓
Response
```

### 性能指标

| 指标 | 现状 | Phase 1 | Phase 2 | Phase 3 |
|------|------|---------|---------|---------|
| 检索延迟 | 100ms | 110ms | 130ms | 150ms |
| 相关性 | 基础 | +15% | +25% | +30% |
| 知识发现 | 0% | +20% | +40% | +50% |
| 可解释性 | 低 | 中 | 中 | 高 |

---

## 📋 实现时间表

```
Week 1 (Mar 3-9):
  ├─ Phase 1: Episode 层 (2-3 天)
  ├─ 测试 & 优化 (1 天)
  └─ 部署 & 监控 (1 天)

Week 2 (Mar 10-16):
  ├─ Phase 2: Semantic 层 (3-5 天)
  ├─ 集成 Phase 1 (1 天)
  └─ 测试 & 优化 (1 天)

Week 3-4 (Mar 17-30):
  ├─ Phase 2 部署 & 监控 (2 天)
  ├─ Phase 3: Theme 层 (5-7 天)
  ├─ 集成 Phase 1+2 (2 天)
  └─ 完整测试 (2 天)

Week 5 (Mar 31+):
  ├─ Phase 3 部署 & 监控 (2 天)
  ├─ 性能优化 (3 天)
  └─ 文档 & 培训 (2 天)
```

---

## 🚀 快速启动

### 立即开始 Phase 1

```bash
# 1. 创建 Episode 表
npm run migrate -- add-episodes-table

# 2. 实现 EpisodeAggregator
npm run dev -- episode-aggregator

# 3. 集成到 memory-lancedb-pro
npm run build

# 4. 测试
npm test -- episode-aggregator.test.ts

# 5. 部署
npm run deploy
```

### 监控指标

```bash
# 检索延迟
SELECT AVG(query_time) FROM search_logs WHERE created_at > NOW() - INTERVAL 1 HOUR;

# 相关性评分
SELECT AVG(relevance_score) FROM search_logs WHERE created_at > NOW() - INTERVAL 1 HOUR;

# Episode 分组效果
SELECT COUNT(*) as episode_count, AVG(memory_count) FROM episodes;
```

---

## 💡 关键决策

1. **短期保持现状**：混合检索已足够强，无需立即升级
2. **中期加 Episode 层**：对话分组收益最高，成本最低
3. **长期完整实现**：4 层架构是终极目标，但分阶段降低风险
4. **自动化优先**：Episode 和 Semantic 聚类应自动化，减少人工干预
5. **可观测性**：每个阶段都需要详细的性能监控

---

## 📚 参考资源

- xMemory 论文：https://arxiv.org/abs/2406.08552
- LanceDB 文档：https://lancedb.com/docs
- K-means 聚类：https://scikit-learn.org/stable/modules/clustering.html#k-means
- 向量相似度：https://en.wikipedia.org/wiki/Cosine_similarity
