--[[
  Studio Rhythm AutoPlay v5  --  Roblox (Luau), jalan di executor
  Mode 2/3/4/5-Key (tombol X C V B N) terdeteksi otomatis, tingkat kesulitan ikut pilihan.

  Yang baru di v5 (note pendek masih miss, long note rapat dengan note lain kelewat, tekan sendiri tanpa note):
    - MISS NOTE PENDEK: humanizer dulu bisa menaruh tekan di +-90..117 ms (tier good/ok) dan sengaja miss. Itu
      tebakan jendela hit, kalau jendela asli game lebih sempit hasilnya miss betulan. Sekarang simpangan dibatasi
      Config.MaxOffsetMs (55) dan miss sengaja mati (Config.AllowMiss = false). Mau tes murni? Profile "Perfect".
    - LONG NOTE PENDEK: syarat panjang tail dulu >= 1.2x tinggi head, jadi long note pendek dianggap tap dan
      dilepas setelah 48 ms. Sekarang cukup 0.5x tinggi head, dan keputusan hold terus dicek sampai detik tekan
      (dulu dikunci begitu head dekat garis, jadi head yang telat kebaca selalu jadi tap).
    - LONG NOTE RAPAT: jarak ke note sesudah long note dihitung dari UJUNG long note (bukan dari awalnya), jadi
      note setelahnya dikenali sebagai spam dan offsetnya dijepit. Long note dilepas lebih awal paling banyak
      Config.HoldEarlyMaxMs (35) untuk memberi ruang tekan berikutnya; tidak lagi dipotong sembarangan.
      Jeda lepas -> tekan dipendekkan (ReleaseGapMs 12 -> 6, tanpa tambahan 1 frame).
    - TEKAN SENDIRI: (1) note yang jatuh di dalam jendela long note di lane yang sama (ujung/cap long note, objek
      ganda) dibuang sebagai note palsu; (2) deteksi objek kembar lebih longgar (selisih Y setengah tinggi, pakai
      posisi perkiraan); (3) note yang hilang dari UI saat masih jauh dari garis (lagu berhenti / pause / objek
      dihapus) dibatalkan, tidak ditekan lagi dari posisi perkiraan; (4) filter tinggi note ikut dipelajari;
      (5) pelepas-ulang tombol nyangkut baru jalan 90 ms setelah skrip melepas, supaya tidak salah deteksi dan
      menunda tekan berikutnya satu frame.
    - SCAN RINGAN: scan kandidat note dipecah per frame (maks ~2.5 ms/frame), jadi tidak ada hitch tiap 0.12 dtk.
    - DUMP: ada log 24 tekan terakhir (lane, jenis, judge, offset, jarak, ukuran, nama objek) untuk mencari sumber
      tekan sendiri kalau masih ada.

  Yang baru di v4 (perbaikan dari video: tiap lane cuma kena sekali lalu miss terus, tombol nyangkut):
    - PENYEBAB UTAMA: garis panduan lane (garis putih tipis, tinggi, DIAM, dari atas layar sampai tombol) dulu
      dibaca sebagai ekor long note. Setelah menahan long note, "ekor" palsu itu bikin tombol tidak pernah dilepas
      (sampai 20 dtk), jadi semua note berikutnya di lane itu miss. Sekarang ekor harus HIDUP (bergerak / berubah
      bentuk / baru muncul gara-gara ditekan); objek diam dibuang.
    - Batas keras lama tahan: long note yang panjangnya sudah terukur dilepas paling lambat ujung tail + 350 ms.
      Tail yang panjangnya belum kelihatan dibatasi HoldMaxSec (12 dtk), dan dipersempit begitu ujungnya terlihat turun.
    - Rantai tail dimulai dari potongan paling bawah dan disambung ketat, jadi tail note berikutnya tidak ikut terhitung.
    - Jadwal: tekan tidak pernah digeser lebih dari 50 ms lebih awal; kalau long note bentrok dengan note berikutnya di
      lane yang sama, long note dipotong (dilepas lebih awal), bukan ditekan kepagian.
    - Tombol nyangkut di sisi game (IsKeyDown masih true padahal skrip sudah lepas) otomatis dilepas lagi.
    - Cadangan (Config.ReactiveHold, default mati): tap yang memunculkan beam turun dianggap hold.
    - Panel + Dump: tampil lane yang sedang ditekan, jumlah objek diam yang dibuang, umur/gerak tiap tail.

  Yang baru di v3:
    - DETEKSI NOTE: note harus terbukti BERGERAK turun (objek diam / partikel / bayangan tidak ditekan),
      ukuran note dipelajari otomatis, GuiObject kembar dibuang.
    - KECEPATAN NOTE: dihitung per note pakai regresi linear (bukan selisih 2 frame), lalu median global.
      Kalau scroll speed berubah di tengah lagu, otomatis menyesuaikan.
    - PANJANG NOTE: ujung tail dilacak tiap frame sampai tepat di garis hit; tail yang terpotong di atas layar
      tetap ditahan sampai habis. Long note TANPA gauss / jitter: tekan tepat waktu, lepas tepat di ujung.
    - JARAK ANTAR NOTE: jarak ke note tetangga diukur per lane. Yang rapat (< 160 ms) dianggap SPAM: tahan tombol
      sependek mungkin, tidak pernah miss sengaja, jadwal tekan disebar rata (maju-mundur) supaya tidak telat menumpuk.
    - Panel: status kecepatan / jarak terkecil / panjang hold terakhir, tombol "lepas -5/+5" untuk geser waktu lepas
      long note, tombol minimize (-/+) tetap ada.

  Cara pakai:
    1. Masuk map, ambil gitar, mulai lagu.
    2. Execute skrip ini. Panel kecil muncul (bisa digeser dari judulnya, tombol "-" untuk minimize).
    3. Kalau tap tidak masuk, ganti tombol "Input" (key -> click -> touch).
       Catatan: mode "click" cuma satu jari, jadi chord / long note bareng lebih bagus pakai key atau touch.
    4. Kalau sering GREAT padahal maunya PERFECT, geser pakai "awal +3" / "telat -3".
       Kalau notenya kena terlalu cepat/lambat secara posisi, geser pakai "garis -2 / +2".
    5. Long note terlepas kurang/lebih dari ujung: geser pakai "lepas -5 / +5" (negatif = lepas lebih awal).
    6. Kalau long note masih cuma ke-tap (hold = 0 di panel) atau note tidak terdeteksi,
       tekan "Dump" lalu kirim hasilnya (juga masuk clipboard).
    7. Baris "diam N" di panel = jumlah objek tinggi-tipis yang diam dan dibuang (garis panduan lane), "turun: XV" =
       tombol yang sedang ditekan skrip, "lepas-ulang" = berapa kali tombol nyangkut di sisi game dilepas paksa.
       Kalau long note tidak pernah kebaca sebelum ditekan, set Config.ReactiveHold = true.
       Catatan: tombol X C V B N yang kamu tekan sendiri saat autoplay jalan akan ikut dilepas oleh skrip.
]]

