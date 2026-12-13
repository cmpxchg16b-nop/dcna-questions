# Changelog

本项目所有准备保留在仓库中的实质性修改均应记录在此文件中，包括题库、代码、资源、测试、配置和项目治理文档的变更。

## 记录规则

- 当前采用 `v0.x` 版本号；既有版本为 `v0.0.1`—`v0.0.4`，后续文档治理基线为 `v0.1.0`。
- 尚未形成正式版本的修改统一放入 `Unreleased`，不得虚构发布日期、提交号或 Git 标签。
- 每次修改按 `Added`、`Changed`、`Fixed`、`Removed`、`Documentation`、`Testing` 等类别记录；不适用的类别无需保留空标题。
- 条目应说明实际修改、涉及对象、技术影响和验证结果；没有执行的验证不得写成已通过。
- 形成正式版本时，再将相应条目移入具体版本，并记录日期及实际存在的提交或标签。
- `v0.0.1`—`v0.0.4` 为根据既有 Git 标签和提交主题补记的历史摘要；完整细节以 Git 历史为准。

## [Unreleased]

### Added

- 新建根目录 `AGENTS.md`，规定 DCNA 题库修改前后必须读取、参考并回写专题设计文档，并要求所有实质性修改同步记录到本文件。
- 新建本 `CHANGELOG.md`，建立从既有 `v0.0.x` 到后续 `v0.x` 版本的持续变更记录。
- 扩展 `exams/exam.xsd` 和 Go 题库模型：题目支持多值业务 `label`、整体 `explanation` 与多条 `reference`，选择题选项支持独立 `explanation`；旧 XML 结构保持兼容。
- DCNA 第 1 题新增完整元数据示范：5 个业务标签、全部 5 个选项的正误理由、整体解析及 RFC 1997／RFC 4271 参考链接；未开展其余 31 题的全库补齐。
- 练习模式在点击“检查”后展示逐项解析、整体解析和参考资料，支持随机选项顺序，并将选项控件与解析文本顶部对齐。
- 新增根目录 `docker-compose.yaml` 示例，Compose 项目名为 `exam-server`，启动参数对齐 VPS 上的 `exam-server.service`，端口为 `18971`，并提供运行时配置、签名目录挂载及 `.env`／`.env.local` 注入方式。

### Changed

- Dockerfile 新增前端静态构建 stage，依据锁文件安装依赖并生成 `web/exam-lab/out`，再交由 Go builder 嵌入；多平台镜像构建不再依赖宿主机预先生成前端产物，构建上下文会排除宿主机 `.next` 和 `out`。
- 容器默认启动参数对齐 `vie1` 的 `exam-server.service`，内置 `assets`、`exams-dn42`、`exams-ncc-arl` 和 `exams-carc`；`serverConfig.xml`、签名证书私钥及 dotenv 文件不进入构建上下文或镜像，改由运行时挂载或注入。

### Fixed

- 练习题下发阶段同步剥离选项解析、整体解析和参考链接，防止新增元数据在点击“检查”前泄露答案提示；认证考试仍不返回原题及学习反馈。
- 选择题选项控件与选项文字对齐：`QuestionCard` 的单选、复选控件新增 `mt: -9px; mb: 9px`，抵消 `alignItems: flex-start` 下 42px 高控件（24px 图标 + 上下各 9px 内边距）与 24px 首行行盒之间的半差值；圆点/复选框中心原先比首行文字中心低约 9px，修复后偏差约 0.25px，行高仍为 42px，命中区域与水波纹仍以首行为中心；有无检查提示两种状态表现一致。
- 题干与答题区域间距：题干 `Typography` 由 `gutterBottom`（约 5.6px）改为 `mb: 2`（16px），单选题、多选题、拖拽题统一生效，并与检查结果 Alert 上下已有的 16px 间距一致。
- 第 10 题：将题干与答案错位的问题重写为 OSPFv2 virtual link 和非 stub transit area 场景；正确答案编号保持 `3`。
- 第 30 题：统一为选择两项，明确地址分配及回程路由前提；正确答案由 `x、y、z` 修正为 `x、y`，不再把直连 LAN 经 PC-1 的静态路由作为必要操作。
- 第 35 题：明确每条汇总路由恰好覆盖两个 `/24`、不包含额外地址空间且至少提供 400 个可用 IPv4 地址；正确答案保持 `x、y`。
- 全库英文：审查全部 32 题，修订第 4、6—9、11—20、22—29、31—34 题及考试描述，处理语法、主谓一致、冠词、拼写和不地道表达，并统一部分术语及 RFC 编号格式；本次语言校对未改变任何答案。

