class ApiConfig {
  // Ganti dengan IP komputer Anda jika test di HP real device
  // Jangan pakai 'localhost' kalau test di device fisik!
  // static const String baseUrl = 'http://localhost:3000/api';

  // Untuk testing di Android Emulator gunakan:
  static const String baseUrl = 'http://10.0.2.2:3000/api';

  // Untuk testing di device fisik, ganti dengan IP komputer:
  // static const String baseUrl = 'http://192.168.1.X:3000/api';

  static const Duration timeout = Duration(seconds: 30);
}
