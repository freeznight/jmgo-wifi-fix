# JMGO Wi-Fi Fix

Experimental v0.1.0 — not a stable release.

A rootless workaround for periodic full-band Wi-Fi scans on a JMGO Android 9 projector, using ADB and Android's internal Wi-Fi connectivity manager interface. This is intended for a fixed, trusted local network, not general Wi-Fi optimization.

Observed: the projector logged full-band scans approximately every 20 seconds. After a disable request, the scan log stopped advancing during the observed interval. Scanning previously resumed without an OS reboot. The V2 OpenWrt watcher was installed and issued its first disable request successfully; automatic repair after wake, reconnect, and reboot is not yet validated.

## Status and requirements

- Android 9 device with explicitly authorized ADB shell access; other firmware is untested.
- OpenWrt watcher requires `adb`, `timeout`, standard shell utilities, and the compiled DEX.
- The Java source here is reconstructed from the previously tested interface and command; it is not a byte-for-byte recovery of the original tested source or DEX. Build and device tests are pending. No compiled DEX is included.
- Disabling the connectivity manager may impair auto-join, roaming and recovery. Do not expose ADB to the Internet. Only use on a device you own or administer.

## Build and manual use

Install JDK 11+ and Android SDK Build Tools with D8. Set `D8` to its executable path, then run:

```sh
sh scripts/build.sh
adb -s YOUR_DEVICE_SERIAL push build/classes.dex /data/local/tmp/wifi-control.dex
adb -s YOUR_DEVICE_SERIAL shell 'CLASSPATH=/data/local/tmp/wifi-control.dex app_process /system/bin WifiScanControl off'
```

Check `adb -s YOUR_DEVICE_SERIAL shell dumpsys wifi` for recent scan records. A successful request is not proof that scanning actually stopped.

To restore the manager:

```sh
adb -s YOUR_DEVICE_SERIAL shell 'CLASSPATH=/data/local/tmp/wifi-control.dex app_process /system/bin WifiScanControl on'
```

Stop the watcher first if installed. `on` enables the manager, rather than recovering every prior internal setting.

## OpenWrt (experimental)

Copy `openwrt/watch.sh` and `build/classes.dex` to `/etc/jmgo-wifi-fix/` on your router, naming the DEX `wifi-control.dex`. Copy `openwrt/config.example` to `/etc/jmgo-wifi-fix/config` and enter your own target and Wi-Fi MAC. Run the watcher manually with `sh /etc/jmgo-wifi-fix/watch.sh` before enabling persistent automation. The original init.d service has not been recovered, so this snapshot does not include a tested installer.

See [Chinese README](README.zh-CN.md) and [research notes](docs/research.md).

Reference: [Android 9 IWifiManager AIDL](https://android.googlesource.com/platform/frameworks/base/+/android-9.0.0_r20/wifi/java/android/net/wifi/IWifiManager.aidl).
