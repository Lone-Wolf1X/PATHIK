import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/pathik_button.dart';
import '../../../shared/widgets/pathik_text_field.dart';
import '../../driver/models/driver_model.dart';
import '../../driver/repositories/driver_repository.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _vehicleNumberController = TextEditingController();
  final _vehicleModelController = TextEditingController();

  UserRole _selectedRole = UserRole.rider;
  String _selectedVehicleType = 'Car';
  int _currentStep = 0;

  @override
  void dispose() {
    _nameController.dispose();
    _vehicleNumberController.dispose();
    _vehicleModelController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final uid = FirebaseService.currentUid!;
    final phone = FirebaseService.currentUser!.phoneNumber ?? '';

    final user = UserModel(
      uid: uid,
      name: _nameController.text.trim(),
      phone: phone,
      role: _selectedRole,
      createdAt: DateTime.now(),
    );

    final success = await ref.read(authActionsProvider.notifier).saveProfile(user);
    if (!success || !mounted) return;

    // Save driver profile if role is driver
    if (_selectedRole == UserRole.driver || _selectedRole == UserRole.both) {
      final driver = DriverModel(
        uid: uid,
        name: user.name,
        phone: phone,
        vehicleType: _selectedVehicleType,
        vehicleNumber: _vehicleNumberController.text.trim(),
        vehicleModel: _vehicleModelController.text.trim(),
      );
      await DriverRepository().saveDriver(driver);
    }

    if (!mounted) return;
    switch (_selectedRole) {
      case UserRole.driver:
        context.go(RouteConstants.driverHome);
        break;
      default:
        context.go(RouteConstants.riderHome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionsState = ref.watch(authActionsProvider);
    final isLoading = actionsState is AsyncLoading;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Progress indicator
              LinearProgressIndicator(
                value: (_currentStep + 1) / 2,
                backgroundColor: AppColors.surfaceVariant,
                color: AppColors.primary,
                minHeight: 4,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      Text(
                        _currentStep == 0 ? 'Your Profile' : 'Vehicle Details',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _currentStep == 0
                            ? 'Tell us a bit about yourself'
                            : 'Enter your vehicle information',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 32),
                      if (_currentStep == 0) ...[
                        PathikTextField(
                          label: 'Full Name',
                          hint: 'Ram Bahadur Thapa',
                          controller: _nameController,
                          validator: Validators.name,
                          textInputAction: TextInputAction.done,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'I want to',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        _RoleSelector(
                          selected: _selectedRole,
                          onChanged: (role) =>
                              setState(() => _selectedRole = role),
                        ),
                      ] else ...[
                        // Vehicle type selection
                        Text(
                          'Vehicle Type',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        _VehicleTypeSelector(
                          selected: _selectedVehicleType,
                          onChanged: (type) =>
                              setState(() => _selectedVehicleType = type),
                        ),
                        const SizedBox(height: 20),
                        PathikTextField(
                          label: 'Vehicle Number',
                          hint: 'BA 1 PA 1234',
                          controller: _vehicleNumberController,
                          validator: Validators.vehicleNumber,
                        ),
                        const SizedBox(height: 16),
                        PathikTextField(
                          label: 'Vehicle Model',
                          hint: 'Honda CB Shine 125',
                          controller: _vehicleModelController,
                          validator: (v) => Validators.required(v,
                              fieldName: 'Vehicle model'),
                          textInputAction: TextInputAction.done,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: _currentStep == 0
                    ? PathikButton(
                        label: 'Continue',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: () {
                          if (!_formKey.currentState!.validate()) return;
                          if (_selectedRole == UserRole.rider) {
                            _saveProfile();
                          } else {
                            setState(() => _currentStep = 1);
                          }
                        },
                      )
                    : Row(
                        children: [
                          PathikButton(
                            label: 'Back',
                            isOutlined: true,
                            width: 100,
                            onPressed: () =>
                                setState(() => _currentStep = 0),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: PathikButton(
                              label: 'Get Started',
                              isLoading: isLoading,
                              onPressed: _saveProfile,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleSelector extends StatelessWidget {
  final UserRole selected;
  final void Function(UserRole) onChanged;

  const _RoleSelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _RoleCard(
          role: UserRole.rider,
          icon: Icons.person_rounded,
          label: 'Ride',
          subtitle: 'Book rides',
          isSelected: selected == UserRole.rider,
          onTap: () => onChanged(UserRole.rider),
        ),
        const SizedBox(width: 12),
        _RoleCard(
          role: UserRole.driver,
          icon: Icons.drive_eta_rounded,
          label: 'Drive',
          subtitle: 'Earn money',
          isSelected: selected == UserRole.driver,
          onTap: () => onChanged(UserRole.driver),
        ),
        const SizedBox(width: 12),
        _RoleCard(
          role: UserRole.both,
          icon: Icons.swap_horiz_rounded,
          label: 'Both',
          subtitle: 'Ride & Drive',
          isSelected: selected == UserRole.both,
          onTap: () => onChanged(UserRole.both),
        ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  final UserRole role;
  final IconData icon;
  final String label;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.role,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withOpacity(0.08)
                : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                size: 28,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VehicleTypeSelector extends StatelessWidget {
  final String selected;
  final void Function(String) onChanged;

  const _VehicleTypeSelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: AppConstants.vehicleTypes.map((type) {
        final isSelected = selected == type;
        final icon = type == 'Bike'
            ? Icons.two_wheeler_rounded
            : type == 'Car'
                ? Icons.directions_car_rounded
                : Icons.electric_car_rounded;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(
                  right: type != AppConstants.vehicleTypes.last ? 8 : 0),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withOpacity(0.08)
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(icon,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary),
                  const SizedBox(height: 4),
                  Text(
                    type,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
