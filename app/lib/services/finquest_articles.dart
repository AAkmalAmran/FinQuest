import '../models/news_article.dart';
import '../utils/formatters.dart';

typedef _LibraryArticle = ({
  String slug,
  String category,
  String title,
  String description,
  String content,
});

/// Original FinQuest financial literacy articles, bundled for offline reading.
class FinquestArticles {
  FinquestArticles._();

  static const int articlesPerDay = 4;

  static int get libraryLength => _library.length;

  /// Articles for the local calendar day of [date], rotating through the library.
  ///
  /// The date is part of each URL, so an article that returns in a later
  /// edition can be claimed again without breaking the unique-URL rule.
  static List<NewsArticle> editionFor(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final dayNumber = DateTime.utc(date.year, date.month, date.day)
            .millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    return [
      for (var i = 0; i < articlesPerDay; i++)
        _toArticle(
          _library[(dayNumber * articlesPerDay + i) % _library.length],
          day,
        ),
    ];
  }

  static NewsArticle _toArticle(_LibraryArticle item, DateTime day) {
    return NewsArticle(
      url: 'https://finquest.local/articles/${item.slug}?edition=${dateKey(day)}',
      title: item.title,
      description: item.description,
      sourceName: 'FinQuest',
      category: item.category,
      publishedAt: day,
      content: item.content,
    );
  }

