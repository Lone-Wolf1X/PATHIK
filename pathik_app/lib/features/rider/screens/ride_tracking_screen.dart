import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../driver/providers/driver_provider.dart';
import '../../trip/models/trip_model.dart';
import '../../trip/providers/trip_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../shared/widgets/pathik_button.dart';

class RideTrackingScreen extends ConsumerStatefulWidget {
  final String tripId;

  const RideTrackingScreen({super.key, required this.tripId});

  @override
  ConsumerState<RideTrackingScreen> createState() =>
      _RideTrackingScreenState();
}

class _RideTrackingScreenState extends ConsumerState<RideTrackingScreen> {
  final Completer<GoogleMapController> _mapController = Completer();
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
  }

  void _updateMapForTrip(TripModel trip) {
    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('pickup'),
        position: trip.pickupLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(title: 'Pickup', snippet: trip.pickupAddress),
      ),
      Marker(
        markerId: const MarkerId('destination'),
        position: trip.destinationLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(
            title: 'Destination', snippet: trip.destinationAddress),
      ),
    };

    setState(() => _markers = markers);
  }

  Future<void> _cancelTrip() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel Ride?'),
        content: const Text('Are you sure you want to cancel this ride?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Yes, Cancel',
                  style: TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (confirm == true) {
      await ref
          .read(rideRequestProvider.notifier)
          .cancelTrip(widget.tripId);
      if (mounted) context.go(RouteConstants.riderHome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tripAsync = ref.watch(riderActiveTripProvider(widget.tripId));

    return tripAsync.when(
      data: (trip) {
        if (trip == null) {
          return const Scaffold(
            body: Center(child: Text('Trip not found')),
          );
        }

        // Navigate to summary when completed
        if (trip.status == TripStatus.completed && mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.go(RouteConstants.tripSummary, extra: trip);
          });
        }

        _updateMapForTrip(trip);

        return Scaffold(
          body: Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: trip.pickupLocation,
                  zoom: AppConstants.defaultZoom,
                ),
                onMapCreated: (c) => _mapController.complete(c),
                markers: _markers,
                polylines: _polylines,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
              ),

              // Bottom status card
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _TripStatusCard(
                  trip: trip,
                  onCancel: _cancelTrip,
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _TripStatusCard extends StatelessWidget {
  final TripModel trip;
  final VoidCallback onCancel;

  const _TripStatusCard({required this.trip, required this.onCancel});

  String get _statusTitle {
    switch (trip.status) {
      case TripStatus.searching:
        return 'Finding your driver...';
      case TripStatus.accepted:
        return 'Driver is on the way';
      case TripStatus.driverArrived:
        return 'Driver has arrived!';
      case TripStatus.inProgress:
        return "You're on the way";
      case TripStatus.completed:
        return 'Arrived!';
      case TripStatus.cancelled:
        return 'Ride cancelled';
    }
  }

  Color get _statusColor {
    switch (trip.status) {
      case TripStatus.searching:
        return AppColors.statusSearching;
      case TripStatus.accepted:
        return AppColors.statusAccepted;
      case TripStatus.driverArrived:
        return AppColors.statusArrived;
      case TripStatus.inProgress:
        return AppColors.statusInProgress;
      default:
        return AppColors.statusCompleted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: Offset(0, -4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Status
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: _statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _statusTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: _statusColor,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              if (trip.status == TripStatus.searching)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.statusSearching,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Destination
          Row(
            children: [
              const Icon(Icons.location_on_rounded,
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

          // Estimated fare
          if (trip.fareNPR != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.payments_rounded,
                    color: AppColors.textSecondary, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Est. ${Helpers.formatNPR(trip.fareNPR!)} • Cash',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ],

          if (trip.status == TripStatus.searching) ...[
            const SizedBox(height: 16),
            PathikButton(
              label: 'Cancel Ride',
              isOutlined: true,
              backgroundColor: AppColors.error,
              onPressed: onCancel,
            ),
          ],
        ],
      ),
    );
  }
}
