import 'package:flutter/foundation.dart';

import '../models/buku.dart';
import '../services/api_service.dart';

const List<String> kKategoriFilter = ['Semua', 'Pelajaran', 'Fiksi', 'Non Fiksi', 'Referensi'];

const Map<String, String> kSortLabel = {
  'terbaru': 'Terbaru',
  'judul': 'Judul A-Z',
};

class KatalogProvider extends ChangeNotifier {
  final _api = ApiService.instance;

  List<BukuRingkas> _semua = [];
  List<BukuRingkas> get buku => _semua;

  String search = '';
  String kategori = 'Semua';
  String sort = 'terbaru';

  int totalCount = 0;
  int _page = 1;
  int _lastPage = 1;
  bool get hasMore => _page < _lastPage;

  bool isLoading = false;
  bool isLoadingMore = false;
  String? errorMessage;

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    _page = 1;
    notifyListeners();

    try {
      final result = await _fetchPage(1);
      _semua = result.$1;
      totalCount = result.$2;
      _lastPage = result.$3;
    } on ApiException catch (e) {
      errorMessage = e.message;
    } catch (_) {
      errorMessage = 'Tidak dapat memuat katalog buku.';
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore) return;

    isLoadingMore = true;
    notifyListeners();

    try {
      final result = await _fetchPage(_page + 1);
      _semua = [..._semua, ...result.$1];
      totalCount = result.$2;
      _lastPage = result.$3;
      _page += 1;
    } catch (_) {
      // gagal load more: biarkan data yang sudah ada, pengguna bisa scroll ulang
    }

    isLoadingMore = false;
    notifyListeners();
  }

  Future<(List<BukuRingkas>, int, int)> _fetchPage(int page) async {
    final query = <String, dynamic>{'page': page, 'sort': sort};
    if (search.isNotEmpty) query['q'] = search;
    if (kategori != 'Semua') query['kategori'] = kategori;

    final data = await _api.get('/buku', query: query) as Map<String, dynamic>;
    final list = (data['data'] as List<dynamic>? ?? [])
        .map((e) => BukuRingkas.fromJson(e as Map<String, dynamic>))
        .toList();

    final meta = data['meta'] as Map<String, dynamic>? ?? {};
    final total = meta['total'] as int? ?? list.length;
    final lastPage = meta['last_page'] as int? ?? 1;

    return (list, total, lastPage);
  }

  void setSearch(String value) {
    search = value;
    load();
  }

  void setKategori(String value) {
    kategori = value;
    load();
  }

  void setSort(String value) {
    sort = value;
    load();
  }

  void resetFilters() {
    search = '';
    kategori = 'Semua';
    sort = 'terbaru';
    load();
  }

  Future<BukuDetail> loadDetail(int id) async {
    final data = await _api.get('/buku/$id') as Map<String, dynamic>;
    return BukuDetail.fromJson(data['data'] as Map<String, dynamic>);
  }
}
