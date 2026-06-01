# Dify 可复用模块清单（商业化重构参考）

**目标**：构建电视大屏 + 康养场景的 SaaS 智能体平台
**团队**：1-3 人，1 个月 MVP
**协议风险**：Dify 使用 Apache 2.0 + 商业限制（禁止多租户 SaaS）

---

## 图例说明

| 标识 | 含义 | 说明 |
|------|------|------|
| ✅ | 可参考 | 设计思路可学习，代码需自研 |
| 🔵 | 可复用 | 第三方库可直接用（MIT/Apache） |
| ⚠️ | 需改造 | 思路可用，但实现要重写 |
| ❌ | 禁止用 | Dify 有商业限制，需完全独立实现 |
| 🆕 | 必须自研 | Dify 没有或不符合你的场景 |

---

## 一、核心引擎层（优先级：最高）

### 1.1 工作流引擎

| 模块 | 路径 | 可复用性 | 说明 | 自研难度 | 建议 |
|------|------|----------|------|----------|------|
| 图引擎核心 | `api/core/workflow/workflow_entry.py` | ⚠️ 需改造 | graphon 引擎是 Dify 自研，需独立实现 | 高 (10 人天) | 参考 DAG 执行思路，用 networkx 实现 |
| 节点工厂 | `api/core/workflow/node_factory.py` | ✅ 可参考 | 工厂模式可学习 | 中 (5 人天) | 参考实现 |
| 变量池 | `api/core/workflow/variable_pool.py` | ✅ 可参考 | 变量传递机制 | 中 (3 人天) | 参考实现 |
| 执行层 | `api/core/workflow/layers/*` | ⚠️ 需改造 | 配额/观测逻辑 | 中 (5 人天) | 简化实现 |
| 节点类型 | `api/core/workflow/nodes/*` | ✅ 可参考 | 各节点实现逻辑 | 中 (8 人天) | 参考后自研 |

**推荐的自研方案**：
```python
# 使用轻量级库替代 graphon
import networkx as nx  # DAG 图处理 (BSD 许可)
from celery import chain, group  # 任务编排

# 核心接口设计（参考 Dify 但独立实现）
class WorkflowEngine:
    def execute(self, graph: dict, variables: dict) -> Generator:
        """执行工作流，流式返回结果"""
        pass
```

---

### 1.2 RAG 引擎

| 模块 | 路径 | 可复用性 | 说明 | 自研难度 | 建议 |
|------|------|----------|------|----------|------|
| 文档解析 | `api/core/rag/datasource/*` | ✅ 可参考 | 文档处理流程 | 中 (5 人天) | 用 LlamaIndex/PDFplumber |
| 分块策略 | `api/core/rag/splitter/*` | ✅ 可参考 | 文本分块算法 | 低 (2 人天) | 用 langchain.text_splitter |
| 嵌入处理 | `api/core/rag/embedding/*` | 🔵 可复用 | 调用 Embedding API | 低 (1 人天) | 直接调 API |
| 索引处理 | `api/core/rag/index_processor/*` | ⚠️ 需改造 | 索引构建流程 | 中 (4 人天) | 简化实现 |
| 检索器 | `api/core/rag/retrieval/*` | ✅ 可参考 | 检索策略 | 中 (4 人天) | 参考多路召回 |
| 重排序 | `api/core/rag/rerank/*` | 🔵 可复用 | Rerank 模型调用 | 低 (2 人天) | 用 Cohere/BGE |

**推荐的自研方案**：
```python
# RAG 流程（可复用第三方库）
from langchain.text_splitter import RecursiveCharacterTextSplitter
from langchain_community.document_loaders import PyPDFLoader
from langchain.vectorstores import Chroma  # 或 Milvus/Qdrant

# 流程：加载→分块→嵌入→存储→检索→重排序
# 思路参考 Dify，代码用 LangChain 生态
```

---

### 1.3 Agent 引擎

| 模块 | 路径 | 可复用性 | 说明 | 自研难度 | 建议 |
|------|------|----------|------|----------|------|
| CoT 推理 | `api/core/agent/cot_agent_runner.py` | ✅ 可参考 | Chain of Thought | 中 (4 人天) | 参考 prompt 设计 |
| Function Calling | `api/core/agent/fc_agent_runner.py` | ✅ 可参考 | 函数调用解析 | 中 (5 人天) | 参考工具匹配逻辑 |
| ReAct | `api/core/agent/base_agent_runner.py` | ✅ 可参考 | ReAct 模式 | 中 (4 人天) | 参考循环逻辑 |
| 输出解析 | `api/core/agent/output_parser/*` | 🔵 可复用 | JSON/格式解析 | 低 (2 人天) | 用 json_repair 库 |

**建议**：康养场景 Agent 逻辑相对简单，可基于 LangChain 的 Agent 框架自研。

---

### 1.4 工具引擎

