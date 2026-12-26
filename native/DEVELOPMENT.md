# Crafactory Engine NPL 开发手册

后续开发以 Linux 上的 NPL/mynpl 工作台为准。它打开现有 Markdown Vault，
支持原位 Live/Source 输入、自动保存和基础捕获，不加载 Electron 或 Obsidian 插件。Electron、Node.js/Web
和 Capacitor Android 保持冻结，不作为新功能的实现目标。

[功能目标与知识工作流](../docs/PRODUCT-FEATURES.md)是唯一产品清单；用
[功能验收用例](../docs/PRODUCT-ACCEPTANCE.md)核对行为、失败路径与通过证据。
当前 Live 可编辑并呈现基础语法，复杂 Markdown 与 Dataview 仍要进入 Reading。

## 构建与验证

| 路径 | 触发方式 | 做什么 |
| --- | --- | --- |
| [Native Vault](../.github/workflows/native-vault.yml) | `native/`、`pkgs/` 或工作流变更的 PR 和 `main` 推送；也支持手动触发 | 准备锁定的 mynpl，分别以 `npl --locked test` 验证九个子包与工作台，再用 `npl --locked build` 构建原生二进制，上传验证脚本生成的原生截图。新提交会取消同一 ref 上未完成的旧验证。 |
| 本地开发 | `bash native/verify-linux.sh` | 运行与 CI 相同的测试、构建和截图；输出目录为 `native/build/verify.*`。 |
| Electron、Web、Android | 不再由 CI 运行 | 移除了 Node/Playwright 验证、三平台 Electron 打包、Android APK/模拟器测试，以及手动 Linux 预发布和插件语料工作流。原始脚本、源码和历史产物仍可追溯。 |

