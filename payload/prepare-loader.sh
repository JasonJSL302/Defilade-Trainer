#!/bin/bash
# Local dependency verification, no game installation.
set -euo pipefail
umask 077
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
lib="libsentry.macos.release.dylib"
dep_stage="${1:?missing private staging directory}"
[[ -d "$dep_stage" && ! -L "$dep_stage" ]] || exit 1
native="$dep_stage/$lib"
[[ ! -e "$native" && ! -L "$native" ]] || exit 1
fail(){ printf '\n依赖检查失败：%s\n' "$*" >&2; exit 1; }
expected_archive="723f7b0881a1875fcbe96d459eed50ab78fca4ada12b467803ef7a9df4806cd2"
expected_loader="28560b3c738429e4b7f4d2f1c19993bc0296c476f28204d40bdc196da14579b6"
upstream_url="https://github.com/VannilaCat/Defilade-Community-Mods/releases/download/v1.0.0-EA.3.8/Mac-AppleSilicon-Full-ZH-Beta-Defilade-EA.3.8.zip"
archive_member="Defilade-EA-1.0.0-EA.3.8-macOS-arm64-beta/data/$lib"
# Avoid downloading again when an exact upstream file is already present.
found=""
for candidate in "$HOME/Downloads/Mac-AppleSilicon-Full-ZH-Beta-Defilade-EA.3.8"*.zip; do
  if [[ -f "$candidate" && ! -L "$candidate" ]] &&
     [[ "$(shasum -a 256 "$candidate" | cut -d' ' -f1)" == "$expected_archive" ]]; then
    found="$candidate"
    break
  fi
done
if [[ -z "$found" ]]; then
  echo "此安装包不包含原社区加载器，需要原作者的 EA.3.8 Mac ZIP（约 77 MB）。"
  echo "No bundled loader. Download the exact upstream archive from the original author's GitHub release?"
  choice="$(osascript -e 'button returned of (display dialog "需要原作者 VannilaCat 的 EA.3.8 Mac ZIP（约 77 MB）。从原作者 GitHub 下载并校验？不会运行原作者的安装程序。" & linefeed & "Download verified upstream ZIP (77 MB), or choose an existing copy?" buttons {"取消", "选择已有 ZIP", "从 GitHub 下载"} default button "从 GitHub 下载" cancel button "取消")')" || fail "已取消。"
  case "$choice" in
    "从 GitHub 下载")
      found="$dep_stage/upstream.zip"
      echo "正在从原作者 GitHub 下载，请稍候……"
      /usr/bin/curl --fail --location --proto '=https' --retry 2 --connect-timeout 20 --max-time 600 --output "$found" "$upstream_url" || fail "下载失败，请稍后重试或选择已有 ZIP。"
      ;;
    "选择已有 ZIP")
      found="$(osascript -e 'POSIX path of (choose file with prompt "Choose original Mac-AppleSilicon-Full-ZH-Beta-Defilade-EA.3.8.zip")')" || fail "未选择 ZIP。"
      ;;
    *) fail "已取消。" ;;
  esac
fi
[[ -f "$found" && ! -L "$found" ]] || fail "无效原版 ZIP。"
[[ "$(shasum -a 256 "$found" | cut -d' ' -f1)" == "$expected_archive" ]] || fail "原作者 ZIP 校验失败；不会运行未经确认的依赖。"
unzip -p "$found" "$archive_member" > "$native" || fail "未能读取原版加载器。"
[[ "$(shasum -a 256 "$native" | cut -d' ' -f1)" == "$expected_loader" ]] || fail "加载器校验失败。"
echo "原作者 ZIP 与加载器 SHA-256 均已通过校验。"
