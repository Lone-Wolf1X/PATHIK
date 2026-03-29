import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../auth/providers/auth_provider.dart';
import '../../trip/providers/trip_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../shared/widgets/pathik_button.dart';
import '../../../shared/widgets/pathik_text_field.dart';

class SelectDestinationScreen extends ConsumerStatefulWidget {
  const SelectDestinationScreen({super.key});

  @override
  ConsumerState<SelectDestinationScreen> createState() =>
      _SelectDestinationScreenState();
}

class _SelectDestinationScreenState
    extends ConsumerState<SelectDestinationScreen> {
  final _destinationController = TextEditingController();

  LatLng? _pickupLocation;
  String _pickupAddress = '';
  LatLng? _destinationLocation;
  String _destinationAddress = '';

  bool _isLoadingPickup = true;
  bool _isSearching = false;
  List<Location> _searchResults = [];
  List<Placemark> _placemarks = [];

  @override
  void initState() {
    super.initState();
    _loadCurrentLocation();
  }

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentLocation() async {
    final position = await LocationService.getCurrentPosition();
    if (position == null || !mounted) return;
    final location = LatLng(position.latitude, position.longitude);
    final address = await LocationService.getAddressFromLatLng(location);
    setState(() {
      _pickupLocation = location;
      _pickupAddress = address;
      _isLoadingPickup = false;
    });
  }

  Future<void> _searchDestination(String query) async {
    if (query.length < 3) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() => _isSearching = true);
    try {
      final locations = await locationFromAddress('$query, Nepal');
      final placemarks = await Future.wait(
        locations.take(5).map(
              (loc) => placemarkFromCoordinates(loc.latitude, loc.longitude),
            ),
      );
      setState(() {
        _searchResults = locations.take(5).toList();
        _placemarks = placemarks.map((p) => p.first).toList();
        _isSearching = false;
      });
    } catch (_) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
    }
  }

  void _selectDestination(int index) {
    final loc = _searchResults[index];
    final place = _placemarks[index];
    final address = [
      place.street,
      place.subLocality,
      place.locality,
    ].where((p) => p != null && p!.isNotEmpty).join(', ');

    setState(() {
      _destinationLocation = LatLng(loc.latitude, loc.longitude);
      _destinationAddress = address;
      _destinationController.text = address;
      _searchResults = [];
    });
  }

  Future<void> _bookRide() async {
    if (_pickupLocation == null || _destinationLocation == null) return;
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;

    final success = await ref.read(rideRequestProvider.notifier).requestRide(
          riderId: user.uid,
          pickupLocation: _pickupLocation!,
          pickupAddress: _pickupAddress,
          destinationLocation: _destinationLocation!,
          destinationAddress: _destinationAddress,
        );

    if (success && mounted) {
      final tripId = ref.read(activeTripIdProvider)!;
      context.go(RouteConstants.rideTracking, extra: tripId);
    }
  }

  double get _estimatedFare {
    if (_pickupLocation == null || _destinationLocation == null) return 0;
    final distance =
        LocationService.calculateDistance(_pickupLocation!, _destinationLocation!);
    return Helpers.calculateFare(
        distanceKm: distance, durationMinutes: distance * 3);
  }

  double get _estimatedDistance {
    if (_pickupLocation == null || _destinationLocation == null) return 0;
    return LocationService.calculateDistance(
        _pickupLocation!, _destinationLocation!);
  }

  @override
  Widget build(BuildContext context) {
    final rideState = ref.watch(rideRequestProvider);
    final canBook = _pickupLocation != null && _destinationLocation != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Destination'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // Pickup & destination inputs
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.surface,
            child: Column(
              children: [
                // Pickup (read-only, shows current location)
                Row(
                  children: [
                    const Icon(Icons.circle, color: AppColors.mapPickup, size: 14),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _isLoadingPickup ? 'Getting location...' : _pickupAddress,
                        style: Theme.of(context).textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 6),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 16,
                        child: VerticalDivider(
                            width: 2, color: AppColors.divider, thickness: 2),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded,
                        color: AppColors.mapDestination, size: 14),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _destinationController,
                        decoration: const InputDecoration(
                          hintText: 'Where to?',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: _searchDestination,
                        autofocus: true,
                      ),
                    ),
                    if (_destinationController.text.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _destinationController.clear();
                          setState(() {
                            _destinationLocation = null;
                            _searchResults = [];
                          });
                        },
                        child: const Icon(Icons.close,
                            size: 18, color: AppColors.textSecondary),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Search results
          if (_isSearching)
            const Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            )
          else if (_searchResults.isNotEmpty)
            Expanded(
              child: ListView.separated(
                itemCount: _searchResults.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, indent: 56),
                itemBuilder: (context, i) {
                  final place = _placemarks[i];
                  final name = place.street ?? 'Location';
                  final area = [place.subLocality, place.locality]
                      .where((p) => p != null && p!.isNotEmpty)
                      .join(', ');
                  return ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.surfaceVariant,
                      child: Icon(Icons.location_on_rounded,
                          color: AppColors.textSecondary, size: 18),
                    ),
                    title: Text(name,
                        style: Theme.of(context).textTheme.bodyMedium),
                    subtitle: Text(area,
                        style: Theme.of(context).textTheme.bodySmall),
                    onTap: () => _selectDestination(i),
                  );
                },
              ),
            )
          else if (canBook) ...[
            // Fare estimate
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _VehicleTypeRow(
                      distance: _estimatedDistance,
                      fare: _estimatedFare,
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: PathikButton(
                label: 'Book Now · ${Helpers.formatNPR(_estimatedFare)}',
                isLoading: rideState.isLoading,
                onPressed: _bookRide,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _VehicleTypeRow extends ConsumerWidget {
  final double distance;
  final double fare;

  const _VehicleTypeRow({required this.distance, required this.fare});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
        rideRequestProvider.select((s) => s.selectedVehicleType));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Choose vehicle',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        ...AppConstants.vehicleTypes.map((type) {
          final isSelected = selected == type;
          final icon = type == 'Bike'
              ? Icons.two_wheeler_rounded
              : type == 'Car'
                  ? Icons.directions_car_rounded
                  : Icons.electric_car_rounded;
          final multiplier = type == 'Bike' ? 0.7 : type == 'Car' ? 1.0 : 0.85;
          return GestureDetector(
            onTap: () => ref
                .read(rideRequestProvider.notifier)
                .selectVehicleType(type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withOpacity(0.06)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(icon,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(type,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            )),
                        Text(Helpers.formatDistance(distance),
                            style:
                                Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Text(
                    Helpers.formatNPR(fare * multiplier),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
