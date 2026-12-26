# Disable ZRAM (KernelSU Module)

一个用于关闭 Android 系统 ZRAM 交换分区的 **KernelSU** 模块（同时兼容 **Magisk** 与 **APatch**）。

## 功能特性

- **开机自动关闭 ZRAM**：通过 `service.sh` 在系统启动完成（`sys.boot_completed=1`）后自动对 `/proc/swaps` 中的 ZRAM 设备执行 `swapoff`，并向 `/sys/block/zram*/reset` 写入 `1` 释放已分配内存与重置 `disksize`。
- **延迟复检防护**：开机后间隔 10s、20s 再次检查并关闭 ZRAM，避免部分 OEM 系统服务在开机后期重新启用 ZRAM。
- **手动即时执行（Action）**：支持 KernelSU（v0.9.4+）与新版 Magisk 的模块卡片 **执行（Action）** 按钮，点击即可立即关闭 ZRAM 并查看当前 `/proc/swaps` 与 `disksize` 状态。
- **无侵入可逆**：不修改 `persist.*` 属性或系统分区文件，在管理器中停用或卸载模块并重启即可恢复系统默认 ZRAM。

## 安装方法

1. 前往本仓库的 [Releases](../../releases) 页面下载最新的 `ksu-disable-zram-v*.zip` 压缩包。
2. 打开 **KernelSU 管理器** → **模块** → **安装**，选择下载的 `.zip` 文件刷入。
3. 重启设备（或在管理器中点击模块卡片的 **执行 / Action** 按钮立即生效）。

## 验证状态

可通过模块卡片的 **执行** 按钮查看状态，或在 root 终端运行：

```sh
cat /proc/swaps
cat /sys/block/zram0/disksize
cat /data/adb/modules/disable_zram/zram_disable.log
```
