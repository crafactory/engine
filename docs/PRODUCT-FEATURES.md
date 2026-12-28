# Crafactory Engine 功能目标与知识工作流

这是 Linux 原生版（NPL/mynpl）的产品功能清单，不是与 Obsidian 已实现等价的声明。旧平台历史提供行为基线，Obsidian 是 Vault 格式和核心交互的直接对标，Roam Research 与 Notion 提供补充模式。每个功能编号在[功能验收用例](PRODUCT-ACCEPTANCE.md)中都有可执行的判定条件。

## 产品定义：先写起来，整理可以晚一些

用户不应为了记一条观察先建目录、定义数据库或切换编辑器。已有 Vault 的用户也不应为了迁移复制一套文档。产品默认是本地、可直接输入的笔记工作台；随着笔记变多，再用链接、属性、视图、图和画布逐层组织。同一份 Markdown 是事实来源，派生索引、查询结果、图和画布文件卡不是第二份笔记。

### 默认编辑方式

原生版已改为默认原位输入和自动保存，格式化仍是子集。要保留的历史行为是直接在 Live 输入，离开活动片段后重新呈现格式，同一文档在 Source、Live、Reading 之间保持撤销历史，表格和任务可原位修改。实际原生证据见[功能验收记录](PRODUCT-ACCEPTANCE.md)。

原生目标拆成三个独立契约：

1. **输入即时生效：** 打开笔记即留在可编辑的 Live Preview。点击正文移动光标，输入和撤销立即反映在同一页面；活动行或选区按需露出 Markdown，其余内容保持格式化。无需点击 Edit、切换弹窗或重新预览。可切 Source 处理复杂语法，主动进入 Reading 才只读。
2. **相关视图及时更新：** 标题、目录、链接和查询随编辑变化，但必须区分草稿与已提交状态。派生视图不得发布尚未落盘的跨文件结果；同页可展示临时预览，保存完成后再使搜索、Base、Dataview、反链和 Canvas 文件卡收敛到同一版本。
3. **写盘自动且可解释：** 停止输入后短暂合并写入，Ctrl+S 立即请求刷新。界面明确区分保存中、已保存、失败和冲突；失败不吞草稿，离开或关闭时不假装保存成功。即时不是每击键同步写盘。中文 IME 的候选态不是一次提交。

### 三条端到端旅程

| 旅程 | 连续操作 | 用户完成了什么 |
| --- | --- | --- |
| J01 研究记录 | 打开现有 Vault → 快捷键打开今天或 Inbox → 原位记下观察、剪贴图片 → 键入 `[[项目名称]]`、选已有笔记或创建 → 标出任务，搜索原文 → 从反链回到上下文 | 在不中断写作的情况下，把临时观察变成能找回的证据；候选态和冲突都不造成内容丢失。 |
| J02 项目推进 | 在项目页用模板开会 → 在正文写决定和任务 → 原位设置类型化状态与截止日期 → 从命名 Base 切到项目看板或日历 → 在表格改单元格、拖动状态 → 同一项目页中的查询更新 → 周会导出 | 一次写入，多处呈现；视图能操作真实笔记或任务，但公式与聚合仍只读。 |
| J03 对照与复用 | 快速打开素材 → 右侧比较来源 → 引用标题或一个稳定块而非复制 → 在 Canvas 排布笔记和证据并连边 → 定位路径和遗漏项 → 重命名仍保留可解析引用 → 离线重开并导出可携带成果 | 研究上下文留在本地，跨笔记证据可追溯，摘要、图与 Canvas 不要求重录笔记。 |

产品面向写作者、个人研究者、维护项目知识库的工程师。新用户靠 Today、New、Open、Search 四个入口起步；重度用户用快捷键、属性和多视图加速。不强制 PARA、日记、块式数据库或项目管理模板；这些是可选工作方式。

## 参考产品比较与取舍

这是对公开帮助与已提交代码的核对，不是安装后逐项黑盒测试。未核实的竞争产品行为不作为缺失或优劣结论。后续兼容性结论必须记录参考版本、平台与输入样例。

