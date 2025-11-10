class AppConstants {
  // WordPress Configuration
  static const String wordPressBaseUrl = 'http://172.20.10.2'; // Replace with your computer's IP

  // App Configuration
  static const int noticesPerPage = 20;
  static const int schedulesPerPage = 50;

  // API Endpoints
  static const String wordPressNoticeEndpoint = '/wp-json/wp/v2/notice';
}