------------------------------------------------------------------
-- CONFIG
------------------------------------------------------------------
local Config = {
    Enabled         = true,
    Profile         = "Pro",      -- "Legit" | "Pro" | "Perfect" | "Random" | "Custom"
    Difficulty      = "Auto",     -- "Auto" (baca dari game) | "Baby" | "Easy" | "Medium" | "Natural" | "More"
    InputMode       = "key",      -- "key" | "click" | "touch"
    LatencyMs       = 0,          -- positif = tekan lebih awal (kompensasi delay input / ping)
    HitLineOffsetPx = 0,          -- geser garis hit ke bawah (+) / atas (-)

    -- Lebar jendela judgement dalam ms (tebakan awal, sesuaikan kalau perlu)
    Windows = { perfect = 30, great = 60, good = 90, ok = 130 },

    -- Bobot untuk profile "Custom" (bebas, tidak harus total 100)
    Custom = { perfect = 50, great = 30, good = 14, ok = 4, miss = 2 },

    PerfectJitterMs = 2.5,        -- simpangan timing untuk profile Perfect (ms)
    MaxOffsetMs     = 55,         -- simpangan tekan dari waktu tepat tidak pernah lebih dari ini (jendela hit asli game belum pasti)
    AllowMiss       = false,      -- true = profile boleh sengaja miss; false = tier "miss" dimatikan

    -- Note pendek / spam
    MaxTapsPerSec  = 0,           -- 0 = tanpa batas (profile Perfect selalu tanpa batas)
    MinLaneGapMs   = 30,          -- jeda minimum antar tekan di lane yang sama (otomatis naik kalau FPS rendah)
    StreamSpacingMs = 160,        -- jarak antar note di lane yang sama di bawah ini = spam
    TapHoldMs      = { 48, 8 },   -- lama tombol ditahan untuk note pendek: rata-rata, simpangan (ms)
    MinTapHoldMs   = 20,          -- batas bawah lama tahan
    ReleaseGapMs   = 6,           -- jeda lepas -> tekan berikutnya di lane yang sama
    LateGraceMs    = 90,          -- note yang telat terbaca masih ditekan kalau belum lewat segini
    MinFirstEtaMs  = 100,         -- objek yang pertama kali terlihat sudah dekat garis dianggap bayangan, diabaikan

    -- Long note
    HoldEnabled    = true,
    HoldReleaseMs  = 15,          -- waktu lepas long note relatif ke ujung tail: negatif = lebih awal, positif = lebih telat
    HoldLostMs     = 350,         -- tail panjang aslinya tidak diketahui & tidak terbaca selama ini -> lepas
    HoldMaxSec     = 12,          -- pengaman: lepas paksa kalau ditahan selama ini (panjang tail belum diketahui)
    HoldSlackMs    = 350,         -- panjang sudah terukur: lepas paling lambat ujung tail + ini, apa pun yang terbaca
    TailMoveSec    = 0.35,        -- tail dianggap hidup kalau bentuk/posisinya berubah dalam jendela ini
    MaxEarlyPressMs = 50,         -- jadwal tekan tidak boleh digeser lebih awal dari ini oleh penyebaran spam
    ReactiveHold   = false,       -- cadangan: tap yang memunculkan beam turun di lane -> jadi hold (nyalakan kalau long note tidak terbaca sebelum ditekan)
    ReactiveProbeMs = 110,        -- tap tunggal ditahan segini lama untuk mengintip beam (hanya kalau jarak note lega)
    HoldEarlyMaxMs = 35,          -- long note boleh dilepas paling awal segini sebelum ujung kalau note berikutnya di lane yang sama rapat
    HoldMinTailFrac = 0.5,        -- panjang tail minimum (x tinggi head) supaya dianggap long note; kecil = long note pendek ikut terbaca
    CapAfterMs     = 25,          -- note yang jatuh di dalam jendela long note sampai segini setelah ujungnya = ujung/objek ganda, dibuang

    -- Note yang hilang dari UI
    MaxUnseenMs    = 250,         -- note tidak terlihat selama ini...
    VanishFarEtaMs = 350,         -- ...dan terakhir terlihat masih sejauh ini dari garis -> dibatalkan (bukan ditekan dari perkiraan)
    HealAfterMs    = 90,          -- tombol "nyangkut" baru dilepas-ulang kalau masih terbaca turun segini lama setelah skrip melepas

    -- Deteksi
    ScanInterval   = 0.12,        -- detik, interval scan penuh kandidat note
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
    focus = 0.9,      -- 1 = fokus penuh; turun saat "lapse", pulih pelan
    bias = 0,         -- kecenderungan telat/awal (ms), berubah pelan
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
        return clamp(gauss(0, Config.PerfectJitterMs), -6, 6)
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
    lanes = {},       -- status tombol per lane: down, downAt, lastDown, upAt, releaseAt, hold, ...
    history = {},
    speed = nil,      -- kecepatan jatuh note (px/detik): median dari note yang sudah terukur
    speedHist = {},
    noteW = nil,      -- lebar note yang sudah terbukti bergerak (untuk menyaring objek aneh)
    noteH = nil,      -- tinggi note yang sudah terbukti bergerak
    log = {},         -- 24 tekan terakhir (untuk Dump)
    dtAvg = 1 / 60,
    info = { holdMs = nil, spacingMs = nil, streams = 0 },
    stats = { perfect = 0, great = 0, good = 0, ok = 0, miss = 0, taps = 0, holds = 0, skip = 0, phantom = 0, vanished = 0 },
}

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
-- kecepatan (px/detik) dari sampel dalam jendela `win` detik terakhir; nil kalau sampel kurang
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
    if span < 0.05 then return nil end
    local sx, sy, sxx, sxy = 0, 0, 0, 0
    for i = i0, cnt do
        local x, y = ts[i] - tc, ys[i]
        sx, sy, sxx, sxy = sx + x, sy + y, sxx + x * x, sxy + x * y
    end
    local den = m * sxx - sx * sx
    if den < 1e-9 then return nil end
    return (m * sxy - sx * sy) / den, span
