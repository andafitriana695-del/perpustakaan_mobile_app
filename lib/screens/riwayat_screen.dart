import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../models/peminjaman.dart';
import '../providers/permintaan_provider.dart';
import '../providers/riwayat_provider.dart';
import '../widgets/buku_cover.dart';
import '../widgets/status_badge.dart';
import 'riwayat_detail_screen.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  static const _tabs = ['Semua', 'Dipinjam', 'Selesai', 'Diajukan'];

  String _activeTab = 'Semua';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RiwayatProvider>().load();
    });
  }

  void _selectTab(String tab) {
    setState(() => _activeTab = tab);

    if (tab == 'Diajukan') {
      context.read<PermintaanProvider>().load();
    } else {
      context.read<RiwayatProvider>().setStatusFilter(tab);
    }
  }

  String _fmt(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    try {
      return DateFormat('d MMMM yyyy', 'id_ID').format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }

  bool _isLewatTempo(RiwayatPeminjaman item) {
    if (!item.sedangDipinjam) return false;
    try {
      return DateTime.parse(item.tanggalJatuhTempo).isBefore(DateTime.now());
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final riwayatProvider = context.watch<RiwayatProvider>();
    final permintaanProvider = context.watch<PermintaanProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Peminjaman'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _selectTab(_activeTab),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(20),
          child: Padding(
            padding: EdgeInsets.only(left: 16, bottom: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Catatan semua buku yang pernah kamu pinjam', style: TextStyle(color: Colors.white70, fontSize: 12.5)),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: Row(
              children: _tabs.map((tab) {
                final selected = _activeTab == tab;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: OutlinedButton(
                      onPressed: () => _selectTab(tab),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: selected ? AppColors.primary : AppColors.surface,
                        foregroundColor: selected ? Colors.white : AppColors.textPrimary,
                        side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(
                        tab,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: _activeTab == 'Diajukan'
                ? _buildPermintaanBody(permintaanProvider)
                : _buildRiwayatBody(riwayatProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildRiwayatBody(RiwayatProvider provider) {
    if (provider.isLoading && provider.riwayat.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && provider.riwayat.isEmpty) {
      return Center(child: Text(provider.errorMessage!));
    }

    if (provider.riwayat.isEmpty) {
      return const Center(child: Text('Belum ada riwayat peminjaman.'));
    }

    return RefreshIndicator(
      onRefresh: provider.load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
        itemCount: provider.riwayat.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = provider.riwayat[index];
          final lewatTempo = _isLewatTempo(item);

          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => RiwayatDetailScreen(item: item)),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 64, child: BukuCover(url: item.buku.sampulUrl)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.buku.judul,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(Icons.person_outline, size: 13, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                item.buku.pengarang,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined, size: 12, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text('Dipinjam: ${_fmt(item.tanggalPeminjaman)}', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                          ],
                        ),
                        const SizedBox(height: 2),
                        if (item.sedangDipinjam)
                          Row(
                            children: [
                              Icon(Icons.event_busy, size: 12, color: lewatTempo ? AppColors.danger : AppColors.textSecondary),
                              const SizedBox(width: 4),
                              Text(
                                'Jatuh tempo: ${_fmt(item.tanggalJatuhTempo)}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: lewatTempo ? AppColors.danger : AppColors.textSecondary,
                                  fontWeight: lewatTempo ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ],
                          )
                        else
                          Row(
                            children: [
                              const Icon(Icons.event_available, size: 12, color: AppColors.textSecondary),
                              const SizedBox(width: 4),
                              Text('Dikembalikan: ${_fmt(item.tanggalDikembalikan)}', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                            ],
                          ),
                        const SizedBox(height: 8),
                        StatusBadge(status: item.status),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPermintaanBody(PermintaanProvider provider) {
    if (provider.isLoading && provider.permintaan.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && provider.permintaan.isEmpty) {
      return Center(child: Text(provider.errorMessage!));
    }

    if (provider.permintaan.isEmpty) {
      return const Center(child: Text('Belum ada permintaan peminjaman yang diajukan.'));
    }

    return RefreshIndicator(
      onRefresh: provider.load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
        itemCount: provider.permintaan.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = provider.permintaan[index];

          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 64, child: BukuCover(url: item.buku.sampulUrl)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.buku.judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Kode: ${item.kodePermintaan}',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, size: 12, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text('Diajukan: ${_fmt(item.tanggalPermintaan)}', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                        ],
                      ),
                      if (item.status == 'Ditolak' && item.catatanPetugas != null && item.catatanPetugas!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Alasan: ${item.catatanPetugas}',
                          style: const TextStyle(fontSize: 11.5, color: AppColors.danger, fontStyle: FontStyle.italic),
                        ),
                      ],
                      const SizedBox(height: 8),
                      StatusBadge(status: item.status),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
