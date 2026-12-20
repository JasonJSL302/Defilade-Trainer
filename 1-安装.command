#!/bin/bash
# Offline-only, noncommercial community preview. No bundled loader or game files.
set -euo pipefail
umask 077
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
unset DEFILADE_SOLO_PREFLIGHT_FILE DEFILADE_COMPAT_CHECK
cd -P "$(dirname "$0")"
kit="$PWD"
parent="$HOME/Library/Application Support/Defilade Community"
target="$parent/SoloTrainer-0.1.256-beta8"
# The existing community loader expects this exact app bundle basename.
appname="Defilade Community.app"
lib="libsentry.macos.release.dylib"
stage=''
dep_stage=''
fail(){ printf '\n安装未完成：%s\nSteam 原版未覆盖。\n' "$*" >&2; exit 1; }
cleanup(){
  if [[ -n "$stage" && "$stage" == "$parent"/.solo-install.???????? && -d "$stage" && ! -L "$stage" ]]; then
    rm -rf -- "$stage"
  fi
  if [[ -n "$dep_stage" && "$dep_stage" == "$parent"/.solo-dependency.???????? && -d "$dep_stage" && ! -L "$dep_stage" ]]; then
    rm -rf -- "$dep_stage"
  fi
}
trap cleanup EXIT
trap 'exit 130' INT TERM HUP
trap 'echo "安装中断，请查看上方错误。Steam 原版未覆盖。" >&2' ERR
[[ "$(uname -s)" == Darwin && "$(sysctl -n hw.optional.arm64 2>/dev/null)" == 1 ]] || fail "仅支持 Apple 芯片 Mac。"
[[ "$EUID" -ne 0 ]] || fail "无需管理员权限，请正常双击运行。"
[[ ! -L "$parent" ]] || fail "社区安装目录是符号链接，已停止。"
[[ ! -e "$target" && ! -L "$target" ]] || fail "已有本测试版，请使用 2-启动.command；如要重装，请先用 4-定位安装目录.command 移走旧副本。"
if pgrep -x Defilade >/dev/null; then fail "请完全退出正在运行的 Defilade。"; fi
if ! pgrep -x steam_osx >/dev/null && ! pgrep -x Steam >/dev/null; then fail "请先启动 Steam 并登录拥有 Defilade 的账号。"; fi
[[ -f "$kit/payload/main.gd" && -f "$kit/payload/game-components.sha256" && -f "$kit/payload/payload.sha256" ]] || fail "请完整解压本测试包。"
(cd "$kit/payload" && shasum -a 256 -c payload.sha256) || fail "测试包文件损坏。"
source_game="$HOME/Library/Application Support/Steam/steamapps/common/Defilade/Defilade.app"
if [[ ! -f "$source_game/Contents/MacOS/Defilade" ]]; then
  source_game="$(osascript -e 'POSIX path of (choose file of type {"com.apple.application-bundle"} with prompt "请选择 Steam 安装的原版 Defilade.app")')" || fail "未选择游戏。"
fi
[[ -d "$source_game/Contents" && ! -L "$source_game" ]] || fail "没有找到原版应用。"
source_game="$(cd -P "$source_game" && pwd -P)"
[[ "$source_game" == */steamapps/common/Defilade/Defilade.app ]] || fail "请选择 Steam 库中的原版 Defilade.app。"
src="$source_game/Contents"
bin="$src/MacOS/Defilade"
pack="$src/Resources/Defilade.pck"
[[ -x "$bin" && -f "$pack" && ! -L "$bin" && ! -L "$pack" ]] || fail "原版游戏不完整。"
version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$src/Info.plist")"
[[ "$version" == 0.1.256 ]] || fail "目前仅针对游戏 0.1.256（本机是 $version）。请勿强行使用。"
echo "正在核对 Steam 原版 v$version 和社区加载器……"
[[ "$(shasum -a 256 "$bin" | cut -d' ' -f1)" == c1cb71355b584001e020b29d51c11ea6c4e9a6091d68fe2492795beccfa7e2a8 ]] || fail "游戏主程序已改变。"
codesign --verify --strict "$source_game" || fail "原版签名校验失败，请使用 Steam 验证文件完整性。"
(cd "$src" && shasum -a 256 -c "$kit/payload/game-components.sha256") || fail "原版运行库或资源组件发生变化。"
mkdir -p "$parent"
# The exact upstream ZIP and loader are pinned and independently checked.
# No upstream installation script is run, nor is its archive unpacked as a whole.
dep_stage="$(mktemp -d "$parent/.solo-dependency.XXXXXXXX")"
native="$dep_stage/$lib"
/bin/bash "$kit/payload/prepare-loader.sh" "$dep_stage" || fail "原作者依赖未通过校验。"
[[ -f "$native" && ! -L "$native" && "$(shasum -a 256 "$native" | cut -d' ' -f1)" == 28560b3c738429e4b7f4d2f1c19993bc0296c476f28204d40bdc196da14579b6 ]] || fail "加载器校验失败。"
echo "原作者加载器校验通过。"
stage="$(mktemp -d "$parent/.solo-install.XXXXXXXX")"
report="$(mktemp -d "$parent/SoloTrainer-report.XXXXXXXX")"
# Back up likely save folders before even a headless game launch.
# Actual game save path can differ. No global HOME or system changes.
mkdir -p "$report/save-backup"
index=0
for save in "$HOME/Library/Application Support/Godot/app_userdata/Defilade" "$HOME/Library/Application Support/Defilade" "$HOME/Library/Application Support/com.rbgames.defilade"; do
  if [[ -d "$save" && ! -L "$save" ]]; then
    index=$((index + 1))
    echo "备份可能的存档：$save"
    ditto "$save" "$report/save-backup/$index"
    printf '%s\n' "$save" > "$report/save-backup/$index-original-path.txt"
  fi