| 模块 | 路径 | 可复用性 | 说明 | 自研难度 | 建议 |
|------|------|----------|------|----------|------|
| 工具管理 | `api/core/tools/tool_manager.py` | ✅ 可参考 | 工具注册/发现 | 中 (3 人天) | 参考插件机制 |
| 内置工具 | `api/core/tools/builtin_tool/*` | 🔵 可复用 | 实际调用第三方 API | 低 (1 人天) | 直接调 API |
| 自定义工具 | `api/core/tools/custom_tool/*` | ✅ 可参考 | API 封装逻辑 | 低 (2 人天) | 参考 OpenAPI 解析 |
| MCP 工具 | `api/core/tools/mcp_tool/*` | 🔵 可复用 | MCP 协议客户端 | 中 (3 人天) | 用官方 mcp 库 |

---

## 二、数据模型层（优先级：高）

### 2.1 核心数据模型

| 模块 | 路径 | 可复用性 | 说明 | 自研难度 | 建议 |
|------|------|----------|------|----------|------|
| 应用模型 | `api/models/model.py` | ✅ 可参考 | App/Conversation/Message | 低 (2 人天) | 参考表结构 |
| 工作流模型 | `api/models/workflow.py` | ✅ 可参考 | Workflow/WorkflowRun | 低 (2 人天) | 参考表结构 |
| 知识库模型 | `api/models/dataset.py` | ✅ 可参考 | Dataset/Document/Segment | 低 (2 人天) | 参考表结构 |
| 账户模型 | `api/models/account.py` | ⚠️ 需改造 | 多租户设计 | 中 (3 人天) | 需适配你的租户模型 |

**推荐的表结构（参考 Dify 简化）**：
```sql
-- 租户表
CREATE TABLE tenants (
    id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(255),
    created_at TIMESTAMP
);

-- 应用表
CREATE TABLE apps (
    id VARCHAR(36) PRIMARY KEY,
    tenant_id VARCHAR(36),
    name VARCHAR(255),
    type VARCHAR(50),  -- chat/agent/workflow
    config JSONB,
    FOREIGN KEY (tenant_id) REFERENCES tenants(id)
);

-- 工作流表
CREATE TABLE workflows (
    id VARCHAR(36) PRIMARY KEY,
    app_id VARCHAR(36),
    graph JSONB,  -- 图结构
    version VARCHAR(50)
);
```

---

## 三、服务层（优先级：中）

| 模块 | 路径 | 可复用性 | 说明 | 自研难度 | 建议 |
|------|------|----------|------|----------|------|
| 应用服务 | `api/services/app_service.py` | ✅ 可参考 | CRUD 逻辑 | 低 (2 人天) | 参考业务逻辑 |
| 工作流服务 | `api/services/workflow_service.py` | ⚠️ 需改造 | 工作流调度 | 中 (4 人天) | 简化实现 |
| 知识库服务 | `api/services/dataset_service.py` | ✅ 可参考 | 文档处理流程 | 中 (5 人天) | 参考索引流程 |
| Agent 服务 | `api/services/agent_service.py` | ✅ 可参考 | Agent 执行 | 中 (3 人天) | 参考工具调用 |
| 计费服务 | `api/services/billing_service.py` | ❌ 禁止用 | Dify 商业逻辑 | 🆕 必须自研 | 自研计费系统 |

---

## 四、API 控制器层（优先级：中）

| 模块 | 路径 | 可复用性 | 说明 | 自研难度 | 建议 |
|------|------|----------|------|----------|------|
| 控制台 API | `api/controllers/console/*` | ✅ 可参考 | RESTful 设计 | 低 (3 人天) | 参考 API 设计 |
| Web App API | `api/controllers/web/*` | ✅ 可参考 | 终端用户 API | 低 (2 人天) | 参考 API 设计 |
| 认证授权 | `api/controllers/console/auth/*` | ⚠️ 需改造 | JWT/OAuth | 中 (3 人天) | 用 Auth0/自建 |

---

## 五、前端 UI 层（优先级：高）

### 5.1 工作流编辑器

| 模块 | 路径 | 可复用性 | 说明 | 自研难度 | 建议 |
|------|------|----------|------|----------|------|
| 画布组件 | `web/app/components/workflow/index.tsx` | ✅ 可参考 | React Flow 用法 | 中 (5 人天) | 参考交互设计 |
| 节点组件 | `web/app/components/workflow/nodes/*` | ✅ 可参考 | 节点 UI 渲染 | 中 (8 人天) | 参考后自研 |
| 属性面板 | `web/app/components/workflow/panel/*` | ✅ 可参考 | 配置表单 | 中 (5 人天) | 参考字段设计 |
| 运行面板 | `web/app/components/workflow/run/*` | ✅ 可参考 | 流式展示 | 中 (3 人天) | 参考 SSE 处理 |

**技术栈建议**：
```typescript
// 可直接复用的第三方库
import ReactFlow from 'reactflow'  // 工作流可视化 (MIT)
import { useQuery, useMutation } from '@tanstack/react-query'
import { create } from 'zustand'  // 状态管理
```

---

### 5.2 应用管理界面

