/// Model ringkas untuk daftar katalog.
class BukuRingkas {
  final int id;
  final String judul;
  final String pengarang;
  final String penerbit;
  final String kategori;
  final String? sampulUrl;
  final int tersedia;
  final String statusLabel;

  BukuRingkas({
    required this.id,
    required this.judul,
    required this.pengarang,
    required this.penerbit,
    required this.kategori,
    required this.tersedia,
    required this.statusLabel,
    this.sampulUrl,
  });

  factory BukuRingkas.fromJson(Map<String, dynamic> json) {
    return BukuRingkas(
      id: json['id'] as int,
      judul: json['judul']?.toString() ?? '',
      pengarang: json['pengarang']?.toString() ?? '',
      penerbit: json['penerbit']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? '',
      sampulUrl: json['sampul_url'] as String?,
      tersedia: json['tersedia'] as int? ?? 0,
      statusLabel: json['status_label']?.toString() ?? '',
    );
  }
}

class StokBuku {
  final int total;
  final int tersedia;
  final int dipinjam;
  final int rusakHilang;

  StokBuku({
    required this.total,
    required this.tersedia,
    required this.dipinjam,
    required this.rusakHilang,
  });

  factory StokBuku.fromJson(Map<String, dynamic> json) {
    return StokBuku(
      total: json['total'] as int? ?? 0,
      tersedia: json['tersedia'] as int? ?? 0,
      dipinjam: json['dipinjam'] as int? ?? 0,
      rusakHilang: json['rusak_hilang'] as int? ?? 0,
    );
  }
}

/// Status permintaan peminjaman yang sedang berjalan milik siswa yang login
/// untuk buku ini (kalau ada) — dipakai untuk mengatur tombol "Pinjam Buku Ini".
class PermintaanAktif {
  /// 'Menunggu' | 'Disetujui'
  final String status;
  final String kodePermintaan;

  PermintaanAktif({required this.status, required this.kodePermintaan});

  factory PermintaanAktif.fromJson(Map<String, dynamic> json) {
    return PermintaanAktif(
      status: json['status']?.toString() ?? '',
      kodePermintaan: json['kode_permintaan']?.toString() ?? '',
    );
  }
}

/// Model lengkap untuk halaman Detail Buku.
///
/// CATATAN: sengaja TIDAK ada field lokasi rak (rak/blok/kolom) —
/// fitur "Lokasi Rak Buku" dilewatkan sesuai revisi desain.
class BukuDetail {
  final int id;
  final String kodeBuku;
  final String? isbn;
  final String judul;
  final String pengarang;
  final String penerbit;
  final String tahunTerbit;
  final String kategori;
  final String? sampulUrl;
  final String? deskripsi;
  final StokBuku stok;
  final bool stokTersedia;
  final PermintaanAktif? permintaanAktif;

  BukuDetail({
    required this.id,
    required this.kodeBuku,
    required this.judul,
    required this.pengarang,
    required this.penerbit,
    required this.tahunTerbit,
    required this.kategori,
    required this.stok,
    required this.stokTersedia,
    this.isbn,
    this.sampulUrl,
    this.deskripsi,
    this.permintaanAktif,
  });

  factory BukuDetail.fromJson(Map<String, dynamic> json) {
    return BukuDetail(
      id: json['id'] as int,
      kodeBuku: json['kode_buku']?.toString() ?? '',
      isbn: json['isbn'] as String?,
      judul: json['judul']?.toString() ?? '',
      pengarang: json['pengarang']?.toString() ?? '',
      penerbit: json['penerbit']?.toString() ?? '',
      tahunTerbit: json['tahun_terbit']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? '',
      sampulUrl: json['sampul_url'] as String?,
      deskripsi: json['deskripsi'] as String?,
      stok: StokBuku.fromJson(json['stok'] as Map<String, dynamic>? ?? {}),
      stokTersedia: json['stok_tersedia'] as bool? ?? false,
      permintaanAktif: json['permintaan_aktif'] != null
          ? PermintaanAktif.fromJson(json['permintaan_aktif'] as Map<String, dynamic>)
          : null,
    );
  }
}
