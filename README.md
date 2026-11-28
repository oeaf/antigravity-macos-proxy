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

## 改代理端口

默认端口是 `10808`（本机 SOCKS/HTTP 代理常用口）。你的代理端口不同的话，装完后直接改 `~/.zshrc` 里 `agy-desktop` 函数中的 `127.0.0.1:10808` 为你的地址即可；也可以改 `install.sh` 里的函数模板再重跑安装。

## 卸载

删除 `~/.zshrc` 中 `# >>> agy-desktop proxy >>>` 到 `# <<< agy-desktop proxy <<<` 之间的整段即可，不留其他痕迹。

## 说明

- 仅适用于 macOS + zsh（macOS 默认 shell）
- 脚本不修改 Antigravity 客户端文件、不需要管理员权限
- 与 Windows 上的 DLL 注入式代理方案（如 antigravity-proxy）是完全不同的实现路线：这里只是带环境变量启动
