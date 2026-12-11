import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../models/buku.dart';
import '../providers/katalog_provider.dart';
import '../providers/permintaan_provider.dart';
import '../services/api_service.dart';
import '../widgets/buku_cover.dart';
import '../widgets/dialogs.dart';
import '../widgets/stat_tile.dart';

/// Halaman Detail Buku — meniru mobile/detail-buku.jpeg, DENGAN REVISI:
/// section "Lokasi Rak Buku" (rak/blok/kolom) SENGAJA DILEWATKAN sesuai
/// permintaan (ditandai coretan hijau pada mockup).
class DetailBukuScreen extends StatefulWidget {
  final int bukuId;

  const DetailBukuScreen({super.key, required this.bukuId});

  @override
  State<DetailBukuScreen> createState() => _DetailBukuScreenState();
}

class _DetailBukuScreenState extends State<DetailBukuScreen> {
  late Future<BukuDetail> _future;
  bool _isAjukan = false;

  @override
  void initState() {
    super.initState();
    _muatDetail();
  }

  void _muatDetail() {
    _future = context.read<KatalogProvider>().loadDetail(widget.bukuId);
  }

  Future<void> _ajukanPinjam(BukuDetail buku) async {
    setState(() => _isAjukan = true);

    try {
      await context.read<PermintaanProvider>().ajukan(buku.id);

      if (!mounted) return;

      await showInfoDialog(
        context,
        title: 'Permintaan Terkirim',
        message: 'Permintaan peminjaman "${buku.judul}" berhasil diajukan. '
            'Silakan tunggu konfirmasi dari petugas perpustakaan.',
        icon: Icons.check_circle_outline_rounded,
        iconColor: AppColors.success,
        iconBg: AppColors.successBg,
      );

      if (!mounted) return;
      setState(_muatDetail);
    } on ApiException catch (e) {
      if (!mounted) return;
      await showInfoDialog(
        context,
        title: 'Tidak Bisa Mengajukan',
        message: e.message,
        icon: Icons.error_outline_rounded,
        iconColor: AppColors.danger,
        iconBg: AppColors.dangerBg,
      );
    } catch (_) {
      if (!mounted) return;
      await showInfoDialog(
        context,
        title: 'Gagal Mengajukan',
        message: 'Tidak dapat terhubung ke server. Periksa koneksi Anda dan coba lagi.',
        icon: Icons.wifi_off_rounded,
        iconColor: AppColors.danger,
        iconBg: AppColors.dangerBg,
      );
    } finally {
      if (mounted) setState(() => _isAjukan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Detail Buku'),
            SizedBox(height: 4),
            Text('Informasi lengkap buku', style: TextStyle(color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.normal)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fitur bagikan segera hadir.')),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<BukuDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Gagal memuat detail buku.\n${snapshot.error}', textAlign: TextAlign.center),
              ),
            );
          }

          final buku = snapshot.data!;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 110, child: BukuCover(url: buku.sampulUrl)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  buku.judul,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 10),
                                _InfoRow(label: 'Penulis', value: buku.pengarang),
                                _InfoRow(label: 'Penerbit', value: buku.penerbit),
                                _InfoRow(label: 'Tahun Terbit', value: buku.tahunTerbit),
                                _InfoRow(label: 'ISBN', value: (buku.isbn != null && buku.isbn!.isNotEmpty) ? buku.isbn! : '-'),
                                const SizedBox(height: 6),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(
                                      width: 84,
                                      child: Text('Kategori', style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                      decoration: BoxDecoration(color: AppColors.infoBg, borderRadius: BorderRadius.circular(20)),
                                      child: Text(
                                        buku.kategori,
                                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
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
                            const Row(
                              children: [
                                Icon(Icons.inventory_2_outlined, color: AppColors.primary, size: 18),
                                SizedBox(width: 8),
                                Text('Informasi Ketersediaan Stok', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: StatTile(
                                    icon: Icons.layers_outlined,
                                    color: AppColors.success,
                                    background: AppColors.successBg,
                                    value: '${buku.stok.total}',
                                    label: 'Total',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: StatTile(
                                    icon: Icons.check_circle_outline,
                                    color: AppColors.success,
                                    background: AppColors.successBg,
                                    value: '${buku.stok.tersedia}',
                                    label: 'Tersedia',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: StatTile(
                                    icon: Icons.access_time,
                                    color: AppColors.warning,
                                    background: AppColors.warningBg,
                                    value: '${buku.stok.dipinjam}',
                                    label: 'Dipinjam',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: StatTile(
                                    icon: Icons.menu_book_outlined,
                                    color: AppColors.danger,
                                    background: AppColors.dangerBg,
                                    value: '${buku.stok.rusakHilang}',
                                    label: 'Rusak / Hilang',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: buku.stokTersedia ? AppColors.successBg : AppColors.dangerBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    buku.stokTersedia ? Icons.check_circle : Icons.cancel,
                                    color: buku.stokTersedia ? AppColors.success : AppColors.danger,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          buku.stokTersedia ? 'Stok tersedia' : 'Stok habis',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: buku.stokTersedia ? AppColors.success : AppColors.danger,
                                          ),
                                        ),
                                        Text(
                                          buku.stokTersedia
                                              ? 'Buku ini dapat dipinjam.'
                                              : 'Semua eksemplar sedang dipinjam / tidak tersedia.',
                                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        // NOTE: Section "Lokasi Rak Buku" (rak/blok/kolom) sengaja
                        // TIDAK ditampilkan di sini sesuai revisi permintaan.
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
                            const Row(
                              children: [
                                Icon(Icons.description_outlined, color: AppColors.primary, size: 18),
                                SizedBox(width: 8),
                                Text('Deskripsi Buku', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              (buku.deskripsi == null || buku.deskripsi!.isEmpty)
                                  ? 'Belum ada deskripsi untuk buku ini.'
                                  : buku.deskripsi!,
                              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: _buildTombolPinjam(buku),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTombolPinjam(BukuDetail buku) {
    final permintaan = buku.permintaanAktif;

    if (permintaan != null && permintaan.status == 'Menunggu') {
      return ElevatedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.hourglass_top_rounded, size: 18),
        label: const Text('Menunggu Persetujuan Petugas'),
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: AppColors.warning,
          disabledForegroundColor: Colors.white,
        ),
      );
    }

    if (permintaan != null && permintaan.status == 'Disetujui') {
      return ElevatedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
        label: const Text('Disetujui — Ambil ke Petugas'),
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: AppColors.success,
          disabledForegroundColor: Colors.white,
        ),
      );
    }

    if (!buku.stokTersedia) {
      return const ElevatedButton(
        onPressed: null,
        child: Text('Stok Tidak Tersedia'),
      );
    }

    return ElevatedButton.icon(
      onPressed: _isAjukan ? null : () => _ajukanPinjam(buku),
      icon: _isAjukan
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : const Icon(Icons.bookmark_add_outlined, size: 18),
      label: Text(_isAjukan ? 'Mengirim Permintaan...' : 'Pinjam Buku Ini'),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