end

-- Kecepatan global = kelompok (klaster) kecepatan yang paling dominan di riwayat. Partikel / efek yang lambat
-- tidak bisa "mengunci" estimasi, karena note asli jauh lebih banyak. Sampel terbaru bobotnya 2x supaya
-- perubahan scroll speed di tengah lagu cepat terikuti.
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

-- kecepatan yang dipakai untuk menghitung ETA note ini
function Core.pickSpeed(n, now, hy)
    local g = Core.speed
    local vn0 = noteVelocity(n, now, 0.3)
    local ref = g or vn0
    if not ref or ref < 40 then return nil end
    local ey = n.y + ref * (now - n.t)
    local eta = (hy - ey) / ref
    local win = clamp(eta * 0.6, 0.15, 0.4)            -- makin dekat garis, makin pendek jendelanya
    local vn, span = noteVelocity(n, now, win)
    if vn and span >= 0.1 and vn > 40 then
        if g then
            local dev = math.abs(vn - g) / g
            if dev < 0.06 then return g * 0.7 + vn * 0.3 end   -- sama dengan global: pakai yang stabil
            if span >= 0.2 then return vn end                   -- beda jauh: percaya ukuran note sendiri
            return g
        end
        return vn
    end
    return g
end

------------------------------------------------------------------
-- Deteksi PANJANG: ujung tail yang tersambung dari garis hit ke atas
------------------------------------------------------------------
-- pieces: { {top=, bottom=, w=, born=, geoLast=}, ... }  hy: posisi garis hit.
-- Tail HIDUP = bergerak / berubah bentuk baru-baru ini, atau baru muncul / berubah bentuk saat tombol ditekan
-- (beam long note). Objek tinggi-tipis yang diam sejak sebelum ditekan (garis panduan lane, dekorasi) BUKAN tail.
local function tailAlive(t, now, downAt)
    if not t.geoLast then return true end                          -- tanpa info dari adapter: anggap hidup
    if now - t.geoLast < Config.TailMoveSec then return true end   -- sedang bergerak / berubah
    if downAt then
        if (t.born or t.geoLast) >= downAt - 0.35 then return true end
        if t.geoLast >= downAt - 0.35 then return true end
    end
    return false
end

