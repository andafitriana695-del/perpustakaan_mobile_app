import 'package:flutter/material.dart';

import '../config/theme.dart';

/// Badge status peminjaman & permintaan peminjaman:
/// Dipinjam/Menunggu (kuning/biru), Terlambat/Ditolak (merah), Selesai/Disetujui (hijau).
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    late final Color fg;
    late final Color bg;
    late final IconData icon;
    late final String label;

    switch (status) {
      case 'Selesai':
        fg = AppColors.success;
        bg = AppColors.successBg;
        icon = Icons.check_circle;
        label = 'SELESAI';
        break;
      case 'Disetujui':
        fg = AppColors.success;
        bg = AppColors.successBg;
        icon = Icons.check_circle;
        label = 'DISETUJUI';
        break;
      case 'Terlambat':
        fg = AppColors.danger;
        bg = AppColors.dangerBg;
        icon = Icons.error;
        label = 'TERLAMBAT';
        break;
      case 'Ditolak':
        fg = AppColors.danger;
        bg = AppColors.dangerBg;
        icon = Icons.cancel;
        label = 'DITOLAK';
        break;
      case 'Menunggu':
        fg = AppColors.info;
        bg = AppColors.infoBg;
        icon = Icons.hourglass_top_rounded;
        label = 'MENUNGGU';
        break;
      default:
        fg = AppColors.warning;
        bg = AppColors.warningBg;
        icon = Icons.access_time_filled;
        label = 'DIPINJAM';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
