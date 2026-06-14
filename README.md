# Spring Boot Harness 工程管理模板

> **核心定位**：Harness 是部署在工作区根目录的"监管层"。当你在同一工作区内创建任意 Spring Boot 子项目时，Harness 的规范文件和工程标准**自动对该子项目生效**，AI 助手在整个研发生命周期中均受 Harness 约束，无需额外配置。

---

## 模板概述

Spring Boot Harness 工程管理模板将工程标准内嵌到 AI 辅助开发流程中，实现**规范即代码、门禁即流程**的研发基线。

| 场景 | 模式 | 说明 |
|------|------|------|
| 从零创建新项目 | Bootstrap_Mode | 全量质量门禁，Harness 对新建子项目全流程监管 |
| 历史项目接入 | Retrofit_Mode | 三阶段渐进接入，不破坏存量交付节奏 |

**监管范围**：需求分析 → 技术设计 → 编码实现 → 测试验证 → 文档同步 → CI 发布（六阶段全覆盖）

---

## 目录结构

```
Workspace_Root/                          ← 工作区根目录（Harness 监管层）
├── .antigravity/
│   ├── steering/                        ← 规范配置文件
│   │   ├── java-engineering-standards.md    # Java 工程规范（四层架构、编码标准）
│   │   ├── testing-quality-standards.md     # 测试与质量规范（分层测试策略）
│   │   ├── api-doc-sync-protocol.md         # API 文档同步规范
│   │   ├── ai-collaboration-protocol.md     # AI 协作协议（AI 助手行为约束）
│   │   └── project-lifecycle.md             # Dev_Lifecycle 六阶段流程
│   └── hooks/                           ← IDE 事件触发器配置
│       ├── api-doc-sync-check.json          # Controller 变更时提示更新 API 文档
│       ├── layer-constraint-check.json      # 新建 Java 文件时检查包路径合法性
│       ├── test-coverage-reminder.json      # 业务代码变更时提示同步测试
│       └── maven-profile-check.json         # 新建 pom.xml 时提示继承 Harness Profile
├── harness-collab/                      ← AI 协作文档体系
│   ├── README.md
│   ├── AGENTS.md                            # AI 协作协议（完整版）
│   ├── func.md                              # 功能资产总表
│   ├── 01-product-specs/                    # 需求文档（PRD）
│   ├── 02-design-docs/                      # 技术设计文档
│   ├── 03-exec-plans/                       # 执行计划与测试记录
│   ├── 04-api-docs/                         # API 接口文档
│   ├── 05-methodology/                      # 方法论（架构约束、工作流、AI 交付手册）
│   └── 06-adapters/                         # 接入指南（Bootstrap / Retrofit）
├── config/
│   ├── checkstyle/
│   │   ├── checkstyle.xml                   # 默认规则
│   │   └── checkstyle-strict.xml            # 严格规则
│   └── spotbugs/
│       └── exclude.xml                      # SpotBugs 误报排除清单
├── .github/
│   └── workflows/
│       └── ci-verify.yml                    # GitHub Actions CI 配置
├── pom.xml                              ← Maven 多 Profile 构建配置
├── README.md                            ← 本文件
├── AGENTS.md                            ← AI 协作协议入口
├── harness-verify.sh                    ← 模板完整性验证脚本（Linux/macOS）
├── harness-verify.ps1                   ← 模板完整性验证脚本（Windows PowerShell）
└── {sub-project}/                       ← 开发者新建的 Spring Boot 子项目（自动受监管）
    ├── pom.xml
    └── src/
        ├── main/java/com/example/{project}/
        │   ├── config/
        │   ├── common/
        │   ├── exception/
        │   ├── controller/
        │   ├── service/
        │   ├── domain/
        │   └── repository/
        └── test/java/com/example/{project}/
```

---

## 快速入门

### Bootstrap_Mode：新项目接入

**步骤 1：验证模板完整性**

```bash
# Linux/macOS
bash harness-verify.sh

# Windows PowerShell
.\harness-verify.ps1
```

**步骤 2：在工作区根目录下创建 Spring Boot 子项目**

```bash
# 使用 Spring Initializr 生成子项目
curl https://start.spring.io/starter.zip \
  -d type=maven-project \
  -d language=java \
  -d bootVersion=3.2.0 \
  -d baseDir=my-service \
  -d groupId=com.example \
  -d artifactId=my-service \
  -d javaVersion=21 \
  -d dependencies=web,data-jpa,mysql,lombok \
  -o my-service.zip
unzip my-service.zip
```

**步骤 3：开始受监管的 AI 辅助开发**

打开工作区根目录，AI 助手会自动读取 `AGENTS.md`，遵循六阶段 Dev_Lifecycle 流程和四层架构约束进行开发。

---

## 核心规范速览

### 四层架构约束

```
controller → service → repository → DB
     ↓           ↓          ↓
     └───────────┴──────────┘
              domain
```

| 层级 | 包路径 | 允许依赖 |
|------|--------|----------|
| controller | `{base}.controller` | service |
| service | `{base}.service` | domain、repository |
| domain | `{base}.domain` | 无（纯 POJO） |
| repository | `{base}.repository` | domain |

### Dev_Lifecycle 六阶段

1. **需求分析** → 创建 PRD 需求文档
2. **技术设计** → 创建技术设计文档
3. **编码实现** → 生成代码 + 测试，符合分层约束
4. **测试验证** → `mvn clean verify`，覆盖率 ≥ 80%
5. **文档同步** → 更新 API 文档 + func.md
6. **CI 发布** → PR 合并，CI 通过

### 代码规范

- ✅ 构造器注入优先
- ✅ 所有公共方法含 Javadoc
- ✅ 同步生成测试类（service → Mockito、controller → @WebMvcTest）
- ✅ 统一响应格式（R<T>、PageResult<T>）
- ✅ 全局异常处理（@RestControllerAdvice）

---

## 验证与构建

```bash
# 验证 Harness 模板完整性
bash harness-verify.sh        # Linux/macOS
.\harness-verify.ps1          # Windows PowerShell

# 构建子项目
cd {sub-project}
mvn clean verify              # 全量构建（测试 + 静态检查）
mvn test                      # 仅运行测试
```

---

## 文档导航

| 文档 | 路径 | 说明 |
|------|------|------|
| AI 协作协议入口 | [AGENTS.md](AGENTS.md) | 五条核心规则快速参考 |
| AI 协作协议完整版 | [harness-collab/AGENTS.md](harness-collab/AGENTS.md) | 完整协作协议 |
| AI 交付手册 | [harness-collab/05-methodology/ai-delivery-playbook.md](harness-collab/05-methodology/ai-delivery-playbook.md) | 各阶段操作规范 |
| 架构约束文档 | [harness-collab/05-methodology/architecture-constraints.md](harness-collab/05-methodology/architecture-constraints.md) | 四层架构详细说明 |
| 工程工作流 | [harness-collab/05-methodology/dev-workflow.md](harness-collab/05-methodology/dev-workflow.md) | 流程图 + 阶段概要 |
| 功能资产总表 | [harness-collab/func.md](harness-collab/func.md) | 功能状态一览 |
| Bootstrap 接入指南 | [harness-collab/06-adapters/bootstrap-guide.md](harness-collab/06-adapters/bootstrap-guide.md) | 新项目接入步骤 |
| Retrofit 接入指南 | [harness-collab/06-adapters/retrofit-guide.md](harness-collab/06-adapters/retrofit-guide.md) | 历史项目接入步骤 |
