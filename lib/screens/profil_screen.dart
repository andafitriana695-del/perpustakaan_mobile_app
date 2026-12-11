import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/dialogs.dart';
import '../widgets/stat_tile.dart';
import 'login_screen.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await context.read<AuthProvider>().fetchProfil();
      } catch (_) {
        // biarkan data lama (dari login) tetap tampil kalau refresh gagal
      } finally {
        if (mounted) setState(() => _loading = false);
      }
    });
  }

  Future<void> _logout() async {
    final confirmed = await showLogoutDialog(context);
    if (!confirmed || !mounted) return;

    await context.read<AuthProvider>().logout();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final anggota = auth.anggota;
    final ringkasan = auth.ringkasan;

    if (anggota == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => context.read<AuthProvider>().fetchProfil(),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 90),
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(22), bottomRight: Radius.circular(22)),
                  image: DecorationImage(
                    image: AssetImage('assets/images/profil_bg.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Profil', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                            Text('Informasi akun dan data diri', style: TextStyle(color: Colors.white70, fontSize: 12.5)),
                          ],
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.settings_outlined, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Container(
                          width: 66,
                          height: 66,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.person, color: AppColors.primary, size: 36),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(anggota.nama, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                                child: const Text('Siswa', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(height: 6),
                              const Text('SMPS IT IBU HARAPAN', style: TextStyle(color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Card(
                      title: 'Data Diri',
                      icon: Icons.badge_outlined,
                      child: Column(
                        children: [
                          _DataRow(Icons.badge_outlined, 'NIS', anggota.nis),
                          _DataRow(Icons.person_outline, 'Nama Lengkap', anggota.nama),
                          _DataRow(Icons.school_outlined, 'Kelas', anggota.kelas),
                          _DataRow(Icons.mail_outline, 'Email', anggota.email ?? '-'),
                          _DataRow(Icons.phone_outlined, 'No. HP', anggota.noHp ?? '-', showDivider: false),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _Card(
                      title: 'Informasi Keanggotaan',
                      icon: Icons.credit_card_outlined,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Tanggal Bergabung', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                    const SizedBox(height: 4),
                                    Text(anggota.tanggalBergabung ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text('Status Keanggotaan', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(color: AppColors.successBg, borderRadius: BorderRadius.circular(20)),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.check_circle, size: 13, color: AppColors.success),
                                        const SizedBox(width: 4),
                                        Text(anggota.statusKeanggotaan, style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: AppColors.infoBg, borderRadius: BorderRadius.circular(10)),
                            child: const Row(
                              children: [
                                Icon(Icons.info_outline, size: 15, color: AppColors.primary),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text('Akun ini digunakan untuk mengakses layanan perpustakaan.', style: TextStyle(fontSize: 11.5, color: AppColors.textPrimary)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _Card(
                      title: 'Ringkasan Aktivitas',
                      icon: Icons.bar_chart_rounded,
                      child: Column(
                        children: [
                          if (_loading)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                            )
                          else
                            Row(
                              children: [
                                Expanded(
                                  child: StatTile(
                                    icon: Icons.menu_book_outlined,
                                    color: AppColors.primary,
                                    background: AppColors.infoBg,
                                    value: '${ringkasan?.sedangDipinjam ?? 0}',
                                    label: 'Sedang Dipinjam',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: StatTile(
                                    icon: Icons.check_circle_outline,
                                    color: AppColors.success,
                                    background: AppColors.successBg,
                                    value: '${ringkasan?.selesaiDipinjam ?? 0}',
                                    label: 'Selesai Dipinjam',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: StatTile(
                                    icon: Icons.access_time,
                                    color: AppColors.warning,
                                    background: AppColors.warningBg,
                                    value: '${ringkasan?.terlambat ?? 0}',
                                    label: 'Terlambat',
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.textSecondary),
                              const SizedBox(width: 6),
                              Text(
                                'Peminjaman terakhir: ${ringkasan?.peminjamanTerakhir ?? '-'}',
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          _MenuItem(icon: Icons.lock_outline, label: 'Ubah Password', onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Fitur ubah password segera hadir.')),
                            );
                          }),
                          _MenuItem(icon: Icons.help_outline, label: 'Pusat Bantuan', onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Hubungi petugas perpustakaan untuk bantuan.')),
                            );
                          }),
                          _MenuItem(icon: Icons.info_outline, label: 'Tentang Aplikasi', onTap: () {
                            showAboutDialog(
                              context: context,
                              applicationName: 'Perpustakaan SMPS IT Ibu Harapan',
                              applicationVersion: '1.0.0',
                            );
                          }),
                          _MenuItem(icon: Icons.logout, label: 'Keluar', danger: true, showDivider: false, onTap: _logout),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _Card({required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  const _DataRow(this.icon, this.label, this.value, {this.showDivider = true});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(icon, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 10),
              SizedBox(width: 96, child: Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary))),
              const Text(':  ', style: TextStyle(color: AppColors.textSecondary)),
              Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1, color: AppColors.border),
      ],
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
  final bool showDivider;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.textPrimary;

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 12),
                Expanded(child: Text(label, style: TextStyle(fontSize: 14, color: color, fontWeight: FontWeight.w500))),
                Icon(Icons.chevron_right, size: 18, color: color.withValues(alpha: 0.6)),
              ],
            ),
          ),
        ),
        if (showDivider) const Divider(height: 1, color: AppColors.border, indent: 16, endIndent: 16),
      ],
    );
  }
}
