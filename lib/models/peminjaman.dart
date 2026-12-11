class BukuRiwayat {
  final int id;
  final String judul;
  final String pengarang;
  final String? sampulUrl;

  BukuRiwayat({
    required this.id,
    required this.judul,
    required this.pengarang,
    this.sampulUrl,
  });

  factory BukuRiwayat.fromJson(Map<String, dynamic> json) {
    return BukuRiwayat(
      id: json['id'] as int,
      judul: json['judul']?.toString() ?? '',
      pengarang: json['pengarang']?.toString() ?? '',
      sampulUrl: json['sampul_url'] as String?,
    );
  }
}

/// Satu baris riwayat peminjaman (satu buku dalam satu transaksi peminjaman).
class RiwayatPeminjaman {
  final int id;
  final int peminjamanId;
  final String kodePeminjaman;
  final BukuRiwayat buku;
  final int jumlah;
  final String tanggalPeminjaman;
  final String tanggalJatuhTempo;
  final String status;
  final String? tanggalDikembalikan;
  final num? denda;

  RiwayatPeminjaman({
    required this.id,
    required this.peminjamanId,
    required this.kodePeminjaman,
    required this.buku,
    required this.jumlah,
    required this.tanggalPeminjaman,
    required this.tanggalJatuhTempo,
    required this.status,
    this.tanggalDikembalikan,
    this.denda,
  });

  bool get sedangDipinjam => status == 'Dipinjam' || status == 'Terlambat';

  factory RiwayatPeminjaman.fromJson(Map<String, dynamic> json) {
    return RiwayatPeminjaman(
      id: json['id'] as int,
      peminjamanId: json['peminjaman_id'] as int,
      kodePeminjaman: json['kode_peminjaman']?.toString() ?? '',
      buku: BukuRiwayat.fromJson(json['buku'] as Map<String, dynamic>? ?? {}),
      jumlah: json['jumlah'] as int? ?? 1,
      tanggalPeminjaman: json['tanggal_peminjaman']?.toString() ?? '',
      tanggalJatuhTempo: json['tanggal_jatuh_tempo']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      tanggalDikembalikan: json['tanggal_dikembalikan'] as String?,
      denda: json['denda'] as num?,
    );
  }
}
