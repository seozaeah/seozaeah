--[[
  Studio Rhythm AutoPlay v19  --  Roblox (Luau), jalan di executor

  Yang baru di v19 (dari Dump v18: speed 221 px/s, hold 120 padahal hold asli cuma beberapa, "hold terakhir 151 ms", palsu 25):
    - NOTE PENDEK YANG BERUNTUN MASIH DIBACA JADI HOLD: pangkal ekor dipilih dari potongan bar yang BAWAHNYA paling dekat ke pusat
      head. Bar tiap note pendek menjulur ~12 px di bawah pusat head-nya sendiri. Kalau note di belakangnya hanya 14-24 px
      (60-105 ms) di atas, bawah bar NOTE ITU lebih dekat ke head kita daripada bar kita sendiri, jadi skrip memakai bar tetangga
      sebagai "ekor" kita. v18 mengukur bagian bar di atas head (>= 28.7 px) dan bar tetangga itu lolos (atasnya ~29 px).
      Akibatnya note pertama dari tumpukan ditandai HOLD, dan note-note sesudahnya yang jaraknya 37-130 ms dibuang sebagai
      "palsu" (contoh di Dump: lane 1 note -224 HOLD ditahan 27 ms lalu note -162 palsu; lane 2 note -298 HOLD lalu note -261 palsu).
    - Sekarang yang dinilai TINGGI TOTAL tiap potongan bar (tidak peduli milik head yang mana): bar note pendek 12-27 px,
      jadi batasnya MinHoldMs = 170 ms (~38 px di 221 px/s). Long note asli (ratusan ms sampai detik) jauh di atas itu. Bar tetangga
      tidak mungkin lolos lagi.
    - Snapshot "ekor saat hold ditekan" di Dump sebelumnya kosong karena catatan hanya diambil saat note belum ditandai hold di dekat
      garis. Sekarang diambil sekali saat dekat garis, jadi kalau masih ada hold palsu bentuk bar-nya kelihatan.
    - Duplikat objek: jarak < 0.18x tinggi note (dulu 0.25x), supaya note pendek yang hampir menempel tidak ikut dibuang.

  Yang baru di v18 (dari Dump v17: tap 682, hold 116, MISS 6, WRONG 2, speed 228 px/s):
    - MASIH ADA HOLD PALSU (sebagian besar sisa miss): bar tiap note pendek tingginya 21-27 px, dan sebagian masuk ke bawah head
      (bawah +12, atas -15 dari pusat head). v17 membandingkan TINGGI TOTAL potongan (21-27 px) dengan 100 ms x 228 px/s = 22.8 px,
      jadi bar yang tingginya >= 23 px lolos jadi hold 70-93 ms ("ekor saat hold ditekan" semuanya panjang 70-93 ms). Hold palsu itu
      masih membuang note di belakangnya yang jaraknya < ~110 ms (3 dari 6 MISS = "palsu", 5 chord split = "lane-hold").
      Sekarang yang diukur hanya bagian bar DI ATAS pusat head (ey - atas) dan batasnya MinHoldMs = 130 ms (dulu total tinggi / 100 ms).
      Long note asli (1.5-3.4 detik di dump) jauh di atas batas itu.
    - CHORD TIDAK MENGGABUNG NOTE YANG BEDA 60+ ms: di Dump v17 ada note lane 3 ditekan 51 ms terlalu awal karena digabung jadi
      chord dengan note lane 2 yang selisihnya 67 ms. Kelompok chord yang sudah dikenali sekarang dipertahankan sampai 1.5x jendela
      (dulu 2x), selisih jadwal maksimal yang diseragamkan 40 ms (dulu 50), dan anggota chord ditarik ikut tekan paling awal 40 ms.
    - Dump: "early40" = jumlah tekan yang > 40 ms lebih awal dari waktu note (selain "late" yang sudah ada).

  Yang baru di v17 (note pendek yang ditumpuk / menempel jaraknya 0 jangan dibaca jadi long note):
    v16 hanya menolak ekor yang TOTAL panjangnya < 100 ms. Itu bolong untuk tumpukan: tiap note pendek punya HoldBar kecil ~58 ms,
    dan kalau note-note itu menempel (jarak = panjang bar) bar-barnya tersambung ujung ke ujung. Rantai 2-3 bar jadi 120-170 ms
    dan lolos jadi "long note" -> note di belakangnya dibuang sebagai palsu -> MISS. Sekarang yang dinilai PANJANG TIAP POTONGAN:
    - potongan bar yang lebih pendek dari MinHoldMs (100 ms x kecepatan) tidak boleh jadi pangkal ekor, dan tidak boleh
      disambung ke rantai (baik saat membaca ekor di plan maupun saat menahan hold). Tumpukan note pendek = beberapa bar
      58 ms yang tidak pernah bisa jadi satu hold, tiap note tetap tap sendiri-sendiri.
    - long note asli (satu HoldBar panjang) tidak terpengaruh, dan bar pendek yang menempel di ujung long note tidak lagi ikut
      menambah panjang hold (dulu bisa bikin hold ditahan kelamaan lalu note sesudahnya miss).
    - Dump: "shortBars" = jumlah note yang pangkal ekornya terlalu pendek (jadi tap).

  Yang baru di v16 (dari Dump v15: tap 632, hold 629, palsu 57, 26 MISS semua di note pendek):
    AKAR MASALAH: hampir SEMUA note (629 dari 632) kebaca sebagai long note. Game menggambar HoldBar kecil (~55-60 ms, panjangnya
    sama walau jarak ke note berikutnya 30 ms atau 270 ms) di setiap note pendek, dan skrip mengira itu ekor long note.
    Akibatnya:
    - filter "palsu" (ujung / tutup long note) membuang note berikutnya di lane yang sama yang jatuh dalam ~78 ms dari note itu
      (ekor palsu 58 ms + CapAfterMs 20 ms). Semua autopsi MISS = note bertanda "PALSU DILEWATI" yang tidak pernah ditekan,
      dan 44 dari 44 "lewat garis tanpa tekan" juga "palsu".
    - lane ditandai sedang HOLD ~50 ms tiap tekan, jadi anggota chord di lane itu menunggu (3 split, semuanya "lane-hold").
    Perbaikan: ekor yang panjangnya < Config.MinHoldMs (100 ms) tidak dianggap long note, note-nya diperlakukan sebagai tap biasa.
    Long note asli (ratusan ms sampai detik) tidak terpengaruh. Dump: "shortBars" = jumlah note dengan ekor pendek yang dibuang.

  Yang baru di v15 (chord / note sejajar harus kena BARENG):
    Akar masalah di v14: tiap anggota chord dijadwalkan sendiri-sendiri per lane. Kalau satu lane masih "sibuk" (tap sebelumnya
    belum lepas, jadwal digeser), waktu tekannya beda dari anggota lain; selisih 1 frame (23-40 ms) cukup bikin satu perfect, satu
    good, atau cuma satu yang kena. Perbaikan:
    - WAKTU TEKAN CHORD DISERAGAMKAN: setelah jadwal tiap lane jadi, semua anggota satu chord dipaksa memakai waktu yang SAMA
      (yang paling akhir di antara mereka, selama selisihnya <= ChordSpreadMaxMs = 50 ms). Satu lane telat = semua telat sama
      besar, jadi nilainya tetap kembar dan tidak ada yang terlepas.
    - SATU JATUH TEMPO = SEMUA DITEKAN: begitu salah satu anggota waktunya, semua anggota ditekan di frame yang sama (dulu cuma yang
      selisihnya < 45 ms, dicari lewat pemindaian semua note).
    - KELOMPOK CHORD LENGKET: sekali dua note dikenali sebagai chord, mereka tetap satu kelompok walau perkiraan waktunya
      bergeser sampai 2x jendela (dulu keluar kelompok kalau lewat 28 ms, lalu ditekan sendiri-sendiri). Jendela chord
      dilebarkan 28 -> 32 ms (Config.ChordWindowMs).
    - LANE SIBUK TIDAK MENUNDA CHORD: anggota chord boleh melepas tap yang baru ditahan >= setengah frame (dulu 0.8 frame) dan
      boleh memotong hold yang sisa ekornya tinggal HoldEarlyMaxMs. Jadwal lane juga tidak lagi menunggu tap sebelumnya
      "selesai ditahan penuh" (cukup 1 frame), karena tap bisa dilepas paksa.
    - DIAGNOSA: panel menampilkan "split" (chord yang ketekan tidak bareng), dan Dump punya bagian "chord terpisah" yang
      menyebut lane mana ditekan, lane mana menunggu, dan kenapa (lane tap / hold, atau jadwalnya beda).

  Yang baru di v14 (long note jangan sampai habis ekornya + note biasa diperketat):
    - LONG NOTE DILEPAS SEBELUM EKOR HABIS: dulu tombol baru dilepas 8 ms SETELAH ujung ekor, jadi di frame 23 ms tombol masih
      menahan lane waktu note berikutnya jatuh tempo -> note itu telat / miss / (ditekan setelah lewat) WRONG. Sekarang tombol
      dilepas Config.HoldLeaveMs (30 ms) sebelum ujung, dan makin rapat note berikutnya makin awal lepasnya (sampai
      Config.HoldLeaveTightMs = 80 ms kalau jarak ujung ke note berikutnya ~0). Batas: tidak pernah lebih dari 30% panjang hold.
      Tombol panel "sisa -5 / +5" mengatur HoldLeaveMs langsung (naikkan kalau note sesudah long note masih kena).
    - JANGAN KLIK SETELAH NOTE LEWAT: sebelumnya note yang tertunda (lane masih ditahan / telat terbaca) tetap ditekan sampai
      220 ms sesudah jadwalnya, itu yang jadi "kelebihan klik" (WRONG). Sekarang ada batas MaxLateMs (105 ms dari waktu note
      yang sebenarnya, bukan dari jadwal) dan LateGraceMs turun 220 -> 100.
    - WAKTU TEKAN LEBIH KETAT: jitter Perfect 2.5 -> 1.5 ms (dijepit +/-3 ms, dulu +/-6), tekan lebih awal maksimal 28 ms (dulu 50),
      offset note rapat dijepit sp * 100 (dulu sp * 400): spam / note menyatu ditekan tepat di waktunya.
    - NOTE MENYATU TIDAK DIBUANG: pemeriksaan duplikat membuang objek baru yang posisinya < 0.5x tinggi note dari note lain di lane
      yang sama. Untuk note pendek yang benar-benar menempel itu ikut terbuang (MISS). Sekarang 0.25x (Config.DupFrac).
    - Lepas paksa tap / hold sebelum note berikutnya sekarang menyisakan 1 frame penuh (dulu setengah frame).

  Yang baru di v13 (dari Dump v12: palsu 0, skip 0, tidak ada hold yang kebablasan; sisa 6 MISS / 4 WRONG di hitungan):
    - HITUNGAN MISS / WRONG MENIPU: 3 MISS + 3 WRONG di Dump v12 (dan v11) muncul di detik yang SAMA, semua lane "up", tanpa tekan
      apa pun = label MISS / WRONG di layar hasil (ResultsScreenUI) yang ikut terbaca. Sekarang label di ScreenGui yang namanya
      mengandung "result" diabaikan, jadi angka di panel / Dump cuma miss yang beneran terjadi saat main. Buffer autopsi 8 -> 16.
    - EKOR KETAT DARI AWAL: Dump v12 memastikan ekor asli bernama HoldBar (4923x dilihat, dipakai 69 hold, tidak ada yang kebablasan).
      Dulu mode ketat baru nyala setelah HoldBar pertama muncul, sebelum itu objek "Frame" / "Accent" / "Body" bisa lolos jadi
      ekor palsu di awal lagu. Config.TailStrict = true menyalakannya dari awal.
    - TAHAN TAP MINIMAL ~2 FRAME: sisa miss di Dump v12 ada di spam chord lane 4+5 (jarak 130-170 ms), tombol cuma ditahan 31-37 ms
      di FPS ~43 (frame 23 ms). Kalau game membaca input per frame, tekan yang cuma 1.4 frame bisa lolos. Sekarang tap ditahan minimal
      Config.MinTapFrames (2.2) frame selama jarak ke note berikutnya cukup (maks setengah jarak). Set 0 untuk mematikan.
    - WATCHDOG DETEKSI: head yang sudah lewat garis hit tanpa pernah ditekan dicatat beserta alasannya (tak dilacak / palsu / dilewati /
      tak dinilai / tak dijadwalkan). Dump bagian "lewat garis tanpa tekan". Kalau bagian itu kosong tapi masih ada MISS, berarti
      masalahnya bukan di deteksi skrip (input / timing), kalau ada isinya langsung kelihatan penyebabnya.

  Yang baru di v12 (dari Dump v11: 40 MISS + 19 WRONG di 4-lane, 15 MISS + 10 WRONG di 5-lane XCVBN):
    AKAR MASALAH: "ekor" long note diambil dari SEMUA objek tipis di lane, padahal di game ini banyak objek efek yang tipis juga:
      BurstShard (w3, percikan hit, muncul tiap tekan), Lane1Rail..Lane5Rail (w3 h285, sinar lane), VigLeft, Cell.
    Akibatnya:
    - tap biasa dikira long note ~63-103 ms (ekor palsu = percikan BurstShard, panjangnya cuma 14-25 px). Note di belakangnya yang
      jaraknya < ~90 ms dibuang sebagai "palsu" (phantom) -> MISS di stream / spam.
    - Lane*Rail (tinggi 285 px, diam) kebaca sebagai ekor 1.2 detik -> tailClipped -> tombol ditahan 400-970 ms ("tidak" di
      log hold), melewati note berikutnya 70-180 ms -> note itu telat 165 ms / MISS, dan kadang WRONG.
    Perbaikan:
    - Ekor hanya dihitung kalau namanya bukan efek: daftar abaikan Config.TailIgnore (Burst, Shard, Rail, Vig, Cell, ...), dan
      begitu objek bernama "HoldBar" (Config.TailNames) pernah terlihat, HANYA objek ber-nama itu yang dianggap ekor.
    - Dump: bagian baru "nama ekor" (jumlah per nama, diterima / diabaikan) supaya kalau nama ekor di game lain beda, langsung kelihatan.

  Yang baru di v11 (dari Dump v10: semua note bernama "Gem" 23x23; skip 0, palsu 0, late 1 -> skrip merasa menekan semua note):
    Karena skrip sendiri tidak mencatat ada note terlewat, miss pada long note rapat harus dilihat dari sisi game. Maka:
    - AUTOPSI MISS / WRONG: tiap kali game memunculkan teks MISS atau WRONG, skrip menyimpan 1 detik terakhir (tekan / lepas
      tiap lane, jenisnya hold atau tap, dan status tiap note di sekitar: ditekan / dilewati / dibuang / jadwal). Tampil di Dump
      bagian "autopsi" + hitungan MISS / WRONG di panel. Kirim Dump setelah ada beberapa miss, itu data yang paling berguna.
    - EKOR HOLD: saat long note ditekan, nama + ukuran + posisi semua potongan ekor di lane dicatat (Dump: "ekor saat hold").
    - DETEKSI NOTE BERDASARKAN NAMA: objek bernama "Gem" langsung dianggap head (tanpa batas ukuran), dan head bernama lain
      hanya diterima kalau berada di ScreenGui yang sama dengan Gem (membuang objek Fx / panel yang bergerak).
    - LEPAS HOLD: aturan v10 "lepas 20 ms sebelum ujung kalau note berikutnya rapat" DIHAPUS (lepas sebelum ujung bisa memutus hold).
      HoldReleaseMs default 8 ms. Kalau note berikutnya di lane yang sama sudah jatuh tempo dan hold sudah mencapai ujung, hold
      dilepas paksa supaya note itu tidak ditunda.

  Yang baru di v10 (long note yang rapat dengan note sesudahnya, note kecil tidak kena):
    Dari video: long note disusul note berikutnya di lane yang sama dengan jarak cuma ~100 ms dari ujung beam. Penyebab:
    - EKOR SALAH TEMPEL: pencarian ekor long note mengambil ekor dengan ujung paling atas dalam toleransi yang lebar
      (v8 melebarkannya), jadi beam note BERIKUTNYA ikut terhitung -> panjang hold terukur jauh terlalu panjang -> ditahan
      terlalu lama -> note sesudahnya miss. Sekarang dipilih ekor yang pangkalnya PALING DEKAT dengan head, lalu disambung
      ke atas hanya lewat potongan yang rapat (dua beam yang terpisah celah tidak digabung). Toleransi dipersempit lagi.
    - NOTE SESUDAH LONG NOTE DIBUANG: jendela "ujung / tutup long note" ditambah jadi 60 ms di v9; kalau ujung beam terukur
      sedikit terlalu jauh, note asli yang cuma ~100 ms sesudahnya ikut dibuang sebagai note palsu. Dikembalikan ke 20 ms.
    - LEPAS LEBIH AWAL: kalau note berikutnya di lane itu < 200 ms dari ujung, long note dilepas 20 ms SEBELUM ujung
      (bukan sesudahnya) supaya ada jeda sebelum tekan berikutnya.
    - NOTE KECIL: di layout ini note cuma ~0.3x diameter tombol; batas ukuran v9 (28% lebar tombol) terlalu ketat dan membuang
      note kecil. Sekarang minimum = max(18% lebar tombol, 2% tinggi layar), tetap membuang percikan partikel yang jauh lebih kecil.
    - Dump: log hold (panjang terukur, lama ditahan, jarak ke note berikutnya) untuk mencari sisa masalah.

  Yang baru di v9 (WRONG / tekan tanpa note, partikel dibaca jadi note):
    Dari video: banyak teks WRONG dan MISS, dan di sekitar lane beterbangan partikel / percikan cyan kecil (lingkaran 10-20 px)
    yang bergerak turun. v8 melonggarkan filter ukuran (0.25x), jadi partikel itu bisa lolos jadi "note" -> tombol ditekan
    tanpa note (WRONG), menahan lane, dan note asli di lane itu telat / miss. Perbaikan:
    - Head harus punya ukuran minimum mutlak: >= 28% lebar tombol lane DAN >= 2.8% tinggi layar (partikel kecil tidak pernah lolos).
    - Filter ukuran relatif terhadap note yang sudah terbukti dikembalikan ke 0.4x - 3.5x.
    - Objek baru boleh dianggap note kalau sudah menempuh jarak minimal 0.4x tingginya (partikel yang cuma bergetar tidak).
    - Ujung / tutup long note (objek bulat di ujung beam) dibuang lebih lama (CapAfterMs 25 -> 60) supaya tidak ditekan sebagai note baru.
    - Long note setengah panjang: ekor minimal 0.25x tinggi head sudah dianggap long note.

  Yang baru di v8 (chord note pendek + panjang jadi "great", deteksi note kurang):
    Dari video: FPS game cuma 24-40, jadi satu frame bisa 25-40 ms. Dua note chord yang jadwalnya selisih sedikit saja
    jatuh di frame BERBEDA dan salah satunya jadi "great". Penyebab di v7:
    - KECEPATAN BEDA TIAP NOTE: tiap note memakai campuran kecepatan sendiri, jadi perkiraan waktu hit dua note
      yang seharusnya bareng bisa selisih 15-30 ms (jarak ke garis jauh). v8 memakai kecepatan global yang sama untuk semua
      note kalau cocok (selisih < 12%).
    - CHORD HANYA DIGABUNG KALAU SELISIH < 12 ms: sekarang note di lane berbeda yang waktu hit-nya selisih
      < max(28 ms, 0.7 frame) dijadikan satu kelompok, waktunya jadi titik tengah, dan SEMUA anggota ditekan di frame yang sama
      (note long ikut kelompok yang sama).
    - DETEKSI: filter ukuran terlalu sempit (note setengah ukuran / kecil ikut terbuang) -> dilonggarkan; ekor long note
      pendek (>= 0.35x tinggi head) ikut terbaca, toleransi posisi ekor dilebarkan; ReactiveHold default NYALA sebagai jaring pengaman
      (tap yang memunculkan beam turun diubah jadi hold, jadi long note yang telat terbaca tidak terlepas).
    - BEBAN: hasil klasifikasi objek di-cache 0.2 dtk dan scan penuh dijarangkan (0.3 dtk), supaya skrip tidak ikut menurunkan FPS.

  Yang baru di v7 (note spam rapat di drum / semua lane, lane N delay):
    - SPAM: dulu satu siklus tekan -> lepas -> tekan minimal 3 frame (~55 ms di 52 FPS), jadi note yang jaraknya < 55 ms
      telat menumpuk lalu miss. Sekarang lepas + tekan ulang boleh di frame yang SAMA (urutan event: up lalu down),
      jadi siklus cuma 1 frame. Tahan tap untuk spam = sependek mungkin. Jeda minimum antar tekan di lane = 1 frame.
    - LANE BERKEDIP: kalau label huruf (mis. N yang dekat panel FX / efek nyala) sesaat tidak terbaca, skrip dulu
      menganggap mode berganti dan MERESET semua (note, kecepatan, kandidat) -> note lane itu telat/miss. Sekarang
      perubahan lane baru dipercaya kalau stabil 2 detik, dan tombol lane yang hilang sesaat tetap dipakai.
    - TRIM PER LANE: panel punya baris "lane N +0ms" (ganti lane lalu +/-2 ms), kalau satu huruf terasa selalu
      telat / kecepatan. Dump menampilkan statistik per lane (tap, late, skip, trim).
    - Hold: untuk drum yang tidak punya long note, matikan "Hold: OFF" di panel supaya garis lane tidak salah dibaca.
  Mode 2/3/4/5-Key (tombol X C V B N) terdeteksi otomatis, tingkat kesulitan ikut pilihan.

  Yang baru di v6 (fokus: tidak ada note terlewat):
    Dari video: note cuma terlihat sebentar di dekat tombol (jatuh dari atas layar), jadi telat mendeteksi
    note sekian puluh ms saja sudah cukup untuk miss. Penyebab di v5:
    - DETEKSI TELAT: kandidat note dibangun ulang tiap scan (scan penuh ribuan GuiObject dipecah per frame, jadi satu putaran
      bisa 0.2-0.3 dtk). Note yang objeknya didaur ulang (pool) baru "ketemu" di scan berikutnya, padahal sudah dekat garis.
      v6: kolam kandidat PERMANEN (dicek tiap frame), plus sapuan anak-anak kontainer note yang sudah terbukti tiap frame,
      plus tebakan lewat nama objek note. Objek baru dicoba 30 frame (dulu 4).
    - NOTE DIBUANG: note yang pertama terlihat < 100 ms dari garis dianggap bayangan dan dibuang, dan note yang telat
      > 90 ms juga dibuang. v6: tidak ada pembuangan karena dekat garis (MinFirstEtaMs = 0), telat sampai 220 ms tetap
      ditekan. Objek diam / partikel tetap disaring lewat syarat "terbukti bergerak" (sekarang cukup 35 ms pengamatan).
    - LANE TERKUNCI: tekan sebelumnya (mis. objek palsu) menahan tombol 48 ms dan note asli di lane itu telat / miss.
      v6: kalau ada note jatuh tempo di lane yang tombolnya masih ditahan tap, tombol dilepas dulu lalu ditekan di
      frame berikutnya. Lepas tap juga dimajukan otomatis kalau ada note rapat di belakangnya.
    - PROFILE default sekarang "Perfect" (simpangan <= 6 ms, tidak pernah sengaja miss).
    - Panel: ada hitungan "late" (tekan telat > 45 ms) dan Dump mencatat "forced" (lepas paksa tap).

  Cara pakai:
    1. Masuk map, ambil gitar, mulai lagu.
    2. Execute skrip ini. Panel kecil muncul (geser dari judulnya, tombol "-" untuk minimize).
    3. Kalau tap tidak masuk, ganti tombol "Input" (key -> click -> touch).
    4. Geser waktu pakai "awal +3" / "telat -3", posisi garis pakai "garis -2 / +2",
       lepas long note pakai "lepas -5 / +5".
    5. Kalau masih ada miss: tekan "Dump" lalu kirim hasilnya (masuk clipboard juga). Lihat angka skip / late di panel:
       skip > 0 berarti note terdeteksi terlalu telat, late > 0 berarti tekan telat dari waktu tepat.
]]

