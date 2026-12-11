import 'package:flutter/foundation.dart';

import '../models/permintaan_peminjaman.dart';
import '../services/api_service.dart';

class PermintaanProvider extends ChangeNotifier {
  final _api = ApiService.instance;

  List<PermintaanPeminjaman> _semua = [];
  List<PermintaanPeminjaman> get permintaan => _semua;

  bool isLoading = false;
  String? errorMessage;

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final data = await _api.get('/permintaan-peminjaman') as Map<String, dynamic>;
      _semua = (data['data'] as List<dynamic>? ?? [])
          .map((e) => PermintaanPeminjaman.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      errorMessage = e.message;
    } catch (_) {
      errorMessage = 'Tidak dapat memuat permintaan peminjaman.';
    }

    isLoading = false;
    notifyListeners();
  }

  /// Ajukan permintaan peminjaman buku baru. Melempar [ApiException] kalau
  /// gagal (stok habis, sudah ada permintaan menunggu, dll) — biar layar
  /// pemanggil (Detail Buku) bisa menampilkan pesannya langsung.
  Future<void> ajukan(int bukuId) async {
    await _api.post('/permintaan-peminjaman', body: {'buku_id': bukuId});
  }
}
