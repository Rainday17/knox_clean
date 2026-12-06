#!/system/bin/sh
# KernelSU 安装器会 source 这个文件，MODPATH 是本次安装的模块目录。
#
# system.prop 只写设备上真实存在的 warranty_bit 属性。开机之后往属性区里新增属性
# 本身就会留下痕迹，所以设备上没有的一律不写。

PROP_NAMES="ro.boot.warranty_bit ro.warranty_bit ro.vendor.boot.warranty_bit ro.vendor.warranty_bit"

: > "$MODPATH/system.prop"
for name in $PROP_NAMES; do
  [ -z "$(getprop "$name")" ] && continue
  echo "$name=0" >> "$MODPATH/system.prop"
  ui_print "- $name -> 0"
done

if [ ! -s "$MODPATH/system.prop" ]; then
  abort "! 这台设备上没有 warranty_bit 属性，模块不适用"
fi

# 装完立刻生效，不用等重启；之后每次开机由 ksud 自动加载 system.prop
MODULE_HOT_INSTALL_REQUEST=true
MODULE_HOT_RUN_SCRIPT=apply.sh