| 模块 | 路径 | 可复用性 | 说明 | 自研难度 | 建议 |
|------|------|----------|------|----------|------|
| 应用列表 | `web/app/(commonLayout)/app/` | ✅ 可参考 | 列表/筛选 | 低 (2 人天) | 参考布局 |
| 应用配置 | `web/app/components/app/` | ✅ 可参考 | 表单设计 | 低 (3 人天) | 参考字段 |
| 数据集管理 | `web/app/(commonLayout)/datasets/` | ✅ 可参考 | 文档上传/预览 | 中 (4 人天) | 参考交互 |

---

### 5.3 电视大屏前端（🆕 必须自研）

| 模块 | 说明 | 自研难度 | 建议 |
|------|------|----------|------|
| 遥控器交互 | 方向键导航、焦点管理 | 中 (5 人天) | 用 react-tv |
| 语音输入 | 语音识别集成 | 中 (3 人天) | 用 Web Speech API |
| 大字 UI | 康养场景适配 | 低 (2 人天) | 自定义主题 |
| 紧急呼叫 | 一键呼叫功能 | 低 (1 人天) | WebSocket 实时 |

---

## 六、基础设施层（优先级：高）

### 6.1 多租户架构（🆕 必须自研）

| 模块 | 说明 | 自研难度 | 建议 |
|------|------|----------|------|
| 租户隔离 | 数据隔离策略 | 中 (3 人天) | 每租户独立 schema |
| 用户认证 | JWT + Refresh Token | 中 (2 人天) | 参考 Dify 设计 |
| 配额管理 | Token 限制/速率限制 | 中 (3 人天) | Redis 计数器 |

---

### 6.2 可复用的第三方库

| 类别 | 推荐库 | 许可证 | 用途 |
|------|--------|--------|------|
| 图处理 | `networkx` | BSD | DAG 执行 |
| 向量库 | `chromadb` / `qdrant-client` | Apache | 向量存储 |
| RAG | `langchain` / `llama-index` | MIT | RAG 流程 |
| Agent | `langchain-agent` | MIT | Agent 框架 |
| 任务队列 | `celery` / `rq` | BSD | 异步任务 |
| Web 框架 | `fastapi` | MIT | 替代 Flask |
| 前端 | `reactflow` | MIT | 工作流 UI |
| 状态管理 | `zustand` / `jotai` | MIT | 状态管理 |
| UI 组件 | `shadcn/ui` | MIT | 组件库 |

---

## 七、优先级排序（1 个月 MVP）

### 第 1 周：基础框架
- [ ] 多租户架构设计（🆕 自研）
- [ ] 数据模型设计（✅ 参考 Dify）
- [ ] 用户认证系统（✅ 参考 Dify）

### 第 2 周：核心引擎
- [ ] 轻量工作流执行器（⚠️ 参考 graphon 思路）
- [ ] 基础节点类型（✅ 参考 Dify 节点设计）
- [ ] RAG 流程（🔵 用 LangChain 实现）

### 第 3 周：前端界面
- [ ] 工作流编辑器（✅ 参考 Dify + React Flow）
- [ ] 应用管理界面（✅ 参考 Dify）
- [ ] 电视大屏基础 UI（🆕 自研）

### 第 4 周：场景适配
- [ ] 康养场景专用节点（🆕 自研）
- [ ] 健康数据对接（🆕 自研）
- [ ] 紧急呼叫功能（🆕 自研）

---

## 八、总结：复用边界

### ✅ 可以做的（安全区域）
1. 学习 Dify 的架构设计思路（分层、模块化）
2. 参考数据模型设计（表结构、关系）
3. 使用相同的第三方库（LangChain、React Flow 等）
4. 参考 API 设计模式（RESTful、流式响应）
5. 学习 UI 交互设计（布局、操作流程）

### ⚠️ 需要小心的（灰色区域）
1. 不要直接复制 Dify 的代码（尤其是 core/和 services/）
2. 不要使用 Dify 的前端代码（web/目录有额外限制）
3. 不要使用 Dify 的商标、LOGO

### ❌ 禁止做的（红色区域）
1. 直接用 Dify 搭建多租户 SaaS 平台
2. 去掉 Dify 的 LOGO 后商用
3. 直接复制 Dify 的核心引擎代码（graphon）

---

## 九、推荐的自研路线

```
你的平台
├── 多租户框架 (自研，参考 Dify 数据模型)
├── 工作流引擎 (自研，用 networkx 替代 graphon)
├── RAG 引擎 (LangChain + 参考 Dify 流程)
├── Agent 引擎 (LangChain Agents + 参考 Dify 设计)
├── 前端 UI (React + React Flow，参考 Dify 交互)
└── 电视场景功能 (完全自研，差异化)
```

这种方式的**优势**：
- ✅ 协议安全：核心代码自研，无法律风险
- ✅ 可控性强：自己的代码，后续维护方便
- ✅ 轻量级：只实现康养场景需要的功能
- ✅ 差异化：电视大屏交互是 Dify 没有的

**预计工作量**：1-3 人，1 个月可完成 MVP
