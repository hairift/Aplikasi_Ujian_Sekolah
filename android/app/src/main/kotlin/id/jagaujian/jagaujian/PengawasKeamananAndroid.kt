package id.jagaujian.jagaujian

import android.accessibilityservice.AccessibilityServiceInfo
import android.app.Activity
import android.app.ActivityManager
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.hardware.display.DisplayManager
import android.hardware.input.InputManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.Build
import android.provider.Settings
import android.view.Display
import android.view.InputDevice
import android.view.accessibility.AccessibilityManager
import java.io.File
import java.net.NetworkInterface

/**
 * Mengumpulkan sinyal integritas perangkat, jaringan, aksesibilitas,
 * layar eksternal, dan periferal input secara langsung dari sistem Android.
 */
class PengawasKeamananAndroid(private val konteks: Context) {

    fun kumpulkanStatusKeamanan(aktivitas: Activity?): Map<String, Any> {
        val aksesibilitas = daftarAksesibilitasBerbahaya()
        val layarEksternal = daftarLayarEksternal()
        val periferal = daftarPeriferalEksternal()
        val statusDns = periksaCustomDns()
        val modeSplitScreen = aktivitas?.let {
            it.isInMultiWindowMode || (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && it.isInPictureInPictureMode)
        } ?: false

        return mapOf(
            "platform" to "android",
            "isRooted" to cekPerangkatRoot(),
            "isEmulator" to cekEmulator(),
            "isAdbAktif" to cekAdbAktif(),
            "isVpnAktif" to cekVpnAktif(),
            "isProxyAktif" to cekProxyAktif(),
            "isCustomDnsAktif" to statusDns.first,
            "infoDns" to statusDns.second,
            "layananAksesibilitasBerbahaya" to aksesibilitas,
            "isIzinOverlayAktif" to cekIzinOverlay(),
            "isSplitScreenAtauPip" to modeSplitScreen,
            "layarEksternalTerdeteksi" to layarEksternal,
            "periferalEksternalTerdeteksi" to periferal,
            "isLockTaskAktif" to cekLockTaskAktif(),
        )
    }

