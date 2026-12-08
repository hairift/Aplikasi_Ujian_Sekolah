import Flutter
import GameController
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
    private let namaKanalMetode = "id.jagaujian.app/keamanan"
    private let namaKanalPeristiwa = "id.jagaujian.app/peristiwa_keamanan"

    private let pengawas = PengawasKeamananIos()
    private var penampungPeristiwa: FlutterEventSink?
    private var modeUjianAktif = false

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        daftarkanObserverSistem()
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

        let messenger = engineBridge.applicationRegistrar.messenger()
        let kanalMetode = FlutterMethodChannel(name: namaKanalMetode, binaryMessenger: messenger)
        kanalMetode.setMethodCallHandler { [weak self] (panggilan, hasil) in
            guard let self = self else { return }
            switch panggilan.method {
            case "periksaKeamananPerangkat":
                hasil(self.pengawas.kumpulkanStatusKeamanan())
            case "mulaiModeUjian":
                let args = panggilan.arguments as? [String: Any]
                if args?["aktifkanLockTask"] as? Bool == true && !UIAccessibility.isGuidedAccessEnabled {
                    hasil(false)
                    return
                }
                self.modeUjianAktif = true
                UIApplication.shared.isIdleTimerDisabled = true
                self.pengawas.bersihkanClipboard()
                if UIScreen.main.isCaptured {
                    self.pengawas.pasangPelindungLayar()
                }
                hasil(true)
            case "akhiriModeUjian":
                self.modeUjianAktif = false
                UIApplication.shared.isIdleTimerDisabled = false
                self.pengawas.hentikanAlarm()
                self.pengawas.lepasPelindungLayar()
                self.pengawas.bersihkanClipboard()
                hasil(true)
            case "aktifkanLockTask":
                hasil(UIAccessibility.isGuidedAccessEnabled)
            case "nonaktifkanLockTask":
                hasil(true)
            case "bunyikanAlarmDarurat":
                let args = panggilan.arguments as? [String: Any]
                let pesan = args?["pesanSuara"] as? String
                let ulangi = args?["ulangiSirene"] as? Bool ?? true
                self.pengawas.bunyikanAlarm(pesanSuara: pesan, ulangiSirene: ulangi)
                hasil(true)
            case "ucapkanPeringatan":
                let args = panggilan.arguments as? [String: Any]
                let pesan = args?["pesan"] as? String ?? ""
                self.pengawas.ucapkanPeringatan(pesan: pesan)
                hasil(true)
            case "hentikanAlarmDarurat":
                self.pengawas.hentikanAlarm()
                hasil(true)
            case "bersihkanClipboard":
                self.pengawas.bersihkanClipboard()
                hasil(true)
            default:
                hasil(FlutterMethodNotImplemented)
            }
        }

        let kanalPeristiwa = FlutterEventChannel(name: namaKanalPeristiwa, binaryMessenger: messenger)
        kanalPeristiwa.setStreamHandler(PenanganAliranPeristiwa(onListen: { [weak self] sink in
            self?.penampungPeristiwa = sink
        }, onCancel: { [weak self] in
            self?.penampungPeristiwa = nil
        }))
    }

    private func daftarkanObserverSistem() {
        let pusat = NotificationCenter.default
        pusat.addObserver(forName: UIApplication.willResignActiveNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self = self, self.modeUjianAktif else { return }
            self.kirimPeristiwa(jenis: "fokus_hilang", pesan: "Aplikasi kehilangan fokus aktif di iOS.")
        }
        pusat.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self = self, self.modeUjianAktif else { return }
            self.pengawas.bunyikanAlarm(
                pesanSuara: "Peringatan! Anda terdeteksi keluar dari layar ujian.",
                ulangiSirene: true
            )
            self.kirimPeristiwa(jenis: "keluar_aplikasi", pesan: "Siswa keluar ke latar belakang saat ujian aktif.")
        }
        pusat.addObserver(forName: UIApplication.userDidTakeScreenshotNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self = self, self.modeUjianAktif else { return }
            self.kirimPeristiwa(jenis: "tangkapan_layar", pesan: "Tangkapan layar iOS terdeteksi saat ujian aktif.")
        }
        pusat.addObserver(forName: UIScreen.capturedDidChangeNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self = self, self.modeUjianAktif else { return }
            if UIScreen.main.isCaptured {
                self.pengawas.pasangPelindungLayar()
                self.kirimPeristiwa(jenis: "rekam_layar", pesan: "Perekaman layar atau AirPlay iOS aktif saat ujian.")
            } else {
                self.pengawas.lepasPelindungLayar()
            }
        }
        pusat.addObserver(forName: UIScreen.didConnectNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self = self, self.modeUjianAktif else { return }
            self.kirimPeristiwa(jenis: "layar_eksternal", pesan: "Layar eksternal iOS terhubung saat ujian berlangsung.")
        }
    }

    private func kirimPeristiwa(jenis: String, pesan: String) {
        penampungPeristiwa?([
            "jenis": jenis,
            "pesan": pesan,
            "waktu": Int(Date().timeIntervalSince1970 * 1000),
        ])
    }
}

private final class PenanganAliranPeristiwa: NSObject, FlutterStreamHandler {
    private let onListenCallback: (FlutterEventSink?) -> Void
    private let onCancelCallback: () -> Void

    init(onListen: @escaping (FlutterEventSink?) -> Void, onCancel: @escaping () -> Void) {
        self.onListenCallback = onListen
        self.onCancelCallback = onCancel
    }

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        onListenCallback(events)
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        onCancelCallback()
        return nil
    }
}
