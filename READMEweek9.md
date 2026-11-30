### Tugas 9

1. Mengapa kita menggunakan @JsonSerializable dan @JsonKey(includeToJson: false) alih-alih mengirim objek Map mentah langsung dari widget?
Menggunakan `@JsonSerializable` membuat kode lebih aman (type-safe) dan menghindari kesalahan pengetikan manual pada key JSON. Jika kita mengirim `Map` mentah, kita rentan typo saat memanggil API. `@JsonKey(includeToJson: false)` pada `id` mencegah bug double-ID. Saat membuat Artwork baru lewat POST, `id` dikirim kosong atau null, dan biar Django (backend) yg men-generate UUID-nya. Jika kita enga menyembunyikannya saat serialisasi, API bisa menolak request karena mencoba mengisi ID yg read-only.

2. Mengapa Future yg diteruskan ke FutureBuilder harus diinisialisasi di dalam initState() alih-alih langsung di dalam build(), dan mengapa ApiClient sebaiknya melempar ApiException?
Jika `Future` diinisialisasi di dalam `build()`, maka setiap kali UI melakukan rebuild (misal karena ada animasi atau ganti tema), Flutter akan memanggil HTTP GET ulang ke server secara berulang-ulang. Ini membuang resource dan menyebabkan data berkedip. `initState()` memastikan request hanya terjadi sekali saat halaman dibuka. 
`ApiClient` harus melempar `ApiException` agar `FutureBuilder` bisa menangkapnya di `snapshot.hasError`. Jika mengembalikan `null`, aplikasi enga akan tahu bahwa ada yg salah, dan UI bisa crash saat mencoba mem-parsing data kosong.

3. Bandingkan SessionAuthentication dan TokenAuthentication!
- SessionAuthentication (Tutorial 04/07): Menggunakan Cookie dan CSRF Token. Sangat cocok untuk Web (Django biasa) karena browser otomatis mengatur Cookie.
- TokenAuthentication (Tutorial 10): Berupa string yg dikirim via Header HTTP `Authorization: Token <key>`. Cocok untuk Mobile (Flutter) karena aplikasi mobile enga punya mekanisme Cookie dan CSRF bawaan browser.
`myportfolio_mobile` menggunakan TokenAuthentication karena lebih simpel untuk aplikasi native. Backend Django tetap menyalakan SessionAuthentication agar website portofolio web-nya (yg sudah dikerjakan di awal semester) tetap berfungsi normal tanpa harus login ulang.

4. Menjelaskan peran job build & build_apk pada CI, serta kenapa .g.dart di-gitignore.
- Job `build` (very_good_workflows): Menjalankan pemeriksaan kualitas kode (linting, `flutter analyze`, `dart format`) dan unit test. Jika ada 1 saja error atau penulisan format yg salah, pipeline akan gagal.
- Job `build_apk`: Mengompilasi kode Dart menjadi aplikasi Android yg siap pasang (`.apk`), lalu mengunggahnya sbg artifact yg bisa diunduh.
- `.g.dart` di-gitignore: File ini adalah hasil generate otomatis dari `build_runner`. Jika di-commit, ukuran repository membengkak dan sering terjadi konflik Git (merge conflict) jika dua orang mengubah model. Karena CI punya step khusus untuk menjalankan `dart run build_runner build`, file ini bisa dibuat ulang dalam hitungan detik, jadi enga perlu disimpan di Git.