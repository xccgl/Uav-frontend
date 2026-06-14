# harness-collab 文档体系

`harness-collab/` 是 Spring Boot Harness 模板的 AI 协作文档中心，存放整个研发生命周期（Dev_Lifecycle）所需的规范文档、模板和方法论指南。AI 助手在每次对话中通过读取这些文档自动感知项目规范，并在适当时机引导开发者创建和维护对应文档。

---

## 目录结构与用途

| 目录 | 用途 | 文档优先级 | 对应 Dev_Lifecycle 阶段 |
|------|------|-----------|------------------------|
| `01-product-specs/` | 存放功能需求文档（PRD），描述用户故事、验收标准和非功能性需求 | 🔴 高（阶段门禁前置条件） | 阶段 1：需求分析 |
| `02-design-docs/` | 存放技术设计文档，包含架构图、接口定义、数据模型和技术选型 | 🔴 高（阶段门禁前置条件） | 阶段 2：技术设计 |
| `03-exec-plans/` | 存放测试执行记录、问题跟踪和发布检查清单 | 🟡 中（测试验证阶段产出物） | 阶段 4：测试验证 |
| `04-api-docs/` | 存放 REST API 接口文档，需与代码变更保持同步 | 🔴 高（文档同步阶段强制要求） | 阶段 5：文档同步 |
| `05-methodology/` | 存放架构约束、工程工作流和 AI 交付手册等方法论文档 | 🟢 低（参考文档，不随功能迭代） | 全阶段参考 |
| `06-adapters/` | 存放新项目接入指南（Bootstrap）和历史项目迁移指南（Retrofit） | 🟢 低（一次性接入参考） | 接入阶段 |

---

## 各子目录详细说明

### `01-product-specs/` — 需求文档

- **何时创建**：开始任何新功能开发前，AI 助手会要求先在此目录创建需求文档
- **命名规范**：`{功能英文名}-spec.md`，例如 `user-management-spec.md`
- **模板位置**：`01-product-specs/templates/product-spec-template.md`
- **门禁要求**：需求文档经开发者确认后，方可进入技术设计阶段

### `02-design-docs/` — 技术设计文档

- **何时创建**：需求文档确认后，AI 助手会要求在此目录创建技术设计文档
- **命名规范**：`{功能英文名}-design.md`，例如 `user-management-design.md`
- **模板位置**：`02-design-docs/templates/design-doc-template.md`
- **门禁要求**：设计文档经开发者确认后，方可开始生成代码

### `03-exec-plans/` — 执行计划

- **何时创建**：测试验证阶段，记录每次测试执行的结果和问题
- **命名规范**：`{功能英文名}-exec-plan.md`，例如 `user-management-exec-plan.md`
- **模板位置**：`03-exec-plans/templates/exec-plan-template.md`
- **门禁要求**：测试执行记录完成后，方可进入文档同步阶段

### `04-api-docs/` — API 文档

- **何时创建/更新**：每次新增或修改公共 API 端点后，必须同步更新
- **命名规范**：`{模块英文名}-api.md`，例如 `user-api.md`
- **模板位置**：`04-api-docs/templates/api-doc-template.md`
- **门禁要求**：API 文档更新后，同步更新 `func.md` 中的功能状态

### `05-methodology/` — 方法论文档

- **内容**：架构约束规则、Dev_Lifecycle 工作流、AI 交付手册
- **更新频率**：随团队规范演进而更新，不随功能迭代
- **主要文件**：
  - `architecture-constraints.md`：四层架构规则和禁止事项
  - `dev-workflow.md`：Dev_Lifecycle 六阶段流程图和说明
  - `ai-delivery-playbook.md`：AI 助手操作规范和交付摘要格式

### `06-adapters/` — 接入指南

- **内容**：新项目 Bootstrap 接入指南、历史项目 Retrofit 迁移指南
- **使用时机**：首次接入 Harness 模板或迁移历史项目时参考
- **主要文件**：
  - `bootstrap-guide.md`：新项目从零接入的全流程指南
  - `retrofit-guide.md`：历史项目渐进式迁移的三阶段指南

---

## 文档维护规则

1. **门禁不可跳过**：需求文档和设计文档是代码生成的前置条件，不可跳过
2. **代码与文档同步**：API 变更后必须同步更新 API 文档
3. **func.md 为功能总表**：所有功能的状态和文档链接在此统一登记
4. **模板先行**：创建新文档时，优先使用 `templates/` 下的模板确保结构一致