### Documentation

- 回写 `docs/DCNA题库长期提升演进追踪.md`：完成 `DCNA-QA-001`—`DCNA-QA-004`，补充第 10、30、35 题的技术依据、实际答案变化、英文校对范围、验证结果和变更台账。
- 更新 README 的 XML 编写说明及 DCNA 演进文档：记录 `DCNA-META-001` 已完成、元数据展示边界、1/32 实际覆盖率，并新增后续全库补齐任务 `DCNA-META-002`。
- 更新 README 容器运行说明，改用 Compose 示例和 `18971` 端口，说明运行时配置、签名密钥及非 root 用户的读取权限要求。
- 回写 `docs/DCNA题库长期提升演进追踪.md` 的容器默认资源打包台账；本轮未修改题库 XML、答案、题量或领域分布。
- 更新 `AGENTS.md`：合并通用最小改动与格式化纪律，明确禁止无意义格式收尾、禁止覆盖已有成果、禁止脚本／重定向／下载覆盖受追踪文件，并补充异常大 diff 处置和按需跨会话 note 规则；通读参考项目 `.ai/memories/1.md`—`8.md` 后，进一步记录 YAML 覆盖事故的完整因果链、配置漂移与重建风险、停止信号和恢复证明要求；未搬入 Ansible/Kubernetes 专属部署条款。
- 新建 `.ai/memories/1.md`：本仓库首个跨会话 note，记录选项控件对齐与题干间距两个显示问题的复现、根因、修改内容、验收方式和实测数据。
- 更新 `AGENTS.md` 的「跨会话 Note/Memory」章节：参考外部项目的 note 工作流，改为“实质性修改必须建 note 留痕”，并补充 note 位置、顺序编号、frontmatter、正文结构、计划→执行→回填→收尾流程及 subagent 结论回写要求。
- 新增 `AGENTS.md` 的「组合式验收（表格化矩阵）」章节：把本次“维度枚举 → 一行一个组合 → 数值判定”的验收做法规范化（何时使用、九步流程、表格示例、常见反例），并在「验证要求」中指向该章节。
- 新增 `AGENTS.md` 的「文档敏感信息约束」章节：禁止文档出现真实用户姓名（或其英文名、拼音等）、账号名、系统用户名、真实公司名称、真实产品名称和疑似商业元素的名称，引用外部对象时使用中性描述，已有镜像名称按现状保留；要求提交前扫描本次新增或修改的文档内容，命中即改写后再提交；本次扫描命中的 MUI、Prettier、Zed、Docker、Helm、Kubernetes、Go、Node、npm、Ansible、GitHub、Google、Microsoft、Cisco 列入白名单；开源、公开、周知的名称不计入本约束。

### Testing