done
echo "正在创建独立副本（约 6 GB），请稍候……"
app="$stage/$appname"
ditto "$source_game" "$app"
dst="$app/Contents"
cmp -s "$bin" "$dst/MacOS/Defilade" || fail "复制时主程序发生变化。"
cmp -s "$pack" "$dst/Resources/Defilade.pck" || fail "复制时资源包发生变化。"
# Reuse only the community loader from the user's verified local kit.
# The sole script is stored in the known loader slot previously used for diagnostics.
# No original resource replacement, old overlay files, translation, weapons, or lobby modules.
[[ ! -L "$dst/Frameworks" && ! -L "$dst/Info.plist" && ! -L "$dst/Frameworks/$lib" ]] || fail "副本的文件结构异常。"
if [[ -e "$dst/Frameworks/$lib" ]]; then chmod u+w "$dst/Frameworks/$lib"; fi
cp "$native" "$dst/Frameworks/$lib"
chmod u+x "$dst/Frameworks/$lib"
chmod u+w "$dst/Info.plist"
/usr/libexec/PlistBuddy -c 'Set :CFBundleIdentifier org.defiladecommunity.ea38' "$dst/Info.plist"
/usr/libexec/PlistBuddy -c 'Set :CFBundleDisplayName Defilade Community' "$dst/Info.plist"
mkdir -p "$stage/mods/community_zh" "$stage/profile" "$stage/Defilade-zh-CN"
# Preserve the community directory layout without any translation assets.
printf '[zh]\nenabled=false\n\n[mod]\nchinese=false\n' > "$stage/Defilade-zh-CN/settings.cfg"
cp "$kit/payload/main.gd" "$stage/mods/community_zh/main.gd"
printf '[mod]\nenabled=true\n' > "$stage/mods/community_zh/mod.cfg"
printf 'Defilade-EA.3.1-27426062\n' > "$stage/community.version"
printf '%s\n' "$source_game" > "$stage/steam-source.txt"
printf '%s\n' c1cb71355b584001e020b29d51c11ea6c4e9a6091d68fe2492795beccfa7e2a8 > "$stage/steam-engine.sha256"
shasum -a 256 "$pack" | cut -d' ' -f1 > "$stage/steam-pack.sha256"
[[ "$(shasum -a 256 "$bin" | cut -d' ' -f1)" == "$(cat "$stage/steam-engine.sha256")" ]] || fail "游戏更新发生在安装过程中。"
shasum -a 256 "$stage/mods/community_zh/main.gd" | cut -d' ' -f1 > "$stage/trainer.sha256"
cp "$kit/LICENSE.txt" "$kit/原生组件许可.txt" "$kit/署名.txt" "$stage/"
echo "正在为独立副本创建本地签名……"
codesign --force --sign - --timestamp=none "$dst/Frameworks/$lib"
codesign --force --sign - --timestamp=none "$app"
codesign --verify --deep --strict "$app" || fail "社区副本签名校验失败。"
echo "正在自动验证 Beta 8 脚本与 v0.1.256 的资源方法（不会启动对局或修改游戏资源）……"
result="$report/preflight.txt"
# The preflight script calls quit at ready; quit-after protects against a missing mod entry.
status=0
HOME="$stage/profile" SteamAppId=5246700 DEFILADE_SOLO_PREFLIGHT_FILE="$result" "$dst/MacOS/Defilade" \
    --headless --audio-driver Dummy --quit-after 120 --log-file "$report/game.log" > "$report/terminal.log" 2>&1 || status=$?
if [[ "$status" -ne 0 || ! -f "$result" ]]; then
    echo "加载器未完成测试。日志目录：$report"
    echo "优先显示社区加载器及脚本错误："
    grep -E "\\[EA\\.3\\.1\\]|Solo Trainer|SCRIPT ERROR|Parse Error|Failed to load|GDScript" "$report/terminal.log" | head -30 || true
    tail -n 15 "$report/terminal.log" || true
    fail "Beta 8 脚本未成功加载。"
fi
cat "$result"
IFS= read -r answer < "$result"
[[ "$answer" == PASS ]] || fail "当前游戏资源接口不兼容，未安装。详细结果：$result"
[[ ! -e "$target" && ! -L "$target" ]] || fail "已有目标目录，未覆盖。"
printf '%s\n' "$report" > "$stage/report-directory.txt"
printf '%s\n' 'SoloTrainer-0.1.256-beta8' > "$stage/trainer.version"
mv "$stage" "$target"
stage=''
echo
echo "安装完成！双击 2-启动.command，进入原版单人遭遇战，按 Command+Shift+M 或点击 Trainer。"
echo "这是独立英文社区预发布测试版，未安装汉化、联机大厅或武器修改。"
echo "存档备份及检查结果：$report"
echo "原版仍由 Steam 正常启动。请发回 PASS/FAIL 和 VERSION/STAMP 行。"
