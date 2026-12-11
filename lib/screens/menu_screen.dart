import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/dialogs.dart';
import 'login_screen.dart';
import 'main_shell.dart';

/// Tab "Menu" — kumpulan akses cepat & pengaturan (tidak ada mockup khusus,
/// dibuat konsisten dengan gaya visual layar lain).
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showLogoutDialog(context);
    if (!confirmed || !context.mounted) return;

    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final anggota = context.watch<AuthProvider>().anggota;

    return Scaffold(
      appBar: AppBar(title: const Text('Menu')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(anggota?.nama ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 2),
                Text('NIS: ${anggota?.nis ?? '-'}', style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _MenuTile(
            icon: Icons.menu_book_outlined,
            label: 'Katalog Buku',
            onTap: () => MainShell.of(context)?.goToTab(1),
          ),
          _MenuTile(
            icon: Icons.access_time_outlined,
            label: 'Riwayat Peminjaman',
            onTap: () => MainShell.of(context)?.goToTab(2),
          ),
          _MenuTile(
            icon: Icons.person_outline,
            label: 'Profil Saya',
            onTap: () => MainShell.of(context)?.goToTab(3),
          ),
          _MenuTile(
            icon: Icons.help_outline,
            label: 'Pusat Bantuan',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Hubungi petugas perpustakaan untuk bantuan.')),
              );
            },
          ),
          _MenuTile(
            icon: Icons.info_outline,
            label: 'Tentang Aplikasi',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Perpustakaan SMPS IT Ibu Harapan',
                applicationVersion: '1.0.0',
              );
            },
          ),
          _MenuTile(
            icon: Icons.logout,
            label: 'Keluar',
            danger: true,
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  const _MenuTile({required this.icon, required this.label, required this.onTap, this.danger = false});

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.textPrimary;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          leading: Icon(icon, color: color),
          title: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          trailing: Icon(Icons.chevron_right, color: color.withValues(alpha: 0.6)),
          onTap: onTap,
        ),
      ),
    );
  }
}
