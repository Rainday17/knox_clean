#!/system/bin/sh
# 把本模块的 system.prop 立刻写进内存里的系统属性区。
# 安装时由 ksud 调用（MODULE_HOT_RUN_SCRIPT），在管理器里点「操作」也会再跑一遍。
#
# 只改已经存在的属性：读出来是空说明设备上没有这个属性，跳过。
# -n 表示不走 property_service、直接写属性区，所以只读属性（ro.）也能改，
# 并且不落盘，重启后就是内核给的原值。

MODDIR=${0%/*}

RESETPROP="$(command -v resetprop 2>/dev/null)"
[ -z "$RESETPROP" ] && [ -x /data/adb/ksu/bin/resetprop ] && RESETPROP=/data/adb/ksu/bin/resetprop
[ -z "$RESETPROP" ] && { echo "! 找不到 resetprop"; exit 1; }

while IFS= read -r line || [ -n "$line" ]; do
  case "$line" in
    ''|'#'*) continue ;;
  esac
  name="${line%%=*}"
  [ -z "$("$RESETPROP" "$name" 2>/dev/null)" ] && continue
  "$RESETPROP" -n "$name" "${line#*=}" || { echo "! 写入 $name 失败"; exit 1; }
  echo "- $name=$("$RESETPROP" "$name")"
done < "$MODDIR/system.prop"
