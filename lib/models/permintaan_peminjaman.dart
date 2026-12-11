class BukuPermintaan {
  final int id;
  final String judul;
  final String pengarang;
  final String? sampulUrl;

  BukuPermintaan({
    required this.id,
    required this.judul,
    required this.pengarang,
    this.sampulUrl,
  });

  factory BukuPermintaan.fromJson(Map<String, dynamic> json) {
    return BukuPermintaan(
      id: json['id'] as int,
      judul: json['judul']?.toString() ?? '',
      pengarang: json['pengarang']?.toString() ?? '',
      sampulUrl: json['sampul_url'] as String?,
    );
  }
}

/// Permintaan peminjaman buku yang diajukan siswa dari mobile app,
/// menunggu disetujui/ditolak petugas lewat web admin.
class PermintaanPeminjaman {
  final int id;
  final String kodePermintaan;
  final BukuPermintaan buku;
  final int jumlah;

  /// 'Menunggu' | 'Disetujui' | 'Ditolak'
  final String status;
  final String? catatanPetugas;
  final String tanggalPermintaan;
  final String? tanggalDiproses;

  PermintaanPeminjaman({
    required this.id,
    required this.kodePermintaan,
    required this.buku,
    required this.jumlah,
    required this.status,
    required this.tanggalPermintaan,
    this.catatanPetugas,
    this.tanggalDiproses,
  });

  factory PermintaanPeminjaman.fromJson(Map<String, dynamic> json) {
    return PermintaanPeminjaman(
      id: json['id'] as int,
      kodePermintaan: json['kode_permintaan']?.toString() ?? '',
      buku: BukuPermintaan.fromJson(json['buku'] as Map<String, dynamic>? ?? {}),
      jumlah: json['jumlah'] as int? ?? 1,
      status: json['status']?.toString() ?? '',
      catatanPetugas: json['catatan_petugas'] as String?,
      tanggalPermintaan: json['tanggal_permintaan']?.toString() ?? '',
      tanggalDiproses: json['tanggal_diproses'] as String?,
    );
  }
}
