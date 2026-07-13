# 🕵️ THE OFFICE CASE

**Sebuah Kasus Investigasi Kantor**

![Godot](https://img.shields.io/badge/Godot-4.7-478CBF?logo=godot-engine&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Mobile%20%7C%20Desktop-blue)
![Status](https://img.shields.io/badge/Status-Selesai-brightgreen)

Game misteri detektif 2D bergaya pixel art, terinspirasi dari seri *Ace Attorney*. Investigasi TKP, kumpulkan bukti, interogasi tersangka, patahkan alibi mereka satu per satu, lalu susun kesimpulan kasusnya sendiri sebelum waktunya habis.

Dibuat dengan **Godot Engine 4.7**, mendukung kontrol keyboard (desktop) maupun touchscreen (mobile/HP).

---

## 📖 Sinopsis

Sore itu, kantor PT Sinar Abadi mendadak gempar. **Pak Budi**, manager operasional, ditemukan tewas di ruang kerjanya sendiri. Tidak ada tanda kekerasan dari luar, pintu tidak dipaksa masuk — semua terlihat begitu rapi, terlalu rapi untuk sebuah tragedi.

Kau, seorang detektif, ditugaskan turun langsung ke lokasi sebelum jejak-jejak penting hilang. Satu nama sudah beredar di antara para karyawan: **Rina**, rekan kerja yang terakhir terlihat menuju ruangan korban sore itu. Tapi kecurigaan saja tidak cukup — kau butuh bukti.

Semakin dalam kau menggali, semakin banyak yang tidak masuk akal. Kesaksian yang saling bertentangan, jadwal yang tidak cocok, dan seorang saudara kembar yang jarang menampakkan diri belakangan ini. Siapa sebenarnya yang terakhir bertemu Pak Budi? Dan benarkah orang yang ditemui itu... benar-benar Pak Budi?

---

## ✨ Fitur

- **Hari 1 — Investigasi TKP**: jelajahi ruang kantor, kumpulkan bukti fisik (kartu akses, cangkir kopi, rekaman CCTV, pesan HP, noda darah, dan lainnya), serta ajak bicara NPC untuk membuka detail bukti tersembunyi.
- **Hari 2 — Interogasi ala Ace Attorney**: interogasi 3 tersangka (Rina, Toni, Rudi) lewat mekanik **Tekan** (gali info tambahan, aman dari kesalahan) dan **Tunjukkan Bukti** (patahkan kontradiksi dalam kesaksian mereka).
- **Information Chain**: bukti dan pengakuan dari satu tersangka bisa membuka jalan untuk mematahkan alibi tersangka lain — investigasi tidak linear, tapi saling terhubung.
- **Sistem Strike**: 3 kali salah menunjukkan bukti dalam interogasi, dan investigasi harus diulang.
- **Formulir Kesimpulan**: setelah semua kontradiksi terbongkar, susun sendiri kesimpulan kasus (Pelaku / Senjata / Motif) lewat pilihan kartu ala Ace Attorney — lengkap dengan sistem strike sendiri dan opsi yang baru muncul begitu bukti pendukungnya benar-benar ditemukan.
- **Multiple Ending**: ungkap pelaku sebenarnya untuk Ending sejati, atau kabur dari TKP di tengah investigasi untuk Bad Ending.
- **Case File / Berkas Bukti**: buka kapan saja untuk membaca ulang semua bukti yang sudah dikumpulkan, lengkap dengan detail lengkapnya (Inspect).
- **Mobile-friendly**: kontrol D-pad + tombol sprint/interaksi di layar sentuh, UI dan tombol dirancang nyaman untuk dimainkan di HP.
- Menu utama dengan **Cara Bermain** bawaan, intro cutscene, dan sistem dialog dengan pilihan Ya/Tidak.

---

## 🎮 Cara Bermain

### Hari 1 — Investigasi TKP
1. Jelajahi ruangan kantor dan cari benda-benda mencurigakan.
2. Interaksi dengan bukti untuk memeriksanya — pilih **Ambil** untuk menyimpannya sebagai bukti.
3. Beberapa bukti awalnya masih samar; bicara dengan NPC tertentu (mis. Toni) untuk membuka detail lengkapnya.
4. Buka **📁 Berkas Bukti** kapan saja untuk melihat ulang semua bukti yang sudah dikumpulkan.
5. Setelah semua bukti Hari 1 terkumpul, tombol **Lanjut ke Hari Berikutnya** akan aktif.
6. *(Opsional)* Interaksi dengan pintu keluar untuk kabur dari TKP — tapi ini akan berujung Bad Ending.

### Hari 2 — Interogasi
1. Pilih salah satu dari 3 tersangka untuk diinterogasi.
2. **👊 Tekan** pernyataan yang sedang tampil untuk menggali info tambahan — selalu aman, tidak pernah kena strike, dan kadang membuka bukti baru ke berkas.
3. **🔍 Tunjukkan Bukti** pada pernyataan yang terdengar janggal — kalau bukti yang dipilih memang bertentangan dengan pernyataan itu, kontradiksinya terbongkar dan interogasi maju ke tahap berikutnya.
4. Salah menunjukkan bukti = 1 kesalahan (Strike). 3 kesalahan = interogasi gagal dan harus diulang dari daftar tersangka.
5. Bukti/pengakuan dari satu tersangka bisa membuka jalan buat mematahkan tersangka lain — jangan ragu untuk berpindah-pindah tersangka.

### Kesimpulan Kasus
1. Begitu semua kontradiksi pelaku sebenarnya terbongkar, detektif akan diminta menyusun kesimpulan: **Pelaku**, **Senjata**, dan **Motif**.
2. Opsi yang berkaitan dengan bukti asli baru akan muncul kalau bukti itu sudah benar-benar dikumpulkan — opsi pengecoh selalu terlihat.
3. Bisa juga langsung menekan **⚖ Langsung ke Kesimpulan** dari layar pilih tersangka kalau merasa sudah cukup yakin (atau ingin coba tebak lebih awal).
4. Kesimpulan salah = strike tersendiri (terpisah dari interogasi). 3 kali salah akan menampilkan opsi untuk kembali ke interogasi mencari bukti tambahan.

---

## 🕹️ Kontrol

| Aksi | Desktop | Mobile |
|---|---|---|
| Gerak | `W` `A` `S` `D` | D-pad di layar |
| Sprint | `Shift` | Tombol sprint |
| Interaksi / Lanjut dialog | `E` | Tombol interaksi |

---

## 🛠️ Dibuat Dengan

- **[Godot Engine 4.7](https://godotengine.org/)** (GDScript)
- Font **PixelOperator** — Justin Windle
- Pixel art: **Modern Office Revamped v1.2** oleh LimeZu, **Modern Tiles** (free version)
- Musik & SFX: cuplikan tema *Ace Attorney* ("Questioning", "Courtroom Lobby") serta efek suara pendukung lainnya

---

## 🚀 Menjalankan Proyek

1. Install [Godot Engine 4.7](https://godotengine.org/download) atau versi yang lebih baru.
2. Clone repository ini:
   ```
   git clone <url-repo-ini>
   ```
3. Buka Godot, pilih **Import**, arahkan ke folder proyek ini (`project.godot`).
4. Tekan **F5** / tombol Run untuk memainkan langsung dari editor.
5. Untuk build Android, gunakan **Project > Export** — preset export mobile sudah tersedia di proyek ini.

---

## 👤 Credits

**Dibuat oleh:** Rajaswa

Dibuat sebagai bagian dari tugas akhir (UAS) mata kuliah pengembangan game — proyek non-komersial untuk keperluan pembelajaran.

Terima kasih untuk seluruh pembuat aset gratis/berlisensi yang dipakai di atas — kredit sepenuhnya milik masing-masing pemilik. Sebagian aset (mis. *Modern Tiles Free*) berlisensi non-komersial, sehingga proyek ini juga dibagikan untuk tujuan non-komersial/pembelajaran saja.

---

## 📌 Catatan

Proyek ini masih bisa terus dikembangkan — beberapa ide lanjutan yang mungkin ditambahkan ke depannya:
- Tersangka atau kasus baru dengan alur cerita berbeda
- Sistem save/load progres
- Voice acting atau teks multi-bahasa
- Balancing tambahan untuk sistem strike/kesulitan

Kalau ada bug atau saran, jangan ragu untuk membuka *issue* di repository ini.
