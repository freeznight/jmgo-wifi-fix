# Research log — 2026-12-09

Device logs and router logs appeared to differ by approximately eight hours. The following timeline normalizes router time by adding eight hours; clock alignment has not been independently verified.

| Approximate device time | Observation |
|---|---|
| 01:08:39 | V1 reported successful application. |
| 01:15:33 | Full-band scans appeared again; boot identifier remained unchanged. |
| 01:15:53–01:17:53 | Seven consecutive full-band scan records at approximately 20-second intervals. |
| 01:21:19 | Last scan record visible in the subsequent dump; V2 service started at roughly this time. |
| 01:21:21 | V2 reported that the disable request was sent. |

Sanitized example:

```
01:16:13.841 - periodicScanTimerHandler
01:16:13.842 - No scan channels for [SSID redacted]. Perform full band scan
01:16:13.842 - startSingleScan
01:16:33.843 - No scan channels for [SSID redacted]. Perform full band scan
```

ADB was connected during the inspection; the shell UID was 2000. OpenWrt reported the service running and enabled. Later router log inspection did not retain the earlier V2 entries; log eviction is plausible but not proven. The unchanged boot identifier excludes an observed OS reboot as the explanation for the recurrence, not other internal state changes.

Pending: validate standby/wake, actual reboot, Wi-Fi reconnect, persistent streaming, repair latency, overhead of dumpsys polling, restoration, and packet loss/latency before and after under controlled conditions. Check watcher logic for missed events, stale logs, and request-versus-state verification. Avoid interpreting the last scan timestamp alone as proof of permanent success.
