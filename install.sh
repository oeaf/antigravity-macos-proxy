#!/bin/zsh
# agy-desktop-proxy 安装脚本
# 作用：定位 macOS 上的 Antigravity.app，把 agy-desktop 启动函数写入 ~/.zshrc。
# 之后在终端输入 agy-desktop，即可带着本地代理启动 Antigravity 桌面版。
# 注意：脚本里默认的 10808 只是示例端口，必须换成你本地代理软件实际监听的端口
# （Clash 常见 7890、V2RayN 常见 SOCKS 10808 / HTTP 10809，以你软件设置里显示的为准）。
# 重复运行安全：会先删除旧的同名配置块再写入，不会重复叠加。

APP_PATH="/Applications/Antigravity.app"
[ -d "$APP_PATH" ] || APP_PATH="$HOME/Applications/Antigravity.app"
EXEC_NAME=$(/usr/libexec/PlistBuddy -c "Print :CFBundleExecutable" "$APP_PATH/Contents/Info.plist" 2>/dev/null)
EXEC_BIN="$APP_PATH/Contents/MacOS/$EXEC_NAME"

if [ ! -x "$EXEC_BIN" ]; then
  echo "未找到 Antigravity，请确认已拖入 Applications 文件夹。"
else
  touch ~/.zshrc
  sed -i '' '/# >>> agy-desktop proxy >>>/,/# <<< agy-desktop proxy <<</d' ~/.zshrc
  cat <<EOF >> ~/.zshrc

# >>> agy-desktop proxy >>>
agy-desktop() {
  HTTP_PROXY="http://127.0.0.1:10808" \
  HTTPS_PROXY="http://127.0.0.1:10808" \
  ALL_PROXY="socks5://127.0.0.1:10808" \
  http_proxy="http://127.0.0.1:10808" \
  https_proxy="http://127.0.0.1:10808" \
  NO_PROXY="localhost,127.0.0.1,.local" \
  NODE_USE_ENV_PROXY=1 \
  nohup "$EXEC_BIN" >/dev/null 2>&1 & disown
}
# <<< agy-desktop proxy <<<
EOF
  source ~/.zshrc
  echo "配置成功！已定位程序：$EXEC_BIN"
  echo "请先完全退出 Antigravity (Cmd+Q)，然后输入 agy-desktop 启动。"
fi
