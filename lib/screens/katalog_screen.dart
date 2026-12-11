import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../providers/katalog_provider.dart';
import '../widgets/buku_cover.dart';
import 'detail_buku_screen.dart';
import 'main_shell.dart';

const Map<String, IconData> _kategoriIcon = {
  'Semua': Icons.grid_view_rounded,
  'Pelajaran': Icons.menu_book_outlined,
  'Fiksi': Icons.star_border_rounded,
  'Non Fiksi': Icons.description_outlined,
  'Referensi': Icons.bookmark_border_rounded,
};

class KatalogScreen extends StatefulWidget {
  const KatalogScreen({super.key});

  @override
  State<KatalogScreen> createState() => _KatalogScreenState();
}

class _KatalogScreenState extends State<KatalogScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<KatalogProvider>().load();
    });
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      context.read<KatalogProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      context.read<KatalogProvider>().setSearch(value);
    });
  }

  Future<void> _openFilterSheet() async {
    final provider = context.read<KatalogProvider>();

    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Urutkan Buku', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              RadioGroup<String>(
                groupValue: provider.sort,
                onChanged: (value) {
                  if (value != null) {
                    context.read<KatalogProvider>().setSort(value);
                    Navigator.of(context).pop();
                  }
                },
                child: Column(
                  children: kSortLabel.entries.map((entry) {
                    return RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      value: entry.key,
                      activeColor: AppColors.primary,
                      title: Text(entry.value),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KatalogProvider>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(0, 8, 16, 22),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 56,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        } else {
                          MainShell.of(context)?.goToTab(0);
                        }
                      },
                    ),
                  ),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Katalog Buku',
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Temukan buku yang tersedia di perpustakaan',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Belum ada notifikasi baru.')),
                      );
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                        decoration: const InputDecoration(
                          hintText: 'Cari judul, pengarang, atau penerbit...',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _openFilterSheet,
                      icon: const Icon(Icons.tune_rounded, size: 18),
                      label: const Text('Filter'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.border),
                        backgroundColor: AppColors.surface,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: kKategoriFilter.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final label = kKategoriFilter[index];
                  final selected = provider.kategori == label;
                  return ChoiceChip(
                    showCheckmark: false,
                    avatar: Icon(
                      _kategoriIcon[label] ?? Icons.label_outline,
                      size: 16,
                      color: selected ? Colors.white : AppColors.primary,
                    ),
                    label: Text(label),
                    selected: selected,
                    onSelected: (_) => context.read<KatalogProvider>().setKategori(label),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                    backgroundColor: AppColors.surface,
                    side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Total ${provider.totalCount} buku',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                    ),
                  ),
                  InkWell(
                    onTap: _openFilterSheet,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Urutkan: ',
                            style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                          ),
                          Container(
                            padding: const EdgeInsets.only(left: 10, right: 6, top: 3, bottom: 3),
                            decoration: BoxDecoration(color: AppColors.infoBg, borderRadius: BorderRadius.circular(20)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  kSortLabel[provider.sort] ?? '-',
                                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12),
                                ),
                                const Icon(Icons.expand_more, size: 15, color: AppColors.primary),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: _buildBody(provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(KatalogProvider provider) {
    Widget child;
    String stateKey;

    if (provider.isLoading && provider.buku.isEmpty) {
      stateKey = 'loading';
      child = const Center(key: ValueKey('loading'), child: CircularProgressIndicator());
    } else if (provider.errorMessage != null && provider.buku.isEmpty) {
      stateKey = 'error';
      child = Center(
        key: const ValueKey('error'),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, color: AppColors.textSecondary, size: 40),
              const SizedBox(height: 12),
              Text(provider.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: provider.load, child: const Text('Coba lagi')),
            ],
          ),
        ),
      );
    } else if (provider.buku.isEmpty) {
      stateKey = 'empty';
      child = _buildEmptyState(provider);
    } else {
      stateKey = 'grid';
      child = Stack(
        key: const ValueKey('grid'),
        children: [
          _buildGrid(provider),
          if (provider.isLoading)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: provider.isLoading ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    color: AppColors.background.withValues(alpha: 0.72),
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(strokeWidth: 2.6),
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: KeyedSubtree(key: ValueKey(stateKey), child: child),
    );
  }

  Widget _buildEmptyState(KatalogProvider provider) {
    final adaFilter = provider.search.isNotEmpty || provider.kategori != 'Semua';

    return Center(
      key: const ValueKey('empty'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(color: AppColors.infoBg, shape: BoxShape.circle),
              child: const Icon(Icons.search_off_rounded, size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            const Text(
              'Buku tidak ditemukan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              adaFilter
                  ? 'Tidak ada buku yang cocok dengan kata kunci atau filter yang dipilih.'
                  : 'Belum ada buku di katalog perpustakaan.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
            ),
            if (adaFilter) ...[
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: () {
                  _searchController.clear();
                  provider.resetFilters();
                },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Reset Pencarian & Filter'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(KatalogProvider provider) {
    return RefreshIndicator(
      onRefresh: provider.load,
      child: GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.62,
        ),
        itemCount: provider.buku.length + (provider.hasMore ? 2 : 0),
        itemBuilder: (context, index) {
          if (index >= provider.buku.length) {
            return const Center(child: CircularProgressIndicator(strokeWidth: 2));
          }

          final buku = provider.buku[index];
          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => DetailBukuScreen(bukuId: buku.id)),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: BukuCover(url: buku.sampulUrl)),
                  const SizedBox(height: 8),
                  Text(
                    buku.judul,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    buku.pengarang,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: buku.tersedia > 0 ? AppColors.success : AppColors.danger),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          buku.statusLabel,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: buku.tersedia > 0 ? AppColors.success : AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
