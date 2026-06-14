# 工程工作流文档（Dev_Lifecycle）

本文档以流程图形式描述 Spring Boot Harness 模板定义的完整研发生命周期（Dev_Lifecycle），供 AI 助手和开发者在整个开发过程中随时参考。

---

## Dev_Lifecycle 六阶段流程图

```mermaid
flowchart TD
    Start([🚀 开始新功能开发]) --> Phase1

    subgraph Phase1["阶段 1：需求分析"]
        P1A[开发者描述功能需求] --> P1B[AI 助手引导填写需求文档模板]
        P1B --> P1C[创建 01-product-specs/{功能名}-spec.md]
        P1C --> P1D{开发者确认\n需求文档？}
        P1D -->|否，需要修改| P1B
        P1D -->|是| GATE1
    end

    GATE1{{"🔒 GATE-01\n需求文档已确认？"}} -->|通过| Phase2
    GATE1 -->|未通过| P1B

    subgraph Phase2["阶段 2：技术设计"]
        P2A[AI 助手基于需求提出技术方案] --> P2B[填写设计文档模板]
        P2B --> P2C[创建 02-design-docs/{功能名}-design.md]
        P2C --> P2D{开发者确认\n设计文档？}
        P2D -->|否，需要调整| P2B
        P2D -->|是| GATE2
    end

    GATE2{{"🔒 GATE-02\n设计文档已确认？"}} -->|通过| Phase3
    GATE2 -->|未通过| P2B

    subgraph Phase3["阶段 3：编码实现"]
        P3A[AI 助手按设计文档生成代码] --> P3B{代码符合\n分层架构约束？}
        P3B -->|否| P3C[修正包路径\n和依赖关系]
        P3C --> P3A
        P3B -->|是| P3D[同步生成测试类]
        P3D --> P3E[添加 Javadoc 注释]
        P3E --> GATE3
    end

    GATE3{{"🔒 GATE-03\n代码符合约束？\n测试类已创建？"}} -->|通过| Phase4
    GATE3 -->|未通过| P3A

    subgraph Phase4["阶段 4：测试验证"]
        P4A[执行 mvn clean verify] --> P4B{测试全部\n通过？}
        P4B -->|否| P4C[修复失败测试]
        P4C --> P4A
        P4B -->|是| P4D{覆盖率\n≥ 80%？}
        P4D -->|否| P4E[补充测试用例]
        P4E --> P4A
        P4D -->|是| P4F[创建 03-exec-plans/{功能名}-exec-plan.md]
        P4F --> GATE5
    end

    GATE5{{"🔒 GATE-05\n覆盖率 ≥ 80%？\n执行记录已创建？"}} -->|通过| Phase5
    GATE5 -->|未通过| P4E

    subgraph Phase5["阶段 5：文档同步"]
        P5A[更新 04-api-docs/{模块}-api.md] --> P5B[更新 func.md 功能状态]
        P5B --> P5C{API 文档\n已更新？}
        P5C -->|否| P5A
        P5C -->|是| GATE6
    end

    GATE6{{"🔒 GATE-06/07\nAPI 文档已更新？\nfunc.md 已更新？"}} -->|通过| Phase6
    GATE6 -->|未通过| P5A

    subgraph Phase6["阶段 6：CI 发布"]
        P6A[创建 Pull Request] --> P6B[GitHub Actions 执行构建]
        P6B --> P6C{CI 全量\n通过？}
        P6C -->|否| P6D[查看失败报告\n修复问题]
        P6D --> P6B
        P6C -->|是| P6E[Code Review 通过]
        P6E --> P6F[合并到主干]
        P6F --> GATE8
    end

    GATE8{{"🔒 GATE-08\nCI 全量通过？\nPR 已合并？"}} -->|通过| End
    GATE8 -->|未通过| P6D

    End([✅ 功能交付完成\n更新 func.md 状态为"已交付"])

    style Phase1 fill:#E3F2FD,stroke:#1565C0
    style Phase2 fill:#E8F5E9,stroke:#2E7D32
    style Phase3 fill:#FFF3E0,stroke:#E65100
    style Phase4 fill:#F3E5F5,stroke:#6A1B9A
    style Phase5 fill:#E0F2F1,stroke:#00695C
    style Phase6 fill:#FCE4EC,stroke:#880E4F
    style GATE1 fill:#FF8F00,color:#fff
    style GATE2 fill:#FF8F00,color:#fff
    style GATE3 fill:#FF8F00,color:#fff
    style GATE5 fill:#FF8F00,color:#fff
    style GATE6 fill:#FF8F00,color:#fff
    style GATE8 fill:#FF8F00,color:#fff
```

---

## 阶段概要速查

| 阶段 | 关键产出物 | 核心检查点 |
|------|-----------|-----------|
| 1. 需求分析 | `01-product-specs/{功能名}-spec.md` | GATE-01：需求文档已确认 |
| 2. 技术设计 | `02-design-docs/{功能名}-design.md` | GATE-02：设计文档已确认 |
| 3. 编码实现 | Controller + Service + Repository + Domain + Test | GATE-03/04：分层合规 + 测试同步 |
| 4. 测试验证 | `03-exec-plans/{功能名}-exec-plan.md` | GATE-05：覆盖率 ≥ 80% |
| 5. 文档同步 | `04-api-docs/{模块}-api.md` + `func.md` | GATE-06/07：文档已更新 |
| 6. CI 发布 | PR 合并 | GATE-08：CI 全量通过 |

---

## 多项目工作区使用说明

本工作区支持在同一根目录下管理多个 Spring Boot 子项目，Harness 的规范对所有子项目自动生效。

### 子项目文档结构

每个子项目可选择以下两种文档组织方式：

**方式一：集中管理（推荐）** — 文档放在 `harness-collab/` 下统一管理
```
harness-collab/01-product-specs/my-service-spec.md
harness-collab/02-design-docs/my-service-design.md
```

**方式二：分散管理** — 文档放在各子项目的 `docs/` 目录下
```
my-service/docs/01-product-specs/my-service-spec.md
my-service/docs/02-design-docs/my-service-design.md
```

无论采用哪种方式，都必须在 `harness-collab/func.md` 中登记功能状态和文档链接。
