/// Konfigurasi alamat API backend Laravel.
///
/// - Android emulator: `10.0.2.2` merujuk ke `localhost` mesin host.
/// - iOS simulator / Chrome (flutter run -d chrome): gunakan `127.0.0.1`.
/// - HP fisik: ganti dengan IP LAN komputer yang menjalankan `php artisan serve`,
///   misal `http://192.168.1.10:8000/api`.
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.100.21:8000/api',
  );
}
