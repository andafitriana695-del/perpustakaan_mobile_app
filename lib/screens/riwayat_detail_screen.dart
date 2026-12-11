import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config/theme.dart';
import '../models/peminjaman.dart';
import '../widgets/buku_cover.dart';
import '../widgets/status_badge.dart';

class RiwayatDetailScreen extends StatelessWidget {
  final RiwayatPeminjaman item;

  const RiwayatDetailScreen({super.key, required this.item});

  String _fmt(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    try {
      return DateFormat('d MMMM yyyy', 'id_ID').format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Peminjaman')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 84, child: BukuCover(url: item.buku.sampulUrl)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.buku.judul, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5)),
                        const SizedBox(height: 4),
                        Text(item.buku.pengarang, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5)),
                        const SizedBox(height: 10),
                        StatusBadge(status: item.status),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Informasi Peminjaman', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
                  const SizedBox(height: 12),
                  _Row('Kode Peminjaman', item.kodePeminjaman),
                  _Row('Jumlah', '${item.jumlah} eksemplar'),
                  _Row('Tanggal Dipinjam', _fmt(item.tanggalPeminjaman)),
                  _Row('Jatuh Tempo', _fmt(item.tanggalJatuhTempo)),
                  _Row('Tanggal Dikembalikan', item.tanggalDikembalikan != null ? _fmt(item.tanggalDikembalikan) : '-'),
                  if (item.denda != null && item.denda! > 0)
                    _Row('Denda', 'Rp ${NumberFormat('#,###', 'id_ID').format(item.denda)}', valueColor: AppColors.danger),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.infoBg, borderRadius: BorderRadius.circular(12)),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.primary, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Jika ada kesalahan data peminjaman, silakan hubungi petugas perpustakaan.',
                      style: TextStyle(fontSize: 12.5, color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _Row(this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: valueColor ?? AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
