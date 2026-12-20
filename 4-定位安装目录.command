#!/bin/bash
set -euo pipefail
root="$HOME/Library/Application Support/Defilade Community/SoloTrainer-0.1.256-beta8"
if [[ ! -d "$root" || -L "$root" ]]; then
  echo "尚未安装独立测试版。"
  exit 1
fi
open -R "$root"
