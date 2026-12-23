// ============================================================================
// KONSEP DASAR — APA ITU MODEL?
//   - Model itu ibarat "formulir kosong / cetakan" untuk menentukan 1 data transaksi
//     harus punya kolom apa saja (judul, nominal, jenis, kategori, tanggal, catatan, dll).
//   - Kenapa perlu toMap(), fromMap(), dan toFirestore()? Karena di Dart data berupa Objek,
//     sedangkan database SQLite dan Firestore cuma paham format Map/JSON (pasangan "nama kolom : isinya").
//
// RINGKASAN FILE: lib/models/transaction_model.dart
// Peran: Cetakan (blueprint) data untuk satu catatan transaksi di Homely.
// Terhubung dengan:
//   - local_db_service.dart & firestore_service.dart (simpan/ambil data)
//   - transaction_controller.dart & report_controller.dart (olah daftar transaksi)
//   - transaction_form_view.dart & transaction_card.dart (input & tampilan UI)
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "Ini cetakan data 1 transaksi. Karena SQLite & Firestore cuma paham format Map
//    (seperti JSON), file ini punya penerjemah toMap(), fromMap(), dan toFirestore()."
// ============================================================================

// Class TransactionModel mewakili 1 catatan pemasukan atau pengeluaran.
// Dipakai setiap kali aplikasi membuat, menyimpan, membaca, mengubah, atau menampilkan transaksi.
class TransactionModel {
  // ID unik transaksi (dibuat dari timestamp milidetik seperti KTP, biar tiap catatan nggak tertukar).
  final String id;
  // UID akun Firebase Auth pemilik transaksi (supaya catatan kita nggak kecampur punya akun lain).
  final String userId;
  // Nama atau judul transaksi (contoh: "Belanja Sayur").
  final String title;
  // Nominal uang transaksi dalam bentuk angka desimal (double) agar aman untuk perhitungan.
  final double amount;
  // Jenis transaksi: bernilai 'income' (pemasukan) atau 'expense' (pengeluaran).
  final String type; // 'income' atau 'expense'
  // Nama kategori transaksi (contoh: 'Belanja Dapur', 'Uang Bulanan').
  final String category; // 'Dapur', 'Tagihan', 'Anak', 'Arisan', 'Bulanan', dll
  // Tanggal terjadinya transaksi dalam tipe DateTime Dart.
  final DateTime date;
  // Catatan tambahan opsional yang diisi pengguna (boleh kosong).
  final String note;
  // Penanda sinkronisasi lokal di HP: 1 = sudah terkirim ke Firestore, 0 = baru tersimpan offline di SQLite.
  final int isSynced; // 1 = sudah sinkron ke Firestore, 0 = baru di lokal SQLite

  // Constructor TransactionModel: dipanggil saat membuat 1 objek transaksi baru di form atau saat baca database.
  // Field bertanda 'required' wajib diisi; 'note' (default '') dan 'isSynced' (default 0) opsional.
  TransactionModel({
    // Wajib: ID unik transaksi.
    required this.id,
    // Wajib: UID akun Firebase pemilik transaksi.
    required this.userId,
    // Wajib: judul transaksi.
    required this.title,
    // Wajib: nominal uang transaksi.
    required this.amount,
    // Wajib: jenis transaksi ('income' atau 'expense').
    required this.type,
    // Wajib: nama kategori transaksi.
    required this.category,
    // Wajib: objek tanggal transaksi.
    required this.date,
    // Opsional: catatan tambahan default kosong.
    this.note = '',
    // Opsional: status sinkron default 0 (belum dikirim ke server Firestore).
    this.isSynced = 0,
  });

  // Konversi untuk SQLite
  // Dipanggil oleh LocalDbService & TransactionController sebelum menyimpan data ke tabel SQLite di HP.
  // Bahasa simpel: mengubah 1 objek transaksi menjadi daftar "nama kolom : isinya" (Map) berisi 9 kolom.
  Map<String, dynamic> toMap() {
    return {
      // Simpan ID unik transaksi.
      'id': id,
      // Simpan kode akun (UID) pemilik transaksi.
      'userId': userId,
      // Simpan nama/judul transaksi.
      'title': title,
      // Simpan jumlah uangnya.
      'amount': amount,
      // Simpan jenisnya ('income' atau 'expense').
      'type': type,
      // Simpan nama kategorinya.
      'category': category,
      // Ubah tanggal jadi tulisan teks ISO-8601 (contoh: "2026-12-22T15:30:00.000") karena SQLite tidak punya tipe DateTime khusus.
      'date': date.toIso8601String(),
      // Simpan catatan tambahan.
      'note': note,
      // Simpan status sinkronisasi (0 = belum terkirim, 1 = sudah sinkron).
      'isSynced': isSynced,
    };
  }

  // Factory constructor fromMap: kebalikannya toMap(), dipanggil saat membaca data mentah dari SQLite/Firestore.
  // Menerima Map<String, dynamic>, menghasilkan objek TransactionModel utuh yang siap ditampilkan di layar.
  // Catatan simbol '??' di bawah = nilai cadangan kalau data dari database kosong (null).
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      // Ambil ID transaksi dari map.
      id: map['id'],
      // Ambil UID pemilik dari map.
      userId: map['userId'],
      // Ambil judul transaksi dari map.
      title: map['title'],
      // 'as num' lalu '.toDouble()' memastikan nominal aman diubah ke double (karena dari SQLite/JSON bisa terbaca int atau double).
      amount: (map['amount'] as num).toDouble(),
      // Ambil jenis transaksi ('income'/'expense').
      type: map['type'],
      // Ambil kategori transaksi.
      category: map['category'],
      // DateTime.parse() mengubah balik tulisan teks tanggal ISO-8601 dari database menjadi objek DateTime Dart.
      date: DateTime.parse(map['date']),
      // Kalau catatan kosong/null di database, ganti jadi teks kosong '' biar tidak error.
      note: map['note'] ?? '',
      // Kalau dari Firestore tidak ada kolom isSynced, anggap sudah sinkron (1).
      isSynced: map['isSynced'] ?? 1,
    );
  }

  // Konversi untuk Cloud Firestore (tanpa kolom isSynced)
  // Dipanggil oleh FirestoreService.saveTransaction() saat mengunggah transaksi ke server Firebase.
  // Bahasa simpel: sama seperti toMap(), tapi kolom isSynced tidak ikut dikirim karena kalau sudah di server pasti sudah tersinkron.
  Map<String, dynamic> toFirestore() {
    return {
      // Simpan ID dokumen.
      'id': id,
      // Simpan UID pemilik.
      'userId': userId,
      // Simpan judul transaksi.
      'title': title,
      // Simpan nominal uang.
      'amount': amount,
      // Simpan jenis transaksi.
      'type': type,
      // Simpan kategori.
      'category': category,
      // Simpan tanggal dalam format teks ISO-8601 agar konsisten dan mudah diurutkan (orderBy) di Firestore.
      'date': date.toIso8601String(),
      // Simpan catatan tambahan.
      'note': note,
    };
  }
}
