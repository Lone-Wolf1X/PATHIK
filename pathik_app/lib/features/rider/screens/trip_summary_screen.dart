import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../trip/models/trip_model.dart';
import '../../trip/providers/trip_provider.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../shared/widgets/pathik_button.dart';

class TripSummaryScreen extends ConsumerStatefulWidget {
  final TripModel trip;

  const TripSummaryScreen({super.key, required this.trip});

  @override
  ConsumerState<TripSummaryScreen> createState() => _TripSummaryScreenState();
}

class _TripSummaryScreenState extends ConsumerState<TripSummaryScreen> {
  double _rating = 5.0;
  bool _hasRated = false;

  Future<void> _submitRating() async {
    await ref.read(rideRequestProvider.notifier).rateDriver(
          tripId: widget.trip.id,
          rating: _rating,
        );
    setState(() => _hasRated = true);
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              // Success icon
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: AppColors.successLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                  size: 48,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Trip Completed!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Text(
                'You have reached your destination',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),

              // Fare card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Text(
                      'Total Fare',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withOpacity(0.8),
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      trip.fareNPR != null
                          ? Helpers.formatNPR(trip.fareNPR!)
                          : '—',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Cash Payment',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Trip details
              _DetailRow(
                icon: Icons.location_on_rounded,
                iconColor: AppColors.mapPickup,
                label: 'Pickup',
                value: trip.pickupAddress,
              ),
              const Divider(height: 24),
              _DetailRow(
                icon: Icons.flag_rounded,
                iconColor: AppColors.mapDestination,
                label: 'Destination',
                value: trip.destinationAddress,
              ),
              const Divider(height: 24),
              if (trip.distanceKm != null)
                _DetailRow(
                  icon: Icons.route_rounded,
                  label: 'Distance',
                  value: Helpers.formatDistance(trip.distanceKm!),
                ),
              if (trip.durationSeconds != null) ...[
                const Divider(height: 24),
                _DetailRow(
                  icon: Icons.timer_rounded,
                  label: 'Duration',
                  value: Helpers.formatDuration(trip.durationSeconds!),
                ),
              ],
              const SizedBox(height: 24),

              // Rating
              if (!_hasRated) ...[
                Text(
                  'Rate your driver',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    final starValue = i + 1.0;
                    return GestureDetector(
                      onTap: () => setState(() => _rating = starValue),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          _rating >= starValue
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: AppColors.accent,
                          size: 40,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                PathikButton(
                  label: 'Submit Rating',
                  onPressed: _submitRating,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    ref.read(rideRequestProvider.notifier).reset();
                    context.go(RouteConstants.riderHome);
                  },
                  child: const Text('Skip'),
                ),
              ] else ...[
                const Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 32),
                const SizedBox(height: 8),
                const Text('Thanks for your rating!',
                    style: TextStyle(color: AppColors.success)),
                const SizedBox(height: 16),
                PathikButton(
                  label: 'Back to Home',
                  onPressed: () {
                    ref.read(rideRequestProvider.notifier).reset();
                    context.go(RouteConstants.riderHome);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor ?? AppColors.textSecondary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 2),
              Text(value, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
