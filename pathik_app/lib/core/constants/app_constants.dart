class AppConstants {
  AppConstants._();

  static const String appName = 'Pathik';
  static const String appNameNepali = 'पथिक';
  static const String appTagline = 'Your journey, our path';
  static const String appTaglineNepali = 'तपाईंको यात्रा, हाम्रो बाटो';

  // Nepal phone
  static const String nepaliCallingCode = '+977';
  static const int nepaliPhoneLength = 10;

  // Google Maps API key placeholder — replace with your key
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String driversCollection = 'drivers';
  static const String tripsCollection = 'trips';
  static const String ratingsCollection = 'ratings';

  // Realtime DB paths
  static const String locationsPath = 'locations';
  static const String driverLocationsPath = 'driver_locations';

  // Ride settings
  static const double searchRadiusKm = 5.0;
  static const int rideRequestTimeoutSecs = 30;
  static const double baseFareNPR = 50.0;
  static const double perKmRateNPR = 25.0;
  static const double perMinRateNPR = 3.0;

  // Nepal map center (Kathmandu)
  static const double defaultLat = 27.7172;
  static const double defaultLng = 85.3240;
  static const double defaultZoom = 14.0;

  // Timeouts & durations
  static const int otpResendSeconds = 60;
  static const int locationUpdateIntervalMs = 3000;

  // SharedPreferences keys
  static const String prefUserRole = 'user_role';
  static const String prefOnboardingDone = 'onboarding_done';
  static const String prefThemeMode = 'theme_mode';

  // Vehicle types
  static const List<String> vehicleTypes = ['Bike', 'Car', 'Electric'];

  // Rating
  static const double minRating = 1.0;
  static const double maxRating = 5.0;
}
