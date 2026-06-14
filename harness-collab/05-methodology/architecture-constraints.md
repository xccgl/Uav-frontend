# 架构约束文档

本文档定义 Spring Boot Harness 模板强制执行的四层架构规则。所有在 Harness 工作区下开发的 Spring Boot 项目必须遵守这些约束，AI 助手在生成代码时会自动检查并执行这些规则。

---

## 四层架构概览

```
┌─────────────────────────────────────────────────────────┐
│                    客户端（HTTP 请求）                     │
└─────────────────────────┬───────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────┐
│  controller 层（表现层）                                   │
│  职责：接收 HTTP 请求，参数校验，调用 service，返回响应      │
│  包路径：{basePackage}.controller                         │
└─────────────────────────┬───────────────────────────────┘
                          │ 调用（单向）
                          ▼
┌─────────────────────────────────────────────────────────┐
│  service 层（业务逻辑层）                                  │
│  职责：实现业务逻辑，编排 domain 和 repository 操作         │
│  包路径：{basePackage}.service                            │
└──────────┬──────────────────────────┬───────────────────┘
           │ 使用                      │ 调用（单向）
           ▼                          ▼
┌──────────────────────┐  ┌──────────────────────────────┐
│  domain 层（领域层）  │  │  repository 层（数据访问层）   │
│  职责：领域模型、DTO  │  │  职责：数据库 CRUD 操作        │
│  包路径：.domain     │  │  包路径：.repository           │
│  ← 被 service 使用   │  │  ← 被 service 调用            │
└──────────────────────┘  └──────────────────────────────┘
                                       │
                                       ▼
                          ┌────────────────────────┐
                          │  数据库（MySQL/PostgreSQL）│
                          └────────────────────────┘
```

**合法依赖方向**：
- `controller` → `service`（controller 调用 service）
- `service` → `domain`（service 使用 domain 对象）
- `service` → `repository`（service 调用 repository）
- `repository` → `domain`（repository 操作 domain 实体）

---

## 各层详细说明

### controller 层（表现层）

**职责**：
- 接收并解析 HTTP 请求（路径参数、查询参数、请求体）
- 执行请求参数校验（使用 `@Valid` 注解）
- 调用 service 层执行业务逻辑
- 将 service 返回结果包装为统一响应格式
- 处理 HTTP 状态码映射

**允许的注解**：
- `@RestController`、`@RequestMapping`、`@GetMapping`、`@PostMapping` 等
- `@Valid`、`@Validated`（参数校验）
- `@PathVariable`、`@RequestParam`、`@RequestBody`（参数绑定）

**禁止事项**：
- ❌ 禁止直接注入 `Repository` 接口
- ❌ 禁止在 controller 中编写业务逻辑（if/else 业务判断）
- ❌ 禁止直接操作数据库（SQL 语句、JPA 操作）
- ❌ 禁止在 controller 中处理事务（`@Transactional`）

### service 层（业务逻辑层）

**职责**：
- 实现核心业务逻辑
- 编排多个 repository 操作（事务管理）
- 执行业务规则校验
- 将 domain 实体转换为 DTO（或使用 MapStruct）
- 处理业务异常

**允许的注解**：
- `@Service`（Spring 组件注解）
- `@Transactional`（事务管理）
- `@Autowired` 或构造器注入

**禁止事项**：
- ❌ 禁止直接处理 HTTP 请求/响应（`HttpServletRequest`、`ResponseEntity`）
- ❌ 禁止返回 HTTP 状态码
- ❌ 禁止包含 Spring MVC 相关注解（`@RequestMapping` 等）

### domain 层（领域层）

**职责**：
- 定义领域实体（JPA Entity 或 MyBatis 映射对象）
- 定义数据传输对象（DTO、Request、Response）
- 定义枚举类型
- 定义值对象（Value Object）

**允许的注解**：
- JPA 注解：`@Entity`、`@Table`、`@Column`、`@Id` 等
- 验证注解：`@NotNull`、`@Size`、`@Email` 等
- Lombok 注解：`@Data`、`@Builder`、`@AllArgsConstructor` 等

**子包建议**：
- `domain.entity`：数据库实体
- `domain.dto`：数据传输对象
- `domain.query`：查询条件对象
- `domain.enums`：枚举类型

**禁止事项**：
- ❌ 禁止包含 `@Service`、`@Repository`、`@Controller` 注解
- ❌ 禁止注入 Spring 组件
- ❌ 禁止包含业务逻辑方法

### repository 层（数据访问层）

**职责**：
- 数据库 CRUD 操作
- 自定义查询方法
- 数据库实体与领域对象的转换

**允许的注解**：
- `@Repository` 或 `@Mapper`（MyBatis）
- `@Query`（JPA 自定义查询）

**禁止事项**：
- ❌ 禁止包含业务逻辑
- ❌ 禁止调用 service 层
- ❌ 禁止返回 HTTP 相关对象
- ❌ 禁止直接使用 controller 层的请求/响应对象

---

## config 层（配置层）

**职责**：
- Spring 框架配置（`@Configuration` 类）
- 安全配置（Shiro、Spring Security）
- CORS 配置
- 拦截器注册
- 数据库连接池配置

**允许的注解**：
- `@Configuration`、`@Bean`
- `@EnableWebMvc`、`@EnableCaching` 等

---

## common 层（公共层）

**职责**：
- 工具类（StringUtils、DateUtils 等）
- 公共常量
- 统一响应包装类（如 `R<T>`、`PageResult<T>`）
- 基础异常类

**允许的注解**：
- 无特殊限制

**禁止事项**：
- ❌ 禁止依赖 controller、service、domain、repository 层

---

## exception 层（异常层）

**职责**：
- 自定义业务异常类
- 全局异常处理器（`@RestControllerAdvice`）
- 异常码枚举

**允许的注解**：
- `@RestControllerAdvice`、`@ExceptionHandler`

**禁止事项**：
- ❌ 禁止依赖 controller、service、domain、repository 层

---

## 依赖方向总结

```
config ────────────────────────────────────────────────┐
   │                                                    │
   │  可以依赖所有层                                      │
   │                                                    │
   ▼                                                    │
controller ────► service ────► repository ────► DB     │
   │                │             │                      │
   │                │             │                      │
   │                ▼             ▼                      │
   │             domain ◄─────────┘                      │
   │                                                    │
   ▼                                                    │
common ◄───────────────────────────────────────────────┘

exception ◄────────────────────────────────────────────┘

箭头 = 合法依赖方向
```

**关键规则记忆**：
1. **controller → service → repository → DB**（自上而下调用链）
2. **所有层都可以使用 domain**（领域对象在各层间传递）
3. **common 和 exception 不依赖任何业务层**（独立工具层）
4. **config 可以依赖所有层**（配置层需要访问各层组件）
