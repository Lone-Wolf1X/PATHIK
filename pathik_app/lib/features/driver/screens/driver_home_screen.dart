import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../providers/driver_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../trip/models/trip_model.dart';
import '../../trip/providers/trip_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../shared/widgets/pathik_button.dart';

class DriverHomeScreen extends ConsumerStatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  ConsumerState<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends ConsumerState<DriverHomeScreen> {
  final Completer<GoogleMapController> _mapController = Completer();

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    final driverProfile = ref.watch(driverProfileProvider).value;
    final sessionState = ref.watch(driverSessionProvider);
    final availableTrips = ref.watch(
      availableTripsProvider(driverProfile?.vehicleType ?? 'Car'),
    );

    // Listen for active trip changes and navigate
    ref.listen(driverSessionProvider.select((s) => s.activeTrip), (_, trip) {
      if (trip != null && mounted) {
        context.push(RouteConstants.activeTrip, extra: trip.id);
      }
    });

    return Scaffold(
      body: Stack(
        children: [
          // Map
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(AppConstants.defaultLat, AppConstants.defaultLng),
              zoom: AppConstants.defaultZoom,
            ),
            onMapCreated: (c) => _mapController.complete(c),
            myLocationEnabled: sessionState.isOnline,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),

          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.shadow,
                            blurRadius: 12,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: sessionState.isOnline
                                  ? AppColors.online
                                  : AppColors.offline,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            sessionState.isOnline ? 'Online' : 'Offline',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: sessionState.isOnline
                                  ? AppColors.online
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          if (driverProfile != null)
                            Text(
                              driverProfile.vehicleType,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => context.push(RouteConstants.profile),
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        Helpers.getInitials(user?.name ?? 'D'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom panel
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 20,
                      offset: Offset(0, -4)),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Toggle button
                        PathikButton(
                          label: sessionState.isOnline
                              ? 'Go Offline'
                              : 'Go Online',
                          isLoading: sessionState.isLoading,
                          backgroundColor: sessionState.isOnline
                              ? AppColors.error
                              : AppColors.success,
                          onPressed: () {
                            if (user == null) return;
                            if (sessionState.isOnline) {
                              ref
                                  .read(driverSessionProvider.notifier)
                                  .goOffline(user.uid);
                            } else {
                              ref
                                  .read(driverSessionProvider.notifier)
                                  .goOnline(user.uid);
                            }
                          },
                        ),

                        // Available trips when online
                        if (sessionState.isOnline) ...[
                          const SizedBox(height: 16),
                          availableTrips.when(
                            data: (trips) => trips.isEmpty
                                ? Text(
                                    'Waiting for ride requests...',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${trips.length} ride request${trips.length > 1 ? 's' : ''} nearby',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      const SizedBox(height: 8),
                                      ...trips.take(2).map((trip) =>
                                          _TripRequestCard(
                                            trip: trip,
                                            onAccept: () async {
                                              if (user == null) return;
                                              await ref
                                                  .read(driverSessionProvider
                                                      .notifier)
                                                  .acceptTrip(
                                                    tripId: trip.id,
                                                    driverId: user.uid,
                                                  );
                                            },
                                          )),
                                    ],
                                  ),
                            loading: () =>
                                const CircularProgressIndicator(),
                            error: (e, _) => Text('Error: $e'),
                          ),
                        ] else ...[
                          const SizedBox(height: 12),
                          // Earnings summary
                          if (driverProfile != null)
                            _EarningsSummary(
                              totalEarnings: driverProfile.totalEarningsNPR,
                              totalTrips: driverProfile.totalTrips,
                              rating: driverProfile.rating,
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TripRequestCard extends StatelessWidget {
  final TripModel trip;
  final VoidCallback onAccept;

  const _TripRequestCard({required this.trip, required this.onAccept});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.circle,
                        color: AppColors.mapPickup, size: 10),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        trip.pickupAddress,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded,
                        color: AppColors.mapDestination, size: 10),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        trip.destinationAddress,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (trip.fareNPR != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    Helpers.formatNPR(trip.fareNPR!),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: onAccept,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              minimumSize: const Size(72, 40),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: const Text('Accept', style: TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class _EarningsSummary extends StatelessWidget {
  final double totalEarnings;
  final int totalTrips;
  final double rating;

  const _EarningsSummary({
    required this.totalEarnings,
    required this.totalTrips,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCard(
          label: 'Earnings',
          value: Helpers.formatNPR(totalEarnings),
          icon: Icons.account_balance_wallet_rounded,
          color: AppColors.success,
        ),
        const SizedBox(width: 8),
        _StatCard(
          label: 'Trips',
          value: totalTrips.toString(),
          icon: Icons.route_rounded,
          color: AppColors.primary,
        ),
        const SizedBox(width: 8),
        _StatCard(
          label: 'Rating',
          value: rating.toStringAsFixed(1),
          icon: Icons.star_rounded,
          color: AppColors.accent,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: color,
                fontSize: 13,
              ),
            ),
            Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
