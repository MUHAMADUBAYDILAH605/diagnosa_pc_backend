class ApiConfig {
  ApiConfig._();

  // Hosting InfinityFree
  static const String baseUrl = 'https://diagnosapc.wuaze.com/diagnosa_pc';

  // Emulator Android (kalau mau balik ke lokal)
  // static const String baseUrl = 'http://10.0.2.2/diagnosa_pc';

  /// Batas waktu menunggu respon server
  static const Duration timeout = Duration(seconds: 15);
}