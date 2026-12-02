# NVDA Speak Trigger — Panduan pengembang Bahasa Indonesia

[Halaman utama proyek](../README.md) | [English guide](eng.md)

Rilis publik pertama.

## 1\. Apa fungsi add-on ini?

NVDA Speak Trigger merupakan penghubung lokal antara ucapan NVDA dan AutoHotkey (AHK). Add-on ini tidak menyediakan fitur yang dapat digunakan secara mandiri oleh pengguna umum. Memasangnya saja tidak menambahkan suara, tombol pintas, perintah ucapan, bantuan permainan, atau tindakan otomatis.

Add-on ini hanya diperlukan apabila kamu membuat script yang bereaksi terhadap ucapan NVDA, atau menggunakan script AHK maupun EXE dari pengembang lain yang secara khusus membutuhkan penghubung ini. Script AHK biasa tidak otomatis mendapatkan kemampuan trigger.

NVDA mengirim teks yang dipersiapkan untuk diucapkan kepada library AHK. Library mencocokkan teks dengan frasa yang kamu daftarkan, kemudian menjalankan fungsi aksi. Semua aturan berada di script AHK. Cukup simpan dan reload script AHK saat mengganti aturan.

## 2\. Persyaratan dan isi paket

* Windows dan NVDA aktif, minimal NVDA 2024.2.
* AutoHotkey v2.0 untuk menjalankan script .ahk. AHK v1 tidak didukung.
* Ahk2Exe dengan base v2 jika ingin membuat EXE.
* Python tidak diperlukan.

Struktur file project:

```text
nvda\_speak\_trigger-2.0.0.nvda-addon
NVDA\_Speak.ahk
demo.ahk
README.md
docs/
    eng.md
    id.md
```

File `.nvda-addon` merupakan installer. `NVDA\_Speak.ahk` adalah library untuk coder. `demo.ahk` merupakan contoh pengujian yang bersifat opsional. Versi minimum NVDA adalah 2024.2 dan target kompatibilitas pada manifest adalah 2026.2. Angka tersebut bukan bukti semua versi telah diuji langsung.

## 3\. Instalasi dan pengujian pertama

1. Unduh paket `.nvda-addon` dari penerbit proyek.
2. Pastikan NVDA aktif, buka paket, konfirmasi instalasi, kemudian restart NVDA. Jika Enter tidak membuka dialog, gunakan menu NVDA > Tools > Add-on Store > Install from external source. Nama menu dapat berbeda menurut bahasa atau versi.
3. Pastikan add-on aktif. Hentikan receiver speech lain yang sedang aktif.
4. Unduh demo dan library ke folder yang sama. Jalankan `demo.ahk` menggunakan AutoHotkey v2. Pastikan `NVDA\_Speak.ahk` berada di folder yang sama.
5. Buka Notepad dan ketik `welcome to the bedroom`. Baca baris menggunakan NVDA+Panah Atas (layout desktop) atau NVDA+L (layout laptop). Hasil yang diharapkan adalah bunyi 1000 Hz selama 150 ms.
6. Uji `welcome to the kitchen` untuk bunyi 1500 Hz dan `game over` sebagai satu ucapan utuh untuk bunyi 400 Hz. Tunggu lebih lama dari cooldown sebelum mengulang.
7. Hentikan demo melalui menu ikon AHK di system tray sebelum menjalankan project sendiri. Tidak adanya jendela receiver yang terlihat merupakan hal normal.

Jika memakai script pihak ketiga, instal add-on lalu jalankan script atau EXE sesuai petunjuk pengembangnya. Tidak perlu menjalankan demo secara bersamaan. EXE yang dikompilasi dengan benar sudah memuat library yang di-include, tetapi mungkin masih membutuhkan aset eksternal.

## 4\. Membuat project AHK sendiri

Letakkan `NVDA\_Speak.ahk` dan `main.ahk` dalam satu folder. Salin contoh lengkap berikut ke `main.ahk`.

