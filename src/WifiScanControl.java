// Reconstructed candidate; not the original device-tested source.
public final class WifiScanControl {
    public static void main(String[] args) throws Exception {
        if (args.length != 1 || !("on".equals(args[0]) || "off".equals(args[0]))) {
            System.err.println("Usage: WifiScanControl on|off");
            System.exit(2);
        }
        Class<?> binder = Class.forName("android.os.IBinder");
        Object service = Class.forName("android.os.ServiceManager")
                .getMethod("getService", String.class).invoke(null, "wifi");
        if (service == null) throw new IllegalStateException("Wi-Fi service not found");
        Object manager = Class.forName("android.net.wifi.IWifiManager$Stub")
                .getMethod("asInterface", binder).invoke(null, service);
        Class.forName("android.net.wifi.IWifiManager")
                .getMethod("enableWifiConnectivityManager", boolean.class)
                .invoke(manager, "on".equals(args[0]));
        System.out.println("Request sent: " + args[0]);
    }
}