------------------------------------------------------------------
-- CONFIG
------------------------------------------------------------------
local Config = {
    Enabled         = true,
    Profile         = "Perfect",  -- "Legit" | "Pro" | "Perfect" | "Random" | "Custom"
    Difficulty      = "Auto",     -- "Auto" (baca dari game) | "Baby" | "Easy" | "Medium" | "Natural" | "More"
    InputMode       = "key",      -- "key" | "click" | "touch"
    LatencyMs       = 0,          -- positif = tekan lebih awal (kompensasi delay input / ping)
    HitLineOffsetPx = 0,          -- geser garis hit ke bawah (+) / atas (-)

    Windows = { perfect = 30, great = 60, good = 90, ok = 130 },
    Custom = { perfect = 50, great = 30, good = 14, ok = 4, miss = 2 },

    PerfectJitterMs = 1.5,
    PerfectClampMs  = 3,          -- simpangan maksimal profil Perfect (ms)
    MaxOffsetMs     = 55,
    AllowMiss       = false,

    -- Note pendek / spam
    MaxTapsPerSec  = 0,
    MinLaneGapMs   = 16,
    StreamSpacingMs = 160,
    ChordWindowMs  = 32,          -- note di lane berbeda yang waktunya selisih < ini dianggap satu chord (min 0.8 frame)
    ChordStickyMul = 1.5,         -- anggota chord yang sudah dikenali tetap satu kelompok sampai segini x jendela (dulu 2)
    ChordSpreadMaxMs = 40,        -- waktu tekan anggota chord diseragamkan kalau selisih jadwal antar lane <= ini
    StreamOffsetFactor = 100,     -- offset note rapat dijepit jarak(dtk) * ini ms (dulu 400)
    DupFrac        = 0.18,        -- objek baru dianggap duplikat kalau jaraknya < ini x tinggi note (dulu 0.5)
    TapHoldMs      = { 40, 6 },   -- lama tombol ditahan untuk note pendek: rata-rata, simpangan (ms)
    MinTapHoldMs   = 12,
    ReleaseGapMs   = 6,
    LateGraceMs    = 100,         -- note yang telat dari JADWAL tetap ditekan kalau belum lewat segini
    MaxLateMs      = 105,         -- tidak pernah menekan lebih dari segini sesudah waktu note ASLI (lebih dari ini = WRONG). 0 = mati
    MinFirstEtaMs  = 0,           -- 0 = jangan buang note yang pertama terlihat dekat garis (dulu 100)
    ForceReleaseTap = true,       -- lepas tap yang masih ditahan kalau ada note jatuh tempo di lane itu
    NoteNames      = { Gem = true },   -- nama objek note di game (dari Dump); head dengan nama ini tanpa batas ukuran
    RepressSameFrame = true,      -- up + down di frame yang sama untuk spam (siklus 1 frame). Matikan kalau game membaca IsKeyDown per frame
    LaneOffsetMs   = {},          -- trim per lane, contoh { N = 6 }: positif = tekan lebih awal (diatur juga lewat panel)

    -- Long note
    HoldEnabled    = true,
    HoldReleaseMs  = 0,           -- geser lepas hold secara global (+ = sesudah ujung)
    HoldLeaveMs    = 30,          -- lepas SEBELUM ujung ekor habis segini (ms), selalu
    HoldLeaveTightMs = 80,        -- lepas sebelum ujung segini kalau note berikutnya menempel di ujung
    HoldTightGapMs = 260,         -- jarak ujung -> note berikutnya di bawah ini dianggap rapat (leave naik linear)
    HoldLeaveMaxFrac = 0.3,       -- leave tidak pernah lebih dari segini x panjang hold
    HoldLostMs     = 350,
    HoldMaxSec     = 12,
    HoldSlackMs    = 350,
    TailMoveSec    = 0.35,
    MaxEarlyPressMs = 28,
    ReactiveHold   = true, 
    ReactiveProbeMs = 110,
    HoldEarlyMaxMs = 95,          -- batas paling awal lepas hold kalau note berikutnya sangat rapat
    HoldMinTailFrac = 0.25,
    MinHoldMs      = 170,         -- potongan HoldBar yang TINGGI TOTALNYA lebih pendek dari ini (ms x kecepatan) = bar note pendek, BUKAN long note
    CapAfterMs     = 20,
    TailStrict     = true,         -- true = hanya nama di TailNames yang dihitung ekor sejak awal (Dump v12: HoldBar terbukti ekor asli)
    MinTapFrames   = 2.2,          -- tap ditahan minimal segini frame (dibatasi setengah jarak ke note berikutnya). 0 = mati
    JudgeIgnoreGui = { "result" },  -- label MISS / WRONG di ScreenGui bernama ini bukan hasil permainan
    TailNames      = { HoldBar = true },   -- nama batang long note yang asli (dari Dump). Kalau salah satunya terlihat, hanya nama ini yang dihitung ekor
    TailIgnore     = { "burst", "shard", "rail", "vig", "cell", "spark", "glow", "trail", "particle", "flash", "ring" },  -- potongan nama efek (huruf kecil)

    -- Note yang hilang dari UI
    MaxUnseenMs    = 250,
    VanishFarEtaMs = 350,
    HealAfterMs    = 90,

    -- Deteksi
    ScanInterval   = 0.3,         -- detik, jeda antar scan penuh (sekarang hanya pelengkap kolam kandidat)
    PendingTries   = 30,          -- objek baru dicoba dicek sebagai note selama ini (frame)
    StartMinimized = false,
}