```autohotkey
#Requires AutoHotkey v2.0
#SingleInstance Force
#Include NVDA\_Speak.ahk

NVDASpeak("welcome to the bedroom", Bedroom)
NVDASpeak("welcome to the kitchen", (\*) => SoundBeep(1500, 150))
NVDASpeak("game over", GameOver, "exact", 1000)

Bedroom() {
    SoundBeep 1000, 150
}

GameOver() {
    SoundBeep 400, 300
}
```

Jalankan main.ahk. Ketika ingin mengganti frasa atau aksi, cukup edit, simpan dan reload script AHK. Jangan menjalankan demo bersama main.ahk. `NVDASpeak` mendaftarkan aturan, bukan menunggu ucapan secara blocking dan bukan fungsi yang mengembalikan true/false saat frasa terdengar.

## 5\. Referensi API

### NVDASpeak

```autohotkey
id := NVDASpeak(phrase, callback, mode := "substring", cooldown := 800)
```

Baris di atas adalah bentuk deklarasi parameter, bukan kode yang perlu disalin mentah. Parameter `phrase` wajib berupa frasa yang tidak kosong setelah normalisasi. `callback` adalah fungsi yang dapat dipanggil tanpa argumen wajib. `mode` opsional, berisi `substring` atau `exact`. `cooldown` opsional, berupa angka nonnegatif dalam milidetik. Aturan tidak valid menghasilkan Error. Fungsi mengembalikan ID numerik yang unik selama script berjalan. Pendaftaran pertama otomatis membuat hidden window dan membuat script tetap aktif.

Gunakan referensi fungsi `Bedroom`, bukan `Bedroom()`, karena bentuk kedua langsung menjalankan fungsi. Callback tidak menerima teks atau ID sebagai argumen. Gunakan closure atau Bind untuk memberikan argumen sendiri.

### NVDA.OnSpeak

`NVDA.OnSpeak(phrase, callback, mode, cooldown)` setara dengan NVDASpeak dan memiliki nilai default yang sama.

### NVDA.Init

`NVDA.Init()` membuat receiver secara eksplisit. Tidak wajib dipanggil karena NVDASpeak sudah menginisialisasinya. Jika ada receiver dengan judul window yang sama, fungsi menghasilkan Error.

### NVDA.OffSpeak

`NVDA.OffSpeak(id)` menghapus aturan sesuai ID. Hasilnya true jika ditemukan dan false jika tidak. Fungsi ini tidak menutup receiver atau membatalkan callback yang telah berjalan atau dipilih dalam snapshot pemrosesan saat ini. Exit atau reload script untuk mengatur ulang seluruh aturan dan data antrean. Belum ada API publik untuk pause, regex, callback teks mentah, atau menunggu frasa secara blocking.

## 6\. Pencocokan dan cooldown

Kedua mode mengubah kapitalisasi menjadi huruf kecil, memangkas spasi tepi, dan menyatukan whitespace berlebih. Tanda baca tetap diperhitungkan. Substring mencari frasa di mana saja, sehingga `bed` juga cocok dengan `bedroom` atau `embedded`. Tidak ada analisis makna atau batas kata. Exact mencocokkan seluruh sequence setelah normalisasi, bukan hanya kalimat yang terlihat di layar.

Untuk frasa `welcome to the bedroom`, substring cocok dengan `Welcome to the bedroom!`, tetapi exact tidak cocok karena tanda seru. Kedua mode cocok dengan kapitalisasi berbeda jika isi lainnya sama. NVDA dapat menambahkan nama peran kontrol atau status sehingga exact lebih mudah gagal.

Cooldown default 800 ms berlaku per ID pendaftaran berdasarkan waktu pesan tiba di receiver. Pengulangan dalam interval tersebut diabaikan. Nilai 0 menonaktifkan cooldown. Dua aturan dengan frasa yang sama dapat menjalankan dua callback. Banyak kemunculan frasa dalam satu sequence hanya menghasilkan satu aksi per aturan. Sequence speech yang berbeda tidak digabungkan.

```autohotkey
NVDASpeak("bedroom", Bedroom, "substring", 2000)
NVDASpeak("game over", GameOver, "exact", 0)
```

