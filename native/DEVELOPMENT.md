# Crafactory Engine NPL 开发手册

后续开发以 Linux 上的 NPL/mynpl 工作台为准。它读取现有 Markdown Vault，
目前不写文件，也不加载 Electron 或 Obsidian 插件。Electron、Node.js/Web
和 Capacitor Android 代码及历史发布保持原样，不作为新功能的实现目标。

## 构建与验证

| 路径 | 触发方式 | 做什么 |
| --- | --- | --- |
| [Native Vault](../.github/workflows/native-vault.yml) | `native/` 或工作流变更的 PR 和 `main` 推送；也支持手动触发 | 安装 Linux 图形依赖和 NPL SDK；构建锁定的 mynpl；运行 `npl test` 和 `npl build`；上传浅色、深色、窄窗、局部图和快速打开截图。新提交会取消同一 ref 上未完成的旧验证。 |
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

脚本先按 [mynpl.rev](mynpl.rev) 检出依赖并构建 Linux UI 库，随后使用
[`package.meta`](package.meta) 和 [`package.lock`](package.lock) 做锁定验证。
改动依赖或库声明后，先运行 `npl --manifest native/package.meta pkg resolve`，
提交锁文件，再走同一验证流程。CI 的 SDK selector 当前为 `master`，会在日志记录
实际提交；mynpl pin 不等于 SDK pin。排查行为差异时先对齐 SDK 提交、mynpl pin、
Vulkan 驱动和字体，而不是更新锁文件碰运气。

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
| [vault](lib/engine/vault.scm) | 文件索引、受限读取和搜索、Wiki 解析、来链索引。不依赖界面状态。 |
| [article](lib/engine/article.scm) | 将纯 NPL Markdown AST 转成阅读节点，处理标题、章节、表格、callout 和 Wiki 行内交互。 |
| [navigation](lib/engine/navigation.scm) | 快速打开的排名，以及局部关系图对同一目标和双向关系的归并。 |
| [exploration](lib/engine/exploration.scm) | 快速打开弹窗、键盘选择，以及可点击的局部图节点。 |
| [desktop](lib/engine/desktop.scm) / [widgets](lib/engine/widgets.scm) | Vault、标签页和历史的状态协同；mynpl 信号、主题、弹窗和各面板。 |
| [测试](tests) | 用真实磁盘目录覆盖 Vault 语义，用 mynpl UI 自动化覆盖交互。示例用同一组三种布局截图验收。 |

## 后续开发顺序

1. **先守住浏览和探索：** 为导航、索引、Markdown 渲染分别加回归；对大 Vault
   测量首次打开、搜索和来链延迟，再评估后台索引与增量更新。局部图不是全库图，
   不要用它的结果声称完整的关系覆盖。
2. **再做只读到可写的迁移：** 先增加独立的原子保存接口、外部修改检测和断电／失败回归，
   再接编辑器。验收时比较修改前后的原始字节，确认未编辑文件不变。
3. **最后扩展画布、编辑器和内置功能：** 每项单独定义读写格式与交互验收。
   不重新启用冻结平台 CI，也不为了兼容插件而迁移旧插件宿主。

每支 PR 都应说明测试了哪些实际用户路径、哪些限制仍在，附上改动前后的原生截图或
交互证据。通过构建不能替代使用真实 Vault 的验证。
