class Anggota {
  final int id;
  final String nis;
  final String nama;
  final String jenisKelamin;
  final String kelas;
  final String alamat;
  final String? email;
  final String? noHp;
  final String? tanggalBergabung;
  final String statusKeanggotaan;

  Anggota({
    required this.id,
    required this.nis,
    required this.nama,
    required this.jenisKelamin,
    required this.kelas,
    required this.alamat,
    this.email,
    this.noHp,
    this.tanggalBergabung,
    this.statusKeanggotaan = 'Aktif',
  });

  factory Anggota.fromJson(Map<String, dynamic> json) {
    return Anggota(
      id: json['id'] as int,
      nis: json['nis']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      jenisKelamin: json['jenis_kelamin']?.toString() ?? '',
      kelas: json['kelas']?.toString() ?? '',
      alamat: json['alamat']?.toString() ?? '',
      email: json['email'] as String?,
      noHp: json['no_hp'] as String?,
      tanggalBergabung: json['tanggal_bergabung'] as String?,
      statusKeanggotaan: json['status_keanggotaan']?.toString() ?? 'Aktif',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nis': nis,
      'nama': nama,
      'jenis_kelamin': jenisKelamin,
      'kelas': kelas,
      'alamat': alamat,
      'email': email,
      'no_hp': noHp,
      'tanggal_bergabung': tanggalBergabung,
      'status_keanggotaan': statusKeanggotaan,
    };
  }
}

class RingkasanAktivitas {
  final int sedangDipinjam;
  final int selesaiDipinjam;
  final int terlambat;
  final String? peminjamanTerakhir;

  RingkasanAktivitas({
    required this.sedangDipinjam,
    required this.selesaiDipinjam,
    required this.terlambat,
    this.peminjamanTerakhir,
  });

  factory RingkasanAktivitas.fromJson(Map<String, dynamic> json) {
    return RingkasanAktivitas(
      sedangDipinjam: json['sedang_dipinjam'] as int? ?? 0,
      selesaiDipinjam: json['selesai_dipinjam'] as int? ?? 0,
      terlambat: json['terlambat'] as int? ?? 0,
      peminjamanTerakhir: json['peminjaman_terakhir'] as String?,
    );
  }
}
