# Crafactory Engine

Crafactory Engine 是本地优先的 Markdown 知识工作台。当前开发以 Linux 原生版（NPL/mynpl）为主，目标是让写作、链接、检索和整理在同一个 Vault 上完成。不需要账号，也不会加载现有 Obsidian 插件。

## 开发和产品入口

- [功能目标与知识工作流](docs/PRODUCT-FEATURES.md)：统一维护功能、历史行为证据与当前原生差距。
- [功能验收用例](docs/PRODUCT-ACCEPTANCE.md)：与功能编号对应的验收场景、测试层、中文输入和性能门槛。
- [原生运行指南](native/README.md)与[开发手册](native/DEVELOPMENT.md)：启动、构建、依赖、包边界和 Linux 验证。

运行 `ENGINE_NATIVE_X11_E2E=1 bash native/verify-linux.sh` 可执行锁定 NPL 测试、构建 Linux 二进制并启动真实应用跑 X11 回归。先用样例 Vault 或数据副本。原生版默认使用可直接输入的 Live 视图，并提供 New、Inbox、Today、带冲突保护的自动保存，以及 Source 和 Reading。已支持部分 Markdown 表格、Base 属性和 Canvas 文本卡的原位写回；具体边界以验收记录为准。

## 冻结版本和历史资料

当前树仅维护 NPL 工作区及其文档、测试和构建产物。旧应用、测试和兼容性报告可从[历史发布](https://github.com/crafactory/engine/releases)及[清理前的仓库快照](https://github.com/crafactory/engine/tree/a2e8625f3ec140be98d0b3f2d166913e4bc081aa)查阅，不作为原生验收证据。原始 [SVG 图标](native/assets/crafactory-engine.svg)与 [PNG 图标](native/assets/crafactory-engine.png)随原生版保留。

## 授权

原创实现采用 MIT 许可证，未使用 Obsidian 应用代码或品牌素材，与 Obsidian 无隶属关系。第三方依赖和素材的授权见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)；开发流程见 [CONTRIBUTING.md](CONTRIBUTING.md)。
