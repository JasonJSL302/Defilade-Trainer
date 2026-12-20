#!/bin/bash
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
root="$HOME/Library/Application Support/Defilade Community/SoloTrainer-0.1.256-beta8"
log="$root/trainer-runtime.log"
if [[ ! -f "$log" ]]; then
  echo "没有找到当前版本运行日志。请先正常启动 Beta 8 并测试。"
  exit 1
fi
echo "===== Beta 8 诊断摘要（仅 Trainer 诊断行） ====="
# Exclude generic game output and file paths. Output only statically formatted
# records with expected keys, known shortcut names and numeric ratio candidates.
grep -aE '^\[Solo Trainer beta8 DIAG\] (window_input=(yes|no)|shortcut Cmd\+Shift\+M via (window|node-input|poll|shortcut-input|unhandled-key) panel=(open|closed)|cap (manual|before-apply|after-apply|before-restore|after-restore) api=-?[0-9]+ saved=-?[0-9]+ team_count=([0-9]+|unavailable) ratio_candidates=(no-scene|no-ratio-label-found|[0-9]{1,5}/[0-9]{1,5}:(visible|hidden)(,[0-9]{1,5}/[0-9]{1,5}:(visible|hidden))*)|shortcuts count=[0-9]+ last=(None|Cmd\+Shift\+M via (window|node-input|poll|shortcut-input|unhandled-key)))$' "$log" | tail -80 || true
echo "===== 结束 ====="
echo "请复制上方诊断摘要发回。不要发送整个游戏日志。"
