class ApiConfig {
  // Emulador Android -> 10.0.2.2 apunta a tu PC
  static const String authBase = "http://10.0.2.2:8001";
  static const String ridesBase = "http://10.0.2.2:8002";
  static const String seatsBase = "http://10.0.2.2:8003";
  static const String joinsBase = "http://10.0.2.2:8004";
  static const String matchingBase = "http://10.0.2.2:8005";

  // Auth (según tu swagger)
  static const String loginPath = "/auth/login";
  static const String mePath = "/auth/me";

  // Rides
  static const String createRidePath = "/rides";
  static const String myRidesPath = "/rides/mine"; // si no existe aún, te dejo backend abajo

  // Matching
  static const String matchingPath = "/matching";

  // Joins
  static const String joinPath = "/joins";

  // Seats
  static String seatsAvailabilityPath(int rideId) => "/seats/$rideId";
}