-- Return Y ujung tail yang tersambung dari garis hit ke atas, atau nil kalau tidak ada.
-- Potongan paling BAWAH (beam yang menempel di garis hit) jadi pangkal rantai; sambungan ke atas rapat saja,
-- supaya tail note berikutnya yang kebetulan dekat tidak ikut terhitung.
local function chainTop(pieces, hy, lane, now, downAt)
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
            if p ~= base and p.bottom >= cur - tight and p.top < cur - 1 and tailAlive(p, now, downAt) then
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
    -- 1) rekam kecepatan ke riwayat global (sekali per objek, sebelum validasi supaya riwayat tidak terkunci)
    if not n.vRec and now - n.t0 >= 0.35 then
        local vl, span = noteVelocity(n, now, 0.4)
        if vl and span >= 0.25 and vl > 40 then
            n.vRec = true
            Core.recordSpeed(vl)
        end
    end

    -- 2) harus terbukti bergerak turun dengan kecepatan masuk akal (membuang objek diam / partikel)
    if not n.moving then
        local vm, span = noteVelocity(n, now, 0.4)
        if not vm or span < 0.06 then return end
        local g = Core.speed
        if vm >= math.max(40, (g or 0) * 0.5) and (not g or vm <= g * 3) then
            n.moving = true
            Core.noteW = Core.noteW and (Core.noteW * 0.9 + n.w * 0.1) or n.w
            Core.noteH = Core.noteH and (Core.noteH * 0.9 + n.h * 0.1) or n.h
        else
            return
        end
    end
    -- 3) ukuran harus mirip note yang sudah terbukti (note boleh membesar saat muncul, jadi hanya ditunda)
    if Core.noteW and (n.w < Core.noteW * 0.45 or n.w > Core.noteW * 2.2) then return end
    -- potongan beam long note pendek yang bentuknya kotak ikut terbaca "head": tingginya beda dari head asli
    if Core.noteH and (n.h < Core.noteH * 0.5 or n.h > Core.noteH * 2.2) then return end

    local v = Core.pickSpeed(n, now, hy)
    if not v or v < 40 then return end
    local ey = n.y + v * (now - n.t)      -- perkiraan posisi sekarang (tetap jalan walau note sesaat tidak terbaca)
    local eta = (hy - ey) / v             -- detik sampai kena garis
    if eta > 6 then return end
    if n.lastSeen >= now - 1e-6 then n.etaSeen = eta end   -- eta terakhir saat objeknya masih terlihat (untuk membatalkan note yang lenyap)

    -- 4) long note: cari tail yang menempel di atas head. Keputusan terus dicek sampai note ditekan (dulu dikunci
    -- begitu head dekat garis, jadi head yang telat kebaca selalu jadi tap). Begitu dekat garis dan sudah terbukti hold,
    -- panjangnya dikunci supaya objek lain yang lewat dekat garis tidak merusak ukuran. Tail yang dihitung harus
    -- HIDUP (turun bersama head); garis panduan yang diam bukan ekor.
    if Config.HoldEnabled and not n.done then
        local near = (hy - ey) <= math.max(lane.w * 1.1, 60)
        if not (n.isHold and near) then
            local tolB = near and math.max(n.h * 0.6, 10) or math.max(n.h * 0.9, 12)
            local minLen = math.max(n.h * Config.HoldMinTailFrac, 10)
            local best
            for _, t in ipairs(laneTails or {}) do
                if (not t.geoLast or now - t.geoLast < Config.TailMoveSec)
                   and math.abs(t.bottom - ey) <= tolB
                   and t.top < ey - minLen
                   and t.w <= math.max(n.w * 1.15, 8) then
                    if not best or t.top < best.top then best = t end
                end
            end
            if best then
                n.isHold, n.holdLen = true, ey - best.top
                if not n.tailRef then n.tailRef = { top = best.top, y = ey } end
                -- ujung tail tidak ikut turun padahal head sudah turun = tail terpotong di atas layar, panjang asli belum kelihatan
                if ey - n.tailRef.y > 30 and math.abs(best.top - n.tailRef.top) < 2 then n.tailClipped = true end
            end
        end
    end

    if not n.judge then
        if not n.firstChecked then
            n.firstChecked = true
            if eta < Config.MinFirstEtaMs / 1000 then   -- muncul tepat di dekat garis: bayangan / sisa objek
                n.skipped = true
                return
            end
        end
        if eta < -Config.LateGraceMs / 1000 then
            n.skipped = true
            Core.stats.skip = Core.stats.skip + 1
            return
        end
        n.judge = Human.pickJudge(now, difficulty)
        n.off = Human.sampleOffsetMs(n.judge)
        n.willMiss = (n.off == nil)
        Core.stats[n.judge] = Core.stats[n.judge] + 1
        Human.noteSeen(now)
    end

    n.v = v
    n.baseAt = now + eta                                   -- waktu tepat note (tanpa offset)
    -- long note: tanpa offset / gauss sama sekali, tekan tepat waktu
    n.rawAt = n.baseAt + (n.isHold and 0 or (n.off or 0)) / 1000 - Config.LatencyMs / 1000
    if n.isHold then
        if n.tailClipped then n.endTrue = nil else n.endTrue = n.baseAt + math.min(n.holdLen / v, 12) end
    end
end

------------------------------------------------------------------
-- Deteksi JARAK antar note + jadwal tekan per lane
------------------------------------------------------------------
-- Tiap lane: urutkan note, ukur jarak ke tetangga, batasi offset supaya tekanan tidak "tertukar" ke note sebelah,
-- lalu atur jadwal maju-mundur supaya deretan rapat (spam) tersebar rata, bukan menumpuk telat di belakang.
function Core.schedule(now)
    local byLane = {}
    for _, n in pairs(Core.notes) do
        if n.rawAt and n.baseAt and not n.done and not n.skipped then
            local L = byLane[n.lane]
            if not L then L = {}; byLane[n.lane] = L end
            L[#L + 1] = n
        end
    end
    local gMin = math.max(Config.MinLaneGapMs / 1000, Core.dtAvg * 1.9)
    local minSp, streams = nil, 0

    -- 1) buang note palsu, ukur jarak, hitung waktu keinginan (d) per note
    local laneIdx = {}
    for i in pairs(byLane) do laneIdx[#laneIdx + 1] = i end
    for _, i in ipairs(laneIdx) do
        local list = byLane[i]
        table.sort(list, function(a, b) return a.baseAt < b.baseAt end)
        local ls = Core.lanes[i]

        -- Note yang jatuh DI DALAM jendela long note di lane yang sama tidak mungkin ditekan (tombol sedang turun):
        -- itu ujung/cap long note atau objek ganda. Dibuang supaya tidak memotong hold atau menekan tombol sendiri.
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
                else
                    keep[#keep + 1] = n
                end
            end
            list = keep
            byLane[i] = keep
        end

        -- jarak antar note dihitung dari UJUNG long note (waktu lepas), bukan dari awalnya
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
                local m = sp * 400                      -- ms: maksimal 40% dari jarak ke note tetangga
                off = clamp(off, -m, m)
            end
            n.d = n.baseAt + off / 1000 - Config.LatencyMs / 1000
        end
    end
    Core.info.spacingMs = minSp and math.floor(minSp * 1000 + 0.5) or nil
    Core.info.streams = streams

    -- 2) chord: Perfect ditekan bareng, profile lain jari kedua sedikit tertinggal
    for i, list in pairs(byLane) do
        for _, n in ipairs(list) do
            local at = n.d
            for j, other in pairs(byLane) do
                if j ~= i then
                    for _, m in ipairs(other) do
                        if math.abs(m.d - n.d) < 0.012 then
                            if Config.Profile == "Perfect" or n.isHold or m.isHold then
                                at = math.min(at, m.d)
                            elseif j < i then
                                at = at + (n.spread or 0.004)
                            end
                        end
                    end
                end
            end
            n.d2 = at
        end
    end

    -- 3) per lane: maju (tunda kalau terlalu rapat) + mundur (tarik awal), lalu rata-rata
    for i, list in pairs(byLane) do
        local ls = Core.lanes[i]
        local lo = -math.huge
        if ls then
            lo = ls.lastDown + gMin
            if ls.down then lo = math.max(lo, (ls.releaseAt or now) + Config.ReleaseGapMs / 1000) end
        end
        -- note yang sengaja miss (dan bukan spam / long note) tidak memakai lane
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
                    -- hold boleh dilepas HoldEarlyMaxMs lebih awal supaya note berikutnya di lane ini tidak telat
                    local full = (n.endTrue - n.baseAt) - Config.HoldEarlyMaxMs / 1000 + Config.ReleaseGapMs / 1000
                    -- hanya sisihkan waktu selama hold muat sebelum note berikutnya; kalau bentrok, tekannya tetap tepat waktu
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
                -- penyebaran spam tidak boleh menarik tekan terlalu awal dari waktu keinginan
                if t < sched[k].d2 - early then t = sched[k].d2 - early end
                local floor = (k == 1) and lo or (prev + occ[k - 1])
                if t < floor then t = floor end
                sched[k].fireAt = t
                prev = t
            end
        end
    end
