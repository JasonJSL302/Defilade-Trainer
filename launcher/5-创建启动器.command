#!/bin/bash
# Creates a small native applet locally. Does not modify the game or require admin access.
set -euo pipefail
umask 022
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
cd -P "$(dirname "$0")"
kit="$PWD"
appdir="$HOME/Applications"
target="$appdir/Defilade Trainer Beta 8.app"
root="$HOME/Library/Application Support/Defilade Community/SoloTrainer-0.1.256-beta8"
existing="$root/Defilade Community.app"
stage=""
fail(){ printf '\n安装启动器未完成：%s\n现有游戏和修改器均未修改。\n' "$*" >&2; exit 1; }
cleanup(){
  if [[ -n "$stage" && "$stage" == "$appdir"/.defilade-launcher.???????? && -d "$stage" && ! -L "$stage" ]]; then
    rm -rf -- "$stage"
  fi
}
trap cleanup EXIT
trap 'exit 130' INT TERM HUP
[[ "$(uname -s)" == Darwin && "$EUID" -ne 0 ]] || fail "请在 Mac 上以当前普通用户运行。"
[[ -f "$kit/Launcher.applescript" && -f "$kit/launch.sh" && -f "$kit/launcher.sha256" ]] || fail "请完整解压整个 ZIP。"
(cd "$kit" && shasum -a 256 -c launcher.sha256) || fail "启动器文件校验失败。"
[[ ! -L "$root" && -f "$root/trainer.version" && -f "$root/steam-source.txt" && -x "$existing/Contents/MacOS/Defilade" ]] || fail "未发现之前成功安装的 Defilade Solo Trainer。"
[[ "$(cat "$root/trainer.version")" == SoloTrainer-0.1.256-beta8 ]] || fail "独立修改器安装位置不匹配。"
[[ ! -L "$appdir" ]] || fail "用户应用程序目录为符号链接。"
mkdir -p "$appdir"
if [[ -e "$target" || -L "$target" ]]; then
  echo "已有 Defilade Trainer Beta 8.app；不会覆盖现有应用。"
  open -R "$target" || true
  echo "如需要重新创建，请先将旧启动器移走，再运行本脚本。"
  exit 0
fi
stage="$(mktemp -d "$appdir/.defilade-launcher.XXXXXXXX")"
launcher="$stage/Defilade Trainer Beta 8.app"
echo "正在本机生成 Defilade Trainer Beta 8.app……"
/usr/bin/osacompile -o "$launcher" "$kit/Launcher.applescript"
info="$launcher/Contents/Info.plist"
resources="$launcher/Contents/Resources"
[[ -f "$info" && -d "$resources" ]] || fail "系统未能创建有效的应用包。"
cp "$kit/launch.sh" "$resources/launch.sh"
chmod 755 "$resources/launch.sh"
set_plist(){
  local key="$1"
  local value="$2"
  /usr/libexec/PlistBuddy -c "Delete :${key}" "$info" >/dev/null 2>&1 || true
  /usr/libexec/PlistBuddy -c "Add :${key} string ${value}" "$info"
}
set_plist CFBundleIdentifier org.defiladecommunity.trainerlauncherbeta8
set_plist CFBundleName "Defilade Trainer Beta 8"
set_plist CFBundleDisplayName "Defilade Trainer Beta 8"
set_plist CFBundleShortVersionString "1.0"
set_plist CFBundleVersion "1"
plutil -lint "$info"
/usr/bin/codesign --force --sign - --timestamp=none "$launcher"
/usr/bin/codesign --verify --strict "$launcher" || fail "启动器本地签名校验失败。"
[[ ! -e "$target" && ! -L "$target" ]] || fail "已有同名应用，未覆盖。"
mv "$launcher" "$target"
echo
echo "启动器安装完成：$target"
echo "今后双击这个 App 即可开始修改器版。无需再次运行 .command。"
echo "可以从访达将 App 拖到 Dock 的应用图标区域。"
open -R "$target" || true