## 7\. Contoh untuk coder

Contoh potongan berikut mengasumsikan header dan #Include seperti bagian 4. Pilih sesuai kebutuhan dan hindari nama fungsi yang bertabrakan.

### Beberapa frasa, satu aksi

```autohotkey
NVDASpeak("mission failed", Alert)
NVDASpeak("game over", Alert)
Alert() {
    SoundBeep 400, 250
}
```

### Memberikan argumen melalui Bind

```autohotkey
NVDASpeak("bedroom", PlayTone.Bind(1000))
NVDASpeak("kitchen", PlayTone.Bind(1500))
PlayTone(freq) {
    SoundBeep freq, 150
}
```

### Memainkan audio lokal

```autohotkey
NVDASpeak("bedroom", PlayBedroom)
PlayBedroom() {
    path := A\_ScriptDir "\\bedroom.wav"
    if FileExist(path)
        SoundPlay path
}
```

Letakkan bedroom.wav di samping script atau EXE. File audio tidak otomatis dimasukkan melalui #Include.

### Menghapus aturan saat script aktif

```autohotkey
bedroomId := NVDASpeak("bedroom", (\*) => SoundBeep(1000, 150))
F6:: {
    global bedroomId
    NVDA.OffSpeak(bedroomId)
}
```

F6 menghapus aturan. Untuk mengaktifkannya kembali, daftarkan ulang dan simpan ID yang baru. Hindari pendaftaran berulang jika tidak menginginkan callback ganda.

### Menggabungkan ke script yang sudah ada

Tambahkan #Include dan pendaftaran trigger pada bagian startup yang benar-benar dijalankan. Pertahankan fungsi project yang sudah ada. Jangan menggunakan nama class NVDA atau fungsi NVDASpeak untuk bagian lain. Jika project sudah menangani WM\_COPYDATA, koordinasikan handler dan filter window/pesan. Hanya satu receiver dapat berjalan sekaligus. Buat callback sesingkat mungkin. Aksi yang menyebabkan NVDA mengucapkan frasa pemicu lagi dapat menghasilkan loop. Gunakan frasa yang spesifik dan pengaman pada logika aksi sendiri.

## 8\. Compile dan distribusi EXE

Uji script .ahk dahulu. Buka Ahk2Exe, pilih main.ahk, tentukan base v2 dan nama output EXE, kemudian compile. Library yang dimasukkan melalui #Include ikut dikompilasi. Hentikan script sumber sebelum menguji EXE. Distribusikan EXE, paket .nvda-addon, serta aset eksternal yang diperlukan. Pengguna tidak perlu Python atau mengedit add-on. Pengujian langsung hasil compile untuk build ini masih belum dikonfirmasi secara independen.

## 9\. Mengatasi masalah

* Installer tidak membuka dialog: gunakan Add-on Store, periksa ekstensi .nvda-addon bukan .nvda-addon.zip, dan cek versi NVDA.
* Tidak ada bunyi: pastikan NVDA sudah direstart, add-on aktif, AHK v2 berjalan, dan tidak ada receiver lain. Uji demo di Notepad terlebih dahulu.
* Another NVDA speech receiver is running: hentikan script atau EXE sebelumnya melalui system tray.
* Kesalahan versi AHK atau #Include: gunakan v2 dan letakkan library di folder script atau perbaiki path include.
* Exact tidak cocok: coba substring karena NVDA mungkin menambahkan tanda baca, peran kontrol atau teks lain.
* Trigger ganda atau terlewat: cek aturan berulang dan cooldown. Callback lama, sequence terpisah, batas antrean dan timeout dapat menyebabkan trigger terlewat.
* EXE gagal: cek base compiler, aset eksternal, jumlah receiver, sesi Windows dan tingkat hak akses. Jangan menjalankan sebagai administrator tanpa kebutuhan.
* Log NVDA: buka menu NVDA > Tools > View log. Cari `NVDA Speak Trigger 2.0.0: speech bridge registered`, `speech callback failed`, atau `delivery failed`. Pesan registered hanya membuktikan hook didaftarkan. Receiver tidak ditemukan, timeout atau antrean penuh dapat menyebabkan pesan hilang tanpa log khusus. Error callback AHK dilaporkan melalui OutputDebug, bukan dialog. Hapus informasi pribadi sebelum membagikan log.

