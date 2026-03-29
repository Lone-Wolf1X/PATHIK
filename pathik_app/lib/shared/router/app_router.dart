import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/route_constants.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/phone_input_screen.dart';
import '../../features/auth/screens/otp_screen.dart';
import '../../features/auth/screens/profile_setup_screen.dart';
import '../../features/rider/screens/rider_home_screen.dart';
import '../../features/rider/screens/select_destination_screen.dart';
import '../../features/rider/screens/ride_tracking_screen.dart';
import '../../features/rider/screens/trip_summary_screen.dart';
import '../../features/driver/screens/driver_home_screen.dart';
import '../../features/driver/screens/active_trip_screen.dart';
import '../../features/trip/models/trip_model.dart';

final appRouter = GoRouter(
  initialLocation: RouteConstants.splash,
  debugLogDiagnostics: false,
  routes: [
    // Splash
    GoRoute(
      path: RouteConstants.splash,
      builder: (_, __) => const SplashScreen(),
    ),

    // Auth
    GoRoute(
      path: RouteConstants.phoneInput,
      builder: (_, __) => const PhoneInputScreen(),
    ),
    GoRoute(
      path: RouteConstants.otp,
      builder: (context, state) {
        final phone = state.extra as String;
        return OtpScreen(phoneNumber: phone);
      },
    ),
    GoRoute(
      path: RouteConstants.profileSetup,
      builder: (_, __) => const ProfileSetupScreen(),
    ),

    // Rider
    GoRoute(
      path: RouteConstants.riderHome,
      builder: (_, __) => const RiderHomeScreen(),
    ),
    GoRoute(
      path: RouteConstants.selectDestination,
      builder: (_, __) => const SelectDestinationScreen(),
    ),
    GoRoute(
      path: RouteConstants.rideTracking,
      builder: (context, state) {
        final tripId = state.extra as String;
        return RideTrackingScreen(tripId: tripId);
      },
    ),
    GoRoute(
      path: RouteConstants.tripSummary,
      builder: (context, state) {
        final trip = state.extra as TripModel;
        return TripSummaryScreen(trip: trip);
      },
    ),

    // Driver
    GoRoute(
      path: RouteConstants.driverHome,
      builder: (_, __) => const DriverHomeScreen(),
    ),
    GoRoute(
      path: RouteConstants.activeTrip,
      builder: (context, state) {
        final tripId = state.extra as String;
        return ActiveTripScreen(tripId: tripId);
      },
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded,
              size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text('Page not found',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.go(RouteConstants.splash),
            child: const Text('Go Home'),
          ),
        ],
      ),
    ),
  ),
);
