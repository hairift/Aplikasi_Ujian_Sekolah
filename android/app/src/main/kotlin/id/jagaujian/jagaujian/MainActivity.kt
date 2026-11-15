package id.jagaujian.jagaujian

import android.content.Context
import android.content.res.Configuration
import android.hardware.display.DisplayManager
import android.hardware.input.InputManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.Display
import android.view.MotionEvent
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Activity utama JagaUjian yang menanamkan kait keamanan layar, pengawas fokus jendela,
 * deteksi overlay, pemblokir screenshot, lock task mode, dan pemantau periferal.
 */
class MainActivity : FlutterActivity() {

    private val namaKanalMetode = "id.jagaujian.app/keamanan"
    private val namaKanalPeristiwa = "id.jagaujian.app/peristiwa_keamanan"

    private lateinit var pengawasKeamanan: PengawasKeamananAndroid
    private lateinit var pemutarAlarm: PemutarAlarmDarurat

    private var penampungPeristiwa: EventChannel.EventSink? = null
    private var modeUjianAktif = false
    private var wajibFokusPenuh = true
    private var terakhirLockTaskAktif = false

    private val handlerUtama = Handler(Looper.getMainLooper())
    private var displayListener: DisplayManager.DisplayListener? = null
    private var inputDeviceListener: InputManager.InputDeviceListener? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        pengawasKeamanan = PengawasKeamananAndroid(this)
        pemutarAlarm = PemutarAlarmDarurat(this)
        daftarkanPemantauPerangkat()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, namaKanalMetode)
            .setMethodCallHandler { panggilan, hasil ->
                when (panggilan.method) {
                    "periksaKeamananPerangkat" -> {
                        hasil.success(pengawasKeamanan.kumpulkanStatusKeamanan(this))
                    }
                    "mulaiModeUjian" -> {
                        val argumen = panggilan.arguments as? Map<*, *>
                        val aktifkanLockTask = argumen?.get("aktifkanLockTask") as? Boolean ?: true
                        wajibFokusPenuh = argumen?.get("wajibFokusPenuh") as? Boolean ?: true
                        terapkanModeUjian(aktifkanLockTask)
                        hasil.success(true)
                    }
                    "akhiriModeUjian" -> {
                        lepaskanModeUjian()
                        hasil.success(true)
                    }
                    "aktifkanLockTask" -> {
                        hasil.success(cobaMulaiLockTask())
                    }
                    "nonaktifkanLockTask" -> {
                        hasil.success(cobaHentikanLockTask())
                    }
                    "bunyikanAlarmDarurat" -> {
                        val argumen = panggilan.arguments as? Map<*, *>
                        val pesan = argumen?.get("pesanSuara") as? String
                        val ulangi = argumen?.get("ulangiSirene") as? Boolean ?: true
                        pemutarAlarm.bunyikanAlarm(pesan, ulangi)
                        hasil.success(true)
                    }
                    "ucapkanPeringatan" -> {
                        val argumen = panggilan.arguments as? Map<*, *>
                        val pesan = argumen?.get("pesan") as? String ?: ""
                        pemutarAlarm.ucapkanPeringatan(pesan)
                        hasil.success(true)
                    }
                    "hentikanAlarmDarurat" -> {
                        pemutarAlarm.hentikanAlarm()
                        hasil.success(true)
                    }
                    "bersihkanClipboard" -> {
                        pengawasKeamanan.bersihkanClipboard()
                        hasil.success(true)
                    }
                    else -> hasil.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, namaKanalPeristiwa)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    penampungPeristiwa = events
                }

                override fun onCancel(arguments: Any?) {
                    penampungPeristiwa = null
                }
            })
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (!modeUjianAktif || !wajibFokusPenuh) return
        if (!hasFocus) {
            kirimPeristiwa(
                jenis = "fokus_hilang",
                pesan = "Aplikasi kehilangan fokus layar (kemungkinan jendela mengambang atau bilah sistem dibuka).",
            )
        }
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        if (!modeUjianAktif) return
        kirimPeristiwa(
            jenis = "keluar_aplikasi",
            pesan = "Siswa menekan tombol keluar atau berpindah aplikasi saat ujian masih berlangsung.",
        )
    }

    override fun onStop() {
        super.onStop()
        if (modeUjianAktif && !isChangingConfigurations) {
            pemutarAlarm.bunyikanAlarm(
                "Peringatan! Anda terdeteksi keluar dari layar ujian. Harap segera kembali dan hubungi pengawas.",
                true,
            )
            kirimPeristiwa(
                jenis = "keluar_aplikasi",
                pesan = "Aplikasi berpindah ke latar belakang saat ujian belum diselesaikan.",
            )
        }
    }

    override fun onMultiWindowModeChanged(isInMultiWindowMode: Boolean, newConfig: Configuration) {
        super.onMultiWindowModeChanged(isInMultiWindowMode, newConfig)
        if (modeUjianAktif && isInMultiWindowMode) {
            kirimPeristiwa(
                jenis = "multi_window",
                pesan = "Mode layar terbelah atau multi-jendela terdeteksi saat ujian aktif.",
            )
        }
    }

    override fun dispatchTouchEvent(ev: MotionEvent?): Boolean {
        if (modeUjianAktif && ev != null) {
            val tertutupPenuh = (ev.flags and MotionEvent.FLAG_WINDOW_IS_OBSCURED) != 0
            val tertutupSebagian = (ev.flags and MotionEvent.FLAG_WINDOW_IS_PARTIALLY_OBSCURED) != 0
            if (tertutupPenuh || tertutupSebagian) {
                kirimPeristiwa(
                    jenis = "overlay_terdeteksi",
                    pesan = "Sentuhan terhalang oleh jendela aplikasi mengambang di atas layar ujian.",
                )
                return true
            }
        }
        return super.dispatchTouchEvent(ev)
    }

    override fun onDestroy() {
        lepaskanPemantauPerangkat()
        pemutarAlarm.lepaskan()
        super.onDestroy()
    }

    private fun terapkanModeUjian(aktifkanLockTask: Boolean) {
        modeUjianAktif = true
        runOnUiThread {
            // FLAG_SECURE memblokir tangkapan layar, perekaman layar, dan pratinjau di Recent Apps.
            window.setFlags(
                WindowManager.LayoutParams.FLAG_SECURE,
                WindowManager.LayoutParams.FLAG_SECURE,
            )
            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            window.decorView.filterTouchesWhenObscured = true
            pengawasKeamanan.bersihkanClipboard()
            if (aktifkanLockTask) {
                cobaMulaiLockTask()
            }
        }
    }

    private fun lepaskanModeUjian() {
        modeUjianAktif = false
        runOnUiThread {
            pemutarAlarm.hentikanAlarm()
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            window.decorView.filterTouchesWhenObscured = false
            cobaHentikanLockTask()
            pengawasKeamanan.bersihkanClipboard()
        }
    }

    private fun cobaMulaiLockTask(): Boolean {
        return try {
            startLockTask()
            terakhirLockTaskAktif = true
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun cobaHentikanLockTask(): Boolean {
        return try {
            if (pengawasKeamanan.cekLockTaskAktif()) {
                stopLockTask()
            }
            terakhirLockTaskAktif = false
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun daftarkanPemantauPerangkat() {
        val dm = getSystemService(Context.DISPLAY_SERVICE) as? DisplayManager
        displayListener = object : DisplayManager.DisplayListener {
            override fun onDisplayAdded(displayId: Int) {
                if (modeUjianAktif && displayId != Display.DEFAULT_DISPLAY) {
                    kirimPeristiwa(
                        jenis = "layar_eksternal",
                        pesan = "Layar eksternal atau screen mirroring terhubung (ID $displayId).",
                    )
                }
            }

            override fun onDisplayRemoved(displayId: Int) {}
            override fun onDisplayChanged(displayId: Int) {}
        }
        dm?.registerDisplayListener(displayListener, handlerUtama)

        val im = getSystemService(Context.INPUT_SERVICE) as? InputManager
        inputDeviceListener = object : InputManager.InputDeviceListener {
            override fun onInputDeviceAdded(deviceId: Int) {
                if (!modeUjianAktif) return
                val periferal = pengawasKeamanan.daftarPeriferalEksternal()
                if (periferal.isNotEmpty()) {
                    kirimPeristiwa(
                        jenis = "periferal_eksternal",
                        pesan = "Perangkat input eksternal terhubung: ${periferal.joinToString(", ")}",
                    )
                }
            }

            override fun onInputDeviceRemoved(deviceId: Int) {}
            override fun onInputDeviceChanged(deviceId: Int) {}
        }
        im?.registerInputDeviceListener(inputDeviceListener, handlerUtama)
    }

    private fun lepaskanPemantauPerangkat() {
        val dm = getSystemService(Context.DISPLAY_SERVICE) as? DisplayManager
        displayListener?.let { dm?.unregisterDisplayListener(it) }
        val im = getSystemService(Context.INPUT_SERVICE) as? InputManager
        inputDeviceListener?.let { im?.unregisterInputDeviceListener(it) }
    }

    private fun kirimPeristiwa(jenis: String, pesan: String) {
        handlerUtama.post {
            penampungPeristiwa?.success(
                mapOf(
                    "jenis" to jenis,
                    "pesan" to pesan,
                    "waktu" to System.currentTimeMillis(),
                )
            )
        }
    }
}