## 10\. Arsitektur dan protokol untuk pengembang lanjutan

Komponen NVDA mendaftarkan `speech.extensions.pre\_speech`. String dalam satu speechSequence digabung dengan spasi, sedangkan perintah speech non-string diabaikan. Teks dipangkas, karakter NUL internal diganti spasi, lalu dienkode UTF-16LE dengan NUL penutup. Data kosong atau terlalu besar dibuang. Callback mengisi antrean Python tanpa menunggu. Worker daemon bertugas mengirim pesan Windows di luar callback speech.

Worker mencari window dengan judul `NVDA Speak Trigger Receiver 7E21C9 v2` melalui FindWindowW. Pengiriman menggunakan SendMessageTimeoutW dengan WM\_COPYDATA (0x004A), flags 0x0023, timeout nominal 100 ms dan wParam 0. COPYDATASTRUCT berisi dwData 0x4E535432, cbData (jumlah byte termasuk penutup) dan lpData (pointer data UTF-16LE). Batas data 65536 byte termasuk terminator. Receiver memeriksa window, magic, ukuran, pointer dan NUL penutup, lalu menyalin teks sebelum mengembalikan hasil. Nilai 1 berarti paket diterima, 0 berarti ditolak. Pengirim tidak memproses konfirmasi tersebut atau mengulang pengiriman. Magic bukan autentikasi. Jangan memakai PostMessage untuk pointer WM\_COPYDATA.

Antrean Python dan AHK masing-masing maksimal 64 item. Library memproses antrean melalui timer, busy flag dan salinan array aturan. Callback berjalan berurutan dalam drain. Exception bertipe Error ditangkap dan dilaporkan melalui OutputDebug. Tidak tersedia jaminan pengiriman, riwayat event publik atau broadcast ke beberapa receiver.

## 11\. Privasi dan batasan

Add-on menangkap teks sebelum synthesizer, bukan audio yang benar-benar terdengar. Ucapan yang kemudian dibatalkan masih dapat memicu aksi. Output khusus braille tidak ditangkap oleh hook ini. Sequence berbeda tidak digabungkan. Receiver yang aktif dapat menerima seluruh teks yang diteruskan, bukan hanya frasa yang didaftarkan. Teks dapat berisi pesan pribadi atau isi dokumen. Kode bawaan tidak mengirim data melalui jaringan atau sengaja menyimpan riwayat ucapan, tetapi receiver pihak ketiga dapat memproses, menyimpan atau mengirim data yang diterimanya. Tidak ada autentikasi receiver. Gunakan script tepercaya, hentikan receiver ketika tidak diperlukan, dan jangan menjalankan tindakan sensitif hanya berdasarkan ucapan yang tidak tepercaya. Secure mode menonaktifkan bridge. Pembatasan sesi, desktop dan UIPI Windows berlaku.

## 12\. Status rilis dan referensi

Ini merupakan rilis publik pertama (versi paket 1.0.0). Pengujian runtime Windows dan EXE untuk build ini belum dikonfirmasi secara independen. Uji demo sebelum mengintegrasikan library ke project.

Referensi teknis untuk dibaca lebih lanjut:

* NVDA developer guide: https://api.nvaccess.org/releases/2024.2/documentation/developerGuide.html
* NVDA project: https://github.com/nvaccess/nvda
* AutoHotkey v2 OnMessage: https://www.autohotkey.com/docs/v2/lib/OnMessage.htm
* AutoHotkey v2 #Include: https://www.autohotkey.com/docs/v2/lib/\_Include.htm
* Microsoft WM\_COPYDATA: https://learn.microsoft.com/en-us/windows/win32/dataxchg/wm-copydata
* Microsoft SendMessageTimeoutW: https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-sendmessagetimeoutw

