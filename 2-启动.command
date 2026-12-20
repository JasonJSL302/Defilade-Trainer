#!/bin/bash
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
unset DEFILADE_SOLO_PREFLIGHT_FILE DEFILADE_COMPAT_CHECK
root="$HOME/Library/Application Support/Defilade Community/SoloTrainer-0.1.256-beta8"
app="$root/Defilade Community.app"
fail(){ printf '\n%s\n' "$*" >&2; exit 1; }
[[ ! -L "$root" && -f "$root/trainer.version" && -f "$root/steam-source.txt" && -x "$app/Contents/MacOS/Defilade" ]] || fail "未找到测试版，请先运行本包的 1-安装.command。"
[[ "$(cat "$root/trainer.version")" == SoloTrainer-0.1.256-beta8 ]] || fail "版本不匹配。"
if pgrep -x Defilade >/dev/null; then fail "请先退出当前 Defilade 游戏。"; fi
if ! pgrep -x steam_osx >/dev/null && ! pgrep -x Steam >/dev/null; then fail "请先登录 Steam。"; fi
IFS= read -r source_game < "$root/steam-source.txt"
bin="$source_game/Contents/MacOS/Defilade"
pack="$source_game/Contents/Resources/Defilade.pck"
[[ -x "$bin" && -f "$pack" ]] || fail "找不到 Steam 原版。"
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$source_game/Contents/Info.plist")" == 0.1.256 ]] || fail "Steam 原版已更新，暂停使用测试版。"
echo "正在核对原版游戏与独立副本（约 6 GB）。启动可能需要约 1 分钟，请勿重复打开。"
[[ "$(cat "$root/steam-engine.sha256")" == c1cb71355b584001e020b29d51c11ea6c4e9a6091d68fe2492795beccfa7e2a8 && "$(shasum -a 256 "$bin" | cut -d' ' -f1)" == c1cb71355b584001e020b29d51c11ea6c4e9a6091d68fe2492795beccfa7e2a8 ]] || fail "原版主程序变化，暂停使用测试版。"
[[ "$(shasum -a 256 "$pack" | cut -d' ' -f1)" == "$(cat "$root/steam-pack.sha256")" ]] || fail "原版资源校验已变化。暂停使用。"
cmp -s "$pack" "$app/Contents/Resources/Defilade.pck" || fail "原版资源已更新，暂停使用测试版。"
[[ "$(shasum -a 256 "$root/mods/community_zh/main.gd" | cut -d' ' -f1)" == "$(cat "$root/trainer.sha256")" ]] || fail "Trainer 脚本变化，请重新安装本测试版。"
# Only one module, no overlays.
[[ "$(find "$root/mods" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')" == 1 && -d "$root/mods/community_zh" ]] || fail "检测到额外 Mod，请勿混装。"
codesign --verify --strict "$app" || fail "独立副本签名异常。"
echo "正在启动 Solo Trainer。请进入单人遭遇战，点击右上角 Trainer，或按 Cmd+Shift+M 打开面板。"
open --env SteamAppId=5246700 "$app" --args --log-file "$root/trainer-runtime.log" || fail "启动失败，请查看 macOS 的提示。"
