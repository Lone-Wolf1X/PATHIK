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

class ActiveTripScreen extends ConsumerStatefulWidget {
  final String tripId;

  const ActiveTripScreen({super.key, required this.tripId});

  @override
  ConsumerState<ActiveTripScreen> createState() => _ActiveTripScreenState();
}

class _ActiveTripScreenState extends ConsumerState<ActiveTripScreen> {
  final Completer<GoogleMapController> _mapController = Completer();
  DateTime? _tripStartTime;
  Set<Marker> _markers = {};

  @override
  Widget build(BuildContext context) {
    final tripAsync = ref.watch(riderActiveTripProvider(widget.tripId));
    final sessionState = ref.watch(driverSessionProvider);
    final user = ref.watch(currentUserProvider).value;

    return tripAsync.when(
      data: (trip) {
        if (trip == null) {
          return const Scaffold(body: Center(child: Text('Trip not found')));
        }

        final markers = {
          Marker(
            markerId: const MarkerId('pickup'),
            position: trip.pickupLocation,
            icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueGreen),
          ),
          Marker(
            markerId: const MarkerId('destination'),
            position: trip.destinationLocation,
            icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueRed),
          ),
          if (sessionState.currentLocation != null)
            Marker(
              markerId: const MarkerId('driver'),
              position: sessionState.currentLocation!,
              icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueBlue),
              infoWindow: const InfoWindow(title: 'You'),
            ),
        };

        return Scaffold(
          body: Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: trip.pickupLocation,
                  zoom: AppConstants.defaultZoom,
                ),
                onMapCreated: (c) => _mapController.complete(c),
                markers: markers,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
              ),

              // Trip control panel
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(20),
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
                      // Rider info
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.primary.withOpacity(0.1),
                            child: const Icon(Icons.person_rounded,
                                color: AppColors.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Rider',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                Text(
                                  trip.riderId,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ],
                            ),
                          ),
                          if (trip.fareNPR != null)
                            Text(
                              Helpers.formatNPR(trip.fareNPR!),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: AppColors.success,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Destination
                      Row(
                        children: [
                          const Icon(Icons.flag_rounded,
                              color: AppColors.mapDestination, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              trip.destinationAddress,
                              style: Theme.of(context).textTheme.bodyMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Action buttons based on status
                      _TripActionButton(
                        trip: trip,
                        driverId: user?.uid ?? '',
                        tripStartTime: _tripStartTime,
                        onTripStart: () =>
                            setState(() => _tripStartTime = DateTime.now()),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }
}

class _TripActionButton extends ConsumerWidget {
  final TripModel trip;
  final String driverId;
  final DateTime? tripStartTime;
  final VoidCallback onTripStart;

  const _TripActionButton({
    required this.trip,
    required this.driverId,
    required this.tripStartTime,
    required this.onTripStart,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(driverSessionProvider.notifier);

    switch (trip.status) {
      case TripStatus.accepted:
        return PathikButton(
          label: 'I have Arrived',
          icon: Icons.location_on_rounded,
          backgroundColor: AppColors.statusArrived,
          onPressed: () => notifier.markArrived(trip.id),
        );
      case TripStatus.driverArrived:
        return PathikButton(
          label: 'Start Trip',
          icon: Icons.play_arrow_rounded,
          backgroundColor: AppColors.statusInProgress,
          onPressed: () {
            onTripStart();
            notifier.startTrip(trip.id);
          },
        );
      case TripStatus.inProgress:
        return PathikButton(
          label: 'Complete Trip',
          icon: Icons.check_rounded,
          backgroundColor: AppColors.success,
          onPressed: () async {
            final duration = tripStartTime != null
                ? DateTime.now().difference(tripStartTime!).inSeconds
                : 0;
            final success = await notifier.completeTrip(
              tripId: trip.id,
              driverId: driverId,
              fareNPR: trip.fareNPR ?? 0,
              distanceKm: trip.distanceKm ?? 0,
              durationSeconds: duration,
            );
            if (success && context.mounted) {
              context.go(RouteConstants.driverHome);
            }
          },
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
