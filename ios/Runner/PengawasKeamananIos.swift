import AVFoundation
import Foundation
import CFNetwork
import Flutter
import GameController
import MachO
import UIKit

/// Mengumpulkan sinyal keamanan perangkat iOS (jailbreak, VPN, proxy, perekaman layar,
/// periferal eksternal) serta memutar alarm keras yang menembus tombol mute iPhone/iPad.
final class PengawasKeamananIos {
    private var pemutarAudio: AVAudioPlayer?
    private let pengucap = AVSpeechSynthesizer()
    private var pelindungLayar: UIView?

    func kumpulkanStatusKeamanan() -> [String: Any] {
        let jaringan = periksaVpnDanProxy()
        let aksesibilitas = daftarAksesibilitasBerbahaya()
        let layarEksternal = daftarLayarEksternal()
        let periferal = daftarPeriferalEksternal()
        let isSplitScreen = periksaSplitScreen()

        return [
            "platform": "ios",
            "isRooted": cekJailbreak(),
            "isEmulator": cekSimulator(),
            "isAdbAktif": false,
            "isVpnAktif": jaringan.vpn,
            "isProxyAktif": jaringan.proxy,
            "isCustomDnsAktif": false,
            "infoDns": "Mengikuti konfigurasi jaringan iOS",
            "layananAksesibilitasBerbahaya": aksesibilitas,
            "isIzinOverlayAktif": false,
            "isSplitScreenAtauPip": isSplitScreen,
            "layarEksternalTerdeteksi": layarEksternal,
            "periferalEksternalTerdeteksi": periferal,
            "isLockTaskAktif": UIAccessibility.isGuidedAccessEnabled,
        ]
    }

    func cekJailbreak() -> Bool {
        #if targetEnvironment(simulator)
        return false
        #else
        let jalurJailbreak = [
            "/Applications/Cydia.app",
            "/Applications/Sileo.app",
            "/Applications/Zebra.app",
            "/Library/MobileSubstrate/MobileSubstrate.dylib",
            "/bin/bash",
            "/usr/sbin/sshd",
            "/etc/apt",
            "/private/var/lib/apt/",
            "/usr/bin/ssh",
            "/var/jb",
        ]
        for jalur in jalurJailbreak where FileManager.default.fileExists(atPath: jalur) {
            return true
        }

        let skema = ["cydia://", "sileo://", "zbra://", "undecimus://"]
        for s in skema {
            if let url = URL(string: s), UIApplication.shared.canOpenURL(url) {
                return true
            }
        }

        // Uji apakah aplikasi dapat menulis di luar sandbox resmi iOS.
        let jalurUji = "/private/jagaujian_jb_probe.txt"
        do {
            try "uji".write(toFile: jalurUji, atomically: true, encoding: .utf8)
            try? FileManager.default.removeItem(atPath: jalurUji)
            return true
        } catch {
            // Gagal menulis di luar sandbox menandakan sandbox iOS utuh.
        }

        let pustakaMencurigakan = ["Substrate", "FridaGadget", "SSLKillSwitch", "TweakInject"]
        let jumlahImage = _dyld_image_count()
        for indeks in 0..<jumlahImage {
            if let namaC = _dyld_get_image_name(indeks) {
                let nama = String(cString: namaC)
                if pustakaMencurigakan.contains(where: { nama.contains($0) }) {
                    return true
                }
            }
        }
        return false
        #endif
    }