CI 构建的是 Linux 开发二进制，不打包或发布安装器，也不代表 Windows、macOS
或 Android 的原生支持。冻结前的工作流可在
[历史提交](https://github.com/crafactory/engine/tree/f7dc63ca0f18e6415ac116e117bed4241204bc7d/.github/workflows)查看；
[旧版本发布](https://github.com/crafactory/engine/releases)不受此切换影响。

### 本地启动

1. 安装 NPL SDK，并确保 `npl` 在 `PATH` 上。Ubuntu 依赖见
   [Native Vault 工作流](../.github/workflows/native-vault.yml)；Vulkan 无独立 GPU 时可用 Mesa 软件驱动。
2. 在仓库根目录运行 `bash native/verify-linux.sh`。SDK 前缀若不在
   `npl` 所在 `bin/` 的上一级，设置 `NPL_TOOLCHAIN`。
3. 按[运行指南](README.md)启动验证脚本打印的 `engine-native`，
   先打开 `native/tests/fixtures/vault`，再用自己的 Vault 副本验收。

脚本先按 [mynpl.rev](mynpl.rev) 检出依赖并准备 wgpu-native，由 NPL 包驱动构建 Linux UI 库，随后使用
[`package.meta`](package.meta) 和 [`package.lock`](package.lock) 做锁定验证。
改动依赖或库声明后，先运行相应的 `npl --manifest pkgs/<包名>/package.meta pkg resolve`，
再运行 `npl --manifest native/package.meta pkg resolve`，提交更新后的锁文件。
单跑子包使用 `npl --manifest pkgs/<包名>/package.meta --locked test`。文档包需要
`bash native/bootstrap-mynpl.sh` 准备解析器；文章渲染包的测试还需要验证脚本准备的
mynpl 原生库和 SDK 库路径。CI 的 SDK selector 当前为 `master`，会在日志记录
实际提交；mynpl pin 不等于 SDK pin。排查行为差异时先对齐 SDK 提交、mynpl pin、
Vulkan 驱动和字体，而不是更新锁文件碰运气。
mynpl 使用[多包 UI](https://github.com/npl-lang/mynpl/pull/5)：通过 `(npl ui)` 聚合包
获得公开组件，不再引入 Engine 已不用的 Fieldbook 示例依赖。[mynpl #6](https://github.com/npl-lang/mynpl/pull/6)
新增静态链接元数据；Engine 继续显式使用 shared 模式，本次不增加静态打包矩阵。升级 mynpl pin 后，如本地已有旧检出，
先移走 `native/.deps/mynpl`，再重跑验证脚本。

### 常见问题

- **找不到 UI 原生库：** 先运行验证脚本；手动启动时设置
  `NPL_NATIVE_PATH` 和需要的 `LD_LIBRARY_PATH`，见[运行指南](README.md)。
- **窗口打不开但构建成功：** 分别检查 X11 会话与 Vulkan。无桌面的环境先运行
  `--headless light VAULT NEW-OUTPUT.ppm`；输出目录必须存在且不能在 Vault 内，
  输出文件也不能已存在。
- **画面正常但笔记跳转有误：** 先在 fixture 补一条最小可复现 Wiki 链接，
  用 Vault 单元测试验证解析到的相对路径或片段，再用桌面自动化验证点击结果。
- **来链显示不全：** 来链扫描故意受文件数和字节数限制，界面标注部分结果。
  没有文件监听；重开 Vault 会刷新目录和关系索引。

## 代码从哪里接手

| 模块 | 职责 |
| --- | --- |
| [main.scm](main.scm) | 桌面和无头入口、启动参数、截图输出。 |
| [vault](lib/engine/vault.scm) | 文件类型分类、Wiki 路径消歧、搜索预算、关系索引构建；对接存储、文档和图子包，不依赖界面状态。 |
| [article](lib/engine/article.sld) / [board](lib/engine/board.scm) | 注入 Engine 主题和控件；以 mynpl painter 执行画布绘制，文件节点只打开 Vault 内索引的文件。 |
| [base-index](lib/engine/base-index.scm) / [base-view](lib/engine/base-view.scm) | 首次打开 Base 或含有效 Dataview 查询的笔记后才扫描 Vault。两处共用一个按需刷新、含覆盖信息的类型化属性快照；筛选和排序不读磁盘。 |
| [dataview](lib/engine/dataview.scm) | 识别原始 Markdown AST 的 Dataview 围栏，将查询结果放回原位置；在原生界面处理错误、覆盖提示、分页与跳转。 |
| [editor](lib/engine/editor.scm) | Live/Source 共用 mynpl 多行缓冲，按源字符区间投影可见行；主题、命中、选择和 IME 通过 mynpl 绘制/事件。桌面控制器用防抖计时安排保存，写盘后重建派生索引。 |
| [navigation](lib/engine/navigation.scm) | 快速打开的排名，以及局部关系图对同一目标和双向关系的归并。 |
| [exploration](lib/engine/exploration.scm) | 快速打开弹窗、键盘选择，以及可点击的局部图节点。 |
| [desktop](lib/engine/desktop.scm) / [widgets](lib/engine/widgets.scm) | Vault、标签页和历史的状态协同；mynpl 信号、主题、弹窗和各面板。 |
| [测试](tests) | 用真实磁盘目录覆盖 Vault 语义，用 mynpl UI 自动化覆盖多跳查询、画布选点与跳转，以及既有阅读交互。 |

### 子包契约

| 子包 | 提供 | 暂不承诺 |
| --- | --- | --- |
| [vault-store](../pkgs/vault-store) | 类型分类、有序目录快照、有界读取。保存用 `store-replace!` 比较原始字节并同目录暂存后替换；`store-create-empty!` 只独占创建 Vault 根目录中的空文件。 | 不追踪文件变更、不承诺文件系统 CAS 或断电持久性；路径复核不是针对其他进程并发换路径的隔离。 |
| [knowledge-graph](../pkgs/knowledge-graph) | 用 Vault 相对路径作为节点 ID；正反向邻接、扫描覆盖、确定性的有界最短跳数查询。 | 不持久化。已扫描但无出链的笔记与未扫描的节点可区分；索引不全时，有路径不保证全局最短，没路径不等于不存在。 |
| [properties](../pkgs/properties) | 统一识别 frontmatter 边界，读取平面属性和标量列表。返回类型化字段与是否省略字段；重复键不猜测。 | 不是通用 YAML 解析器，不解析嵌套映射、锚点、自定义标签或块字符串，不回写。 |
| [base-query](../pkgs/base-query) | 输入 `(make-base-row path fields)`；输出稳定顺序。支持路径和属性包含检索、属性存在性、同类型比较与有类型的排序。 | 不接触 Vault、UI 或脚本执行，不读写 Obsidian 的 `.base` 定义。 |
| [dataview](../pkgs/dataview) | `dataview-parse` 返回查询对象与诊断；`dataview-run` 对调用方提供的 Base 行执行，返回限制后的行和限制前的匹配总数。方言见[运行指南](README.md#dataview-syntax)。 | 不提供完整 DQL，不运行脚本，不扫描文件、不持久化。 |
| [document](../pkgs/document) | 纯 NPL Markdown AST、标题、章节、Wiki 目标枚举；阅读与索引用同一个解析入口，与属性解析共用 frontmatter 边界规则。 | 不保留供编辑器回写的源跨度。 |
| [article-renderer](../pkgs/article-renderer) | 把文档块变成 mynpl retained 节点；由宿主注入主题、控件、Wiki 导航及可选的自定义块渲染。 | 不直接操作 Vault，也不承担文档编辑或独立 HTML 导出的职责。 |
| [draw2d](../pkgs/draw2d) | 对矩形做等比视口变换、图层顺序和命中测试；绘制通过宿主的矩形与线段回调执行。 | 不负责 GPU 后端、自动布局或交互状态；原生 GPU 渲染仍使用 mynpl。 |
| [canvas](../pkgs/canvas) | 解析受限的 JSON Canvas，验证节点、端点和几何；将画布模型投影到 `draw2d`。 | 首版仅预览，不编辑、不回写、不访问网络；非必要样式字段不参与展示，不承诺格式往返。 |

先用内存有向图，是因为 Wiki 链接是显式事实，路径与方向可以用 fixture 逐条验证，
不需要 embedding 服务。向量检索面向语义相似度，不替代关系图；等语义检索用例和基准明确后再
作为独立可重建索引接入。Vault 文件仍然是唯一事实来源，派生索引不能成为第二份笔记存储。

## 后续开发顺序

1. **命名 Base 视图：** Base 和 Dataview 已共享只读属性索引和类型化查询。下一步为命名视图、保存配置及
   Obsidian `.base` 兼容各自定义格式契约。测量大 Vault 首次打开和更新时延后再决定持久层。
2. **Template → Slash Commands → Table Editing：** 源文编辑已经有草稿撤销、冲突检测和单文件替换。
   后续把模板展开和斜杠命令做成可撤销的源文编辑操作；表格编辑还需要源跨度，并验证转义管道、
   行列变更和未编辑内容逐字节不变。
3. **Canvas 后续：** 先接缩放、平移和可键盘遍历的节点选择。编辑要等写接口就绪，再做节点移动、
   连线编辑、未知字段保留和现有用户画布的无损往返验收。

新增模块不重新启用冻结平台 CI，也不迁移旧插件宿主。

每支 PR 都应说明测试了哪些实际用户路径、哪些限制仍在，附上改动前后的原生截图或
交互证据。通过构建不能替代使用真实 Vault 的验证。