local PROFILES = {
    Legit   = { perfect = 38,  great = 36, good = 17, ok = 6, miss = 3 },
    Pro     = { perfect = 62,  great = 28, good = 7,  ok = 2, miss = 1 },
    Perfect = { perfect = 100, great = 0,  good = 0,  ok = 0, miss = 0 },
}
local PROFILE_STRESS = { Legit = 1, Pro = 1, Perfect = 0, Random = 1, Custom = 1 }
local PROFILE_LIST   = { "Legit", "Pro", "Perfect", "Random", "Custom" }
local DIFF_STRESS    = { Baby = 0, Easy = 0.03, Medium = 0.08, Natural = 0.14, More = 0.2 }

------------------------------------------------------------------
-- CORE: logika timing + humanizer (tanpa API Roblox)
------------------------------------------------------------------
local rng = Random.new()
local function rand(a, b) return rng:NextNumber(a, b) end
local function clamp(x, a, b) if x < a then return a elseif x > b then return b end return x end
local function gauss(mu, sd)
    local u1, u2 = rand(1e-6, 1), rand(0, 1)
    return mu + sd * math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2)
end

local TIERS = { "perfect", "great", "good", "ok", "miss" }

local Human = {
    focus = 0.9,
    bias = 0,
    t = 0,
    nextRoll = 0,
    recent = {},
    randomWeights = { perfect = 50, great = 30, good = 12, ok = 5, miss = 2 },
}

function Human.step(dt)
    Human.t = Human.t + dt
    Human.focus = Human.focus + (0.9 - Human.focus) * 0.25 * dt + gauss(0, 0.02) * math.sqrt(dt)
    if rand(0, 1) < 0.025 * dt then Human.focus = Human.focus - rand(0.2, 0.45) end
    Human.focus = clamp(Human.focus, 0.35, 1)
    Human.bias = clamp(Human.bias + gauss(0, 1.2) * math.sqrt(dt) - Human.bias * 0.1 * dt, -7, 7)
    if Human.t >= Human.nextRoll then
        Human.randomWeights = {
            perfect = rand(25, 75), great = rand(15, 40), good = rand(4, 18),
            ok = rand(1, 8), miss = rand(0.5, 3),
        }
        Human.nextRoll = Human.t + rand(15, 40)
    end
end

