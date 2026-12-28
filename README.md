# 无限图境 · Codex 插件

[安装包与校验值](https://github.com/thecall-sys/tujing-codex/releases/latest) · [独立 Windows CLI](https://github.com/thecall-sys/tujing-cli)

用自然语言准备一份三镜草稿，回到无限图境逐镜确认，得到自己的可编辑私有工程。也可以只查询已授权项目的结构和可用模型规格。

**服务状态**　插件可以独立安装。在线登录和使用取决于无限图境站点部署及账号准入。未获授权时请勿提供密码、Cookie、API Key 或令牌。

## 从 GitHub 安装

在装有 Codex 的终端执行以下命令。GitHub 来源保留在本机，后续可以直接刷新目录。

```sh
codex plugin marketplace add https://github.com/thecall-sys/tujing-codex.git --ref main
codex plugin add tujing@tujing
codex plugin list --marketplace tujing --json
```

安装后重启本机 Codex 或新开任务，从 MCP 管理中为 `tujing` 发起登录。在无限图境站内核对账号、个人或团队空间、项目和权限。若已安装同名插件，请按下方更新说明操作。

也可以复制这段话给 Codex。

> 请从 https://github.com/thecall-sys/tujing-codex.git 的 main 分支安装无限图境插件 tujing@tujing。先检查是否已有同名来源，未经确认不要覆盖。安装后引导我在网站上亲自授权，并用 connection_check 检查连接。请先展示预览，等我确认后再申请建项。

## 从创意到私有工程

示例请求：「请为一款无线耳机设计清晨出门的三镜广告，先让我看分镜，不要直接建项。」

| 镜头 | 画面描述 | 运镜提示 |
| --- | --- | --- |
| 破晓 | 晨光落在闭合的耳机盒上 | 低角度缓慢推近 |
| 开盒 | 盒盖掀开，露出耳机 | 微距跟随盒盖，焦点落到耳机 |
| 出发 | 主角戴上耳机，走入阳光 | 侧面跟拍，拉远定格 |

1. `connection_check` 核对当前空间和授权。只想建新项目时，可以不授予读取旧项目的权限。
2. Codex 根据描述编写三镜，调用 `preview_draft`。此时只有限时预览和请求号，工作台还没有新项目。
3. 用户要求建项后，`request_create` 返回站内核对链接。用户在网页检查镜头、空间和 0 积分提示，亲自确认或取消。
4. `operation_status` 按原请求号查询，只有 `created` 表示已成功创建。返回工程 ID 和编辑链接。断线后沿用原号。
5. 画布中包含 3 个文字节点、3 个视频草稿、3 条连线和 3 个分组。每镜默认为 5 秒、9:16、720p。需要生成视频时再到画布里操作。

仅查看已有工程时，`list_projects` 列出已勾选项目，`project_summary` 按 ID 查询结构统计，`model_options` 查询可用规格。不会读取原图、完整正文或未授权工程。首版只接收纯文字三镜，不上传素材或提交付费任务。

## 从压缩包安装

macOS 和 Windows 使用同一个插件 `tujing@tujing`，版本 `0.1.0`。它只含一份创作 Skill、图标和远程 MCP 配置，无需安装图境独立命令行程序或本地服务。在线访问需要运营方已部署服务并开通账号权限。

下载**完整目录包** `tujing-codex-0.1.0-universal.zip`。单插件包 `tujing-0.1.0-plugin.zip` 供已有插件目录的维护者使用，不含 marketplace。安装前从可信渠道核对 SHA-256。完整目录解压后应有以下文件，在 Finder 可按 `⌘ ⇧ .` 显示隐藏文件。

```text
.agents/plugins/marketplace.json
plugins/tujing/
  plugin.json                 mcp.json
  .codex-plugin/plugin.json   .mcp.json
  assets/tujing.svg           skills/tujing/SKILL.md
README.md
```

两个 MCP 清单都应指向 `https://tujing.art/prod-api/mcp`。只选下列一种安装方式。已有名为 `tujing` 的来源时，先核对来源及路径，避免重复或覆盖。

## macOS 桌面端

在支持本地插件目录的 [桌面应用](https://developers.openai.com/codex/app/) 中选择本机 Codex 环境。若已安装 Codex 命令，推荐用下节命令登记目录。**只用桌面端**时也可以使用个人插件目录。

1. 解压完整包，在 Finder 按 `⌘ ⇧ G` 前往 `~`。仅在两个目标均不存在时，将解压目录中的 `plugins/tujing` 复制到 `~/plugins/tujing`，再将 `.agents/plugins/marketplace.json` 复制到 `~/.agents/plugins/marketplace.json`。按需创建父目录。不要替换整个 `.agents` 或 `plugins`，已有清单时请改用下节独立登记方式。
2. 完全退出桌面应用（`⌘ Q`）再打开。进入插件目录（Plugins），在本地来源中选择「无限图境」或 `tujing`，检查详情并安装。打开一个新任务。
3. 如果没有本地来源，检查隐藏文件、文件名大小写、解压层级和客户端的工作区策略。仅在本机安装的插件不会随云端任务自动可用。

## 用 Mac 上的 Codex 命令登记

在终端运行 `command -v codex`、`codex --version` 和 `codex plugin --help`。若没有命令或不支持插件，请按 [Codex 安装指南](https://developers.openai.com/codex/cli/) 安装或更新，重开终端确认 PATH 生效。这里用的是 OpenAI 的 Codex 命令。

假设完整包位于「下载」。先用 `shasum -a 256 "$HOME/Downloads/tujing-codex-0.1.0-universal.zip"` 与可信发布者提供的摘要核对。下面示范带空格的目录名，目标已存在时停止，不合并旧文件。

```sh
zip="$HOME/Downloads/tujing-codex-0.1.0-universal.zip"
root="$HOME/Library/Application Support/Tujing Plugins/0.1.0"
mkdir -p "$HOME/Library/Application Support/Tujing Plugins" &&
  mkdir "$root" &&
  unzip -q "$zip" -d "$root" &&
  test -f "$root/.agents/plugins/marketplace.json" &&
  test -f "$root/plugins/tujing/.codex-plugin/plugin.json" &&
  codex plugin marketplace add "$root"
```

保留这个目录。可重启桌面应用，从插件目录安装，或继续执行下列安装命令。终端交互模式也可在 `/plugins` 中选择对应来源。安装后新开任务。

```sh
codex plugin list --marketplace tujing --available --json
codex plugin add tujing@tujing
codex plugin list --marketplace tujing --json
```

## Windows 本地安装

解压完整包，在同时包含 `.agents` 与 `plugins` 的目录打开 PowerShell。核对来源后执行以下命令，完成后新开 Codex 任务。

```powershell
codex plugin marketplace add .
codex plugin add tujing@tujing
codex plugin list --marketplace tujing --json
```

## 授权、重启和使用

1. 安装时如提示连接，请从桌面端 MCP 管理中选择 `tujing` 并点认证（Authenticate）。终端可用 `codex mcp list` 核对服务，再用 `codex mcp login tujing`。只在本机刚发起授权时继续。在浏览器核对无限图境域名、来源 Codex、账号、空间、指定项目、操作和期限。只授予本次需要的权限。
2. 保持发起登录的客户端打开。回调应为本机 `http://127.0.0.1:动态端口/callback`，部分版本会在路径后附加回调 ID。若地址异常或过期，请取消并从原客户端重新发起。不要将授权码、完整回调地址、密码、Cookie 或令牌贴进对话、插件或项目。
3. Codex 管理 OAuth 凭据，可能按其设置使用系统钥匙串。插件不直接读写钥匙串，无需手动导入密钥。重启应用后开新任务，用 `/mcp` 和下方第一个示例核对账号、空间和授权范围。提示失效时重新连接。无需手工再添加同名 MCP 服务。

可以在新任务中尝试以下请求。

- 检查我的无限图境连接，告诉我当前授权的空间和操作。
- 列出我授权的项目，按我指定的 ID 统计画布节点。遇到同名项目先问我。
- 把耳机广告拆成三镜，先给我预览，等我同意再发站内确认。

预览和建项消耗 0 积分。**只有你在站内核对每份申请并确认后，才会创建私有工程。** 断线时用原请求号查回，避免换号重复申请。插件不读取原图或完整正文，不修改已有工程，不上传、充值、生成媒体或付款。

## 更新与卸载

- **本地完整包**。安装副本可能有缓存。仅说明变化且版本相同，无需重装。确有新版本时，先下载、校验并解压到新的空目录。终端登记的来源可按下方示例切换路径。桌面个人目录安装则先卸载插件，保留并备份原目录，核对后仅替换自己安装的 `~/plugins/tujing`，重启后重新安装。
  例如，先将已核验的新包解压到 `Next Version`。确认旧目录只含图境插件、新目录的清单和服务地址无误，再在 Mac 终端运行以下命令。每一步失败都会停止。若原先是个人目录自动发现方式，请勿执行。

  ```sh
  root="$HOME/Library/Application Support/Tujing Plugins/Next Version"
  test -f "$root/.agents/plugins/marketplace.json" &&
    test -f "$root/plugins/tujing/mcp.json" &&
    codex plugin remove tujing@tujing &&
    codex plugin marketplace remove tujing &&
    codex plugin marketplace add "$root" &&
    codex plugin add tujing@tujing &&
    codex plugin list --marketplace tujing --json
  ```

- **GitHub 来源**　先刷新目录并核对可用版本。需要升级时，安装新版本，重启 Codex 或新开任务。

  ```sh
  codex plugin marketplace upgrade tujing
  codex plugin list --marketplace tujing --available --json
  codex plugin add tujing@tujing
  ```
- **更新后**。用 `codex plugin list --marketplace tujing --json` 核对已装版本、启用状态及来源，重启桌面应用并新开任务，再检查连接与权限。如需要回退，按相同步骤重新登记并安装上次已校验的目录。不要直接修改 Codex 缓存。
- **撤销和卸载**。先在无限图境的「连接 Codex」中按账号、空间和授权记录收紧权限或撤销连接。撤销后该授权不能再访问，已有工程保留。退出本机登录或卸载插件都不能代替站内撤销。桌面端在已安装列表卸载，个人目录方式只清理自己添加的条目和文件，保留其他插件。使用命令登记的独立来源可依次执行下列命令，最后一条仅在确认无需该来源时执行。

```sh
codex mcp logout tujing
codex plugin remove tujing@tujing
codex plugin marketplace remove tujing
```

[插件目录和清单格式](https://developers.openai.com/plugins/build/plugins/) · [Codex 命令](https://developers.openai.com/codex/cli/reference/) · [MCP 认证](https://developers.openai.com/codex/mcp/) · [凭据存储选项](https://developers.openai.com/codex/config-reference/)

此包支持本机 Codex 回环授权。GitHub 分发不等于已在 OpenAI 公共目录上架，尚未登记网页端回调。

## 维护者发布

更新 `plugins/tujing/plugin.json` 和 `plugins/tujing/.codex-plugin/plugin.json` 的同一版本号，同步 README 里的版本示例。推送到 `main` 后，等待 [GitHub Actions](https://github.com/thecall-sys/tujing-codex/actions) 完成验证。为已验证的提交推送匹配的 `v主版本.次版本.修订号` 标签，才会发布完整目录、单插件包及 SHA-256 文件。已发布的标签不应覆盖或复用。

日常检查和发版在 Linux 上验证打包、安装及卸载。要在 macOS 上单独复测，进入 [Verify and release](https://github.com/thecall-sys/tujing-codex/actions/workflows/release.yml)，选择 **Run workflow** 和要检查的分支。这项手动检查不会发布版本，也不登录个人账号。
