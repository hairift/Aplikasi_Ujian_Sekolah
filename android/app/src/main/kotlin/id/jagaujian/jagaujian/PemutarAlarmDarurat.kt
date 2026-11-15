package id.jagaujian.jagaujian

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.ToneGenerator
import android.os.Bundle
import android.speech.tts.TextToSpeech
import java.util.Locale

/**
 * Memutar alarm darurat dan pengumuman suara Bahasa Indonesia melalui STREAM_ALARM
 * agar tetap terdengar keras meski siswa mengecilkan volume media atau mengaktifkan mode senyap.
 */
class PemutarAlarmDarurat(private val konteks: Context) : TextToSpeech.OnInitListener {

    private var mediaPlayer: MediaPlayer? = null
    private var toneGenerator: ToneGenerator? = null
    private var tts: TextToSpeech? = null
    private var ttsSiap = false
    private var volumeAlarmAsli: Int? = null
    private var sedangBerbunyi = false
    private var pesanTertunda: String? = null

    init {
        tts = TextToSpeech(konteks.applicationContext, this)
    }

    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            val hasilBahasa = tts?.setLanguage(Locale("id", "ID"))
            ttsSiap = hasilBahasa != TextToSpeech.LANG_MISSING_DATA &&
                hasilBahasa != TextToSpeech.LANG_NOT_SUPPORTED
            if (!ttsSiap) {
                tts?.setLanguage(Locale.getDefault())
                ttsSiap = true
            }
            tts?.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                    .build()
            )
            pesanTertunda?.let {
                pesanTertunda = null
                ucapkanPeringatan(it)
            }
        }
    }

    fun bunyikanAlarm(pesanSuara: String?, ulangiSirene: Boolean = true) {
        paksaVolumeAlarmMaksimal()
        if (!sedangBerbunyi) {
            sedangBerbunyi = true
            try {
                val player = MediaPlayer()
                val asetFd = konteks.resources.openRawResourceFd(R.raw.alarm_darurat)
                player.setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build()
                )
                player.setDataSource(asetFd.fileDescriptor, asetFd.startOffset, asetFd.length)
                asetFd.close()
                player.isLooping = ulangiSirene
                player.setVolume(1.0f, 1.0f)
                player.prepare()
                player.start()
                mediaPlayer = player
            } catch (_: Exception) {
                // Fallback ToneGenerator pada STREAM_ALARM jika MediaPlayer gagal inisialisasi.
                toneGenerator = ToneGenerator(AudioManager.STREAM_ALARM, 100)
                toneGenerator?.startTone(ToneGenerator.TONE_CDMA_EMERGENCY_RINGBACK, 2400)
            }
        }

        if (!pesanSuara.isNullOrBlank()) {
            ucapkanPeringatan(pesanSuara)
        }
    }

    fun ucapkanPeringatan(pesan: String) {
        paksaVolumeAlarmMaksimal()
        if (!ttsSiap) {
            pesanTertunda = pesan
            return
        }
        val parameter = Bundle().apply {
            putInt(TextToSpeech.Engine.KEY_PARAM_STREAM, AudioManager.STREAM_ALARM)
            putFloat(TextToSpeech.Engine.KEY_PARAM_VOLUME, 1.0f)
        }
        tts?.setSpeechRate(0.98f)
        tts?.speak(pesan, TextToSpeech.QUEUE_FLUSH, parameter, "jagaujian_alarm_${System.currentTimeMillis()}")
    }

    fun hentikanAlarm() {
        sedangBerbunyi = false
        try {
            mediaPlayer?.let {
                if (it.isPlaying) it.stop()
                it.release()
            }
        } catch (_: Exception) {
        } finally {
            mediaPlayer = null
        }

        try {
            toneGenerator?.stopTone()
            toneGenerator?.release()
        } catch (_: Exception) {
        } finally {
            toneGenerator = null
        }

        try {
            tts?.stop()
        } catch (_: Exception) {
        }

        pulihkanVolumeAlarm()
    }

    fun lepaskan() {
        hentikanAlarm()
        try {
            tts?.shutdown()
        } catch (_: Exception) {
        }
        tts = null
    }

    private fun paksaVolumeAlarmMaksimal() {
        val am = konteks.getSystemService(Context.AUDIO_SERVICE) as? AudioManager ?: return
        try {
            if (volumeAlarmAsli == null) {
                volumeAlarmAsli = am.getStreamVolume(AudioManager.STREAM_ALARM)
            }
            val maks = am.getStreamMaxVolume(AudioManager.STREAM_ALARM)
            am.setStreamVolume(AudioManager.STREAM_ALARM, maks, 0)
        } catch (_: Exception) {
            // Perangkat dengan kebijakan Do Not Disturb ketat dapat membatasi perubahan volume sistem.
        }
    }

    private fun pulihkanVolumeAlarm() {
        val am = konteks.getSystemService(Context.AUDIO_SERVICE) as? AudioManager ?: return
        val asli = volumeAlarmAsli ?: return
        try {
            am.setStreamVolume(AudioManager.STREAM_ALARM, asli, 0)
        } catch (_: Exception) {
        } finally {
            volumeAlarmAsli = null
        }
    }
}
