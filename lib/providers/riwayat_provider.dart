import 'package:flutter/foundation.dart';

import '../models/peminjaman.dart';
import '../services/api_service.dart';

class RiwayatProvider extends ChangeNotifier {
  final _api = ApiService.instance;

  List<RiwayatPeminjaman> _semua = [];
  List<RiwayatPeminjaman> get riwayat => _semua;

  /// 'Semua' | 'Dipinjam' | 'Selesai'
  String statusFilter = 'Semua';
  bool isLoading = false;
  String? errorMessage;

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final query = <String, dynamic>{};
      if (statusFilter != 'Semua') query['status'] = statusFilter;

      final data = await _api.get('/riwayat-peminjaman', query: query) as Map<String, dynamic>;
      final list = (data['data'] as List<dynamic>? ?? [])
          .map((e) => RiwayatPeminjaman.fromJson(e as Map<String, dynamic>))
          .toList();

      _semua = list;
    } on ApiException catch (e) {
      errorMessage = e.message;
    } catch (_) {
      errorMessage = 'Tidak dapat memuat riwayat peminjaman.';
    }

    isLoading = false;
    notifyListeners();
  }

  void setStatusFilter(String value) {
    statusFilter = value;
    load();
  }
}
