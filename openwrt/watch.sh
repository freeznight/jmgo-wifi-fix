#!/bin/sh
# V2 logic, with personal device settings moved into a local configuration.
export HOME=/root
CONFIG=${JMGO_CONFIG:-/etc/jmgo-wifi-fix/config}
[ -r "$CONFIG" ] || { echo 'Missing local configuration' >&2; exit 1; }
. "$CONFIG"
[ -n "$TARGET" ] && [ -n "$EXPECTED_MAC" ] && [ -r "$DEX" ] || exit 1
LAST_BOOT=""
LAST_EVENT=""
run_adb() { timeout 20 adb "$@"; }
logger -t jmgo-wifi-fix 'V2 service started'
while true; do
    INFO=$(run_adb -s "$TARGET" shell 'getprop sys.boot_completed; cat /proc/sys/kernel/random/boot_id; ip link show wlan0' 2>/dev/null | tr -d '\r')
    BOOT=$(echo "$INFO" | grep -E '^[0-9a-f-]{36}$')
    if [ -z "$BOOT" ]; then
        LAST_BOOT=""
        run_adb connect "$TARGET" >/dev/null 2>&1
        sleep 10
        continue
    fi
    if ! echo "$INFO" | grep -qx '1' || ! echo "$INFO" | grep -Fqi "$EXPECTED_MAC"; then
        sleep 10
        continue
    fi
    EVENT=$(run_adb -s "$TARGET" shell 'dumpsys wifi | grep -E "Perform full band scan|Set WiFiConnectivityManager (enabled|disabled)" | tail -1' 2>/dev/null | tr -d '\r')
    NEED_FIX=0
    if [ "$BOOT" != "$LAST_BOOT" ]; then
        NEED_FIX=1
    elif [ -n "$EVENT" ] && [ "$EVENT" != "$LAST_EVENT" ]; then
        case "$EVENT" in
            *'Perform full band scan'*|*'Manager enabled'*) NEED_FIX=1 ;;
        esac
    fi
    if [ "$NEED_FIX" = 1 ]; then
        if run_adb -s "$TARGET" push "$DEX" /data/local/tmp/wifi-control.dex >/dev/null 2>&1; then
            RESULT=$(run_adb -s "$TARGET" shell 'CLASSPATH=/data/local/tmp/wifi-control.dex app_process /system/bin WifiScanControl off' 2>&1 | tr -d '\r')
            if echo "$RESULT" | grep -qx 'Request sent: off'; then
                LAST_BOOT="$BOOT"
                LAST_EVENT="$EVENT"
                logger -t jmgo-wifi-fix "V2 request sent: $BOOT"
            else
                logger -t jmgo-wifi-fix "V2 failed: $RESULT"
            fi
        fi
    elif [ -n "$EVENT" ]; then
        LAST_EVENT="$EVENT"
    fi
    sleep 30
done
