#!/bin/bash
set -euo pipefail
umask 077
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
cd -P "$(dirname "$0")"
[[ "$(uname -s)" == Darwin && "$EUID" -ne 0 ]] || { echo "请在普通 Mac 账号运行。"; exit 1; }
(cd payload && shasum -a 256 -c payload.sha256)
stage="$(mktemp -d "${TMPDIR:-/tmp}/defilade-dependency.XXXXXXXX")"
cleanup(){ if [[ -d "$stage" && ! -L "$stage" ]]; then rm -rf -- "$stage"; fi; }
trap cleanup EXIT
/bin/bash payload/prepare-loader.sh "$stage"
echo "PASS: 依赖准备成功。没有安装游戏或修改器，也未修改现有游戏。"
