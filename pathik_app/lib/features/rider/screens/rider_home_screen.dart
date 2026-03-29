import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../auth/providers/auth_provider.dart';
import '../../driver/providers/driver_provider.dart';
import '../../trip/providers/trip_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../shared/widgets/loading_overlay.dart';
import '../../../shared/widgets/pathik_button.dart';

class RiderHomeScreen extends ConsumerStatefulWidget {
  const RiderHomeScreen({super.key});

  @override
  ConsumerState<RiderHomeScreen> createState() => _RiderHomeScreenState();
}

class _RiderHomeScreenState extends ConsumerState<RiderHomeScreen> {
  final Completer<GoogleMapController> _mapController = Completer();
  LatLng _currentLocation = const LatLng(
    AppConstants.defaultLat,
    AppConstants.defaultLng,
  );
  String _currentAddress = 'Getting location...';
  bool _isLoadingLocation = true;
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    final position = await LocationService.getCurrentPosition();
    if (position == null || !mounted) return;

    final location = LatLng(position.latitude, position.longitude);
    final address = await LocationService.getAddressFromLatLng(location);

    setState(() {
      _currentLocation = location;
      _currentAddress = address;
      _isLoadingLocation = false;
      _markers = {
        Marker(
          markerId: const MarkerId('current'),
          position: location,
          icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueBlue),
          infoWindow: InfoWindow(title: 'You are here', snippet: address),
        ),
      };
    });

    final controller = await _mapController.future;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: location, zoom: AppConstants.defaultZoom),
      ),
    );
  }

  void _addDriverMarkers(List<dynamic> drivers) {
    final driverMarkers = drivers.map((driver) {
      if (driver.currentLocation == null) return null;
      return Marker(
        markerId: MarkerId('driver_${driver.uid}'),
        position: driver.currentLocation!,
        icon:
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(
          title: driver.name,
          snippet: '${driver.vehicleType} • ${driver.rating.toStringAsFixed(1)}★',
        ),
      );
    }).whereType<Marker>().toSet();

    setState(() {
      _markers = {
        if (_markers.any((m) => m.markerId.value == 'current'))
          _markers.firstWhere((m) => m.markerId.value == 'current'),
        ...driverMarkers,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    final nearbyDrivers = ref.watch(nearbyDriversProvider('Car'));

    nearbyDrivers.whenData(_addDriverMarkers);

    return Scaffold(
      body: Stack(
        children: [
          // Map
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentLocation,
              zoom: AppConstants.defaultZoom,
            ),
            onMapCreated: (controller) => _mapController.complete(controller),
            markers: _markers,
            myLocationEnabled: true,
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
                          const Icon(Icons.search_rounded,
                              color: AppColors.textSecondary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => context
                                  .push(RouteConstants.selectDestination),
                              child: Text(
                                'Where do you want to go?',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: AppColors.textHint,
                                    ),
                              ),
                            ),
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
                        Helpers.getInitials(user?.name ?? 'U'),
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
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 20,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          color: AppColors.mapPickup, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _isLoadingLocation
                              ? 'Getting location...'
                              : _currentAddress,
                          style: Theme.of(context).textTheme.bodyMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  nearbyDrivers.when(
                    data: (drivers) => Text(
                      '${drivers.length} drivers nearby',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: drivers.isNotEmpty
                                ? AppColors.success
                                : AppColors.textHint,
                          ),
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 16),
                  PathikButton(
                    label: 'Book a Ride',
                    icon: Icons.hail_rounded,
                    onPressed: () =>
                        context.push(RouteConstants.selectDestination),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),

          // Recenter button
          Positioned(
            right: 16,
            bottom: 160,
            child: FloatingActionButton.small(
              onPressed: _initLocation,
              backgroundColor: AppColors.surface,
              child: const Icon(Icons.my_location_rounded,
                  color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