| 阶段 | Obsidian：直接对标 | Roam Research：关联思考 | Notion：结构化组织 | Engine 的判断 |
| --- | --- | --- | --- | --- |
| 收集 | 今天的 Daily Note 可自动创建，支持目录、日期格式和模板；Quick switcher 可从键盘打开或创建笔记（[Daily notes](https://help.obsidian.md/plugins/daily-notes)、[Core plugins](https://help.obsidian.md/plugins)）。 | 日期页作为低门槛记录入口，项目组织可以晚些做，段落由可缩进块组成（[Roam 日期页实录](https://interfacelineage.com/roam-bidirectional-links-daily-notes)、[Roam v2 帮助镜像](https://roamdocs.fyi/help/welcome-to-roam-v2)）。 | 通过行内 `+`、斜杠菜单和可移动内容块直接添加内容（[Notion 写作与编辑](https://www.notion.com/help/writing-and-editing-basics)）。 | 采用 Today、Inbox、Quick Open 和原位 `/`，不要求先建知识结构。 |
| 写作 | Live Preview 在光标进入时露出 Markdown；Source 和 Reading 是不同入口；模板在光标处插入（[Views and editing mode](https://help.obsidian.md/edit-and-read)、[Templates](https://help.obsidian.md/plugins/templates)）。 | Enter 新建块，Tab/Shift+Tab 层级变更，`/` 打开行内命令（[Roam v2 帮助镜像](https://roamdocs.fyi/help/welcome-to-roam-v2)）。 | 块可拖动、转换、复制，普通表格和数据库是两类对象（[Notion 写作与编辑](https://www.notion.com/help/writing-and-editing-basics)）。 | 默认 Markdown-first Live Preview；吸收块操作而不强制整篇大纲化。普通 Markdown 表格不是数据库。 |
| 链接与回访 | 支持 Wiki／Markdown 链接、标题及块目标、关联与未关联提及；重命名可更新链接，搜索可按属性和范围收窄（[Internal links](https://help.obsidian.md/links)、[Backlinks](https://help.obsidian.md/Plugins/Backlinks)、[Search](https://help.obsidian.md/plugins/search)）。 | 同一段内容可由稳定块 ID 引用，源块变化同步反映，Shift+点击可在侧栏打开（[Block References](https://roamdocs.fyi/help/block-references)、[Navigation](https://roamdocs.fyi/help/navigation)）。 | 页面可嵌套，正文块内可以用链接或提及指向其他页面（[Notion 写作与编辑](https://www.notion.com/help/writing-and-editing-basics)）。 | 以 Obsidian 可往返的文件、标题和块 ID 为底线；从 Roam 吸收右侧对照、带出处的实时引用，避免隐式写源。 |
| 属性与视图 | 属性保存在 YAML；Bases 在本地文件上建立可编辑、可筛选的多个视图，支持 `.base` 及嵌入（[Properties](https://help.obsidian.md/properties)、[Bases](https://help.obsidian.md/bases)、[Create a base](https://help.obsidian.md/bases/create-base)）。 | 本轮只用已核实的页／块关系来设计引用；不把 Roam 当作文件属性格式基准（[Block References](https://roamdocs.fyi/help/block-references)）。 | 同一组可编辑页面有多个视图，配合分组、筛选、模板及关系汇总（[Notion 项目、文档和会议工作流](https://www.notion.com/help/guides/three-key-databases-for-teams-and-how-to-use-them)、[Relations & rollups](https://www.notion.com/help/relations-and-rollups)）。 | 用 Markdown 属性和一套可重建索引；Base 做视觉视图和类型化写回，Dataview 做可审阅的声明式查询。先保证表格，再做看板、日历和关系汇总。 |
| 整理与交付 | JSON Canvas 支持拖放卡片、边、组、原位卡片编辑、缩放和平移（[Canvas](https://help.obsidian.md/plugins/canvas)）。 | 侧栏并排回看和块级导航适合证据整理（[Navigation](https://roamdocs.fyi/help/navigation)）。 | 按会议、文档、任务和项目建立上下文视图；对同一数据使用表、看板或日历（[Notion 项目、文档和会议工作流](https://www.notion.com/help/guides/three-key-databases-for-teams-and-how-to-use-them)）。 | 图回答「有哪些关系」，Canvas 帮用户排布和表达，Base 用来批阅与更新；三者不互相取代，输出可脱离应用阅读。 |

对标不仅看 UI：Obsidian 的恢复是设备上的快照而不是同步；全局／局部图能按关系范围浏览；Dataview 的 DQL 是单独的社区查询方言，不能用 Obsidian Bases 语法或 Notion 数据库替代（[File recovery](https://help.obsidian.md/Plugins/File+recovery)、[Graph view](https://help.obsidian.md/Plugins/Graph+view)、[Bases syntax](https://help.obsidian.md/bases/syntax)、[Dataview 查询结构](https://blacksmithgu.github.io/obsidian-dataview/queries/structure/)）。Notion 的模板既预填正文也预填属性，适合吸收到「从模板新建」的交互，但不引入重复执行脚本或团队后台（[Notion 数据库模板](https://www.notion.com/help/database-templates)）。

### 旧平台核对与迁移边界

历史证据统一指向清理前的 Git 快照。审计对照旧平台代码、可执行测试、功能台账及 Android 验收记录，不把这些结果计入 Linux NPL 验收。

| 历史行为 | 收录位置与取舍 | 可追溯证据 |
| --- | --- | --- |
| Vault 切换、近用、文件树／上下文菜单、书签、双栏、工作区、命令 | VLT-01/02、NAV-01/02/03；补录悬停预览和阅读现场（NAV-04） | [工作台测试](https://github.com/crafactory/engine/blob/a2e8625f3ec140be98d0b3f2d166913e4bc081aa/e2e/workspace.spec.ts)、[文件菜单键盘用例](https://github.com/crafactory/engine/blob/a2e8625f3ec140be98d0b3f2d166913e4bc081aa/e2e/file-context-menu.spec.ts)、[预览用例](https://github.com/crafactory/engine/blob/a2e8625f3ec140be98d0b3f2d166913e4bc081aa/tests/page-preview.test.ts) |
| 查找替换、格式设置、脚注编辑导航、嵌套 callout、图表与公式、表格／任务、附件和媒体 | EDT-01 至 EDT-08；补录可导航的脚注侧栏（EDT-11）及媒体、编辑偏好，旧版 PDF 是下载而非阅读器 | [历史功能台账](https://github.com/crafactory/engine/blob/a2e8625f3ec140be98d0b3f2d166913e4bc081aa/docs/FEATURE-CHECKLIST.md)、[脚注合同](https://github.com/crafactory/engine/blob/a2e8625f3ec140be98d0b3f2d166913e4bc081aa/docs/FOOTNOTES.md) |
| 模板、斜杠、录音、提取／合并、标签浏览、搜索运算符、全局图 | CAP-02 至 CAP-05、EDT-09、KNO-03/04/06；标签树计数和来源定位纳入验收 | [历史功能台账](https://github.com/crafactory/engine/blob/a2e8625f3ec140be98d0b3f2d166913e4bc081aa/docs/FEATURE-CHECKLIST.md) |
| 命名 Base 的表／列表／卡片、公式、导出；Canvas 节点／边；Dataview 的内联字段、任务、分组、反查及聚合 | DAT-03 至 DAT-08、VIS-01 至 VIS-03；迁移声明式输入，内联表达式与任意脚本不是同一交付 | [Base 模型测试](https://github.com/crafactory/engine/blob/a2e8625f3ec140be98d0b3f2d166913e4bc081aa/tests/bases-views.test.ts)、[Dataview 历史用例](https://github.com/crafactory/engine/blob/a2e8625f3ec140be98d0b3f2d166913e4bc081aa/e2e-desktop/dataview-acceptance.ts) |
| 自动写入／关窗恢复、原生导出、CLI、幻灯片、词数、随机笔记、格式转换；Git 文件状态、差异、暂存、提交、历史和远端测试 | VLT-04/05、IO-02 至 IO-05；Git 先做单 Vault 本地流程，远端验证单列、不自动同步 | [旧版实际落盘](https://github.com/crafactory/engine/blob/a2e8625f3ec140be98d0b3f2d166913e4bc081aa/e2e-desktop/vault.spec.ts)、[Git 用例](https://github.com/crafactory/engine/blob/a2e8625f3ec140be98d0b3f2d166913e4bc081aa/e2e-desktop/git-acceptance.ts) |
| Android 私有 Vault、原生分享 ZIP、二进制附件、配置隔离、真实中文组合输入、Back／后台／旋转的草稿保护、紧凑视图 | IO-06 收录旧私有 Vault 的显式 ZIP 迁移；VLT-04、EDT-03、UX-01 收录 Linux 对应的关闭、失焦、视口变化和 IME 契约，不恢复 Android 应用或设备认证 | [Android 历史边界和证据](https://github.com/crafactory/engine/blob/a2e8625f3ec140be98d0b3f2d166913e4bc081aa/docs/ANDROID.md) |
| 旧 Worker／受信渲染器插件、平台 API、密钥接口、兼容性台账 | 旧运行时、插件目录及执行 ABI 不迁移；文档、任务、Git、可配置外观等终端用户工作流有各自独立的验收 | [插件支持矩阵（历史）](https://github.com/crafactory/engine/blob/a2e8625f3ec140be98d0b3f2d166913e4bc081aa/docs/PLUGIN-SUPPORT-MATRIX.md) |

## 功能清单

优先级按主旅程而非按模块数量：**P0** 代替日常基础工作流的门槛；**P1** Obsidian 核心差距与高频增量；**P2** 吸收其他产品的进阶能力，需要用例与基准支持。状态只描述本分支的原生基线：**部分** 有真实实现但未满足目标，**待做** 尚无目标交互，**子集** 已验证限定输入，仍要继续覆盖。不能用 Electron 的通过记录给 NPL 打勾。

### 捕获、Vault 与工作台

| 编号 | 级别 | 功能行为 | 原生基线 |
| --- | --- | --- | --- |
| VLT-01 | P0 | 打开、创建、切换 Vault；离线使用；打开不修改原文件、配置、目录权限，最近 Vault 可恢复。 | 部分：已有打开和切换 |
| VLT-02 | P0 | 树和文件管理：创建、改名、移动、可恢复删除，冲突时显示目标；同名不误覆盖。 | 部分：浏览、根目录独占创建 |
| VLT-03 | P0 | 文件变更监听、按路径增量刷新；处理中、部分、失败与不可用各有明确状态。 | 部分：后台轮询目录和文件元数据，打开的可编辑笔记比对原字节；清洁笔记刷新、有草稿时提示冲突。不是 OS 事件监听或增量索引 |
| VLT-04 | P0 | 文件写入、草稿、恢复共用事务；外部变化、目录权限、磁盘故障不得吞草稿或毁原文件。 | 子集：自动和手动保存、冲突拒写、已捕获的失败草稿可重启恢复为新文件 |
| VLT-05 | P1 | 版本历史、草稿恢复、改名／移动回滚日志；提供按文件恢复和冲突比对。 | 部分：按 Vault 发现私有恢复副本，显式恢复到新笔记；未做版本历史、强杀前的持续检查点、冲突比对及移动日志 |
| NAV-01 | P0 | 快速打开、命令面板、空状态创建；列表匹配高亮、按键选取，完成后焦点回正文。 | 部分：Quick Open |
| NAV-02 | P0 | 标签页、前后历史、最近、目录跳转、保持位置；工作台从关闭后恢复。 | 部分：标签、历史、目录 |
| NAV-03 | P1 | 书签（页、标题、块、搜索、视图）、分组、右侧并排、固定标签、命名工作区、专注模式。 | 部分：专注模式 |
| NAV-04 | P1 | 鼠标悬停或键盘请求可预览链接目标与引用片段；无需离开正在编辑的笔记，可显式打开目标。 | 待做 |
| CAP-01 | P0 | 一键 New／Inbox／Today；可按标题创建、立即聚焦，存在就打开；不强制字段。 | 部分：三个入口创建／打开后可直接键入，不覆盖已有文件；自定义标题和全局快捷键待做 |
| CAP-02 | P1 | Daily/Unique Note、日历、日期导航、可配置格式、时区与模板；已存在不重复扩展。 | 待做 |
| CAP-03 | P1 | 纯声明式模板与可撤销的斜杠菜单；光标处插入链接、任务、表格、callout、查询和素材。 | 待做 |
| CAP-04 | P1 | 粘贴、拖放、导入图片、文件、音频；安全路径、同名策略、相对引用与预览。 | 待做 |
| CAP-05 | P2 | 音频捕获、引用网页/剪藏、文件批量收集；先离线落盘，权限和复制内容可见。 | 待做 |

### 即时编辑、渲染与内容重构

| 编号 | 级别 | 功能行为 | 原生基线 |
| --- | --- | --- | --- |
| EDT-01 | P0 | Live Preview 默认，点击正文就编辑；同一文档 Source／Live／Reading 保持选区、光标、撤销和滚动。 | 部分：默认原位输入、共享编辑缓冲，Reading 滚动映射待做 |
| EDT-02 | P0 | 稳定源跨度和增量装饰、活动语法局部揭示；多块选区、折叠、长文虚拟化，渲染不会抢焦点。 | 部分：Live 按正文宽度软换行，绘制、命中、垂直导航、选区和 IME 锚点共用视觉行；Source 可横滚。长的多视觉行先按字面 Markdown 显示；未实现增量解析及折叠 |
| EDT-03 | P0 | 自动保存、显式刷新、保存状态；IME、粘贴、大撤销、键盘与鼠标组合，同一操作只有一条事务。 | 子集：确认输入、保存防抖、撤销及冲突；真实 IME 矩阵待验证 |
| EDT-04 | P0 | 标题、强调、链接、列表和嵌套续写；查找替换、段落操作、代码复制与 Markdown 快捷键。 | 部分：源文、基本撤销及阅读 |
| EDT-05 | P0 | 正文任务原位勾选；未确认输入不写盘，嵌入的交互不能修改宿主的同位置文本。 | 子集：普通列表任务原位勾选；嵌入任务无写入口 |
| EDT-06 | P1 | GFM 表格原位编辑：行列增删／重排、对齐、Tab 跨格、类型输入、粘贴 TSV，保留转义及未改字节。 | 部分：Live 正文内直接编辑支持的顶层表格，Enter／Shift+Enter 跨格；选择单元格后可就地增删行列、直接输入新增格，与正文共用撤销。行列重排、修改对齐、Tab 跨格和 TSV 待做 |
| EDT-07 | P1 | 脚注面板／回跳、callouts 折叠、数学、Mermaid、代码高亮、注释、任务、表格、媒体的一致呈现和安全回退。 | 部分：Markdown/GFM、callouts |
| EDT-08 | P1 | 嵌入整页、标题、块、图片／音频／视频、Canvas、Base；PDF 等暂不渲染的文件可显式打开或导出。出处和失效可见，检测循环和深度，默认不跨文件修改。 | 部分：附件占位、Canvas 单独查看 |
| EDT-09 | P1 | 选区提取为笔记、合并、移动段落／块、通过键盘改变层级；预览改动及受影响链接，可撤销。 | 待做 |
| EDT-10 | P2 | 块级专注、块操作菜单、类型转换、跨页块移动；不要求所有段落有稳定 ID。 | 待做 |
| EDT-11 | P1 | 当前笔记的脚注侧栏：命名／内联／重复／未引用脚注、引用与定义回跳，显式转 Source 编辑。 | 待做；不是 EDT-07 的行内渲染 |

### 链接、检索与知识索引

| 编号 | 级别 | 功能行为 | 原生基线 |
| --- | --- | --- | --- |
| KNO-01 | P0 | Wiki／Markdown 链接、相对路径、别名、补全和未建链接；多个目标时让用户选择，从不猜写。 | 部分：Wiki 导航、标题片段 |
| KNO-02 | P0 | 文件／标题／块定位、引用与回跳；改名／移动预览并批量修复可确定引用，不碰代码中的文本。 | 部分：标题片段 |
| KNO-03 | P0 | 反链、外链、上下文、未链接提及、层级标签与计数、目录；点证据片段定位原文，局部结果标注覆盖。 | 部分：目录、Wiki 反链／外链 |
| KNO-04 | P0 | 全文与名称搜索；支持范围、属性、标签、短语，结果高亮和定位；空、语法错和索引中区别处理。 | 部分：有界文本搜索 |
| KNO-05 | P1 | 稳定块引用、复制链接而非内容，右侧引用预览和返回来源；编辑源后各引用更新。 | 待做 |
| KNO-06 | P1 | 全局／局部图、方向、层数、筛选、最短路径、边出处和无结果时覆盖说明。 | 部分：局部图和有界多跳 |
| KNO-07 | P1 | 持久化可重建图／属性／全文索引，增量、并发版本、删除清理；查询接口不绑 UI 或存储后端。 | 部分：内存索引和独立子包 |
| KNO-08 | P2 | 可选的本地语义检索：可取消、模型切换、索引删除、语义与关键词分别呈现，并能回到原文。 | 待做 |

### 属性、Base、Dataview 和任务

| 编号 | 级别 | 功能行为 | 原生基线 |
| --- | --- | --- | --- |
| DAT-01 | P0 | 原位属性编辑与类型：文本、数值、布尔、日期／日期时间、列表、标签、链接；缺失、空、零、false 语义不同。 | 部分：Live 属性表可编辑已有文本、数值、布尔、日期和标量列表；`tags` 以独立标签逐项增删、编辑，支持流式及块式列表；其它块列表目前不能改项数。写回共用撤销与冲突保护；新增／删除一般属性、改类型和不支持的 YAML 仍用 Source。 |
| DAT-02 | P1 | 全库属性检索、类型选择、重命名预览、安全迁移与撤销，未知 YAML 不被重排或重写。 | 待做 |
| DAT-03 | P1 | Base 命名表／列表／卡片、列、排序、筛选、分组、配置持久化；支持受控 `.base` 转入/回写及嵌入。 | 部分：Vault 属性表支持临时列、筛选和类型化排序；独立 Saved Bases 只读打开命名表视图，支持列顺序、行数限制和源笔记跳转。筛选、公式及未知键拒绝并就地提示；未做定义写回、嵌入或其他视图类型 |
| DAT-04 | P1 | Base 写回单元格、键盘导航、多格提交和可撤销操作；非法值只影响草稿，提交写回 Markdown 唯一来源。 | 部分：原位编辑支持类型的现有值；Tab／Shift+Tab 保存当前格后按表格顺序前进／后退，跳过空缺或不支持的格。Enter 保存（文本 Ctrl+Enter），Esc 取消当前草稿；无效值、IME 候选或外部冲突不写盘、不跳格。保留未改源字节，可撤销最近一次提交；不是多格事务。多格提交和公式待做 |
| DAT-05 | P1 | Dataview 的内嵌 LIST／TABLE／TASK、目录／标签／属性／链接来源、普通 Markdown 内联字段和声明式行内值、排序分组和错误定位；有界执行，不执行脚本。 | 子集：LIST／TABLE 支持文件夹和 front matter 标签用 AND／OR 组合、类型化筛选、排序和限制；来源括号与否定、正文标签、TASK 与分组待做 |
| DAT-06 | P1 | 文档任务视图与项目回看：查找未完成项、跳转来源、复查后可勾选正确源任务；不等同任意结果可编辑。 | 待做 |
| DAT-07 | P2 | 同源数据派生看板、日历、时间线；看板拖动修改状态，日历修改合法日期，工作区布局与数据独立。 | 待做 |
| DAT-08 | P2 | 显式关系属性、双向查看、无脚本公式、引用聚合；展示零值、缺值与循环，公式格不可写。 | 待做 |

### Canvas、交付与质量

| 编号 | 级别 | 功能行为 | 原生基线 |
| --- | --- | --- | --- |
| VIS-01 | P1 | JSON Canvas 阅读、文本／笔记／外链／组节点、稳定命中、缩放平移、键盘访问、返回笔记现场。 | 部分：预览和文件卡跳转 |
| VIS-02 | P1 | 创建、移动、缩放、选择、多选、连边、分组、标签、文本卡原位编辑与事务撤销；保存时保留未知字段。 | 部分：选中文本卡后在画布卡片位置直接输入，支持 Ctrl+Enter 保存、Esc 取消和撤销最近一次编辑；只替换目标 JSON 字符串，保留未知字段和未改字节。创建、几何、连边及分组写回待做 |
| VIS-03 | P2 | 丰富卡片（媒体和 Base）、小地图、布局、从文本卡提取为文件；文件卡对源文的写入要显式。 | 待做 |
| IO-01 | P0 | 直接打开既有 Obsidian Vault；保留 Markdown、YAML、附件、JSON Canvas、Base 文件和未支持语法。默认不导入或执行配置／插件。 | 部分：现有 Vault 读取，支持部分格式 |
| IO-02 | P1 | 单篇 Markdown、自包含 HTML、PDF、Vault ZIP 备份与恢复；提供失效链接和未导出内容报告。 | 待做 |
| IO-03 | P2 | 明示损失的 Roam／Notion／通用文件导入、格式转换、批量附件映射；同时提供只预览的 dry run。 | 待做 |
| IO-04 | P2 | CLI／深链、幻灯片、词数／随机笔记、工具与地图、受限网页参考；不把应用变成通用浏览器。 | 待做 |
| IO-05 | P1 | 单 Vault Git 状态、工作树／暂存区差异、本地暂存与取消暂存、提交与历史；远端先做显式、隔离测试，不自动同步。 | 待做 |
| IO-06 | P1 | 预览并显式迁移旧私有 Vault 的 ZIP；Markdown 和二进制附件原样保留，旧布局、属性类型或插件元数据仅识别并报告，不自动执行或覆盖。 | 待做；不是恢复旧运行时 |
| UX-01 | P0 | 支持浅色／深色、紧凑窗口、键盘导航和焦点恢复、读屏名称、缩放、可读对比与中文 IME。 | 部分：主题、紧凑布局、带文字标签及选中样式的 Base／Canvas 图标、带原始 Engine 标识的首页按钮、捕获后直接键入；系统 IME 和读屏待验 |
| UX-02 | P1 | 持久化编辑与布局偏好（拼写、行号、折行、减少动态效果）、可配置快捷键与冲突检测、本地化、字体、声明式主题覆盖；设置不打断编辑。 | 部分：切色和专注入口 |
| QLT-01 | P0 | 保证文件身份、UTF-8／BOM、LF／CRLF、不相关字节和本地路径边界；不自动执行 Vault 中脚本、远程链接或嵌入。 | 部分：存储边界与冲突用例 |
| QLT-02 | P0 | 大文档／大 Vault 的明确延迟预算、回归分档和可观测索引进度；相同输入和版本可重复。 | 部分：资源上限、原生验证器 |
| QLT-03 | P1 | 可重用布局／编辑／绘制原语，按功能子包提供公共契约；CI 验证真实 Linux 构建和 GPU 帧，不靠旧平台通过数。 | 部分：现有子包与 Vulkan CI |

## 开发顺序和非目标

1. **第一道门槛是写作闭环。** 先做源跨度、草稿/保存事务与索引版本，再把 Live Preview、即时输入、任务、捕获、链接和索引刷新串成 J01。不用另一套内容模型替代 Markdown，不为新按钮轮番造孤立窗口。
2. **接着是结构化工作流。** 复用同一编辑事务做属性和 Markdown 表格原位编辑，再做命名 Base、DQL 扩展、模板／斜杠和项目回看，完成 J02。Notion 式视图依赖真实可写属性，不反向定义文件格式。
3. **最后做更深的切换、空间和可携带性。** 块级引用、多窗格、Canvas 编辑、图/搜索索引更新和导出先完成 J03，再按真实查询收益评估本地向量和高级计算。索引先按接口和数据规模选择存储，不先上独立云数据库。

不恢复 Electron／Android CI，不迁移旧 Worker／Node／DOM 插件宿主，不以 Obsidian 社区插件 ABI、DataviewJS、模板脚本、任意 JS 解释器为交付前提。保留用户数据及原有不识别结构，用内置功能替代高频插件工作流。Obsidian Sync、Publish、团队实时协同、云账户和跨平台发行不在此 Linux 里程碑；潜在线程讨论、知识图和看板需求不等于引入 Notion 权限/服务器模型。

交付衡量看整条路径是否能完成：首次捕获不进设置，默认编辑零模式切换；任务、状态和查询从来源到视图一致；重启后文件与关键工作区可恢复；回归中没有静默丢字节。性能与证据格式见[验收用例](PRODUCT-ACCEPTANCE.md#performance-gates)。