  static const List<_LibraryArticle> _library = [
    (
      slug: 'dana-darurat',
      category: 'Dana Darurat',
      title: 'Dana Darurat: Perisai Pertama Sebelum Mengejar Target Lain',
      description:
          'Ban bocor atau ponsel rusak tidak pernah datang dengan jadwal. Dana darurat membuatnya sekadar gangguan, bukan bencana.',
      content: '''
Dana darurat adalah uang yang disisihkan khusus untuk kejadian mendesak yang tidak bisa ditunda, misalnya berobat, memperbaiki motor yang dipakai kuliah, atau mengganti laptop yang rusak saat tugas akhir. Diskon besar dan tiket konser tidak termasuk, semenarik apa pun kelihatannya.

Patokan yang umum dipakai adalah tiga kali pengeluaran bulanan. Kalau kamu menghabiskan Rp 1.500.000 sebulan, targetnya Rp 4.500.000. Angka itu bisa terasa jauh, jadi pecah menjadi tahap kecil. Mulai dari Rp 500.000 pertama, lalu satu bulan pengeluaran, baru naik ke target penuh.

Simpan dana ini di tempat yang aman dan mudah dicairkan, tetapi tidak terlalu dekat dengan uang jajan. Rekening tabungan terpisah sudah cukup. Hindari menaruhnya di instrumen yang nilainya bisa turun tajam, karena kebutuhan mendesak tidak menunggu harga pulih.

Isi dana darurat di awal bulan, bukan dari sisa di akhir bulan. Uang yang menunggu sisa biasanya tidak pernah tersisa. Nominal kecil yang rutin jauh lebih kuat daripada setoran besar yang hanya terjadi sekali.

Jika suatu saat dana ini terpakai, tidak perlu merasa gagal. Memang itulah tugasnya. Begitu keadaan tenang, isi kembali sedikit demi sedikit sampai perisaimu utuh lagi.

Langkah hari ini: hitung pengeluaranmu bulan lalu, kalikan tiga, lalu tulis angkanya sebagai target dana darurat pertamamu.''',
    ),
    (
      slug: 'aturan-24-jam',
      category: 'Belanja Bijak',
      title: 'Aturan 24 Jam: Cara Sederhana Menjinakkan Belanja Impulsif',
      description:
          'Hitung mundur flash sale dirancang agar kamu tidak sempat berpikir. Beri dirimu waktu satu hari sebelum menekan tombol bayar.',
      content: '''
Promo tanggal kembar, stok yang tinggal sedikit, dan jam hitung mundur punya satu tujuan yang sama, yaitu membuatmu memutuskan dengan cepat. Saat terburu-buru, kita cenderung menilai besarnya diskon, bukan kegunaan barangnya.

Aturan 24 jam memutus siklus itu. Ketika ingin membeli sesuatu yang tidak ada di rencana, masukkan ke keranjang, lalu tutup aplikasinya. Kembali lagi besok pada jam yang sama. Sering kali keinginan itu sudah mereda dengan sendirinya.

Sambil menunggu, jawab tiga pertanyaan. Apakah aku tetap mau membelinya kalau harganya normal? Apakah aku sudah punya barang dengan fungsi yang sama? Anggaran kategori mana yang harus dikurangi untuk membayarnya? Kalau pertanyaan terakhir tidak punya jawaban, barang itu belum terjangkau.

Ingat juga bahwa diskon bukan penghasilan. Membeli barang seharga Rp 200.000 dengan potongan 50 persen tetap berarti mengeluarkan Rp 100.000. Kalau barangnya tidak dibutuhkan, cara paling hemat adalah tidak membelinya sama sekali.

Kamu bisa menambah pagar lain. Matikan notifikasi promo, hapus kartu yang tersimpan di aplikasi belanja, dan buat daftar belanja sebelum membuka katalog. Semakin banyak langkah untuk membayar, semakin besar kesempatan untuk berpikir ulang.

Langkah hari ini: buka keranjang belanjamu dan hapus satu barang yang sudah tidak kamu ingat alasannya.''',
    ),
    (
      slug: 'pisah-rekening',
      category: 'Kelola Uang',
      title: 'Pisahkan Uang Jajan dan Tabungan agar Tidak Saling Memakan',
      description:
          'Satu saldo untuk semua kebutuhan membuat kita merasa lebih kaya dari kenyataannya. Memisahkannya membuat batas terlihat jelas.',
      content: '''
Bayangkan saldo rekeningmu Rp 2.000.000. Rasanya cukup untuk makan enak malam ini. Padahal di dalamnya ada uang kos, uang buku, dan tabungan untuk liburan. Karena semuanya bercampur, sulit melihat berapa yang benar-benar boleh dipakai.

Cara termudah mengatasinya adalah memberi setiap uang tempatnya sendiri. Kamu bisa memakai rekening berbeda, fitur kantong di aplikasi bank, atau fitur Dompet di FinQuest untuk mencatatnya. Cukup mulai dengan tiga bagian, yaitu kebutuhan rutin, uang jajan, dan tabungan.

Begitu uang bulanan masuk, bagi saat itu juga. Pindahkan bagian tabungan lebih dulu, lalu uang kos dan tagihan. Sisanya adalah uang jajan yang boleh kamu habiskan tanpa rasa bersalah, karena semua kewajiban sudah aman.

Agar tabungan tidak mudah terpakai, buat sedikit jarak. Jangan hubungkan rekening tabungan dengan dompet digital yang dipakai sehari-hari, dan simpan kartunya di rumah. Hambatan kecil seperti ini memberi waktu untuk bertanya apakah kebutuhanmu memang mendesak.

Perhatikan juga biaya administrasi. Terlalu banyak rekening dengan potongan bulanan justru menggerogoti saldo. Dua tempat yang dirawat dengan baik lebih berguna daripada enam yang terlupakan.

Langkah hari ini: tentukan satu tempat khusus untuk tabungan dan pindahkan nominal pertamamu ke sana, sekecil apa pun.''',
    ),
    (
      slug: 'pengeluaran-kecil',
      category: 'Gaya Hidup Hemat',
      title: 'Kopi Rp 25.000 Sehari dan Hitungan Setahun yang Mengejutkan',
      description:
          'Pengeluaran kecil jarang terasa karena tidak pernah dijumlahkan. Coba lihat angkanya dalam setahun.',
      content: '''
Segelas kopi susu seharga Rp 25.000 terasa ringan. Namun jika dibeli setiap hari, totalnya sekitar Rp 750.000 dalam 30 hari dan Rp 9.125.000 dalam setahun. Jumlah itu bisa menjadi laptop, biaya sertifikasi, atau dana darurat yang hampir penuh.

Masalahnya bukan pada kopinya. Pengeluaran kecil berbahaya karena berulang dan nyaris tidak disadari. Biaya parkir, ongkos kirim, biaya admin transfer, dan camilan sore punya pola yang sama.

Kamu tidak harus berhenti total. Larangan yang terlalu ketat biasanya hanya bertahan seminggu. Coba kurangi frekuensinya. Membeli kopi dua kali seminggu berarti sekitar 104 gelas setahun, atau Rp 2.600.000. Dibandingkan dengan membeli setiap hari, kamu menyimpan lebih dari Rp 6.500.000 dan tetap menikmati kopimu.

Kuncinya adalah memilih dengan sadar. Tentukan satu atau dua kesenangan kecil yang benar-benar kamu nikmati, lalu masukkan ke anggaran. Sisanya, yang dibeli hanya karena kebiasaan atau ikut teman, bisa dipangkas tanpa terasa kehilangan.

Agar penghematannya nyata, pindahkan selisihnya ke tabungan pada hari yang sama. Uang yang tidak jadi dibelanjakan tetapi dibiarkan di dompet biasanya akan lenyap untuk hal lain.

Langkah hari ini: pilih satu pengeluaran kecil yang paling sering muncul di riwayatmu, lalu hitung totalnya dalam setahun.''',
    ),
    (
      slug: 'anggaran-50-30-20',
      category: 'Anggaran',
      title: 'Mengenal Pola 50/30/20 dan Cara Menyesuaikannya',
      description:
          'Kebutuhan, keinginan, dan tabungan masing-masing punya porsi. Pola ini mudah diingat dan boleh diubah sesuai keadaanmu.',
      content: '''
Pola 50/30/20 membagi uang yang masuk menjadi tiga bagian. Sekitar 50 persen untuk kebutuhan, 30 persen untuk keinginan, dan 20 persen untuk tabungan atau membayar utang. Kekuatannya ada pada kesederhanaan, karena kamu tidak perlu mengatur puluhan kategori.

Misalkan uang bulananmu Rp 2.000.000. Berarti Rp 1.000.000 untuk makan, transportasi, dan keperluan kuliah. Lalu Rp 600.000 untuk hiburan dan jajan, serta Rp 400.000 untuk ditabung.

Bagian tersulit adalah membedakan kebutuhan dan keinginan. Makan adalah kebutuhan, tetapi makan di kafe setiap malam adalah keinginan. Paket data untuk kuliah adalah kebutuhan, sedangkan menambah kuota untuk maraton serial adalah keinginan. Tanyakan apa yang terjadi kalau pengeluaran itu ditunda sebulan. Jika hidupmu tetap berjalan, kemungkinan besar itu keinginan.

Pola ini bukan hukum. Kalau biaya kos memakan porsi besar, mungkin kamu perlu 65/20/15. Kalau masih tinggal bersama orang tua, porsi tabungan bisa lebih tinggi. Yang penting setiap bagian punya angka yang jelas dan tabungan tidak bernilai nol.

Setelah menentukan porsi bulanan, bagi menjadi batas harian. Batas harian lebih mudah dijaga karena kamu bisa langsung tahu apakah hari ini masih aman.

Langkah hari ini: tuliskan tiga angka porsimu untuk bulan depan, lalu sesuaikan batas harian di FinQuest.''',
    ),
    (
      slug: 'paylater',
      category: 'Utang',
      title: 'Sebelum Memakai Paylater, Hitung Dulu Harga Sebenarnya',
      description:
          'Cicilan kecil terasa ringan karena total biayanya tersembunyi. Kenali cara menghitungnya sebelum menekan tombol setuju.',
      content: '''
Paylater memindahkan pembayaran ke masa depan, tetapi tidak menghapusnya. Saat kamu memakainya, uang bulan depan sudah terpakai sebelum sempat diterima. Itulah sebabnya cicilan yang terlihat ringan bisa terasa berat ketika menumpuk.

Selalu lihat total yang dibayar, bukan cicilan per bulan. Contohnya, barang seharga Rp 1.200.000 dicicil enam kali sebesar Rp 230.000. Totalnya Rp 1.380.000, jadi kamu membayar Rp 180.000 lebih mahal. Tambahkan biaya layanan dan denda bila terlambat, lalu tanyakan lagi apakah barang itu sepadan.

Utang tidak selalu buruk. Utang yang membantu meningkatkan kemampuan atau penghasilan, dengan cicilan yang sanggup dibayar, bisa masuk akal. Yang perlu diwaspadai adalah utang untuk barang yang nilainya habis sebelum cicilannya lunas.

Riwayat pembayaranmu juga dicatat. Tunggakan dapat memengaruhi penilaian ketika kelak kamu mengajukan kredit, misalnya untuk rumah atau modal usaha. Terlambat karena lupa tetap dihitung terlambat.

Kalau sudah telanjur punya beberapa cicilan, berhenti menambah yang baru. Catat semuanya, lunasi yang bunganya paling tinggi lebih dulu, dan bayar yang lain tepat waktu sesuai tagihan minimalnya.

Langkah hari ini: jumlahkan semua cicilan yang masih berjalan dan catat tanggal jatuh temponya di satu tempat.''',
    ),
    (
      slug: 'memahami-inflasi',
      category: 'Ekonomi Dasar',
      title: 'Inflasi: Alasan Uang Seratus Ribu Terasa Makin Kecil',
      description:
          'Harga naik perlahan sehingga jarang kita sadari. Memahami inflasi membantu menjaga nilai tabunganmu.',
      content: '''
Inflasi adalah kenaikan harga barang dan jasa secara umum dalam jangka waktu tertentu. Bukan hanya satu barang yang naik, melainkan rata-rata banyak kebutuhan. Akibatnya, jumlah uang yang sama membeli lebih sedikit barang.

Bayangkan seporsi nasi ayam berharga Rp 20.000. Jika harganya naik 4 persen per tahun, setelah lima tahun harganya menjadi sekitar Rp 24.300. Uang Rp 100.000 yang dulu cukup untuk lima porsi, sekarang hanya cukup untuk empat.

Kenaikan harga bisa muncul karena biaya produksi naik, permintaan melonjak, atau pasokan terganggu, misalnya saat gagal panen. Kenaikan yang rendah dan stabil masih wajar dalam ekonomi yang tumbuh. Yang menyulitkan adalah kenaikan yang cepat dan sulit diperkirakan.

Bagi penabung, pelajarannya sederhana. Uang tunai yang disimpan bertahun-tahun di laci akan kehilangan daya beli, walaupun jumlahnya tidak berubah. Dana jangka pendek memang sebaiknya tetap di tempat yang aman dan mudah diambil. Untuk tujuan yang masih lama, ada baiknya mempelajari pilihan yang berpeluang tumbuh, lengkap dengan risikonya.

Inflasi juga alasan untuk meninjau anggaran secara berkala. Batas makan harian yang pas tahun lalu mungkin sudah tidak realistis. Menyesuaikannya bukan berarti boros, asalkan ada alasan yang jelas.

Langkah hari ini: bandingkan harga satu makanan favoritmu sekarang dengan harganya dua tahun lalu.''',
    ),
    (
      slug: 'bunga-majemuk',
      category: 'Menabung',
      title: 'Bunga Majemuk: Ketika Waktu Bekerja untuk Tabunganmu',
      description:
          'Memulai lebih awal sering lebih berpengaruh daripada menyetor lebih besar. Inilah penjelasannya.',
      content: '''
Bunga majemuk terjadi ketika hasil yang kamu peroleh ikut menghasilkan lagi. Pada tahun pertama hanya modalmu yang tumbuh. Pada tahun berikutnya, modal beserta hasilnya tumbuh bersama. Awalnya terasa lambat, lalu semakin cepat.

Ambil contoh Rp 1.000.000 yang tumbuh 6 persen per tahun. Setelah satu tahun menjadi Rp 1.060.000. Setelah sepuluh tahun nilainya sekitar Rp 1.790.000, dan setelah dua puluh tahun sekitar Rp 3.207.000. Tambahan pada sepuluh tahun kedua jauh lebih besar, padahal kamu tidak menyetor lagi. Ini hanya ilustrasi, karena hasil sebenarnya bisa naik turun dan tidak dijamin.

Ada cara cepat untuk memperkirakannya, yaitu aturan 72. Bagi angka 72 dengan persentase pertumbuhan per tahun. Dengan 6 persen, uang membutuhkan kira-kira 12 tahun untuk menjadi dua kali lipat.

Prinsip yang sama berlaku untuk utang. Bunga yang tidak dibayar dapat ditambahkan ke pokok, lalu ikut berbunga. Itulah sebabnya utang berbunga tinggi sebaiknya diselesaikan sebelum mengejar keuntungan di tempat lain.

Waspadai pula tawaran yang menjanjikan hasil besar, cepat, dan pasti. Pertumbuhan yang sehat membutuhkan waktu, dan peluang hasil yang tinggi selalu disertai risiko yang tinggi.

Langkah hari ini: tentukan satu nominal yang sanggup kamu sisihkan setiap minggu tanpa putus selama tiga bulan.''',
    ),
    (
      slug: 'waspada-penipuan',
      category: 'Keamanan',
      title: 'Kenali Tanda Pinjol Ilegal dan Investasi Bodong',
      description:
          'Penipu mengandalkan rasa panik dan rasa ingin cepat kaya. Beberapa tanda ini membantu kamu berhenti tepat waktu.',
      content: '''
Penipuan keuangan jarang terlihat mencurigakan di awal. Pesannya rapi, admin ramah, dan testimoninya meyakinkan. Karena itu, jangan menilai dari tampilan. Nilailah dari cara mereka meminta uang dan datamu.

Pinjaman ilegal biasanya menawarkan diri lewat pesan pribadi, menjanjikan pencairan tanpa syarat, dan meminta akses ke kontak serta galeri ponsel. Data itulah yang nantinya dipakai untuk menekan ketika menagih. Biayanya pun sering tidak dijelaskan sejak awal.

Investasi bodong punya ciri lain. Hasilnya disebut pasti dan jauh di atas kewajaran, kamu didesak bergabung hari ini, dan ada bonus bila mengajak teman. Jika keuntungan anggota lama berasal dari setoran anggota baru, sistemnya akan runtuh ketika anggota baru berhenti datang.

Sebelum mengirim uang, periksa legalitasnya melalui kanal resmi Otoritas Jasa Keuangan, misalnya Kontak OJK 157. Cocokkan nama perusahaan, situs, dan aplikasinya, karena penipu kerap meniru nama yang mirip dengan lembaga resmi.

Jaga juga kunci rumah digitalmu. Jangan pernah memberikan kode OTP, PIN, atau kata sandi kepada siapa pun, termasuk orang yang mengaku petugas bank. Jika telanjur, segera hubungi bank lewat nomor resmi dan simpan semua bukti percakapan.

Langkah hari ini: periksa izin aplikasi di ponselmu dan cabut akses kontak dari aplikasi yang tidak membutuhkannya.''',
    ),
    (
      slug: 'tujuan-keuangan',
      category: 'Perencanaan',
      title: 'Ubah Keinginan Menabung Menjadi Tujuan yang Bisa Dihitung',
      description:
          'Niat menabung sering kandas karena tidak punya bentuk. Beri angka dan tanggal, lalu pecah menjadi langkah kecil.',
      content: '''
Kalimat "aku mau lebih rajin menabung" terdengar baik, tetapi sulit dijalankan. Tidak ada cara untuk tahu apakah kamu sudah berhasil. Tujuan yang kuat menjawab tiga hal, yaitu untuk apa, berapa, dan kapan.

Bandingkan dengan ini: "Aku mengumpulkan Rp 3.000.000 untuk kursus dalam enam bulan." Sekarang kamu bisa menghitungnya. Berarti Rp 500.000 per bulan, atau kira-kira Rp 17.000 per hari. Angka harian terasa jauh lebih mungkin daripada tiga juta sekaligus.

Periksa apakah angka itu masuk akal dengan uang yang kamu punya. Kalau terlalu berat, perpanjang waktunya atau kecilkan targetnya. Target yang bisa dicapai membuatmu bertahan, sedangkan target yang mustahil membuatmu berhenti di minggu kedua.

Batasi jumlah tujuan yang berjalan bersamaan. Satu tujuan utama dan satu tujuan kecil sudah cukup. Terlalu banyak target membuat setoran tersebar tipis dan kemajuannya tidak terlihat.

Buat kemajuan itu tampak. Catat setiap setoran, tandai saat mencapai 25, 50, dan 75 persen, lalu rayakan dengan cara yang murah. Rasa maju adalah bahan bakar terbaik untuk terus melanjutkan.

Kalau ada bulan yang meleset, jangan mengulang dari nol. Hitung ulang sisa target dengan sisa waktu, lalu lanjutkan dari tempatmu berada.

Langkah hari ini: tulis satu tujuan lengkap dengan nominal dan tanggalnya.''',
    ),
    (
      slug: 'langganan-digital',
      category: 'Gaya Hidup Hemat',
      title: 'Bersih-Bersih Langganan Digital yang Diam-Diam Menagih',
      description:
          'Musik, film, penyimpanan awan, dan aplikasi premium menagih otomatis. Berapa yang masih benar-benar kamu pakai?',
      content: '''
Langganan dirancang agar mudah dimulai dan mudah dilupakan. Masa percobaan berakhir, kartu ditagih otomatis, dan nominalnya cukup kecil sehingga tidak memancing perhatian. Tiga layanan seharga Rp 50.000 berarti Rp 150.000 sebulan, atau Rp 1.800.000 setahun.

Mulailah dengan membuat daftar. Periksa mutasi rekening, riwayat dompet digital, serta menu langganan di toko aplikasi ponselmu. Catat nama layanan, harga, tanggal tagihan, dan kapan terakhir kali kamu memakainya.

Setelah itu, bagi menjadi tiga kelompok. Pertahankan yang dipakai setiap minggu. Hentikan yang tidak kamu buka selama sebulan terakhir. Untuk yang berada di tengah, coba berhenti dulu. Kalau dalam sebulan kamu tidak merindukannya, berarti keputusanmu tepat.

Untuk layanan yang dipertahankan, cari cara yang lebih hemat dan tetap resmi. Banyak layanan punya paket pelajar atau paket keluarga. Paket tahunan sering lebih murah per bulan, tetapi pilih hanya jika kamu yakin akan memakainya sepanjang tahun.

Cegah penumpukan di kemudian hari. Setiap kali memulai masa percobaan gratis, pasang pengingat dua hari sebelum berakhir. Kamu juga bisa menerapkan aturan satu masuk, satu keluar, sehingga jumlah langganan tidak bertambah.

Langkah hari ini: hentikan satu langganan yang tidak kamu pakai dan pindahkan biayanya ke tabungan.''',
    ),
    (
      slug: 'kebiasaan-mencatat',
      category: 'Kebiasaan',
      title: 'Mencatat Pengeluaran: Kebiasaan Dua Menit yang Mengubah Banyak Hal',
      description:
          'Kamu tidak bisa mengatur apa yang tidak kamu lihat. Mencatat adalah langkah paling sederhana untuk memegang kendali.',
      content: '''
Ketika ditanya ke mana uang bulan lalu pergi, banyak orang hanya bisa mengingat pengeluaran besar. Sisanya menguap menjadi "entahlah". Catatan pengeluaran mengubah tebakan itu menjadi data.

Waktu terbaik untuk mencatat adalah saat itu juga, sebelum ponsel kembali ke saku. Menunda sampai malam membuat banyak hal kecil terlupa. Dua menit sehari sudah cukup, dan makin lama makin terasa otomatis.

Tempelkan kebiasaan ini pada sesuatu yang sudah rutin. Misalnya, mencatat setelah menerima kembalian atau sebelum menyikat gigi. Kebiasaan baru lebih mudah bertahan jika menumpang pada kebiasaan lama.

Jangan mengejar kesempurnaan. Selisih beberapa ribu rupiah bukan masalah. Kalau terlewat sehari, lanjutkan besok tanpa harus menambal semuanya. Catatan yang sederhana tetapi berjalan lama lebih bernilai daripada catatan rinci yang berhenti di hari kelima.

Luangkan waktu sekali seminggu untuk membaca hasilnya. Cari satu kategori yang lebih besar dari dugaanmu, lalu pilih satu perubahan kecil untuk minggu berikutnya. Tanpa langkah ini, catatan hanya menjadi arsip.

Yang terpenting, jujurlah pada diri sendiri. Catatan ini bukan alat untuk menghukum, melainkan peta. Peta yang menunjukkan jalan yang salah tetap lebih berguna daripada tidak punya peta sama sekali.

Langkah hari ini: catat semua pengeluaranmu sejak pagi, termasuk parkir dan camilan.''',
    ),
  ];
}
