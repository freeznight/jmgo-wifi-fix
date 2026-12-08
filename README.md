# 坚果投影仪 Wi-Fi 扫描修复（JMGO Wi-Fi Fix）

[简体中文](README.md) | [English](README.en.md)

**当前版本：v0.1.0 实验版，尚非稳定版本。**

针对坚果 Android 投影仪周期性全频段 Wi-Fi 扫描引发的无线投屏和游戏串流卡顿，探索一种无需 Root 的解决方案，并使用 OpenWrt 路由器自动维护修复状态。

## 问题现象与修复原理

实机日志显示，投影仪约每隔 20 秒触发一次全频段扫描：

```text
01:16:13.841 - periodicScanTimerHandler
01:16:13.842 - No scan channels for [SSID]. Perform full band scan
01:16:13.842 - startSingleScan
```

本项目利用已授权的 ADB Shell，通过 Android 内部 Wi-Fi 接口关闭网络选择管理器（WiFiConnectivityManager），尝试抑制上述周期性扫描。实验中，关闭请求发出后，观察期间扫描日志不再更新。此前也曾观察到扫描在系统没有重启的情况下恢复，因此 V2 增加了按需检测与修复机制。

## 当前进度

- [x] 确认约 20 秒一次的全频段扫描
- [x] 确认原测试设备可在非 Root 的 ADB Shell 下发送关闭请求
- [x] 安装 OpenWrt V2 监控服务并完成首次修复请求
- [ ] 验证待机唤醒、断线重连、设备重启后的自动修复
- [ ] 完成修复前后的延迟及丢包对照实验
- [ ] 验证公开版本的源码、编译产物与完整安装流程

## 使用条件

- 原测试设备为 Android 9 坚果投影仪，其他型号及系统版本尚未验证。
- 需要已授权的 ADB 连接；自动维护方案另外需要 OpenWrt、`adb`、`timeout` 等工具。
- 仓库中的 Java 源码为依据原调用方式重建的候选版本，不是已实测原始源码的逐字恢复，尚需编译及实机验证。暂不提供原始 DEX。

## 编译及手动修复

准备 JDK 11 或更高版本，以及包含 D8 的 Android SDK Build Tools。必要时将环境变量 `D8` 设置为 D8 可执行文件路径。

```sh
sh scripts/build.sh
adb -s YOUR_DEVICE_SERIAL push build/classes.dex /data/local/tmp/wifi-control.dex
adb -s YOUR_DEVICE_SERIAL shell 'CLASSPATH=/data/local/tmp/wifi-control.dex app_process /system/bin WifiScanControl off'
```

将 `YOUR_DEVICE_SERIAL` 替换为自己的 ADB 设备标识。通过以下命令检查扫描日志：

```sh
adb -s YOUR_DEVICE_SERIAL shell dumpsys wifi
```

命令返回 `Request sent: off` 仅表示请求已发出，不代表扫描已经停止。

## OpenWrt 自动修复（V2）

V2 每隔约 30 秒检查设备启动标识及扫描日志，发现新扫描事件或启动标识变化时尝试重新关闭网络选择管理器。

将 `openwrt/watch.sh` 和编译后的 `build/classes.dex` 复制到路由器的 `/etc/jmgo-wifi-fix/`，将 DEX 重命名为 `wifi-control.dex`。复制 `openwrt/config.example` 为同一目录下的 `config`，填写自己的设备地址及 Wi-Fi MAC 地址，然后手动运行：

```sh
sh /etc/jmgo-wifi-fix/watch.sh
```

公开版暂未包含已验证的开机自启安装器。建议先手动测试，再配置长期运行。

## 如何恢复

先停止自动修复服务（如果已启动），再执行：

```sh
adb -s YOUR_DEVICE_SERIAL shell 'CLASSPATH=/data/local/tmp/wifi-control.dex app_process /system/bin WifiScanControl on'
```

该命令重新启用网络选择管理器，但不保证恢复其全部原始内部状态。

## 注意事项

禁用网络选择管理器可能影响自动连接、漫游和断线恢复。请仅在自己管理的可信局域网中使用，不要将 ADB 端口暴露至公网。本项目不是通用 Wi-Fi 优化工具。

## 项目文件

| 路径 | 内容 |
| --- | --- |
| `src/` | Java 修复源码 |
| `openwrt/` | V2 自动维护脚本与配置示例 |
| `scripts/` | 编译脚本 |
| [docs/research.md](docs/research.md) | 原始实验记录（英文） |
| [README.en.md](README.en.md) | 英文说明 |

参考：[Android 9 Wi-Fi 系统接口源码](https://android.googlesource.com/platform/frameworks/base/+/android-9.0.0_r20/wifi/java/android/net/wifi/IWifiManager.aidl)。

欢迎在 GitHub Issues 中交流测试结果。请在分享日志前移除自己的 IP、MAC 地址、Wi-Fi 名称等个人网络信息。
