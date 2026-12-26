# Crafactory Engine

Crafactory Engine 是本地优先的 Markdown 知识工作台。当前开发以 Linux 原生版（NPL/mynpl）为主，目标是让写作、链接、检索和整理在同一个 Vault 上完成。不需要账号，也不会加载现有 Obsidian 插件。

## 开发和产品入口

- [功能目标与知识工作流](docs/PRODUCT-FEATURES.md)：从 Electron 旧版和参考产品梳理出的功能清单、优先级及当前差距。
- [功能验收用例](docs/PRODUCT-ACCEPTANCE.md)：与功能编号对应的验收场景、测试层、中文输入和性能门槛。
- [原生运行指南](native/README.md)与[开发手册](native/DEVELOPMENT.md)：启动、构建、依赖、包边界和 Linux 验证。

运行 `bash native/verify-linux.sh` 可执行锁定 NPL 测试、构建 Linux 二进制并生成原生画面。先用样例 Vault 或数据副本。原生版默认打开可直接输入的 Live 视图，提供 New、Inbox、Today、带冲突保护的自动保存，以及独立的 Source 和 Reading。当前 Live 仅呈现部分 Markdown 语法，复杂内容在 Reading 查看；Markdown 表格、Base 和 Canvas 仍未支持原位写回，不能把开发版当作 Obsidian 的完整替代。

## 冻结版本和历史资料

Electron/Node.js、Web 预览和 Android 均冻结，不再进入 CI；旧二进制、源码和文档见[历史发布](https://github.com/crafactory/engine/releases)及[冻结前的仓库快照](https://github.com/crafactory/engine/tree/f7dc63ca0f18e6415ac116e117bed4241204bc7d)。该快照仅用于查证，新的开发目标不再维护多套历史路线图。

为了让冻结版的软件提示和工具继续工作，[兼容性台账](docs/PARITY.md)、[插件合同](docs/PLUGIN-COMPATIBILITY.md)及 `docs/compatibility/` 的机器数据仍保留原路径。它们不定义原生版的交付范围。

## 授权

原创实现采用 MIT 许可证，未使用 Obsidian 应用代码或品牌素材，与 Obsidian 无隶属关系。第三方依赖和素材的授权见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)；开发流程见 [CONTRIBUTING.md](CONTRIBUTING.md)。
