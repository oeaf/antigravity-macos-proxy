# antigravity-macos-proxy

让 macOS 桌面版 **Antigravity** 走本地代理启动的一键配置脚本。

Antigravity 桌面版不读系统代理设置，网络受限环境里经常连不上。这个脚本往你的 `~/.zshrc` 里装一个 `agy-desktop` 启动函数：以后在终端输入 `agy-desktop`，就会带着代理环境变量在后台启动 Antigravity，不用开 TUN 全局模式，也不用改客户端任何文件。

## 它做了什么

- 自动定位 Antigravity.app（先找 `/Applications`，再找 `~/Applications`），并从 `Info.plist` 读出真实可执行文件名，不写死
- 启动时注入这组环境变量（默认代理地址 `127.0.0.1:10808`）：
  - `HTTP_PROXY` / `HTTPS_PROXY` / `http_proxy` / `https_proxy`
  - `ALL_PROXY`（socks5）
  - `NO_PROXY=localhost,127.0.0.1,.local`
  - `NODE_USE_ENV_PROXY=1`（让客户端内嵌的 Node 运行时也认环境变量代理）
- 用 `nohup ... & disown` 后台启动，关掉终端也不影响 Antigravity 运行

## 安装

把 `install.sh` 的内容粘贴到终端运行一次即可（或下载本仓库后运行）。脚本会：

1. 定位 Antigravity.app，找不到会直接提示
2. 把 `agy-desktop` 函数写入 `~/.zshrc`（带标记块，重复运行先删旧块再写入，不会叠加）
3. 自动 `source ~/.zshrc` 生效

## 使用

1. 先完全退出 Antigravity（`Cmd+Q`）——已经开着的进程不会吃到新环境变量
2. 终端输入：

```sh
agy-desktop
```

## 关于端口（重要）

脚本里的 `10808` **不是固定要求，只是示例默认值**。该填多少，取决于你本地代理软件实际监听的端口——Antigravity 要连的是你自己电脑上正在跑的那个代理，端口对不上就连不上。

常见代理软件的本地端口（以你软件设置里显示的为准）：

| 代理软件 | 常见本地端口 |
| --- | --- |
| V2RayN / Xray 系 | SOCKS 10808、HTTP 10809 |
| Clash / Clash Verge / Mihomo | 混合端口 7890 |
| Surge | HTTP 6152、SOCKS 6153 |
| Shadowsocks 客户端 | SOCKS 1080 |
| Quantumult X | HTTP 9999 |

怎么查自己的端口：打开你的代理软件，看设置里的「本地监听端口 / HTTP 代理端口 / SOCKS 端口」一项，显示多少就填多少。

改法二选一：

1. 装之前：改 `install.sh` 里 `agy-desktop` 函数模板中的 `127.0.0.1:10808`，把端口换成你的，再运行安装
2. 装之后：直接改 `~/.zshrc` 里 `agy-desktop` 函数中的端口，存盘后新开终端（或 `source ~/.zshrc`）即可

注意：`HTTP_PROXY` 填的应是代理的 HTTP 端口、`ALL_PROXY` 填 SOCKS 端口；如果你的软件只有一个混合端口（如 Clash 的 7890，HTTP/SOCKS 通吃），两处填同一个即可。脚本默认 10808 两处通用，是因为 Xray 的 SOCKS 入口同时能接 HTTP 代理请求。

## 卸载

删除 `~/.zshrc` 中 `# >>> agy-desktop proxy >>>` 到 `# <<< agy-desktop proxy <<<` 之间的整段即可，不留其他痕迹。

## 说明

- 仅适用于 macOS + zsh（macOS 默认 shell）
- 脚本不修改 Antigravity 客户端文件、不需要管理员权限
- 与 Windows 上的 DLL 注入式代理方案（如 antigravity-proxy）是完全不同的实现路线：这里只是带环境变量启动