end

-- waktu tekan terjadwal note berikutnya di lane yang sama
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

-- waktu keinginan (sebelum dorongan jeda lane) note berikutnya di lane ini setelah waktu t; dipakai untuk
-- melepas hold sedikit lebih awal kalau ada note rapat sesudahnya. Pakai d2, bukan fireAt, supaya tidak berputar
-- (fireAt sendiri bergantung pada waktu lepas hold).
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

-- Pantau long note yang sedang ditahan: ujung tail asli (diukur tiap frame) menentukan kapan dilepas.
-- Tail yang panjangnya sudah terukur sebelum ditekan hanya boleh dikoreksi sedikit, dan ada batas keras
-- (ujung terukur + HoldSlackMs): tail palsu / rantai yang salah tidak bisa menahan tombol sampai berdetik-detik.
function Core.trackHold(ls, hy, lane, laneTails, now)
    if not hy or not lane then return end
    local g = Core.speed
    local top = chainTop(laneTails or {}, hy, lane, now, ls.downAt)
    if top then
        ls.chainSeen, ls.lostSince = true, nil
        local th = ls.topHist
        th[#th + 1] = { now, top }
        while #th > 40 or (th[1] and now - th[1][1] > 0.45) do table.remove(th, 1) end
        -- ujung yang sudah diukur ikut turun sebelum ditekan harus ikut turun juga saat ditahan; kalau diam, itu bukan beam
        local topStatic = #th >= 3 and (th[#th][1] - th[1][1]) >= 0.25 and math.abs(th[#th][2] - th[1][2]) < 2
        -- kecepatan ujung tail sendiri (regresi), kalau masuk akal dipakai; kalau tidak, kecepatan global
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
            local e2 = now + (hy - top) / v          -- ujung tail terpotong di atas layar pun tetap jadi "belum habis"
            if ls.endKnown then
                -- panjang sudah terukur sebelum ditekan: pembacaan sekarang hanya boleh menggeser sedikit,
                -- dan ujung yang diam tidak dipercaya sama sekali. Menjelang ujung pembacaan tidak dipercaya lagi: begitu
                -- beam hold ini habis, beam note berikutnya di lane yang sama (rapat) mendekati garis dan dibaca sebagai
                -- lanjutan hold ini, sehingga hold ditahan terlalu lama dan note berikutnya miss (bug v4: long note rapat).
                if topStatic or now >= ls.endTrue0 - 0.03 then
                    e2 = ls.endTrue0
                else
                    e2 = clamp(e2, ls.endTrue0 - 0.4, ls.endTrue0 + 0.08)
                end
            end
            ls.endTrue = e2
            -- ujung tail kelihatan turun = sisa panjang pasti, batas keras ikut mengecil
            if vt and vt > 40 and (th[#th][2] - th[1][2]) > 3 then
                ls.hardEnd = math.min(ls.hardEnd or math.huge, e2 + Config.HoldSlackMs / 1000)
            end
        end
    else
        ls.lostSince = ls.lostSince or now
        local lost = now - ls.lostSince
        -- tail tidak pernah terbaca dan panjang aslinya tidak diketahui: jangan menunggu selamanya
        if not ls.chainSeen and ls.clipped and not ls.endKnown and lost > Config.HoldLostMs / 1000 then
            ls.endTrue = now
        end
        -- beam yang tadinya terbaca lalu hilang cukup lama = hold sudah habis
        if ls.chainSeen and lost > 0.2 and (not ls.endKnown or now >= (ls.endTrue0 or now) - 0.6) then
            ls.endTrue = math.min(ls.endTrue, now)
        end
    end
    -- tahan minimal sepanjang tap biasa, supaya long note yang sangat pendek tidak terlepas dalam 1 frame
    ls.releaseAt = math.max(ls.endTrue + Config.HoldReleaseMs / 1000,
        ls.downAt + math.max(Config.MinTapHoldMs / 1000, Core.dtAvg * 0.8))
end

-- Tap yang baru ditekan: kalau dalam waktu singkat muncul beam baru (tinggi, tipis, lahir sesudah tekan) di lane ini,
-- berarti itu long note yang tidak terbaca sebelum ditekan -> ubah jadi hold supaya tidak terlepas.
function Core.probeBeam(ls, hy, lane, laneTails, now)
    if not hy or not lane then return end
    local need = math.max(30, lane.w * 0.5)
    local gap = math.max(14, lane.w * 0.95)
    for _, t in ipairs(laneTails or {}) do
        if t.born and t.born >= ls.downAt - 0.05 and t.bottom >= hy - gap and t.top < hy - need
           and (not Core.noteW or t.w <= Core.noteW * 1.3) then
            -- sorotan lane yang menyala tiap tombol ditekan juga lahir saat ditekan, tapi ujungnya DIAM;
            -- beam long note ujungnya turun. Baru dianggap hold kalau ujungnya terbukti turun.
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

-- adapter melepas tombol yang nyangkut di sisi game: jangan menekan lane ini di frame yang sama
function Core.deferLane(i, now)
    local ls = laneState(i)
    ls.upAt = now
end

local function pressNote(ev, n, now)
    local ls = laneState(n.lane)
    ls.down, ls.downAt, ls.lastDown, ls.upAt = true, now, now, nil
    ls.lastBase = n.baseAt
    Core.history[#Core.history + 1] = now
    Core.stats.taps = Core.stats.taps + 1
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
        -- batas keras: panjang terukur -> ujung + slack; belum diketahui -> HoldMaxSec
        ls.hardEnd = n.endTrue and (n.endTrue + Config.HoldSlackMs / 1000) or (now + Config.HoldMaxSec)
        ls.releaseAt = math.max(ls.endTrue + Config.HoldReleaseMs / 1000,
            now + math.max(Config.MinTapHoldMs / 1000, Core.dtAvg * 0.8))
        Core.stats.holds = Core.stats.holds + 1
        if n.endTrue then Core.info.holdMs = math.floor((n.endTrue - n.baseAt) * 1000 + 0.5) end
    else
        ls.hold, ls.hardEnd, ls.endKnown, ls.probeUntil, ls.probeSeen = nil, nil, false, nil, nil
        local hold = clamp(gauss(Config.TapHoldMs[1], Config.TapHoldMs[2]), Config.MinTapHoldMs, 140) / 1000
        local minHold = math.max(Config.MinTapHoldMs / 1000, Core.dtAvg * 0.8)
        if n.stream and n.spacing and n.spacing < math.huge then
            hold = math.min(hold, math.max(minHold, n.spacing * 0.45))   -- spam: tahan sependek mungkin
        elseif Config.ReactiveHold and Config.HoldEnabled and (not n.spacing or n.spacing > 0.25) then
            -- note tunggal dengan jarak lega: tahan sedikit lebih lama untuk mengintip beam long note
            local pr = Config.ReactiveProbeMs / 1000
            if hold < pr then hold = pr end
            ls.probeUntil = now + pr
        end
        local rel = now + hold
        local nxt = nextFire(n.lane, n)
        if nxt then rel = math.min(rel, nxt - Config.ReleaseGapMs / 1000 - Core.dtAvg * 0.5) end
        ls.releaseAt = math.max(rel, now + minHold)
    end
    ev[#ev + 1] = { type = "down", lane = n.lane }
end

-- obs   : { {key=<id unik note>, lane=<index>, y=<pusat head>, h=<tinggi>, w=<lebar>}, ... }
-- tails : { {lane=<index>, top=, bottom=, w=}, ... }   potongan batang long note
-- hitY[lane] = posisi garis hit, lanes[lane] = info lane (butuh .w)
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
            if n and o.y < n.y - math.max(30, lane.w * 0.5) then   -- objek didaur ulang ke atas
                notes[o.key] = nil
                n = nil
            end
            local fresh = false
            if not n then
                -- dua GuiObject untuk satu note (bayangan, glow, ikon di dalam): dua objek di lane yang sama yang
                -- saling menumpuk (selisih Y < setengah tinggi) bukan dua note, karena dua note tidak bisa di posisi yang sama
                local dup = false
                for _, m in pairs(notes) do
                    if m.lane == o.lane and now - m.lastSeen < 0.15 then
                        local my = m.y + (Core.speed or 0) * (now - m.t)
                        if math.abs(my - o.y) < math.max(4, math.min(o.h, m.h) * 0.5) then
                            dup = true
                            break
                        end
                    end
                end
                if not dup then
                    n = {
                        lane = o.lane, y = o.y, t = now, t0 = now, samples = 0,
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

    -- 2) bersih-bersih + rencana (note yang sesaat hilang tetap direncanakan dari posisi perkiraan)
    for k, n in pairs(notes) do
        local unseen = (not seen[k]) and (now - n.lastSeen) or 0
        if unseen > 0.25 and (n.done or n.skipped or not n.rawAt or now > n.rawAt + 0.2) then
            notes[k] = nil
        elseif unseen > Config.MaxUnseenMs / 1000 and not n.done and not n.skipped
               and (n.etaSeen or 0) > Config.VanishFarEtaMs / 1000 then
            -- hilang dari UI saat masih jauh dari garis (lagu berhenti / pause / objek dihapus game): bukan note yang
            -- akan lewat garis, jadi jangan ditekan dari posisi perkiraan
            Core.stats.vanished = Core.stats.vanished + 1
            notes[k] = nil
        elseif not n.done and not n.skipped then
            local hy, ln = hitY[n.lane], lanes[n.lane]
            if hy and ln then Core.plan(n, hy, ln, tailsBy[n.lane], now, difficulty) end
        end
    end

    -- 3) lepas tombol (note pendek sesuai jadwal, long note sesuai ujung tail)
    for i, ls in pairs(Core.lanes) do
        if ls.down then
            if ls.hold then
                Core.trackHold(ls, hitY[i], lanes[i], tailsBy[i], now)
                -- note berikutnya di lane ini rapat: hold dilepas sedikit lebih awal supaya tekan berikutnya tidak telat,
                -- tapi paling awal HoldEarlyMaxMs sebelum ujung (jangan sampai long note putus gara-gara note lain)
                local nx = nextFireLane(i, ls.downAt)
                if nx then
                    local cut = nx - Config.ReleaseGapMs / 1000 - Core.dtAvg * 0.5
                    if cut < ls.releaseAt then
                        local floorT = ls.endTrue - Config.HoldEarlyMaxMs / 1000
                        ls.releaseAt = math.max(cut, floorT, ls.downAt + math.max(0.02, Core.dtAvg * 0.8))
                    end
                end
            elseif ls.probeUntil and now <= ls.probeUntil + 0.03 then
                Core.probeBeam(ls, hitY[i], lanes[i], tailsBy[i], now)
            end
            if now + lead >= ls.releaseAt or (ls.hardEnd and now >= ls.hardEnd)
               or now - ls.downAt > Config.HoldMaxSec then
                ev[#ev + 1] = { type = "up", lane = i }
                if ls.hold and ls.endTrue then ls.lastBase = ls.endTrue end   -- jarak note berikutnya dihitung dari ujung long note
                ls.down, ls.hold, ls.upAt = false, nil, now
            end
        end
    end

    -- 4) jadwal akhir (jarak antar note, chord, jeda lane)
    Core.schedule(now)

    -- 5) tekan yang sudah waktunya
    for _, n in pairs(notes) do
        if n.fireAt and not n.done and not n.skipped then
            if now > n.fireAt + grace then
                n.skipped = true
                Core.stats.skip = Core.stats.skip + 1
            elseif now + lead >= n.fireAt then
                due[#due + 1] = n
            end
        end
    end
    table.sort(due, function(a, b) return a.fireAt < b.fireAt end)
    for _, n in ipairs(due) do
        local ls = laneState(n.lane)
        if not ls.down and ls.upAt ~= now then        -- lane baru dilepas frame ini: tekan di frame berikutnya
            n.done = true
            if n.willMiss and not n.isHold and not n.stream then
                -- miss sengaja (sesuai profile); long note dan note spam tidak pernah sengaja dimiss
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

    while Core.history[1] and now - Core.history[1] > 2 do table.remove(Core.history, 1) end
    return ev
end

-- @@ROBLOX-ADAPTER@@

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
    heads = {}, tails = {}, candSet = {},
    difficulty = "Medium", diffSrc = "default",
    pressed = {}, pressedAt = {}, releasedAt = {}, note = nil, minimized = Config.StartMinimized,
    tailInfo = setmetatable({}, { __mode = "k" }),   -- lahir & perubahan bentuk terakhir tiap objek tail
    healed = 0, decor = 0,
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

-- daftar semua GuiObject, dijaga lewat DescendantAdded supaya tidak scan ulang tiap saat.
-- objek baru juga masuk antrean "pending" supaya langsung dicek sebagai kandidat note.
local function track(d)
    if d:IsA("GuiObject") then
        guiSet[d] = true
        if d:IsA("TextLabel") or d:IsA("TextButton") then textSet[d] = true end
        if #State.lanes > 0 then pending[d] = 4 end
    end
end
for _, d in ipairs(PlayerGui:GetDescendants()) do track(d) end
conns[#conns + 1] = PlayerGui.DescendantAdded:Connect(track)
conns[#conns + 1] = PlayerGui.DescendantRemoving:Connect(function(d)
    guiSet[d] = nil; textSet[d] = nil; pending[d] = nil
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
    if sig ~= State.laneSig then          -- mode berganti (2/3/4/5-Key): mulai bersih
        releaseAll()
        State.laneSig, State.lanes = sig, lanes
        State.heads, State.tails, State.candSet = {}, {}, {}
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
            if tr >= 0.98 and not hasStroke(inst) then return nil end
            local kind
            if sx >= 6 and math.abs(sx / sy - 1) < 0.45 then kind = "head"
            elseif sy >= 10 and sy >= sx * 1.6 then kind = "tail" end
            if not kind or isLanePart(inst) then return nil end
            return kind, i
        end
    end
    return nil
end

local function addCand(kind, inst, lane)
    if State.candSet[inst] then return end
    State.candSet[inst] = true
    local list = (kind == "head") and State.heads or State.tails
    list[#list + 1] = { inst = inst, lane = lane }
end

-- objek yang baru muncul dicek langsung (ukuran bisa baru terisi beberapa frame kemudian, jadi dicoba ulang)
local function flushPending()
    if #State.lanes == 0 then return end
    local count = 0
    for inst, left in pairs(pending) do
        count = count + 1
        if count > 60 then break end
        if not inst.Parent then
            pending[inst] = nil
        else
            local kind, lane
            if inst.Visible then kind, lane = classify(inst, State.lanes) end
            if kind and shown(inst) then
                addCand(kind, inst, lane)
                pending[inst] = nil
            elseif left <= 1 then
                pending[inst] = nil
            else
                pending[inst] = left - 1
            end
        end
    end
end

local function refreshLaneCands()
    local lanes = State.lanes
    if #lanes == 0 then State.heads, State.tails, State.candSet = {}, {}, {}; return end
    local heads, tails, set = {}, {}, {}
    -- scan dipecah per frame (maks ~2.5 ms): scan penuh ribuan GuiObject sekaligus bikin hitch tiap 0.12 dtk
    -- yang menggeser waktu tekan. Daftar disalin dulu karena guiSet bisa berubah saat thread ini menunggu frame.
    local snap = {}
    for inst in pairs(guiSet) do snap[#snap + 1] = inst end
    local sig = State.laneSig
    local t0 = os.clock()
    for idx = 1, #snap do
        local inst = snap[idx]
        if inst.Parent and inst.Visible then
            local kind, lane = classify(inst, lanes)
            if kind and shown(inst) then
                set[inst] = true
                if kind == "head" then heads[#heads + 1] = { inst = inst, lane = lane }
                else tails[#tails + 1] = { inst = inst, lane = lane } end
            end
        end
        if idx % 40 == 0 and os.clock() - t0 > 0.0025 then
            task.wait()
            t0 = os.clock()
            if State.dead or State.laneSig ~= sig then return end   -- mode berganti / skrip dimatikan: buang hasil
        end
    end
    if State.laneSig ~= sig then return end
    -- kalau ada induk-anak yang sama-sama lolos jadi head, ambil yang paling dalam saja
    local drop = {}
    for _, c in ipairs(heads) do
        local p = c.inst.Parent
        while p and p ~= PlayerGui do
            if set[p] then drop[p] = true end
            p = p.Parent
        end
    end
    local outHeads = {}
    for _, c in ipairs(heads) do
        if not drop[c.inst] then outHeads[#outHeads + 1] = c else set[c.inst] = nil end
    end
    State.heads, State.tails, State.candSet = outHeads, tails, set
end

-- kesulitan: opsi yang dipilih biasanya diwarnai beda dari saudara-saudaranya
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
    P("== lanes ==", #State.lanes, State.laneSig)
    for _, l in ipairs(State.lanes) do
        P(l.key, l.btn:GetFullName(), math.floor(l.x), math.floor(l.y), math.floor(l.w))
    end
    P("== difficulty ==", State.difficulty, State.diffSrc)
    P("== kecepatan px/dtk ==", Core.speed and math.floor(Core.speed) or "?", "lebar note", Core.noteW and math.floor(Core.noteW) or "?",
      "dt", string.format("%.1fms", Core.dtAvg * 1000))
    P("== jarak terkecil ms ==", Core.info.spacingMs or "-", "spam", Core.info.streams, "hold terakhir ms", Core.info.holdMs or "-")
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
    P("== stat ==", "tap", Core.stats.taps, "hold", Core.stats.holds, "skip", Core.stats.skip,
      "probed", Core.info.probed or 0, "lepas-ulang", State.healed, "diam", State.decor,
      "palsu", Core.stats.phantom, "hilang", Core.stats.vanished)
    P("== config ==", "profile", Config.Profile, "maxOffsetMs", Config.MaxOffsetMs, "allowMiss", Config.AllowMiss,
      "holdMinTailFrac", Config.HoldMinTailFrac, "holdEarlyMaxMs", Config.HoldEarlyMaxMs,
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

    local W, HEAD, BODY_H = 224, 28, 254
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

    -- isi panel ada di "body" supaya bisa disembunyikan sekaligus saat minimize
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

    mkButton("lepas -5", 8, 142, 66, 24, function() Config.HoldReleaseMs = Config.HoldReleaseMs - 5 end)
    bRel = mkText("TextLabel", "", 76, 142, 72, 24, 11)
    mkButton("lepas +5", 150, 142, 66, 24, function() Config.HoldReleaseMs = Config.HoldReleaseMs + 5 end)

    local status = mkText("TextLabel", "", 8, 172, 208, 80, 10)
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.TextYAlignment = Enum.TextYAlignment.Top
    status.TextWrapped = true

    setMinimized(State.minimized)

    -- geser panel lewat judul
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
                bRel.Text = string.format("%+dms", Config.HoldReleaseMs)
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
                    "lane: %s | diff: %s (%s)\nnps %.1f  fokus %.2f  tap %d  hold %d\nP%d G%d g%d ok%d miss%d skip%d\nv %s px/s  jarak %s  hold %s\nhead %d  tail %d  spam %d  diam %d\nturun: %s  ulang %d  palsu %d  hilang %d%s",
                    keys, State.difficulty, State.diffSrc, Human.density(os.clock()), Human.focus, st.taps, st.holds,
                    st.perfect, st.great, st.good, st.ok, st.miss, st.skip,
                    speedStr, gapStr, holdStr,
                    #State.heads, #State.tails, Core.info.streams, State.decor, downStr, State.healed,
                    st.phantom, st.vanished,
                    State.note and ("\n" .. State.note) or "")
            end
            task.wait(0.3)
        end
    end)
end

------------------------------------------------------------------
-- Loop utama
------------------------------------------------------------------
local function stepFrame(dt)
    local now = os.clock()
    local lanes = State.lanes
    if not State.enabled or #lanes == 0 then
        if next(Core.notes) or next(Core.lanes) or next(State.pressed) then releaseAll() end
        return
    end

    flushPending()

    local hitY, obs, tails = {}, {}, {}
    for i, l in ipairs(lanes) do hitY[i] = l.y + Config.HitLineOffsetPx end

    for _, c in ipairs(State.heads) do
        local inst = c.inst
        if inst.Parent and inst.Visible then
            local p, s = inst.AbsolutePosition, inst.AbsoluteSize
            local cy = p.Y + s.Y * 0.5
            local l = lanes[c.lane]
            if l and cy > hitY[c.lane] - 1600 and cy < hitY[c.lane] + l.w * 1.5 then
                obs[#obs + 1] = { key = inst, lane = c.lane, y = cy, h = s.Y, w = s.X, name = inst.Name }
            end
        end
    end

    -- tail: catat kapan objek ini lahir dan kapan bentuk/posisinya terakhir berubah. Garis panduan lane (diam sejak
    -- awal) dibuang oleh Core; beam long note (bergerak / baru lahir saat ditekan) tetap dipakai.
    local decor = 0
    if Config.HoldEnabled then
        local info = State.tailInfo
        for _, c in ipairs(State.tails) do
            local inst = c.inst
            if inst.Parent and inst.Visible then
                local p, s = inst.AbsolutePosition, inst.AbsoluteSize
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
                                          born = inf.born, geoLast = inf.geoLast }
                end
            end
        end
    end
    State.decor = decor

    -- tombol yang masih "turun" di sisi game padahal skrip sudah melepasnya (up hilang / terlambat): lepas lagi,
    -- dan jangan menekan lane itu di frame yang sama
    if Config.InputMode == "key" then
        for i, l in ipairs(lanes) do
            -- IsKeyDown baru berubah beberapa frame setelah SendKeyEvent: tunggu HealAfterMs sebelum menganggap nyangkut,
            -- kalau tidak tombol yang baru dilepas dibaca "nyangkut" dan tekan berikutnya di lane itu tertunda 1 frame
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
    for _, e in ipairs(events) do
        local l = lanes[e.lane]
        if l then
            if e.type == "down" then sendDown(l) else sendUp(l) end
        end
    end

    -- pengaman terakhir: tombol tidak boleh ditahan lebih lama dari HoldMaxSec, apa pun yang dipikirkan Core
    for i, l in pairs(State.pressed) do
        local at = State.pressedAt[i]
        if at and now - at > Config.HoldMaxSec + 0.5 then
            sendUp(l)
            State.note = "lepas paksa " .. l.key
        end
    end
end

-- kalau ada error di dalam, jangan sampai tombol tertinggal ditekan: lepas semua, catat, lanjut frame berikutnya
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
print("[NyxAP] v5 siap. Lane, difficulty, note & long note dibaca otomatis; tekan Dump kalau ada yang tidak terdeteksi.")