function Human.noteSeen(now) Human.recent[#Human.recent + 1] = now end

function Human.density(now)
    local r = Human.recent
    while r[1] and now - r[1] > 2 do table.remove(r, 1) end
    return #r / 2
end

function Human.stress(now, difficulty)
    local d = clamp((Human.density(now) - 4) / 12, 0, 0.45)
    local s = (1 - Human.focus) + d + (DIFF_STRESS[difficulty] or 0.08)
    return clamp(s, 0, 1.2) * (PROFILE_STRESS[Config.Profile] or 1)
end

function Human.pickJudge(now, difficulty)
    local base
    if Config.Profile == "Custom" then base = Config.Custom
    elseif Config.Profile == "Random" then base = Human.randomWeights
    else base = PROFILES[Config.Profile] or PROFILES.Pro end

    local s = Human.stress(now, difficulty)
    local w = {
        perfect = base.perfect * math.max(0.4, 1 - 0.45 * s),
        great   = base.great,
        good    = base.good * (1 + 1.5 * s),
        ok      = base.ok * (1 + 3 * s),
        miss    = Config.AllowMiss and (base.miss * (1 + 2 * s)) or 0,
    }
    local total = 0
    for _, k in ipairs(TIERS) do total = total + w[k] end
    if total <= 0 then return "perfect" end
    local r = rand(0, total)
    for _, k in ipairs(TIERS) do
        r = r - w[k]
        if r <= 0 then return k end
    end
    return "perfect"
end

-- Selisih dari waktu tepat dalam ms (+ = telat). nil = sengaja tidak ditekan (miss).
function Human.sampleOffsetMs(judge)
    if Config.Profile == "Perfect" and judge == "perfect" then
        local c = Config.PerfectClampMs or 6
        return clamp(gauss(0, Config.PerfectJitterMs), -c, c)
    end
    local W = Config.Windows
    local lo, hi
    if judge == "perfect" then lo, hi = 0, W.perfect * 0.6
    elseif judge == "great" then lo, hi = W.perfect * 1.15, W.great * 0.9
    elseif judge == "good" then lo, hi = W.great * 1.1, W.good * 0.9
    elseif judge == "ok" then lo, hi = W.good * 1.1, W.ok * 0.9
    else return nil end

    local mag
    if judge == "perfect" then
        mag = math.abs(gauss(0, W.perfect * 0.28))
        if mag > hi then mag = rand(0, hi) end
    else
        mag = lo + (hi - lo) * rand(0, 1) ^ 1.4
    end
    local late = rand(0, 1) < 0.5 + clamp(Human.bias / 40, -0.2, 0.2)
    local off = (late and mag or -mag) + Human.bias * 0.5
    if judge == "perfect" then off = clamp(off, -W.perfect * 0.95, W.perfect * 0.95) end
    local cap = Config.MaxOffsetMs
    if cap and cap > 0 then off = clamp(off, -cap, cap) end
    return off
end

local Core = {
    notes = {},
    lanes = {},
    history = {},
    speed = nil,
    speedHist = {},
    noteW = nil,
    noteH = nil,
    log = {},
    dtAvg = 1 / 60,
    info = { holdMs = nil, spacingMs = nil, streams = 0 },
    stats = { perfect = 0, great = 0, good = 0, ok = 0, miss = 0, taps = 0, holds = 0, skip = 0, phantom = 0, vanished = 0, late = 0, forced = 0, split = 0, early = 0 },
}

Core.laneStats = {}
Core.holdLog = {}
Core.evlog, Core.noteLog, Core.autopsies, Core.holdSnaps = {}, {}, {}, {}
Core.chordLog = {}

local function logNote(n, now, why)
    local nl = Core.noteLog
    nl[#nl + 1] = { t = now, lane = n.lane, base = n.baseAt, why = why, done = n.done, hold = n.isHold,
                    pressed = n.pressedAt, phantom = n.phantom, skipped = n.skipped, stream = n.stream }
    while #nl > 60 do table.remove(nl, 1) end
end

-- dipanggil adapter saat game memunculkan teks MISS / WRONG: simpan apa yang terjadi 1 detik terakhir
function Core.autopsy(kind, now)
    local ap = { t = now, kind = kind, ev = {}, notes = {}, lanes = {} }
    for _, e in ipairs(Core.evlog) do
        if now - e.t < 1.0 then ap.ev[#ap.ev + 1] = e end
    end
    for _, e in ipairs(Core.noteLog) do
        if e.base and math.abs(e.base - now) < 1.0 then ap.notes[#ap.notes + 1] = e end
    end
    for _, n in pairs(Core.notes) do
        if n.baseAt and math.abs(n.baseAt - now) < 1.0 then
            ap.notes[#ap.notes + 1] = { t = now, lane = n.lane, base = n.baseAt, why = "live", done = n.done, hold = n.isHold,
                                        pressed = n.pressedAt, phantom = n.phantom, skipped = n.skipped, stream = n.stream,
                                        fire = n.fireAt }
        end
    end
    for i, ls in pairs(Core.lanes) do ap.lanes[i] = ls.down and (ls.hold and "HOLD" or "down") or "up" end
    local a = Core.autopsies
    a[#a + 1] = ap
    while #a > 16 do table.remove(a, 1) end
end
local function laneStat(i)
    local t = Core.laneStats[i]
    if not t then t = { taps = 0, late = 0, skip = 0 }; Core.laneStats[i] = t end
    return t
end

function Core.reset()
    Core.notes, Core.lanes, Core.history = {}, {}, {}
    Core.speed, Core.speedHist, Core.noteW, Core.noteH = nil, {}, nil, nil
end

local function laneState(i)
    local s = Core.lanes[i]
    if not s then
        s = { down = false, downAt = 0, lastDown = -10, upAt = nil, releaseAt = 0, topHist = {} }
        Core.lanes[i] = s
    end
    return s
end

------------------------------------------------------------------
-- Deteksi KECEPATAN: regresi linear posisi-vs-waktu per note, lalu median global
------------------------------------------------------------------
local function noteVelocity(n, now, win)
    local ts, ys = n.ts, n.ys
    local cnt = #ts
    if cnt < 3 then return nil end
    local i0 = cnt
    while i0 > 1 and now - ts[i0 - 1] <= win do i0 = i0 - 1 end
    local m = cnt - i0 + 1
    if m < 3 then return nil end
    local tc = ts[cnt]
    local span = tc - ts[i0]
    if span < 0.03 then return nil end
    local sx, sy, sxx, sxy = 0, 0, 0, 0
    for i = i0, cnt do
        local x, y = ts[i] - tc, ys[i]
        sx, sy, sxx, sxy = sx + x, sy + y, sxx + x * x, sxy + x * y
    end
    local den = m * sxx - sx * sx
    if den < 1e-9 then return nil end
    return (m * sxy - sx * sy) / den, span
end

function Core.recordSpeed(v)
    local h = Core.speedHist
    h[#h + 1] = v
    while #h > 20 do table.remove(h, 1) end
    local n = #h
    local bestW, bestV = -1, nil
    for i = 1, n do
        local lo, hi = h[i] * 0.92, h[i] * 1.08
        local w, cnt, members = 0, 0, {}
        for j = 1, n do
            if h[j] >= lo and h[j] <= hi then
                w = w + ((j > n - 5) and 2 or 1)
                cnt = cnt + 1
                members[cnt] = h[j]
            end
        end
        if w > bestW or (w == bestW and bestV and h[i] > bestV) then
            table.sort(members)
            bestW, bestV = w, members[math.ceil(cnt / 2)]
        end
    end
    Core.speed = bestV
end

function Core.pickSpeed(n, now, hy)
    local g = Core.speed
    local vn0 = noteVelocity(n, now, 0.3)
    local ref = g or vn0
    if not ref or ref < 40 then return nil end
    local ey = n.y + ref * (now - n.t)
    local eta = (hy - ey) / ref
    local win = clamp(eta * 0.6, 0.15, 0.4)
    local vn, span = noteVelocity(n, now, win)
    if vn and span >= 0.1 and vn > 40 then
        if g then
            local dev = math.abs(vn - g) / g
            if dev < 0.12 then return g end        -- kecepatan sama untuk semua note: waktu hit chord konsisten
            if span >= 0.2 then return vn end
            return g
        end
        return vn
    end
    return g
end

------------------------------------------------------------------
-- Deteksi PANJANG: ujung tail yang tersambung dari garis hit ke atas
------------------------------------------------------------------
local function tailAlive(t, now, downAt)
    if not t.geoLast then return true end
    if now - t.geoLast < Config.TailMoveSec then return true end
    if downAt then
        if (t.born or t.geoLast) >= downAt - 0.35 then return true end
        if t.geoLast >= downAt - 0.35 then return true end
    end
    return false
end

local function chainTop(pieces, hy, lane, now, downAt, minPx)
    local gap = math.max(14, lane.w * 0.95)
    local base
    for _, p in ipairs(pieces) do
        if p.bottom >= hy - gap and p.top < hy - 1 and tailAlive(p, now, downAt) then
            if not base or p.bottom > base.bottom then base = p end
        end
    end
    if not base then return nil end
    local cur = base.top
    local tight = math.max(8, lane.w * 0.12)
    for _ = 1, 8 do
        local moved = false
        for _, p in ipairs(pieces) do
            if p ~= base and p.bottom >= cur - tight and p.top < cur - 1 and tailAlive(p, now, downAt)
               and (not minPx or (p.bottom - p.top) >= minPx) then
                cur = p.top
                moved = true
            end
        end
        if not moved then break end
    end
    return cur
end

-- Rencana satu note: terbukti bergerak, kecepatan, ETA, long note atau bukan, judgement dan offset.
function Core.plan(n, hy, lane, laneTails, now, difficulty)
    -- 1) rekam kecepatan ke riwayat global (note cuma terlihat sebentar, jadi syaratnya dilonggarkan)
    if not n.vRec and now - n.t0 >= 0.2 then
        local vl, span = noteVelocity(n, now, 0.4)
        if vl and span >= 0.15 and vl > 40 then
            n.vRec = true
            Core.recordSpeed(vl)
        end
    end

    -- 2) harus terbukti bergerak turun dengan kecepatan masuk akal (membuang objek diam / partikel)
    if not n.moving then
        local vm, span = noteVelocity(n, now, 0.4)
        if not vm or span < 0.035 then return end
        if n.y - (n.y0 or n.y) < math.max(10, n.h * 0.4) then return end   -- partikel yang cuma bergetar bukan note
        local g = Core.speed
        if vm >= math.max(40, (g or 0) * 0.5) and (not g or vm <= g * 3) then
            n.moving = true
            Core.noteW = Core.noteW and (Core.noteW * 0.9 + n.w * 0.1) or n.w
            Core.noteH = Core.noteH and (Core.noteH * 0.9 + n.h * 0.1) or n.h
        else
            return
        end
    end
    if Core.noteW and (n.w < Core.noteW * 0.4 or n.w > Core.noteW * 3.5) then return end
    if Core.noteH and (n.h < Core.noteH * 0.4 or n.h > Core.noteH * 3.5) then return end

    local v = Core.pickSpeed(n, now, hy)
    if not v or v < 40 then return end
    local ey = n.y + v * (now - n.t)
    local eta = (hy - ey) / v
    if eta > 6 then return end
    if n.lastSeen >= now - 1e-6 then n.etaSeen = eta end

    -- 4) long note
    if Config.HoldEnabled and not n.done then
        local near = (hy - ey) <= math.max(lane.w * 1.1, 60)
        if not (n.isHold and near and n.snapDone) then
            local tolB = near and math.max(n.h * 0.7, 12) or math.max(n.h * 1.0, 16)
            local minLen = math.max(n.h * Config.HoldMinTailFrac, 10)
            -- pangkal ekor = potongan yang PALING DEKAT dengan head (bukan yang paling atas), lalu disambung ke atas hanya
            -- lewat potongan yang rapat. Beam note berikutnya yang terpisah celah tidak ikut terhitung.
            local function alive(t) return (not t.geoLast or now - t.geoLast < Config.TailMoveSec) end
            local base, bd
            local minPx = (Config.MinHoldMs or 0) / 1000 * v      -- potongan bar lebih pendek dari ini = bar note pendek
            local shortHit = false
            for _, t in ipairs(laneTails or {}) do
                if alive(t) and t.top < ey - minLen and t.w <= math.max(n.w * 1.15, 8) then
                    local d = math.abs(t.bottom - ey)
                    if d <= tolB then
                        if (t.bottom - t.top) >= minPx then      -- tinggi total potongan (bar tetangga yang bawahnya kebetulan dekat head tidak lolos)
                            if not bd or d < bd then base, bd = t, d end
                        else
                            shortHit = true
                        end
                    end
                end
            end
            local best
            if base then
                local cur = base.top
                local tight = math.max(8, lane.w * 0.12)
                for _ = 1, 8 do
                    local moved = false
                    for _, t in ipairs(laneTails) do
                        if t ~= base and alive(t) and t.w <= math.max(n.w * 1.15, 8) and (t.bottom - t.top) >= minPx
                           and t.bottom >= cur - tight and t.bottom <= cur + tight and t.top < cur - 1 then
                            cur = t.top
                            moved = true
                        end
                    end
                    if not moved then break end
                end
                best = { top = cur }
            end
            if best then
                if near and not n.snapDone then
                    n.snapDone = true
                    local parts = {}
                    for _, t in ipairs(laneTails or {}) do
                        parts[#parts + 1] = string.format("%s w%s h%s bawah%s atas%s", tostring(t.name),
                            tostring(math.floor(t.w + 0.5)), tostring(math.floor(t.bottom - t.top + 0.5)),
                            tostring(math.floor(t.bottom - ey + 0.5)), tostring(math.floor(t.top - ey + 0.5)))
                    end
                    n.tailSnap = table.concat(parts, " | ")
                end
                n.isHold, n.holdLen = true, ey - best.top
                if not n.tailRef then n.tailRef = { top = best.top, y = ey } end
                if ey - n.tailRef.y > 30 and math.abs(best.top - n.tailRef.top) < 2 then n.tailClipped = true end
            elseif shortHit and not n.shortBarSeen then
                n.shortBarSeen = true
                Core.info.shortBars = (Core.info.shortBars or 0) + 1
            end
        end
    end

    if not n.judge then
        if not n.firstChecked then
            n.firstChecked = true
            -- v6: default tidak ada pembuangan (note yang terlihat telat tetap ditekan)
            if Config.MinFirstEtaMs > 0 and eta < Config.MinFirstEtaMs / 1000 then
                n.skipped = true
                return
            end
        end
        if eta < -Config.LateGraceMs / 1000 then
            n.skipped = true
            Core.stats.skip = Core.stats.skip + 1
            laneStat(n.lane).skip = laneStat(n.lane).skip + 1
            logNote(n, now, "late-skip")
            return
        end
        n.judge = Human.pickJudge(now, difficulty)
        n.off = Human.sampleOffsetMs(n.judge)
        n.willMiss = (n.off == nil)
        Core.stats[n.judge] = Core.stats[n.judge] + 1
        Human.noteSeen(now)
    end

    n.v = v
    n.baseAt = now + eta
    n.trim = (Config.LaneOffsetMs and Config.LaneOffsetMs[lane.key]) or 0
    n.rawAt = n.baseAt + (n.isHold and 0 or (n.off or 0)) / 1000 - (Config.LatencyMs + n.trim) / 1000
    if n.isHold then
        if n.tailClipped then n.endTrue = nil else n.endTrue = n.baseAt + math.min(n.holdLen / v, 12) end
    end
end

-- v14: berapa detik hold dilepas SEBELUM ujung ekor. Makin rapat note berikutnya (nextT) dengan ujung, makin awal.
local function holdLeaveSec(endT, startT, nextT)
    local base = (Config.HoldLeaveMs or 0) / 1000
    local mx = math.max(base, (Config.HoldLeaveTightMs or 0) / 1000)
    local leave = base
    local span = (Config.HoldTightGapMs or 0) / 1000
    if nextT and endT and span > 0 then
        local gap = nextT - endT
        if gap < span then leave = base + (mx - base) * (1 - clamp(gap / span, 0, 1)) end
    end
    if endT and startT then
        local cap = math.max(0, endT - startT) * (Config.HoldLeaveMaxFrac or 0.3)
        if leave > cap then leave = cap end
    end
    return leave
end

------------------------------------------------------------------
-- Deteksi JARAK antar note + jadwal tekan per lane
------------------------------------------------------------------
function Core.schedule(now)
    local byLane = {}
    for _, n in pairs(Core.notes) do
        if n.rawAt and n.baseAt and not n.done and not n.skipped then
            local L = byLane[n.lane]
            if not L then L = {}; byLane[n.lane] = L end
            L[#L + 1] = n
        end
    end
    local gMin = math.max(Config.MinLaneGapMs / 1000, Core.dtAvg * (Config.RepressSameFrame and 1.0 or 1.9))
    local minSp, streams = nil, 0

    local laneIdx = {}
    for i in pairs(byLane) do laneIdx[#laneIdx + 1] = i end
    for _, i in ipairs(laneIdx) do
        local list = byLane[i]
        table.sort(list, function(a, b) return a.baseAt < b.baseAt end)
        local ls = Core.lanes[i]

        local wins = {}
        if ls and ls.down and ls.hold and ls.endKnown and ls.endTrue0 then
            wins[#wins + 1] = { s = ls.downAt, e = ls.endTrue0 }
        end
        for _, n in ipairs(list) do
            if n.isHold and n.endTrue then wins[#wins + 1] = { s = n.baseAt, e = n.endTrue, owner = n } end
        end
        if #wins > 0 then
            local keep = {}
            local capAfter = Config.CapAfterMs / 1000
            for _, n in ipairs(list) do
                local fake = false
                for _, w in ipairs(wins) do
                    if w.owner ~= n and n.baseAt > w.s - 0.025 and n.baseAt < w.e + capAfter then
                        fake = true
                        break
                    end
                end
                if fake then
                    n.skipped, n.phantom = true, true
                    Core.stats.phantom = Core.stats.phantom + 1
                    logNote(n, now, "phantom")
                else
                    keep[#keep + 1] = n
                end
            end
            list = keep
            byLane[i] = keep
        end

        local function endOf(m)
            if m.isHold and m.endTrue then return m.endTrue end
            return m.baseAt
        end
        for k, n in ipairs(list) do
            local sp = math.huge
            if list[k - 1] then sp = math.min(sp, n.baseAt - endOf(list[k - 1])) end
            if list[k + 1] then sp = math.min(sp, list[k + 1].baseAt - endOf(n)) end
            if k == 1 and ls then
                if ls.down and ls.hold and ls.endTrue then
                    sp = math.min(sp, n.baseAt - ls.endTrue)
                elseif ls.lastBase then
                    sp = math.min(sp, math.abs(n.baseAt - ls.lastBase))
                end
            end
            if sp < 0.01 then sp = 0.01 end
            n.spacing = sp
            n.stream = sp < Config.StreamSpacingMs / 1000
            if n.stream then streams = streams + 1 end
            if sp < math.huge and (not minSp or sp < minSp) then minSp = sp end
            local off = n.isHold and 0 or (n.off or 0)
            if sp < 0.3 then
                local m = sp * (Config.StreamOffsetFactor or 400)
                off = clamp(off, -m, m)
            end
            n.d = n.baseAt + off / 1000 - (Config.LatencyMs + (n.trim or 0)) / 1000
        end
    end
    Core.info.spacingMs = minSp and math.floor(minSp * 1000 + 0.5) or nil
    Core.info.streams = streams

    -- 2) chord: note di lane berbeda yang waktu hit-nya berdekatan jadi satu kelompok. Semua anggota memakai waktu tekan yang sama
    -- (titik tengah) dan ditekan di frame yang sama; di FPS rendah satu frame bisa 25-40 ms, jadi tanpa ini sebagian anggota chord
    -- jatuh di frame lain dan hasilnya great.
    local all = {}
    for _, list in pairs(byLane) do
        for _, n in ipairs(list) do all[#all + 1] = n; n.d2 = n.d; n.cl = nil; n.cmem = nil end
    end
    table.sort(all, function(x, y) return x.d < y.d end)
    local W = math.max((Config.ChordWindowMs or 28) / 1000, Core.dtAvg * 0.8)
    local W2 = W * (Config.ChordStickyMul or 2)
    local cid = 0
    for k = 1, #all do
        local a = all[k]
        if not a.cl then
            cid = cid + 1
            a.cl = cid
            local members, used, dmax = { a }, { [a.lane] = true }, a.d
            for q = k + 1, #all do
                local m = all[q]
                local df = m.d - a.d
                if df >= W2 then break end
                -- anggota yang sudah pernah dikenali satu chord (ck sama) tetap satu kelompok sampai 2x jendela
                if not m.cl and not used[m.lane] and (df < W or (a.ck and m.ck == a.ck)) then
                    m.cl = cid
                    used[m.lane] = true
                    members[#members + 1] = m
                    dmax = m.d
                end
            end
            if #members > 1 then
                local mid = (a.d + dmax) / 2
                local ck
                for _, m in ipairs(members) do
                    if m.ck then ck = m.ck; break end
                end
                if not ck then Core.ckN = (Core.ckN or 0) + 1; ck = Core.ckN end
                for _, m in ipairs(members) do m.d2 = mid; m.ck = ck; m.cmem = members end
            end
        end
    end

    for i, list in pairs(byLane) do
        local ls = Core.lanes[i]
        local lo = -math.huge
        if ls then
            lo = ls.lastDown + gMin
            if ls.down then
                if (not ls.hold) and Config.ForceReleaseTap then
                    -- tap yang masih ditahan bisa dilepas paksa saat note berikutnya jatuh tempo: cukup tunggu 1 frame
                    lo = math.max(lo, ls.downAt + math.max(Config.MinTapHoldMs / 1000, Core.dtAvg * 0.8))
                else
                    lo = math.max(lo, (ls.releaseAt or now) + Config.ReleaseGapMs / 1000)
                end
            end
        end
        local sched = {}
        for _, n in ipairs(list) do
            if n.willMiss and not n.isHold and not n.stream then n.fireAt = n.d2 else sched[#sched + 1] = n end
        end
        local N = #sched
        if N > 0 then
            local occ = {}
            for k, n in ipairs(sched) do
                local o = gMin
                if n.isHold and n.endTrue then
                    local lv = holdLeaveSec(n.endTrue, n.baseAt, sched[k + 1] and sched[k + 1].baseAt)
                    local full = (n.endTrue - n.baseAt) - lv + Config.ReleaseGapMs / 1000
                    if sched[k + 1] and sched[k + 1].d2 - n.d2 < full then full = gMin end
                    o = math.max(gMin, full)
                end
                occ[k] = o
            end
            local f, b = {}, {}
            for k = 1, N do
                local v = sched[k].d2
                if k == 1 then v = math.max(v, lo) else v = math.max(v, f[k - 1] + occ[k - 1]) end
                f[k] = v
            end
            b[N] = sched[N].d2
            for k = N - 1, 1, -1 do b[k] = math.min(sched[k].d2, b[k + 1] - occ[k]) end
            local prev
            local early = Config.MaxEarlyPressMs / 1000
            for k = 1, N do
                local t = (f[k] + b[k]) / 2
                if t < sched[k].d2 - early then t = sched[k].d2 - early end
                local floor = (k == 1) and lo or (prev + occ[k - 1])
                if t < floor then t = floor end
                sched[k].fireAt = t
                prev = t
            end
        end
    end

    -- chord: semua anggota satu kelompok memakai waktu tekan yang SAMA (yang paling akhir dari jadwal lane masing-masing).
    -- Satu lane yang tertunda tidak boleh memisahkan chord: lebih baik semua telat sama besar daripada satu perfect, satu good.
    local spreadMax = (Config.ChordSpreadMaxMs or 40) / 1000
    local doneG = {}
    for _, n in ipairs(all) do
        local mem = n.cmem
        if mem and not doneG[mem] then
            doneG[mem] = true
            local tMax, tMin, cnt = -math.huge, math.huge, 0
            for _, m in ipairs(mem) do
                if m.fireAt and not (m.willMiss and not m.isHold and not m.stream) then
                    cnt = cnt + 1
                    if m.fireAt > tMax then tMax = m.fireAt end
                    if m.fireAt < tMin then tMin = m.fireAt end
                end
            end
            if cnt > 1 and tMax - tMin <= spreadMax then
                for _, m in ipairs(mem) do
                    if m.fireAt and not (m.willMiss and not m.isHold and not m.stream) then m.fireAt = tMax end
                end
            end
        end
    end
end

local function nextFire(lane, n)
    local best
    for _, m in pairs(Core.notes) do
        if m ~= n and m.lane == lane and not m.done and not m.skipped and m.fireAt
           and not (m.willMiss and not m.isHold and not m.stream) and m.fireAt > (n.fireAt or 0) - 0.001 then
            if not best or m.fireAt < best then best = m.fireAt end
        end
    end
    return best
end

local function nextFireLane(lane, t)
    local best
    for _, m in pairs(Core.notes) do
        local ft = m.d2 or m.fireAt
        if m.lane == lane and not m.done and not m.skipped and ft
           and not (m.willMiss and not m.isHold and not m.stream) and ft > t + 0.02 then
            if not best or ft < best then best = ft end
        end
    end
    return best
end

function Core.trackHold(ls, hy, lane, laneTails, now, idx)
    if not hy or not lane then return end
    local g = Core.speed
    local top = chainTop(laneTails or {}, hy, lane, now, ls.downAt, g and ((Config.MinHoldMs or 0) / 1000 * g) or nil)
    if top then
        ls.chainSeen, ls.lostSince = true, nil
        local th = ls.topHist
        th[#th + 1] = { now, top }
        while #th > 40 or (th[1] and now - th[1][1] > 0.45) do table.remove(th, 1) end
        local topStatic = #th >= 3 and (th[#th][1] - th[1][1]) >= 0.25 and math.abs(th[#th][2] - th[1][2]) < 2
        local vt
        if #th >= 4 and th[#th][1] - th[1][1] >= 0.08 then
            local tc = th[#th][1]
            local m, sx, sy, sxx, sxy = #th, 0, 0, 0, 0
            for _, p in ipairs(th) do
                local x = p[1] - tc
                sx, sy, sxx, sxy = sx + x, sy + p[2], sxx + x * x, sxy + x * p[2]
            end
            local den = m * sxx - sx * sx
            if den > 1e-9 then vt = (m * sxy - sx * sy) / den end
        end
        local v = g
        if vt and vt > 40 and (not g or math.abs(vt - g) / g < 0.2) then v = vt end
        if (not v or v < 40) and ls.hold then v = ls.hold.v end
        if v and v >= 40 then
            local e2 = now + (hy - top) / v
            if ls.endKnown then
                if topStatic or now >= ls.endTrue0 - 0.03 then
                    e2 = ls.endTrue0
                else
                    e2 = clamp(e2, ls.endTrue0 - 0.4, ls.endTrue0 + 0.08)
                end
            end
            ls.endTrue = e2
            if vt and vt > 40 and (th[#th][2] - th[1][2]) > 3 then
                ls.hardEnd = math.min(ls.hardEnd or math.huge, e2 + Config.HoldSlackMs / 1000)
            end
        end
    else
        ls.lostSince = ls.lostSince or now
        local lost = now - ls.lostSince
        if not ls.chainSeen and ls.clipped and not ls.endKnown and lost > Config.HoldLostMs / 1000 then
            ls.endTrue = now
        end
        if ls.chainSeen and lost > 0.2 and (not ls.endKnown or now >= (ls.endTrue0 or now) - 0.6) then
            ls.endTrue = math.min(ls.endTrue, now)
        end
    end
    local nxh = idx and nextFireLane(idx, ls.downAt)
    local lv = holdLeaveSec(ls.endTrue, ls.downAt, nxh)
    ls.releaseAt = math.max(ls.endTrue + Config.HoldReleaseMs / 1000 - lv,
        ls.downAt + math.max(Config.MinTapHoldMs / 1000, Core.dtAvg * 0.8))
end

function Core.probeBeam(ls, hy, lane, laneTails, now)
    if not hy or not lane then return end
    local need = math.max(30, lane.w * 0.5)
    local gap = math.max(14, lane.w * 0.95)
    for _, t in ipairs(laneTails or {}) do
        if t.born and t.born >= ls.downAt - 0.05 and t.bottom >= hy - gap and t.top < hy - need
           and (not Core.noteW or t.w <= Core.noteW * 1.3) then
            if not ls.probeSeen then ls.probeSeen = { top = t.top } end
            if t.top - ls.probeSeen.top > 3 then
                ls.hold = { v = Core.speed or 300, probed = true }
                ls.clipped, ls.endKnown, ls.endTrue0 = true, false, nil
                ls.chainSeen, ls.lostSince, ls.topHist = false, nil, {}
                ls.endTrue = now + 0.4
                ls.hardEnd = now + Config.HoldMaxSec
                ls.releaseAt = ls.endTrue + Config.HoldReleaseMs / 1000
                ls.probeUntil = nil
                Core.stats.holds = Core.stats.holds + 1
                Core.info.probed = (Core.info.probed or 0) + 1
                return
            end
        end
    end
end

function Core.deferLane(i, now)
    local ls = laneState(i)
    ls.upAt, ls.healAt = now, now
end

local function pressNote(ev, n, now)
    local ls = laneState(n.lane)
    ls.down, ls.downAt, ls.lastDown, ls.upAt = true, now, now, nil
    ls.lastBase = n.baseAt
    Core.history[#Core.history + 1] = now
    Core.stats.taps = Core.stats.taps + 1
    n.pressedAt = now
    if n.isHold and n.tailSnap then
        local hs = Core.holdSnaps
        hs[#hs + 1] = { lane = n.lane, snap = n.tailSnap, len = n.endTrue and (n.endTrue - n.baseAt) or nil }
        while #hs > 6 do table.remove(hs, 1) end
    end
    local lst = laneStat(n.lane)
    lst.taps = lst.taps + 1
    if n.baseAt and now - n.baseAt > 0.045 then
        Core.stats.late = Core.stats.late + 1
        lst.late = lst.late + 1
    end
    if n.baseAt and n.baseAt - now > 0.04 then Core.stats.early = (Core.stats.early or 0) + 1 end
    local lg = Core.log
    lg[#lg + 1] = {
        t = now, lane = n.lane, kind = n.isHold and "hold" or (n.stream and "spam" or "tap"),
        judge = n.judge, off = n.off, sp = n.spacing, w = n.w, h = n.h, name = n.name,
        seen = now - n.t0, late = now - (n.fireAt or now),
        len = (n.isHold and n.endTrue) and (n.endTrue - n.baseAt) or nil,
    }
    while #lg > 24 do table.remove(lg, 1) end
    if n.isHold then
        ls.hold, ls.clipped = n, n.tailClipped and true or false
        ls.chainSeen, ls.lostSince, ls.topHist = false, nil, {}
        ls.endKnown, ls.endTrue0, ls.probeUntil = n.endTrue ~= nil, n.endTrue, nil
        ls.endTrue = n.endTrue or (now + 0.5)
        ls.hardEnd = n.endTrue and (n.endTrue + Config.HoldSlackMs / 1000) or (now + Config.HoldMaxSec)
        local nx0 = n.endTrue and nextFireLane(n.lane, now)
        local lv0 = n.endTrue and holdLeaveSec(n.endTrue, n.baseAt or now, nx0) or 0
        ls.releaseAt = math.max(ls.endTrue + Config.HoldReleaseMs / 1000 - lv0,
            now + math.max(Config.MinTapHoldMs / 1000, Core.dtAvg * 0.8))
        Core.stats.holds = Core.stats.holds + 1
        if n.endTrue then Core.info.holdMs = math.floor((n.endTrue - n.baseAt) * 1000 + 0.5) end
    else
        ls.hold, ls.hardEnd, ls.endKnown, ls.probeUntil, ls.probeSeen = nil, nil, false, nil, nil
        local hold = clamp(gauss(Config.TapHoldMs[1], Config.TapHoldMs[2]), Config.MinTapHoldMs, 140) / 1000
        local minHold = math.max(Config.MinTapHoldMs / 1000, Core.dtAvg * 0.8)
        if n.stream and n.spacing and n.spacing < math.huge then
            hold = math.min(hold, math.max(minHold, n.spacing * 0.45))
            if n.spacing < 0.09 then hold = minHold end      -- spam rapat: tahan 1 frame saja
        elseif Config.ReactiveHold and Config.HoldEnabled and (not n.spacing or n.spacing > 0.25) then
            local pr = Config.ReactiveProbeMs / 1000
            if hold < pr then hold = pr end
            ls.probeUntil = now + pr
        end
        if Config.MinTapFrames and Config.MinTapFrames > 0 and not (n.stream and n.spacing and n.spacing < 0.09) then
            local cap = (n.spacing and n.spacing < math.huge) and (n.spacing * 0.5) or 0.06
            hold = math.max(hold, math.min(Core.dtAvg * Config.MinTapFrames, cap))
        end
        local rel = now + hold
        local nxt = nextFire(n.lane, n)
        if nxt then rel = math.min(rel, nxt - Config.ReleaseGapMs / 1000 - Core.dtAvg * 1.2) end
        ls.releaseAt = math.max(rel, now + minHold)
    end
    ev[#ev + 1] = { type = "down", lane = n.lane, hold = n.isHold and true or false }
end

-- return: daftar event { type="down"|"up", lane=<index> } yang harus dikirim frame ini
function Core.update(obs, tails, hitY, lanes, now, dt, difficulty)
    local ev, notes, seen, due = {}, Core.notes, {}, {}
    Human.step(dt)
    Core.dtAvg = Core.dtAvg + (clamp(dt, 0.004, 0.08) - Core.dtAvg) * 0.08
    local lead = clamp(Core.dtAvg * 0.5, 0.002, 0.02)
    local grace = Config.LateGraceMs / 1000

    local tailsBy = {}
    for _, t in ipairs(tails) do
        local L = tailsBy[t.lane]
        if not L then L = {}; tailsBy[t.lane] = L end
        L[#L + 1] = t
    end

    -- 1) pengamatan head
    for _, o in ipairs(obs) do
        local lane = lanes[o.lane]
        if lane then
            local n = notes[o.key]
            if n and o.y < n.y - math.max(30, lane.w * 0.5) then
                notes[o.key] = nil
                n = nil
            end
            local fresh = false
            if not n then
                local dup = false
                for _, m in pairs(notes) do
                    if m.lane == o.lane and now - m.lastSeen < 0.15 then
                        local my = m.y + (Core.speed or 0) * (now - m.t)
                        if math.abs(my - o.y) < math.max(3, math.min(o.h, m.h) * (Config.DupFrac or 0.5)) then
                            dup = true
                            break
                        end
                    end
                end
                if not dup then
                    n = {
                        lane = o.lane, y = o.y, y0 = o.y, t = now, t0 = now, samples = 0,
                        ts = { now }, ys = { o.y }, name = o.name,
                        h = o.h, w = o.w, lastSeen = now, spread = rand(0.002, 0.009),
                    }
                    notes[o.key] = n
                    fresh = true
                end
            end
            if n then
                if not fresh then
                    local d = now - n.t
                    if d > 1e-4 then
                        n.y, n.t = o.y, now
                        n.samples = n.samples + 1
                        local ts, ys = n.ts, n.ys
                        ts[#ts + 1], ys[#ys + 1] = now, o.y
                        while #ts > 24 or (ts[1] and now - ts[1] > 0.5) do
                            table.remove(ts, 1)
                            table.remove(ys, 1)
                        end
                    end
                end
                n.h, n.w = o.h, o.w
                n.lastSeen = now
                seen[o.key] = true
            end
        end
    end

    -- 2) bersih-bersih + rencana
    for k, n in pairs(notes) do
        local unseen = (not seen[k]) and (now - n.lastSeen) or 0
        if unseen > 0.25 and (n.done or n.skipped or not n.rawAt or now > n.rawAt + 0.2) then
            if n.baseAt then logNote(n, now, n.done and "ok" or (n.skipped and "skip" or "gone")) end
            notes[k] = nil
        elseif unseen > Config.MaxUnseenMs / 1000 and not n.done and not n.skipped
               and (n.etaSeen or 0) > Config.VanishFarEtaMs / 1000 then
            Core.stats.vanished = Core.stats.vanished + 1
            logNote(n, now, "vanish")
            notes[k] = nil
        elseif not n.done and not n.skipped then
            local hy, ln = hitY[n.lane], lanes[n.lane]
            if hy and ln then Core.plan(n, hy, ln, tailsBy[n.lane], now, difficulty) end
        end
    end

    -- 3) lepas tombol
    for i, ls in pairs(Core.lanes) do
        if ls.down then
            if ls.hold then
                Core.trackHold(ls, hitY[i], lanes[i], tailsBy[i], now, i)
                local nx = nextFireLane(i, ls.downAt)
                if nx then
                    local cut = nx - Config.ReleaseGapMs / 1000 - Core.dtAvg * 1.0
                    if cut < ls.releaseAt then
                        local floorT = ls.endTrue - Config.HoldEarlyMaxMs / 1000
                        ls.releaseAt = math.max(cut, floorT, ls.downAt + math.max(0.02, Core.dtAvg * 0.8))
                    end
                end
            elseif ls.probeUntil and now <= ls.probeUntil + 0.03 then
                Core.probeBeam(ls, hitY[i], lanes[i], tailsBy[i], now)
            end
            -- v6: tap yang masih ditahan dimajukan lepasnya kalau ada note (yang baru terbaca) rapat di belakangnya,
            -- supaya tekan berikutnya tidak telat / miss
            if not ls.hold and not ls.probeUntil and Config.ForceReleaseTap then
                local nx = nextFireLane(i, ls.downAt)
                if nx then
                    local cut = nx - Config.ReleaseGapMs / 1000 - Core.dtAvg * 1.2
                    local floorT = ls.downAt + math.max(Config.MinTapHoldMs / 1000, Core.dtAvg * 0.8)
                    local nr = math.max(cut, floorT)
                    if nr < ls.releaseAt then ls.releaseAt = nr end
                end
            end
            if now + lead >= ls.releaseAt or (ls.hardEnd and now >= ls.hardEnd)
               or now - ls.downAt > Config.HoldMaxSec then
                ev[#ev + 1] = { type = "up", lane = i, hold = ls.hold ~= nil }
                if ls.hold then
                    local hl = Core.holdLog
                    local nxt = nextFireLane(i, ls.downAt)
                    hl[#hl + 1] = { t = now, lane = i, held = now - ls.downAt, endIn = ls.endTrue and (ls.endTrue - now) or nil,
                                    gap = (nxt and ls.endTrue) and (nxt - ls.endTrue) or nil, known = ls.endKnown }
                    while #hl > 12 do table.remove(hl, 1) end
                end
                if ls.hold and ls.endTrue then ls.lastBase = ls.endTrue end
                ls.down, ls.hold, ls.upAt = false, nil, now
            end
        end
    end

    -- 4) jadwal akhir
    Core.schedule(now)

    -- 5) tekan yang sudah waktunya
    for _, n in pairs(notes) do
        if n.fireAt and not n.done and not n.skipped then
            local tooLate = now > n.fireAt + grace
            local why = "grace-skip"
            if not tooLate and n.baseAt and (Config.MaxLateMs or 0) > 0 and now > n.baseAt + Config.MaxLateMs / 1000 then
                tooLate, why = true, "wrong-guard"   -- note sudah lewat: tekan sekarang cuma jadi WRONG
            end
            if tooLate then
                n.skipped = true
                Core.stats.skip = Core.stats.skip + 1
                laneStat(n.lane).skip = laneStat(n.lane).skip + 1
                logNote(n, now, why)
            elseif now + lead >= n.fireAt then
                due[#due + 1] = n
            end
        end
    end
    -- anggota kelompok chord yang waktunya hampir sama ikut ditekan di frame yang sama
    if #due > 0 then
        local inDue = {}
        for _, n in ipairs(due) do inDue[n] = true end
        local base = #due
        for idx = 1, base do
            local n = due[idx]
            if n.cmem then
                for _, m in ipairs(n.cmem) do
                    if not inDue[m] and m.fireAt and not m.done and not m.skipped
                       and m.fireAt - now < 0.04 then
                        inDue[m] = true
                        due[#due + 1] = m
                    end
                end
            end
        end
    end
    table.sort(due, function(a, b) return a.fireAt < b.fireAt end)
    for _, n in ipairs(due) do
        local ls = laneState(n.lane)
        -- v6: lane masih menahan tap (mis. dari objek palsu atau note sebelumnya): lepas dulu, tekan di frame berikutnya
        local inChord = n.cmem and #n.cmem > 1
        local minDown = inChord and math.max(0.006, Core.dtAvg * 0.5) or math.max(Config.MinTapHoldMs / 1000, Core.dtAvg * 0.8)
        local holdCut = inChord and (Config.HoldEarlyMaxMs / 1000) or 0.04
        if ls.down and Config.ForceReleaseTap and ((not ls.hold) or (ls.endTrue and now >= ls.endTrue - holdCut))
           and now - ls.downAt >= minDown then
            ev[#ev + 1] = { type = "up", lane = n.lane, hold = ls.hold ~= nil }
            if ls.hold and ls.endTrue then ls.lastBase = ls.endTrue end
            ls.hold = nil
            ls.down, ls.upAt = false, now
            Core.stats.forced = Core.stats.forced + 1
        end
        -- up lalu down di frame yang sama diperbolehkan (spam), kecuali lane baru saja di-heal karena tombol nyangkut
        if not ls.down and (ls.upAt ~= now or (Config.RepressSameFrame and ls.healAt ~= now)) then
            n.done = true
            if n.willMiss and not n.isHold and not n.stream then
                -- miss sengaja (hanya kalau AllowMiss = true)
            else
                local capped = false
                local cap = Config.MaxTapsPerSec
                if cap > 0 and Config.Profile ~= "Perfect" then
                    local cnt = 0
                    for i = #Core.history, 1, -1 do
                        if now - Core.history[i] < 1 then cnt = cnt + 1 else break end
                    end
                    capped = cnt >= cap
                end
                if capped then
                    Core.stats.skip = Core.stats.skip + 1
                else
                    pressNote(ev, n, now)
                end
            end
        end
    end

    -- chord yang sebagian ditekan frame ini tapi sebagian masih menunggu = terpisah (catat alasannya)
    if #due > 0 then
        local logged = {}
        for _, n in ipairs(due) do
            local mem = n.cmem
            if mem and #mem > 1 and not logged[mem] then
                logged[mem] = true
                local got, wait, why = {}, {}, nil
                for _, m in ipairs(mem) do
                    local key = lanes[m.lane] and lanes[m.lane].key or tostring(m.lane)
                    if m.pressedAt == now then
                        got[#got + 1] = key
                    elseif not m.done and not m.skipped then
                        wait[#wait + 1] = key
                        local mls = Core.lanes[m.lane]
                        if mls and mls.down then
                            why = mls.hold and "lane-hold" or "lane-tap"
                        elseif m.fireAt and m.fireAt - now >= 0.05 then
                            why = why or string.format("jadwal-beda %+.0fms", (m.fireAt - now) * 1000)
                        else
                            why = why or "lane-baru-dilepas"
                        end
                    end
                end
                if #got > 0 and #wait > 0 then
                    Core.stats.split = Core.stats.split + 1
                    local cl = Core.chordLog
                    cl[#cl + 1] = { t = now, got = table.concat(got, ""), wait = table.concat(wait, ""), why = why or "?" }
                    while #cl > 12 do table.remove(cl, 1) end
                end
            end
        end
    end

    for _, e in ipairs(ev) do
        local el = Core.evlog
        el[#el + 1] = { t = now, type = e.type, lane = e.lane, hold = e.hold }
    end
    while Core.evlog[1] and (now - Core.evlog[1].t > 3 or #Core.evlog > 80) do table.remove(Core.evlog, 1) end
    while Core.history[1] and now - Core.history[1] > 2 do table.remove(Core.history, 1) end
    return ev
end

------------------------------------------------------------------
-- ADAPTER ROBLOX: baca UI, kirim input, panel kontrol
------------------------------------------------------------------
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService       = game:GetService("GuiService")
local CoreGui          = game:GetService("CoreGui")
local VIM
pcall(function() VIM = game:GetService("VirtualInputManager") end)

local LP        = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")

local State = {
    enabled = Config.Enabled, dead = false,
    lanes = {}, laneSig = "", maxW = 0,
    heads = {}, tails = {},
    pool = setmetatable({}, { __mode = "k" }),         -- kolam kandidat permanen (dicek tiap frame)
    containers = {},                                    -- induk note yang sudah terbukti (disapu tiap frame)
    noteSig = {},                                       -- "Class:Name" objek note yang sudah terbukti
    rejected = setmetatable({}, { __mode = "k" }),
    poolInfo = setmetatable({}, { __mode = "k" }),
    noteRoot = nil,
    judgeSeen = setmetatable({}, { __mode = "k" }), judgeCount = {}, lastJudgeScan = 0,
    difficulty = "Medium", diffSrc = "default",
    pressed = {}, pressedAt = {}, releasedAt = {}, note = nil, minimized = Config.StartMinimized,
    tailInfo = setmetatable({}, { __mode = "k" }),
    healed = 0, decor = 0,
    tailNames = {}, strictTail = (Config.TailStrict and Config.TailNames and next(Config.TailNames) ~= nil) and true or false,
    wd = setmetatable({}, { __mode = "k" }), wdLog = {}, wdCount = 0,
}
local guiSet, textSet, conns, pending = {}, {}, {}, {}
local panel

local genv = (getgenv and getgenv()) or _G
if genv.__NYX_AUTOPLAY then pcall(genv.__NYX_AUTOPLAY) end

local KEYCODES = { X = Enum.KeyCode.X, C = Enum.KeyCode.C, V = Enum.KeyCode.V, B = Enum.KeyCode.B, N = Enum.KeyCode.N }
local KEY_ORDER = { "X", "C", "V", "B", "N" }
local DIFF_NAMES = { Natural = true, Medium = true, Easy = true, Baby = true, More = true }

local function clean(t)
    t = t:gsub("<[^>]*>", ""):gsub("^%s+", ""):gsub("%s+$", "")
    return t
end

local function shown(inst)
    local cur = inst
    while cur and cur ~= PlayerGui do
        if cur:IsA("GuiObject") then
            if not cur.Visible then return false end
        elseif cur:IsA("LayerCollector") then
            if not cur.Enabled then return false end
        end
        cur = cur.Parent
    end
    return cur == PlayerGui
end

local function track(d)
    if d:IsA("GuiObject") then
        guiSet[d] = true
        if d:IsA("TextLabel") or d:IsA("TextButton") then textSet[d] = true end
        if #State.lanes > 0 then pending[d] = Config.PendingTries end
    end
end
for _, d in ipairs(PlayerGui:GetDescendants()) do track(d) end
conns[#conns + 1] = PlayerGui.DescendantAdded:Connect(track)
conns[#conns + 1] = PlayerGui.DescendantRemoving:Connect(function(d)
    guiSet[d] = nil; textSet[d] = nil; pending[d] = nil
    State.pool[d] = nil
end)

------------------------------------------------------------------
-- Input
------------------------------------------------------------------
local function laneScreenPos(l)
    local x, y = l.x + rand(-l.w * 0.18, l.w * 0.18), l.y + rand(-l.w * 0.18, l.w * 0.18)
    local sg = l.btn:FindFirstAncestorWhichIsA("ScreenGui")
    if sg and not sg.IgnoreGuiInset then
        local i = GuiService:GetGuiInset()
        x, y = x + i.X, y + i.Y
    end
    return x, y
end

local function sendDown(l)
    if not VIM then return end
    pcall(function()
        if Config.InputMode == "key" then
            VIM:SendKeyEvent(true, l.keyCode, false, game)
        else
            local x, y = laneScreenPos(l)
            l.px, l.py = x, y
            if Config.InputMode == "click" then VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
            else VIM:SendTouchEvent(l.index, 0, x, y) end
        end
    end)
    State.pressed[l.index] = l
    State.pressedAt[l.index] = os.clock()
end

local function sendUp(l)
    if not VIM then return end
    pcall(function()
        if Config.InputMode == "key" then
            VIM:SendKeyEvent(false, l.keyCode, false, game)
        elseif Config.InputMode == "click" then
            VIM:SendMouseButtonEvent(l.px or l.x, l.py or l.y, 0, false, game, 1)
        else
            VIM:SendTouchEvent(l.index, 2, l.px or l.x, l.py or l.y)
        end
    end)
    State.pressed[l.index] = nil
    State.pressedAt[l.index] = nil
    State.releasedAt[l.index] = os.clock()
end

local function releaseAll()
    for _, l in pairs(State.pressed) do sendUp(l) end
    State.pressed, State.pressedAt = {}, {}
    Core.reset()
end

------------------------------------------------------------------
-- Deteksi lane (tombol X C V B N yang sedang tampil) dan note
------------------------------------------------------------------
local function laneGeom(l)
    local p, s = l.btn.AbsolutePosition, l.btn.AbsoluteSize
    l.x, l.y, l.w = p.X + s.X / 2, p.Y + s.Y / 2, math.max(s.X, s.Y)
    l.tol = math.max(10, l.w * 0.42)
end

local function scanLanes()
    local cands, ys = {}, {}
    for d in pairs(textSet) do
        if d.Parent and #d.Text <= 24 then
            local t = clean(d.Text):upper()
            if KEYCODES[t] and d.TextTransparency < 0.9 then
                local s = d.AbsoluteSize
                if s.X >= 18 and s.X <= 170 and s.Y >= 18 and s.Y <= 170 and shown(d) then
                    cands[t] = cands[t] or {}
                    table.insert(cands[t], d)
                    ys[#ys + 1] = d.AbsolutePosition.Y + s.Y / 2
                end
            end
        end
    end
    if #ys == 0 then return {} end
    table.sort(ys)
    local refY = ys[math.ceil(#ys / 2)]
    local lanes = {}
    for _, k in ipairs(KEY_ORDER) do
        local best, bd
        for _, d in ipairs(cands[k] or {}) do
            local dd = math.abs(d.AbsolutePosition.Y + d.AbsoluteSize.Y / 2 - refY)
            if not bd or dd < bd then best, bd = d, dd end
        end
        if best and bd <= 45 then
            lanes[#lanes + 1] = { key = k, keyCode = KEYCODES[k], btn = best }
        end
    end
    table.sort(lanes, function(a, b) return a.btn.AbsolutePosition.X < b.btn.AbsolutePosition.X end)
    for i, l in ipairs(lanes) do l.index = i end
    return lanes
end

local function rescanLanes()
    local lanes = scanLanes()
    local keys = {}
    for _, l in ipairs(lanes) do keys[#keys + 1] = l.key end
    local sig = table.concat(keys, "")
    if #lanes < 2 then lanes, sig = {}, "" end
    -- perubahan susunan lane baru dipercaya kalau stabil beberapa scan berturut-turut (label yang berkedip karena
    -- efek / panel yang menimpa jangan sampai mereset semuanya)
    if sig ~= State.laneSig and State.laneSig ~= "" then
        if State.candSig == sig then State.candCount = (State.candCount or 0) + 1
        else State.candSig, State.candCount = sig, 1 end
        if State.candCount < 4 then
            for _, l in ipairs(State.lanes) do pcall(laneGeom, l) end
            local mw = 0
            for _, l in ipairs(State.lanes) do if l.w and l.w > mw then mw = l.w end end
            State.maxW = mw
            return
        end
    end
    State.candSig, State.candCount = nil, 0
    if sig ~= State.laneSig then
        releaseAll()
        State.laneSig, State.lanes = sig, lanes
        State.heads, State.tails = {}, {}
        State.pool = setmetatable({}, { __mode = "k" })
        State.containers, State.noteSig = {}, {}
        State.rejected = setmetatable({}, { __mode = "k" })
        State.poolInfo = setmetatable({}, { __mode = "k" })
        State.noteRoot = nil
        pending = {}
    else
        for i, l in ipairs(State.lanes) do l.btn = lanes[i].btn end
    end
    local maxW = 0
    for _, l in ipairs(State.lanes) do
        laneGeom(l)
        if l.w > maxW then maxW = l.w end
    end
    State.maxW = maxW
end

local function isLanePart(inst)
    for _, l in ipairs(State.lanes) do
        if inst == l.btn or inst:IsDescendantOf(l.btn) or l.btn:IsDescendantOf(inst) then return true end
    end
    return false
end

local function hasStroke(inst)
    local st = inst:FindFirstChildOfClass("UIStroke")
    return st ~= nil and st.Enabled and st.Transparency < 0.98
end

-- "head" = note bundar, "tail" = batang tipis long note. Sejajar horizontal dengan salah satu lane.
local function viewH()
    local cam = workspace.CurrentCamera
    return (cam and cam.ViewportSize.Y) or 720
end

local function classify(inst, lanes)
    local s = inst.AbsoluteSize
    local sx, sy = s.X, s.Y
    if sx < 2 or sy < 6 or sx > State.maxW * 0.85 then return nil end
    local cx = inst.AbsolutePosition.X + sx * 0.5
    for i, l in ipairs(lanes) do
        if math.abs(cx - l.x) <= l.tol then
            if sx > l.w * 0.85 then return nil end
            local tr = inst.BackgroundTransparency
            if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
                tr = math.min(tr, inst.ImageTransparency)
            end
            local named = Config.NoteNames and Config.NoteNames[inst.Name]
            if tr >= 0.98 and not hasStroke(inst) and not named then return nil end
            local kind
            local minHead = named and 6 or math.max(6, l.w * 0.18, viewH() * 0.02)    -- partikel / percikan kecil bukan note
            if sx >= minHead and sy >= minHead and math.abs(sx / sy - 1) < 0.45 then kind = "head"
            elseif sy >= 10 and sy >= sx * 1.6 then kind = "tail" end
            if not kind or isLanePart(inst) then return nil end
            -- head bukan bernama note: hanya diterima kalau satu ScreenGui dengan note yang sudah terbukti (membuang objek Fx / panel)
            if kind == "head" and not named and State.noteRoot and not inst:IsDescendantOf(State.noteRoot) then return nil end
            return kind, i
        end
    end
    return nil
end

-- objek baru: dicek tiap frame sampai PendingTries (ukuran bisa baru terisi beberapa frame kemudian)
local function flushPending()
    if #State.lanes == 0 then return end
    local count = 0
    for inst, left in pairs(pending) do
        count = count + 1
        if count > 120 then break end
        if not inst.Parent then
            pending[inst] = nil
        else
            local kind
            if inst.Visible then kind = classify(inst, State.lanes) end
            if kind and shown(inst) then
                State.pool[inst] = true
                pending[inst] = nil
            elseif left <= 1 then
                pending[inst] = nil
            else
                pending[inst] = left - 1
            end
        end
    end
end

-- sapu anak-anak kontainer note yang sudah terbukti: objek note yang didaur ulang (pool) langsung ketahuan,
-- tidak menunggu scan penuh
local function sweepContainers(now)
    if #State.lanes == 0 then return end
    for cont in pairs(State.containers) do
        if not cont.Parent then
            State.containers[cont] = nil
        else
            local kids = cont:GetChildren()
            if #kids > 600 then
                State.containers[cont] = nil
            else
                for _, ch in ipairs(kids) do
                    if not State.pool[ch] and ch:IsA("GuiObject") then
                        if State.noteSig[ch.ClassName .. ":" .. ch.Name] then
                            State.pool[ch] = true        -- bentuk sama dengan note terbukti: langsung masuk kolam
                        else
                            local rj = State.rejected[ch]
                            if not rj or now > rj then
                                local kind
                                if ch.Visible then kind = classify(ch, State.lanes) end
                                if kind and shown(ch) then
                                    State.pool[ch] = true
                                else
                                    State.rejected[ch] = now + 0.15
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

-- scan penuh: pelengkap saja (menambah kandidat ke kolam). Dipecah per frame (maks ~2.5 ms) supaya tidak hitch.
local function refreshLaneCands()
    local lanes = State.lanes
    if #lanes == 0 then return end
    local snap = {}
    for inst in pairs(guiSet) do snap[#snap + 1] = inst end
    local sig = State.laneSig
    local t0 = os.clock()
    for idx = 1, #snap do
        local inst = snap[idx]
        if inst.Parent and inst.Visible and not State.pool[inst] then
            local kind = classify(inst, lanes)
            if kind and shown(inst) then State.pool[inst] = true end
        end
        if idx % 40 == 0 and os.clock() - t0 > 0.0025 then
            task.wait()
            t0 = os.clock()
            if State.dead or State.laneSig ~= sig then return end
        end
    end
end

-- bangun daftar head / tail dari kolam, TIAP FRAME. Hasil klasifikasi di-cache 0.2 dtk (jalur cepat: cuma cek posisi & ukuran)
-- supaya beban per frame kecil dan FPS game tidak ikut turun.
local function collectCandidates(now)
    local lanes = State.lanes
    local info = State.poolInfo
    local heads, tails, hset = {}, {}, {}
    for inst in pairs(State.pool) do
        if not inst.Parent then
            State.pool[inst] = nil
            info[inst] = nil
        elseif not inst.Visible then
            info[inst] = nil
        else
            local p, s = inst.AbsolutePosition, inst.AbsoluteSize
            local inf = info[inst]
            local kind, lane
            local need = true
            if inf and now - inf.at < 0.2 then
                if inf.kind then
                    local l = lanes[inf.lane]
                    if l and s.X >= 2 and s.Y >= 6 and math.abs(p.X + s.X * 0.5 - l.x) <= l.tol then
                        kind, lane = inf.kind, inf.lane
                        need = false
                    end
                elseif now - inf.at < 0.05 then
                    need = false
                end
            end
            if need then
                kind, lane = classify(inst, lanes)
                if kind and not shown(inst) then kind, lane = nil, nil end
                info[inst] = { kind = kind, lane = lane, at = now }
            end
            if kind then
                if kind == "head" then
                    heads[#heads + 1] = { inst = inst, lane = lane, p = p, s = s }
                    hset[inst] = true
                else
                    tails[#tails + 1] = { inst = inst, lane = lane, p = p, s = s }
                end
            end
        end
    end
    -- kalau ada induk-anak yang sama-sama lolos jadi head, ambil yang paling dalam saja
    local drop = {}
    for _, c in ipairs(heads) do
        local pr = c.inst.Parent
        while pr and pr ~= PlayerGui do
            if hset[pr] then drop[pr] = true end
            pr = pr.Parent
        end
    end
    local outHeads = {}
    for _, c in ipairs(heads) do
        if not drop[c.inst] then outHeads[#outHeads + 1] = c end
    end
    State.heads, State.tails = outHeads, tails
end

local function detectDifficulty()
    local groups = {}
    for d in pairs(textSet) do
        if d.Parent and #d.Text <= 24 and DIFF_NAMES[clean(d.Text)] then
            local p1 = d.Parent
            local p2 = p1.Parent
            for _, p in ipairs({ p1, p2 }) do
                if p then
                    groups[p] = groups[p] or {}
                    table.insert(groups[p], d)
                end
            end
        end
    end
    for _, list in pairs(groups) do
        if #list >= 3 then
            local counts = {}
            for _, d in ipairs(list) do
                local c = tostring(d.TextColor3)
                counts[c] = (counts[c] or 0) + 1
            end
            local odd, n = nil, 0
            for _, d in ipairs(list) do
                if counts[tostring(d.TextColor3)] == 1 then odd, n = d, n + 1 end
            end
            if n == 1 then return clean(odd.Text) end
        end
    end
    return nil
end

------------------------------------------------------------------
-- Dump untuk diagnosa (print + clipboard)
------------------------------------------------------------------
local function dump()
    local out = {}
    local function P(...)
        local t = {}
        for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end
        out[#out + 1] = table.concat(t, " ")
    end
    P("== versi == v19")
    P("== lanes ==", #State.lanes, State.laneSig)
    for _, l in ipairs(State.lanes) do
        P(l.key, l.btn:GetFullName(), math.floor(l.x), math.floor(l.y), math.floor(l.w))
    end
    P("== difficulty ==", State.difficulty, State.diffSrc)
    P("== kecepatan px/dtk ==", Core.speed and math.floor(Core.speed) or "?", "lebar note", Core.noteW and math.floor(Core.noteW) or "?",
      "dt", string.format("%.1fms", Core.dtAvg * 1000))
    P("== jarak terkecil ms ==", Core.info.spacingMs or "-", "spam", Core.info.streams, "hold terakhir ms", Core.info.holdMs or "-")
    local poolN, contN, sigN = 0, 0, 0
    for _ in pairs(State.pool) do poolN = poolN + 1 end
    for _ in pairs(State.containers) do contN = contN + 1 end
    for _ in pairs(State.noteSig) do sigN = sigN + 1 end
    P("== kolam ==", poolN, "kontainer", contN, "tanda note", sigN)
    for c in pairs(State.containers) do P("kontainer", c:GetFullName()) end
    for sgn in pairs(State.noteSig) do P("tanda", sgn) end
    P("== kandidat head ==", #State.heads)
    for i, c in ipairs(State.heads) do
        if i <= 20 then
            P(c.lane, c.inst.ClassName, c.inst:GetFullName(), math.floor(c.inst.AbsoluteSize.X), math.floor(c.inst.AbsoluteSize.Y))
        end
    end
    P("== kandidat tail (long note) ==", #State.tails)
    local tnow = os.clock()
    for i, c in ipairs(State.tails) do
        if i <= 24 then
            local p, s = c.inst.AbsolutePosition, c.inst.AbsoluteSize
            local inf = State.tailInfo[c.inst]
            local still = inf and string.format("diam %.1fs umur %.1fs", tnow - inf.geoLast, tnow - inf.born) or "-"
            P(c.lane, c.inst.ClassName, c.inst:GetFullName(), "w", math.floor(s.X), "h", math.floor(s.Y), "top", math.floor(p.Y),
              "transp", string.format("%.2f", c.inst.BackgroundTransparency), still)
        end
    end
    P("== nama ekor (nama, dilihat x, diterima?) == mode", State.strictTail and "ketat(HoldBar)" or "daftar-abaikan")
    do
        local names = {}
        for nm, rec in pairs(State.tailNames) do names[#names + 1] = { nm, rec } end
        table.sort(names, function(a, b) return a[2].seen > b[2].seen end)
        for i, e in ipairs(names) do
            if i <= 16 then P(e[1], e[2].seen, e[2].ok and "ekor" or "abaikan") end
        end
    end
    P("== stat ==", "tap", Core.stats.taps, "hold", Core.stats.holds, "skip", Core.stats.skip,
      "late", Core.stats.late, "forced", Core.stats.forced,
      "probed", Core.info.probed or 0, "lepas-ulang", State.healed, "diam", State.decor,
      "palsu", Core.stats.phantom, "hilang", Core.stats.vanished)
    P("== 12 hold terakhir (t-lalu, lane, ditahan ms, ujung-dari-lepas ms (+ = lepas lebih awal), jarak ke note berikutnya ms, panjang terukur) ==")
    local hnow = os.clock()
    for _, e in ipairs(Core.holdLog) do
        P(string.format("-%.2fs", hnow - e.t), "lane", e.lane, math.floor(e.held * 1000 + 0.5),
          e.endIn and string.format("%+.0f", e.endIn * 1000) or "-",
          e.gap and math.floor(e.gap * 1000 + 0.5) or "-", e.known and "ya" or "tidak")
    end
    P("== ekor saat hold ditekan (nama, lebar, tinggi, posisi bawah/atas relatif ke head px) ==")
    for _, h in ipairs(Core.holdSnaps) do
        P("lane", h.lane, "panjang", h.len and math.floor(h.len * 1000 + 0.5) or "?", h.snap)
    end
    P("== autopsi MISS / WRONG (terbaru terakhir). ev = tekan/lepas 1 dtk terakhir, note = status note di sekitar ==")
    P("hitungan", "MISS", State.judgeCount.MISS or 0, "WRONG", State.judgeCount.WRONG or 0)
    local anow = os.clock()
    for _, ap in ipairs(Core.autopsies) do
        local lanesStr = {}
        for i, v in pairs(ap.lanes) do lanesStr[#lanesStr + 1] = tostring(i) .. "=" .. v end
        P(string.format("-%.2fs", anow - ap.t), ap.kind, "lane:", table.concat(lanesStr, " "))
        local evs = {}
        for _, e in ipairs(ap.ev) do
            evs[#evs + 1] = string.format("%+.0f:%s%s%d", (e.t - ap.t) * 1000, e.type == "down" and "v" or "^", e.hold and "H" or "", e.lane)
        end
        P("  ev(ms rel. teks):", table.concat(evs, " "))
        for _, nn in ipairs(ap.notes) do
            P(string.format("  note lane %d  waktu hit %+.0f ms  %s  %s%s%s%s%s", nn.lane, ((nn.base or ap.t) - ap.t) * 1000, nn.why,
                nn.hold and "HOLD " or "", nn.stream and "spam " or "",
                nn.pressed and string.format("ditekan %+.0f ms ", (nn.pressed - ap.t) * 1000) or "TIDAK-DITEKAN ",
                nn.phantom and "PALSU " or "", nn.skipped and "DILEWATI" or ""))
        end
    end
    P("== lewat garis tanpa tekan (diagnosa deteksi) ==", "jumlah", State.wdCount)
    local wnow = os.clock()
    for _, e in ipairs(State.wdLog) do
        P(string.format("-%.2fs", wnow - e.t), "lane", e.lane, e.why, e.hold and "HOLD" or "", math.floor(e.w) .. "x" .. math.floor(e.h), tostring(e.name))
    end
    P("== per lane (tap, late, skip, trim ms) ==")
    for _, l in ipairs(State.lanes) do
        local t = Core.laneStats[l.index] or { taps = 0, late = 0, skip = 0 }
        P(l.key, t.taps, t.late, t.skip, Config.LaneOffsetMs[l.key] or 0)
    end
    P("== chord terpisah (split total", Core.stats.split, ") : ditekan / menunggu / sebab ==")
    local cnow = os.clock()
    for _, e in ipairs(Core.chordLog) do
        P(string.format("-%.2fs", cnow - e.t), e.got, e.wait, e.why)
    end
    P("== config ==", "profile", Config.Profile, "maxOffsetMs", Config.MaxOffsetMs, "allowMiss", Config.AllowMiss,
      "lateGraceMs", Config.LateGraceMs, "maxLateMs", Config.MaxLateMs, "minFirstEtaMs", Config.MinFirstEtaMs,
      "minHoldMs", Config.MinHoldMs, "shortBars", Core.info.shortBars or 0, "early40", Core.stats.early or 0, "holdLeaveMs", Config.HoldLeaveMs, "holdLeaveTightMs", Config.HoldLeaveTightMs, "maxEarlyMs", Config.MaxEarlyPressMs,
      "noteW", Core.noteW and math.floor(Core.noteW) or "?", "noteH", Core.noteH and math.floor(Core.noteH) or "?")
    P("== 24 tekan terakhir (t-lalu, lane, jenis, judge, offset ms, jarak ms, ukuran, dilihat dtk, telat ms, panjang hold ms, nama) ==")
    local lnow = os.clock()
    for _, e in ipairs(Core.log) do
        P(string.format("-%.2fs", lnow - e.t), "lane", e.lane, e.kind, e.judge or "-",
          e.off and string.format("%+.0f", e.off) or "-",
          (e.sp and e.sp < math.huge) and math.floor(e.sp * 1000 + 0.5) or "-",
          math.floor(e.w) .. "x" .. math.floor(e.h), string.format("%.2f", e.seen), string.format("%+.0f", e.late * 1000),
          e.len and math.floor(e.len * 1000 + 0.5) or "-", tostring(e.name))
    end
    local snap = {}
    for g in pairs(guiSet) do
        if g.Parent then snap[g] = g.AbsolutePosition.Y end
    end
    task.wait(0.3)
    local moving = {}
    for g, y0 in pairs(snap) do
        if g.Parent and g.Visible then
            local s = g.AbsoluteSize
            if math.abs(g.AbsolutePosition.Y - y0) > 6 and s.X < 160 and s.Y < 400 then moving[#moving + 1] = g end
        end
    end
    P("== GuiObject yang bergerak ==", #moving)
    for i, g in ipairs(moving) do
        if i <= 40 then
            P(g.ClassName, g:GetFullName(), math.floor(g.AbsoluteSize.X), math.floor(g.AbsoluteSize.Y))
        end
    end
    local s = table.concat(out, "\n")
    print(s)
    if setclipboard then pcall(setclipboard, s) end
    State.note = "dump -> console + clipboard"
end

------------------------------------------------------------------
-- Panel kontrol
------------------------------------------------------------------
local function buildPanel()
    panel = Instance.new("ScreenGui")
    panel.Name = "NyxAP"
    panel.ResetOnSpawn = false
    panel.DisplayOrder = 1000
    local ok = pcall(function() panel.Parent = (gethui and gethui()) or CoreGui end)
    if not ok or not panel.Parent then panel.Parent = PlayerGui end

    local W, HEAD, BODY_H = 224, 28, 282
    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(W, HEAD + BODY_H)
    frame.Position = UDim2.new(0, 10, 0.5, -(HEAD + BODY_H) / 2)
    frame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    frame.BackgroundTransparency = 0.1
    frame.BorderSizePixel = 0
    frame.ClipsDescendants = true
    frame.Parent = panel
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = frame

    local body = Instance.new("Frame")
    body.BackgroundTransparency = 1
    body.BorderSizePixel = 0
    body.Position = UDim2.fromOffset(0, HEAD)
    body.Size = UDim2.new(1, 0, 1, -HEAD)
    body.Parent = frame

    local function mkText(cls, text, x, y, w, h, size, parent)
        local o = Instance.new(cls)
        o.Position, o.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
        o.BackgroundTransparency = 1
        o.Text, o.TextSize = text, size or 12
        o.TextColor3 = Color3.fromRGB(235, 235, 240)
        o.Font = Enum.Font.GothamMedium
        o.Parent = parent or body
        return o
    end
    local function mkButton(text, x, y, w, h, cb, parent)
        local b = mkText("TextButton", text, x, y, w, h, 12, parent)
        b.BackgroundTransparency = 0
        b.BackgroundColor3 = Color3.fromRGB(44, 44, 54)
        b.AutoButtonColor = true
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = b
        b.Activated:Connect(cb)
        return b
    end

    local title = mkText("TextLabel", "Nyx AutoPlay  ::", 8, 4, W - 48, 20, 13, frame)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Active = true

    local bMin
    local function setMinimized(m)
        State.minimized = m
        body.Visible = not m
        frame.Size = UDim2.fromOffset(W, m and HEAD or (HEAD + BODY_H))
        if bMin then bMin.Text = m and "+" or "-" end
    end
    bMin = mkButton("-", W - 36, 3, 28, 22, function() setMinimized(not State.minimized) end, frame)
    bMin.TextSize = 16

    local bOn, bProf, bIn, bOff, bPx, bHold, bRel
    bOn = mkButton("", 8, 2, 100, 24, function()
        State.enabled = not State.enabled
        if not State.enabled then releaseAll() end
    end)
    bProf = mkButton("", 116, 2, 100, 24, function()
        local idx = 1
        for i, p in ipairs(PROFILE_LIST) do if p == Config.Profile then idx = i end end
        Config.Profile = PROFILE_LIST[idx % #PROFILE_LIST + 1]
    end)
    bIn = mkButton("", 8, 30, 100, 24, function()
        releaseAll()
        local order = { key = "click", click = "touch", touch = "key" }
        Config.InputMode = order[Config.InputMode] or "key"
    end)
    mkButton("Dump", 116, 30, 100, 24, function() task.spawn(dump) end)

    mkButton("telat -3", 8, 58, 66, 24, function() Config.LatencyMs = Config.LatencyMs - 3 end)
    bOff = mkText("TextLabel", "", 76, 58, 72, 24, 11)
    mkButton("awal +3", 150, 58, 66, 24, function() Config.LatencyMs = Config.LatencyMs + 3 end)

    mkButton("garis -2", 8, 86, 66, 24, function() Config.HitLineOffsetPx = Config.HitLineOffsetPx - 2 end)
    bPx = mkText("TextLabel", "", 76, 86, 72, 24, 11)
    mkButton("garis +2", 150, 86, 66, 24, function() Config.HitLineOffsetPx = Config.HitLineOffsetPx + 2 end)

    bHold = mkButton("", 8, 114, 100, 24, function()
        Config.HoldEnabled = not Config.HoldEnabled
    end)
    mkButton("Reset stat", 116, 114, 100, 24, function()
        for k in pairs(Core.stats) do Core.stats[k] = 0 end
    end)

    mkButton("sisa -5", 8, 142, 66, 24, function() Config.HoldLeaveMs = math.max(0, Config.HoldLeaveMs - 5) end)
    bRel = mkText("TextLabel", "", 76, 142, 72, 24, 11)
    mkButton("sisa +5", 150, 142, 66, 24, function() Config.HoldLeaveMs = math.min(120, Config.HoldLeaveMs + 5) end)

    local bTrimLane, bTrimVal
    State.trimSel = 1
    bTrimLane = mkButton("", 8, 170, 66, 24, function()
        local n = #State.lanes
        if n > 0 then State.trimSel = State.trimSel % n + 1 end
    end)
    bTrimVal = mkText("TextLabel", "", 76, 170, 72, 24, 11)
    mkButton("trim -2", 150, 170, 32, 24, function()
        local l = State.lanes[State.trimSel]
        if l then Config.LaneOffsetMs[l.key] = (Config.LaneOffsetMs[l.key] or 0) - 2 end
    end).TextSize = 9
    mkButton("+2", 184, 170, 32, 24, function()
        local l = State.lanes[State.trimSel]
        if l then Config.LaneOffsetMs[l.key] = (Config.LaneOffsetMs[l.key] or 0) + 2 end
    end).TextSize = 10

    local status = mkText("TextLabel", "", 8, 200, 208, 80, 10)
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.TextYAlignment = Enum.TextYAlignment.Top
    status.TextWrapped = true

    setMinimized(State.minimized)

    local dragging, dragStart, startPos
    title.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, i.Position, frame.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    conns[#conns + 1] = UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)

    task.spawn(function()
        while not State.dead do
            if State.minimized then
                title.Text = State.enabled and "Nyx AP  ON" or "Nyx AP  OFF"
            else
                title.Text = "Nyx AutoPlay  ::"
                bOn.Text = State.enabled and "ON" or "OFF"
                bOn.BackgroundColor3 = State.enabled and Color3.fromRGB(40, 110, 70) or Color3.fromRGB(120, 50, 50)
                bProf.Text = Config.Profile
                bIn.Text = "Input: " .. Config.InputMode
                bOff.Text = string.format("%+dms", Config.LatencyMs)
                bPx.Text = string.format("%+dpx", Config.HitLineOffsetPx)
                bRel.Text = string.format("%dms", Config.HoldLeaveMs)
                local tl = State.lanes[State.trimSel]
                if not tl then State.trimSel = 1; tl = State.lanes[1] end
                bTrimLane.Text = tl and ("lane " .. tl.key) or "lane -"
                bTrimVal.Text = tl and string.format("%+dms", Config.LaneOffsetMs[tl.key] or 0) or ""
                bHold.Text = Config.HoldEnabled and "Hold: ON" or "Hold: OFF"
                bHold.BackgroundColor3 = Config.HoldEnabled and Color3.fromRGB(44, 44, 54) or Color3.fromRGB(120, 50, 50)
                local ks = {}
                for _, l in ipairs(State.lanes) do ks[#ks + 1] = l.key end
                local keys = #ks > 0 and table.concat(ks, " ") or "-"
                local st = Core.stats
                local speedStr = Core.speed and tostring(math.floor(Core.speed + 0.5)) or "?"
                local gapStr = Core.info.spacingMs and (tostring(Core.info.spacingMs) .. "ms") or "-"
                local holdStr = Core.info.holdMs and (tostring(Core.info.holdMs) .. "ms") or "-"
                local dn = {}
                for _, l in ipairs(State.lanes) do
                    if State.pressed[l.index] then dn[#dn + 1] = l.key end
                end
                local downStr = #dn > 0 and table.concat(dn, "") or "-"
                status.Text = string.format(
                    "lane: %s | diff: %s (%s)\nnps %.1f  fokus %.2f  tap %d  hold %d\nP%d G%d g%d ok%d miss%d skip%d late%d\nv %s px/s  jarak %s  hold %s\nhead %d  tail %d  spam %d  diam %d\nturun: %s  palsu %d  paksa %d  split %d  MISS %d  WRONG %d%s",
                    keys, State.difficulty, State.diffSrc, Human.density(os.clock()), Human.focus, st.taps, st.holds,
                    st.perfect, st.great, st.good, st.ok, st.miss, st.skip, st.late,
                    speedStr, gapStr, holdStr,
                    #State.heads, #State.tails, Core.info.streams, State.decor, downStr,
                    st.phantom, st.forced, st.split, (State.judgeCount.MISS or 0), (State.judgeCount.WRONG or 0),
                    State.note and ("\n" .. State.note) or "")
            end
            task.wait(0.3)
        end
    end)
end

------------------------------------------------------------------
-- Loop utama
------------------------------------------------------------------
-- pantau teks MISS / WRONG dari game; tiap kemunculan baru memicu autopsi (apa yang dilakukan skrip 1 detik terakhir)
local function watchJudge(now)
    if now - State.lastJudgeScan < 0.08 then return end
    State.lastJudgeScan = now
    for d in pairs(textSet) do
        if d.Parent and #d.Text <= 12 then
            local txt
            if d.Visible and d.TextTransparency < 0.6 then
                txt = clean(d.Text):upper()
                if txt ~= "MISS" and txt ~= "WRONG" then txt = nil end
                if txt and not shown(d) then txt = nil end
                if txt then
                    local sg = d:FindFirstAncestorWhichIsA("ScreenGui")
                    local low = sg and sg.Name:lower() or ""
                    for _, pat in ipairs(Config.JudgeIgnoreGui or {}) do
                        if low:find(pat, 1, true) then txt = nil; break end
                    end
                end
            end
            if txt then
                if State.judgeSeen[d] ~= txt then
                    State.judgeSeen[d] = txt
                    State.judgeCount[txt] = (State.judgeCount[txt] or 0) + 1
                    Core.autopsy(txt, now)
                end
            else
                State.judgeSeen[d] = nil
            end
        end
    end
end

-- apakah objek tipis ini ekor long note asli (bukan percikan / sinar / vignette)?
local function tailOK(name)
    local rec = State.tailNames[name]
    if not rec then rec = { seen = 0, ok = false }; State.tailNames[name] = rec end
    rec.seen = rec.seen + 1
    local ok
    if Config.TailNames and Config.TailNames[name] then
        ok = true
        State.strictTail = true
    else
        local low = tostring(name):lower()
        ok = not State.strictTail
        if ok and Config.TailIgnore then
            for _, pat in ipairs(Config.TailIgnore) do
                if low:find(pat, 1, true) then ok = false; break end
            end
        end
    end
    rec.ok = ok
    return ok
end

local function stepFrame(dt)
    local now = os.clock()
    local lanes = State.lanes
    if not State.enabled or #lanes == 0 then
        if next(Core.notes) or next(Core.lanes) or next(State.pressed) then releaseAll() end
        return
    end

    watchJudge(now)
    flushPending()
    sweepContainers(now)
    collectCandidates(now)

    local hitY, obs, tails = {}, {}, {}
    for i, l in ipairs(lanes) do hitY[i] = l.y + Config.HitLineOffsetPx end

    for _, c in ipairs(State.heads) do
        local inst = c.inst
        if inst.Parent and inst.Visible then
            local p, s = c.p, c.s
            local cy = p.Y + s.Y * 0.5
            local l = lanes[c.lane]
            if l and cy > hitY[c.lane] - 1600 and cy < hitY[c.lane] + l.w * 1.5 then
                obs[#obs + 1] = { key = inst, lane = c.lane, y = cy, h = s.Y, w = s.X, name = inst.Name }
            end
        end
    end

    local decor = 0
    if Config.HoldEnabled then
        local info = State.tailInfo
        for _, c in ipairs(State.tails) do
            local inst = c.inst
            if inst.Parent and inst.Visible and tailOK(inst.Name) then
                local p, s = c.p, c.s
                local l = lanes[c.lane]
                if l and s.Y > 0 and p.Y < hitY[c.lane] + l.w * 1.5 and p.Y + s.Y > hitY[c.lane] - 3000 then
                    local inf = info[inst]
                    if not inf then
                        inf = { y = p.Y, h = s.Y, born = now, geoLast = now }
                        info[inst] = inf
                    elseif math.abs(p.Y - inf.y) > 1.5 or math.abs(s.Y - inf.h) > 1.5 then
                        inf.y, inf.h, inf.geoLast = p.Y, s.Y, now
                    end
                    if now - inf.geoLast >= Config.TailMoveSec then decor = decor + 1 end
                    tails[#tails + 1] = { lane = c.lane, top = p.Y, bottom = p.Y + s.Y, w = s.X,
                                          born = inf.born, geoLast = inf.geoLast, name = inst.Name }
                end
            end
        end
    end
    State.decor = decor

    if Config.InputMode == "key" then
        for i, l in ipairs(lanes) do
            if not State.pressed[i] and now - (State.releasedAt[i] or -10) > Config.HealAfterMs / 1000 then
                local ok, down = pcall(UserInputService.IsKeyDown, UserInputService, l.keyCode)
                if ok and down then
                    pcall(function() VIM:SendKeyEvent(false, l.keyCode, false, game) end)
                    Core.deferLane(i, now)
                    State.healed = State.healed + 1
                end
            end
        end
    end

    local events = Core.update(obs, tails, hitY, lanes, now, dt, State.difficulty)

    -- watchdog: head yang sudah lewat garis hit (>25 px) tanpa pernah ditekan -> catat alasannya
    for _, o in ipairs(obs) do
        local hy = hitY[o.lane]
        if hy then
            if o.y < hy - 60 then
                State.wd[o.key] = nil
            elseif o.y > hy + 25 and not State.wd[o.key] then
                State.wd[o.key] = true
                local n = Core.notes[o.key]
                if not (n and n.pressedAt) then
                    local why
                    if not n then
                        if Core.noteW and o.w < Core.noteW * 1.6 then why = "tak-dilacak" end
                    elseif (n.y - (n.y0 or n.y)) >= 40 then
                        if n.phantom then why = "palsu"
                        elseif n.skipped then why = "dilewati"
                        elseif not n.judge then why = string.format("tak-dinilai moving=%s", tostring(n.moving and true or false))
                        elseif not n.fireAt then why = "tak-dijadwalkan"
                        else why = string.format("terjadwal-belum-ditekan fire=%+.0fms", (n.fireAt - now) * 1000) end
                    end
                    if why then
                        State.wdCount = State.wdCount + 1
                        local wl = State.wdLog
                        wl[#wl + 1] = { t = now, lane = o.lane, why = why, hold = n and n.isHold, w = o.w, h = o.h, name = o.name }
                        while #wl > 16 do table.remove(wl, 1) end
                    end
                end
            end
        end
    end
    for _, e in ipairs(events) do
        local l = lanes[e.lane]
        if l then
            if e.type == "down" then sendDown(l) else sendUp(l) end
        end
    end

    -- note yang sudah terbukti bergerak: catat induk & bentuknya supaya note berikutnya (objek didaur ulang) langsung ketahuan
    for inst, n in pairs(Core.notes) do
        if n.moving and not n.contRec then
            n.contRec = true
            local p = inst.Parent
            if p and p ~= PlayerGui then State.containers[p] = true end
            State.noteSig[inst.ClassName .. ":" .. inst.Name] = true
            if not State.noteRoot and Config.NoteNames and Config.NoteNames[inst.Name] then
                local sg = inst:FindFirstAncestorWhichIsA("ScreenGui")
                if sg then State.noteRoot = sg end
            end
        end
    end

    for i, l in pairs(State.pressed) do
        local at = State.pressedAt[i]
        if at and now - at > Config.HoldMaxSec + 0.5 then
            sendUp(l)
            State.note = "lepas paksa " .. l.key
        end
    end
end

conns[#conns + 1] = RunService.Heartbeat:Connect(function(dt)
    if State.dead then return end
    local ok, err = pcall(stepFrame, dt)
    if not ok then
        pcall(releaseAll)
        State.note = "err: " .. tostring(err):sub(1, 60)
        State.errs = (State.errs or 0) + 1
        if State.errs <= 3 then warn("[NyxAP] " .. tostring(err)) end
    end
end)

task.spawn(function()
    while not State.dead do pcall(rescanLanes); task.wait(0.5) end
end)
task.spawn(function()
    while not State.dead do pcall(refreshLaneCands); task.wait(Config.ScanInterval) end
end)
task.spawn(function()
    while not State.dead do
        if Config.Difficulty ~= "Auto" then
            State.difficulty, State.diffSrc = Config.Difficulty, "manual"
        else
            local ok, d = pcall(detectDifficulty)
            if ok and d then State.difficulty, State.diffSrc = d, "auto" end
        end
        task.wait(2.5)
    end
end)

genv.__NYX_AUTOPLAY = function()
    State.dead = true
    pcall(releaseAll)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    if panel then pcall(function() panel:Destroy() end) end
end

buildPanel()
print("[NyxAP] v19 siap. Bar tetangga di tumpukan note pendek tidak lagi dibaca jadi hold. Tekan Dump setelah beberapa miss dan kirim hasilnya.")
