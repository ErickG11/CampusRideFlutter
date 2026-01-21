class ApiConfig {
  // Android Emulator -> 10.0.2.2 apunta a tu PC
  static const String authBase = "http://10.0.2.2:8001";
  static const String ridesBase = "http://10.0.2.2:8002";
  static const String matchingBase = "http://10.0.2.2:8005";

  // Paths reales según Swagger
  static const String loginPath = "/auth/login";
  static const String mePath = "/auth/me";

  static const String createRidePath = "/rides";
  static const String searchRidePath = "/rides/search";

  static const String matchingPath = "/matching";
}