    fun cekPerangkatRoot(): Boolean {
        val tagBuild = Build.TAGS
        if (tagBuild != null && tagBuild.contains("test-keys")) {
            return true
        }
        val jalurSu = listOf(
            "/system/app/Superuser.apk",
            "/sbin/su",
            "/system/bin/su",
            "/system/xbin/su",
            "/data/local/xbin/su",
            "/data/local/bin/su",
            "/system/sd/xbin/su",
            "/system/bin/failsafe/su",
            "/data/local/su",
            "/su/bin/su",
            "/data/adb/magisk"
        )
        if (jalurSu.any { File(it).exists() }) {
            return true
        }
        val paketRoot = listOf(
            "com.topjohnwu.magisk",
            "eu.chainfire.supersu",
            "com.koushikdutta.superuser",
            "com.noshufou.android.su",
            "de.robv.android.xposed.installer",
            "org.lsposed.manager"
        )
        val pm = konteks.packageManager
        for (paket in paketRoot) {
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    pm.getPackageInfo(paket, PackageManager.PackageInfoFlags.of(0))
                } else {
                    @Suppress("DEPRECATION")
                    pm.getPackageInfo(paket, 0)
                }
                return true
            } catch (_: Exception) {
                // Paket tidak ditemukan, lanjutkan pemeriksaan paket berikutnya.
            }
        }
        return false
    }

    fun cekEmulator(): Boolean {
        val sidik = Build.FINGERPRINT.lowercase()
        val model = Build.MODEL.lowercase()
        val produk = Build.PRODUCT.lowercase()
        val perangkat = Build.DEVICE.lowercase()
        val hardware = Build.HARDWARE.lowercase()
        return sidik.startsWith("generic") ||
            sidik.contains("vbox") ||
            sidik.contains("sdk_gphone") ||
            model.contains("emulator") ||
            model.contains("android sdk built for") ||
            hardware.contains("goldfish") ||
            hardware.contains("ranchu") ||
            (Build.BRAND.startsWith("generic") && perangkat.startsWith("generic")) ||
            produk.contains("sdk_gphone")
    }

    fun cekAdbAktif(): Boolean {
        return try {
            Settings.Global.getInt(konteks.contentResolver, Settings.Global.ADB_ENABLED, 0) == 1
        } catch (_: Exception) {
            false
        }
    }

    fun cekVpnAktif(): Boolean {
        val cm = konteks.getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
        if (cm != null) {
            val jaringan = cm.activeNetwork
            val kapabilitas = cm.getNetworkCapabilities(jaringan)
            if (kapabilitas != null && kapabilitas.hasTransport(NetworkCapabilities.TRANSPORT_VPN)) {
                return true
            }
        }
        return try {
            val antarmuka = NetworkInterface.getNetworkInterfaces()
            while (antarmuka != null && antarmuka.hasMoreElements()) {
                val nif = antarmuka.nextElement()
                if (!nif.isUp) continue
                val nama = nif.name.lowercase()
                if (nama.startsWith("tun") || nama.startsWith("ppp") || nama.startsWith("wg") || nama.contains("ipsec")) {
                    return true
                }
            }
            false
        } catch (_: Exception) {
            false
        }
    }

    fun cekProxyAktif(): Boolean {
        val hostHttp = System.getProperty("http.proxyHost")
        val hostHttps = System.getProperty("https.proxyHost")
        if (!hostHttp.isNullOrBlank() || !hostHttps.isNullOrBlank()) {
            return true
        }
        val cm = konteks.getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
        val proxyBawaan = cm?.defaultProxy
        return proxyBawaan != null && !proxyBawaan.host.isNullOrBlank()
    }

    fun periksaCustomDns(): Pair<Boolean, String> {
        val cm = konteks.getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
            ?: return Pair(false, "Normal")
        val jaringan = cm.activeNetwork ?: return Pair(false, "Offline")
        val tautan = cm.getLinkProperties(jaringan) ?: return Pair(false, "Normal")

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P &&
            tautan.isPrivateDnsActive &&
            !tautan.privateDnsServerName.isNullOrBlank()
        ) {
            return Pair(true, "DNS Pribadi: ${tautan.privateDnsServerName}")
        }

        val daftarDns = tautan.dnsServers.mapNotNull { it.hostAddress }
        val dnsPublikTerkenal = setOf("1.1.1.1", "1.0.0.1", "8.8.8.8", "8.8.4.4", "9.9.9.9", "94.140.14.14")
        val dnsKustom = daftarDns.filter { dnsPublikTerkenal.contains(it) }
        if (dnsKustom.isNotEmpty()) {
            return Pair(true, "DNS Eksternal: ${dnsKustom.joinToString(", ")}")
        }
        return Pair(false, if (daftarDns.isEmpty()) "Otomatis" else daftarDns.joinToString(", "))
    }

    fun daftarAksesibilitasBerbahaya(): List<String> {
        val am = konteks.getSystemService(Context.ACCESSIBILITY_SERVICE) as? AccessibilityManager
            ?: return emptyList()
        val daftar = am.getEnabledAccessibilityServiceList(AccessibilityServiceInfo.FEEDBACK_ALL_MASK)
        val hasil = mutableListOf<String>()
        for (layanan in daftar) {
            val infoService = layanan.resolveInfo?.serviceInfo ?: continue
            val appInfo = infoService.applicationInfo
            val namaPaket = infoService.packageName ?: continue
            val isSistem = (appInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0 ||
                (appInfo.flags and ApplicationInfo.FLAG_UPDATED_SYSTEM_APP) != 0
            // Layanan pihak ketiga (auto-clicker, makro, pembaca layar non-sistem) diblokir saat ujian.
            if (!isSistem) {
                val label = layanan.resolveInfo.loadLabel(konteks.packageManager)?.toString() ?: namaPaket
                hasil.add("$label ($namaPaket)")
            }
        }
        return hasil
    }

    fun cekIzinOverlay(): Boolean {
        return try {
            Settings.canDrawOverlays(konteks)
        } catch (_: Exception) {
            false
        }
    }

    fun daftarLayarEksternal(): List<String> {
        val dm = konteks.getSystemService(Context.DISPLAY_SERVICE) as? DisplayManager ?: return emptyList()
        val hasil = mutableListOf<String>()
        for (layar in dm.displays) {
            if (layar.displayId != Display.DEFAULT_DISPLAY) {
                hasil.add("${layar.name} (ID ${layar.displayId})")
            }
        }
        return hasil
    }

    fun daftarPeriferalEksternal(): List<String> {
        val im = konteks.getSystemService(Context.INPUT_SERVICE) as? InputManager ?: return emptyList()
        val hasil = mutableListOf<String>()
        for (idPerangkat in im.inputDeviceIds) {
            val perangkat = im.getInputDevice(idPerangkat) ?: continue
            if (perangkat.isVirtual || !perangkat.isExternal) continue
            val sumber = perangkat.sources
            val isKeyboardFisik = (sumber and InputDevice.SOURCE_KEYBOARD) == InputDevice.SOURCE_KEYBOARD &&
                perangkat.keyboardType == InputDevice.KEYBOARD_TYPE_ALPHABETIC
            val isMouseAtauTouchpad = (sumber and InputDevice.SOURCE_MOUSE) == InputDevice.SOURCE_MOUSE ||
                (sumber and InputDevice.SOURCE_TOUCHPAD) == InputDevice.SOURCE_TOUCHPAD
            if (isKeyboardFisik || isMouseAtauTouchpad) {
                hasil.add(perangkat.name)
            }
        }
        return hasil
    }

    fun cekLockTaskAktif(): Boolean {
        val am = konteks.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager ?: return false
        return am.lockTaskModeState != ActivityManager.LOCK_TASK_MODE_NONE
    }

    fun bersihkanClipboard() {
        val cb = konteks.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager ?: return
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                cb.clearPrimaryClip()
            } else {
                cb.setPrimaryClip(ClipData.newPlainText("", ""))
            }
        } catch (_: Exception) {
            // Sebagian perangkat OEM membatasi akses clipboard saat latar belakang.
        }
    }
}
