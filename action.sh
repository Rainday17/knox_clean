#!/system/bin/sh
# 管理器里模块卡片上的「操作」按钮：重新应用一次并显示当前值。
MODDIR=${0%/*}
sh "$MODDIR/apply.sh"