- 本轮容器部署变更：`docker compose -f docker-compose.yaml config --quiet` 通过；`linux/arm64` 本地镜像构建通过；使用 `serverConfig.xml.example` 运行时挂载完成容器冒烟，首页和认证后的 `/api/examdocs` 均返回 200，成功加载 DC-01（32 题）、3 份 NCC-ARL 和 3 份 CARC，共 7 份考试；`go test ./...` 全部通过。未在本轮重新推送远端镜像。
- Dockerfile 内的前端 `npm ci`、`npm run build` 及两种目标架构的 Go 编译均通过；通过指定 HTTP 代理执行 `docker buildx build --platform linux/amd64,linux/arm64 --push`，成功推送 `registry.tiancha.me/examserver:12131706`。`docker buildx imagetools inspect` 确认远端清单包含 `linux/amd64` 和 `linux/arm64`，清单 digest 为 `sha256:edd23b3b66fe1bf7e93d9b2e8f730dbdced3757b1917268a9d3fb4d8a5cfeb1f`。
- `xmllint --noout --schema exams/exam.xsd exams-dn42/dcna-dc-01.xml`：通过；另外 8 份现有 XML 也全部通过扩展后的 Schema，确认旧结构兼容。
- `go test ./...`：通过，包含 E2E、元数据 XML 往返、业务标签保留及检查前解析防泄露等回归。
- `npm run lint`、`npm run build`：通过；`go build -o bin/server ./cmd/server`：通过，浏览器验证使用包含最新前端的二进制。
- 内置浏览器实测 DCNA 第 1 题：随机选项顺序下，检查前接口不含解析和参考链接，错误作答并检查后正确显示全部逐项理由、整体解析和两条 RFC 链接；选项控件顶部对齐复验通过。
- 选项对齐与题干间距修复的验证：`npm run lint`、`npm run build`、`go test ./...` 均通过；本地 `:8081` 加载 DC-01 练习模式（Seekable）用浏览器实测深色／亮色 × 宽屏（1440×622）／窄屏（390×844）× 未选中／已选中并 Check × 有提示（第 1 题）／无提示（第 9 题）共 16 种组合，另测多选、拖拽、带附图单选；控件中心与首行文字中心偏差由 9.25px 降至 0.25px，题干到首个选项间距由 5.6px 增至 16px，检查后题干→Alert、Alert→选项均为 16px；逐行结果见 `.ai/memories/1.md`。
- 多平台镜像：使用 `examserver-multiarch-proxy` 构建器执行 `docker buildx build --platform linux/amd64,linux/arm64 --build-arg HTTP_PROXY/HTTPS_PROXY=http://192.168.1.4:7897 -t registry.tiancha.me/examserver:12132351 --push`，成功推送；`docker buildx imagetools inspect` 确认远端清单包含 `linux/amd64` 与 `linux/arm64`，清单 digest 为 `sha256:2ba612cc1170041e226bbaedc1a9fa622a0b0b0f6e4f044315f562f883e8a43f`。静态内容检查（非运行验证）：从 amd64 清单取出的二进制内含 `{mt:"-9px",mb:"9px"}`，与本地构建产物一致，确认镜像包含本次前端修复。`docker-compose.yaml` 的 image 标签仍为 `12131706`，本轮未改。
- `git diff --check`：通过。
- 题库结构保持为 32 题；本轮质量修复及元数据示范未改变题型、分值、正确答案或领域分布。

## [v0.1.0] - 2026-11-21

提交：`bcb1fe3`（`docs: add DCNA improvement roadmap`）。

### Added

- 新建 `docs/DCNA题库长期提升演进追踪.md`，形成 DCNA 题库的设计基线、能力模型、分阶段路线图、实施规范、任务看板和变更台账。
- 规定后续每次 DCNA 题库改进前必须读取和参考专题文档，改进后必须回写实际进展。
- 在 README 的 TODO 中加入基于 WebRTC 的视频 AI Agent 模拟面试方向，作为客观题之外的补充评估设想。

### Documentation

- 记录当前 32 题的题型、分值、领域和 exhibit 基线。
- 制定首批 40 题及第二阶段 20 道运营商专题题的演进计划。

## [v0.0.4] - 2026-08-08

标签对应提交：`0eaf05c`。

### Testing

- 建立通过当时冒烟测试的版本基线；详细修改内容见该标签对应的 Git 历史。

## [v0.0.3] - 2026-08-07

标签对应提交：`acc8278`。

### Added

- 增加与用户关联的虚拟文件系统，支持动态上传考试文档。

## [v0.0.2] - 2026-08-06

标签对应提交：`ee30899`。

### Added

- 增加基础用户子系统。

## [v0.0.1] - 2026-08-04

标签对应提交：`dddc9e0`。

### Added

- 建立匿名用户会话的基本交互能力。