    func cekSimulator() -> Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }

    func periksaVpnDanProxy() -> (vpn: Bool, proxy: Bool) {
        var vpnAktif = false
        var proxyAktif = false

        guard let pengaturan = CFNetworkCopySystemProxySettings()?.takeRetainedValue() as? [String: Any] else {
            return (false, false)
        }

        if let httpProxy = pengaturan["HTTPProxy"] as? String, !httpProxy.isEmpty {
            proxyAktif = true
        }
        if let httpsProxy = pengaturan["HTTPSProxy"] as? String, !httpsProxy.isEmpty {
            proxyAktif = true
        }
        if let pacUrl = pengaturan["ProxyAutoConfigURLString"] as? String, !pacUrl.isEmpty {
            proxyAktif = true
        }

        if let scoped = pengaturan["__SCOPED__"] as? [String: Any] {
            for kunci in scoped.keys {
                let k = kunci.lowercased()
                if k.contains("tap") || k.contains("tun") || k.contains("ppp") || k.contains("ipsec") || k.contains("utun") {
                    vpnAktif = true
                    break
                }
            }
        }
        return (vpnAktif, proxyAktif)
    }

    func daftarAksesibilitasBerbahaya() -> [String] {
        var hasil: [String] = []
        if UIAccessibility.isSwitchControlRunning {
            hasil.append("Switch Control")
        }
        if UIAccessibility.isAssistiveTouchRunning {
            hasil.append("AssistiveTouch")
        }
        return hasil
    }

    func daftarLayarEksternal() -> [String] {
        var hasil: [String] = []
        if UIScreen.screens.count > 1 {
            hasil.append("Layar Eksternal / AirPlay Terhubung (\(UIScreen.screens.count) layar)")
        }
        if UIScreen.main.isCaptured {
            hasil.append("Perekaman / Screen Mirroring Sedang Aktif")
        }
        return hasil
    }

    func daftarPeriferalEksternal() -> [String] {
        var hasil: [String] = []
        if #available(iOS 14.0, *) {
            if GCKeyboard.coalesced != nil {
                hasil.append("Keyboard Eksternal")
            }
            if GCMouse.coalesced != nil {
                hasil.append("Mouse Eksternal")
            }
        }
        return hasil
    }

    func periksaSplitScreen() -> Bool {
        guard let jendela = ambilJendelaAktif() else { return false }
        let ukuranLayar = UIScreen.main.bounds.size
        let ukuranJendela = jendela.bounds.size
        return abs(ukuranLayar.width - ukuranJendela.width) > 4 ||
            abs(ukuranLayar.height - ukuranJendela.height) > 4
    }

    func bunyikanAlarm(pesanSuara: String?, ulangiSirene: Bool) {
        aktifkanSesiAudioPlayback()
        if pemutarAudio == nil {
            let kunci = FlutterDartProject.lookupKey(forAsset: "assets/audio/alarm_darurat.wav")
            let jalurBundel = Bundle.main.path(forResource: kunci, ofType: nil)
            if let jalur = jalurBundel {
                let url = URL(fileURLWithPath: jalur)
                pemutarAudio = try? AVAudioPlayer(contentsOf: url)
                pemutarAudio?.numberOfLoops = ulangiSirene ? -1 : 0
                pemutarAudio?.volume = 1.0
                pemutarAudio?.prepareToPlay()
                pemutarAudio?.play()
            }
        } else if pemutarAudio?.isPlaying == false {
            pemutarAudio?.play()
        }

        if let pesan = pesanSuara, !pesan.isEmpty {
            ucapkanPeringatan(pesan: pesan)
        }
    }

    func ucapkanPeringatan(pesan: String) {
        aktifkanSesiAudioPlayback()
        let tuturan = AVSpeechUtterance(string: pesan)
        tuturan.voice = AVSpeechSynthesisVoice(language: "id-ID")
        tuturan.volume = 1.0
        tuturan.rate = 0.48
        pengucap.stopSpeaking(at: .immediate)
        pengucap.speak(tuturan)
    }

    func hentikanAlarm() {
        pemutarAudio?.stop()
        pemutarAudio = nil
        pengucap.stopSpeaking(at: .immediate)
    }

    func bersihkanClipboard() {
        UIPasteboard.general.items = []
        UIPasteboard.general.string = ""
    }

    func pasangPelindungLayar() {
        guard let jendela = ambilJendelaAktif(), pelindungLayar == nil else { return }
        let lapisan = UIView(frame: jendela.bounds)
        lapisan.backgroundColor = UIColor(red: 19/255, green: 41/255, blue: 61/255, alpha: 0.98)
        let label = UILabel()
        label.text = "Tampilan soal disembunyikan selama perekaman layar."
        label.textColor = .white
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        lapisan.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: lapisan.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: lapisan.centerYAnchor),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: lapisan.leadingAnchor, constant: 24),
            label.trailingAnchor.constraint(lessThanOrEqualTo: lapisan.trailingAnchor, constant: -24),
        ])
        jendela.addSubview(lapisan)
        pelindungLayar = lapisan
    }

    func lepasPelindungLayar() {
        pelindungLayar?.removeFromSuperview()
        pelindungLayar = nil
    }

    private func aktifkanSesiAudioPlayback() {
        let sesi = AVAudioSession.sharedInstance()
        // Kategori .playback tetap membunyikan audio meskipun tombol mute fisik iPhone aktif.
        try? sesi.setCategory(.playback, mode: .default, options: [])
        try? sesi.setActive(true)
    }

    private func ambilJendelaAktif() -> UIWindow? {
        return UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }
}
