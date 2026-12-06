# knox_clean

KernelSU 模块：把三星 Knox 保修熔断位（`ro.boot.warranty_bit`）对应用显示成未熔断（0）。

Knox 已经熔断的设备上这个属性是 1，检测类应用（例如 Duck Detector）会把它列成「危险」项。
装上本模块后，应用读到的值是 0。

## 原理

- 熔断位是硬件熔丝，熔了不可逆。引导程序每次开机通过 `androidboot.warranty_bit=1` 把它交给内核，
  init 再写进系统属性。
- 系统属性存在开机时建的内存文件里（`/dev/__properties__/` 下，重启即重建）。
  模块用 KernelSU 自带的 `resetprop -n` 改这个值：直接写属性区、不经过 property_service，
  所以只读属性也能改，也不会写任何分区。
- 新值和旧值一样长，是原地覆盖，属性区里不留旧值的残片，也不新增属性。

## 它不做什么

- 不改 `/system`、`/vendor` 等分区上的任何文件，不挂载任何东西。模块里没有 `system/` 目录，
  写到闪存上的只有模块自身。
- 骗不过三星自己的 Knox 服务、需要 Knox 授权的 App 和三星的硬件证明，它们不读这个属性。
- 内核命令行和 `/proc/bootconfig` 里仍是真实值。普通应用读不到这两个文件。
- 不处理和熔断无关的检测项。

## 要求

- KernelSU，且自带 `resetprop`（官方 32367 及以上）。KernelSU 的其他分支、Magisk、APatch 没有测试过。
- 安装后立即生效需要官方 32683 及以上，更早的版本重启后才生效。

## 安装

1. 到 [Releases](../../releases) 下载 `knox_clean_<版本>.zip`。
2. 在 KernelSU 管理器的模块页点「从存储安装」，选这个 zip。

装完立即生效，不用重启。

## 工作方式

- 之后每次开机，KernelSU 加载模块时读取模块的 `system.prop`，自动把值改成 0。
  临时 root 的设备是提权之后才生效。
- 只改设备上确实存在的 warranty_bit 属性：`ro.boot.warranty_bit`、`ro.warranty_bit`、
  `ro.vendor.boot.warranty_bit`、`ro.vendor.warranty_bit`。一个都没有时安装会中止。
- 停用或卸载模块后，属性要到下次重启才恢复真实值。
- 在管理器里点模块卡片上的「操作」，会重新应用一次并显示当前值。

验证当前值：

```
adb shell getprop ro.boot.warranty_bit
```

输出 `0` 就是已经生效。

## 自己打包

```
python build.py
```

产物在 `out/knox_clean_<版本>.zip`。

发布新版本：改 `module.prop` 里的 `version`（和 `versionCode`）并推送到 `main`，
会自动打包并发一个同名版本的 Release。

## 实测记录

设备 SM-X810（Galaxy Tab S9+），Android 17，KernelSU 32749（基于官方 32748）。
检测应用是 Duck Detector 2026.11.25。

| 检测项 | 装之前 | 装之后 |
| --- | --- | --- |
| 引导程序 | 危险：`warranty_bit: Tripped` | 无异常：`warranty_bit: Intact`，三处读取一致，观测值 0 |
| 系统属性 | 危险：`ro.boot.warranty_bit` = 1 | 不再报警：`ro.boot.warranty_bit` = 0 |

其余检测项前后一致。

## 声明

仅供在自己的设备上学习、研究使用。使用本模块造成的一切后果由使用者自己承担。

## 许可证

[MIT](LICENSE)

## English

`knox_clean` is a KernelSU module that makes the Samsung Knox warranty bit
(`ro.boot.warranty_bit`) read as `0` (intact) for apps. Detection apps flag the tripped bit as a
danger signal.

It patches the in-memory system property with KernelSU's built-in `resetprop`. No partition file is
modified and nothing is mounted. The change is lost on reboot and re-applied by KernelSU when
modules are loaded (after root is obtained on temporary-root setups). It does not affect Samsung's
own Knox services or hardware attestation.

Requirements: KernelSU with the built-in `resetprop` (official 32367 or later). Installing takes
effect immediately on 32683 or later. Only existing `warranty_bit` properties are touched.
Tested on SM-X810 (Android 17) with KernelSU only.
