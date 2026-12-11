import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/anggota.dart';
import '../services/api_service.dart';

enum AuthStatus { unknown, loggedOut, loggedIn }

class AuthProvider extends ChangeNotifier {
  final _api = ApiService.instance;

  AuthStatus status = AuthStatus.unknown;
  Anggota? anggota;
  RingkasanAktivitas? ringkasan;
  String? errorMessage;
  bool isLoading = false;

  static const _anggotaKey = 'auth_anggota_nama';

  /// Dipanggil sekali saat splash/startup untuk cek sesi tersimpan.
  Future<void> restoreSession() async {
    await _api.loadToken();

    if (!_api.isLoggedIn) {
      status = AuthStatus.loggedOut;
      notifyListeners();
      return;
    }

    try {
      await fetchProfil();
      status = AuthStatus.loggedIn;
    } catch (_) {
      await _api.clearToken();
      status = AuthStatus.loggedOut;
    }

    notifyListeners();
  }

  Future<bool> login(String nis, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final data = await _api.post('/login', body: {
        'nis': nis,
        'password': password,
      });

      final token = data['token'] as String;
      await _api.saveToken(token);
      anggota = Anggota.fromJson(data['anggota'] as Map<String, dynamic>);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_anggotaKey, anggota!.nama);

      status = AuthStatus.loggedIn;
      isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      isLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      errorMessage = 'Tidak dapat terhubung ke server. Periksa koneksi Anda.';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Registrasi mandiri — mengaktifkan akun anggota yang NIS-nya sudah
  /// terdaftar oleh petugas. Sukses langsung auto-login (dapat token).
  Future<bool> register({
    required String nis,
    required String email,
    required String noHp,
    required String password,
    required String passwordConfirmation,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final data = await _api.post('/register', body: {
        'nis': nis,
        'email': email,
        'no_hp': noHp,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });

      final token = data['token'] as String;
      await _api.saveToken(token);
      anggota = Anggota.fromJson(data['anggota'] as Map<String, dynamic>);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_anggotaKey, anggota!.nama);

      status = AuthStatus.loggedIn;
      isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      isLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      errorMessage = 'Tidak dapat terhubung ke server. Periksa koneksi Anda.';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchProfil() async {
    final data = await _api.get('/profil') as Map<String, dynamic>;
    anggota = Anggota.fromJson(data['anggota'] as Map<String, dynamic>);
    ringkasan = RingkasanAktivitas.fromJson(data['ringkasan'] as Map<String, dynamic>);
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await _api.post('/logout');
    } catch (_) {
      // Tetap lanjut hapus sesi lokal meski request logout gagal (mis. offline).
    }

    await _api.clearToken();
    anggota = null;
    ringkasan = null;
    status = AuthStatus.loggedOut;
    notifyListeners();
  }
}
