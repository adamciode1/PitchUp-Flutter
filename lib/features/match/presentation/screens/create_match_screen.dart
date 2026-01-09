import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/glassmorphic_card.dart';
import '../../../../shared/widgets/pitch_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../home/presentation/providers/match_providers.dart';
import '../../domain/models/match.dart';

/// Match creation screen with stepper/page flow
class CreateMatchScreen extends ConsumerStatefulWidget {
  const CreateMatchScreen({super.key});

  @override
  ConsumerState<CreateMatchScreen> createState() => _CreateMatchScreenState();
}

class _CreateMatchScreenState extends ConsumerState<CreateMatchScreen> {
  final _pageController = PageController();
  int _currentStep = 0;
  bool _isSubmitting = false;

  // Form data
  String _locationName = '';
  String _locationAddress = '';
  double _latitude = 0;
  double _longitude = 0;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 19, minute: 0);
  int _duration = 90;
  int _maxPlayers = 10;
  int _priceCents = AppConstants.defaultMatchPriceCents;
  SkillLevel? _skillLevel;
  String _description = '';
  bool _isPrivate = false;

  final _locationController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _pageController.dispose();
    _locationController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: AppConstants.pageTransitionDuration,
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: AppConstants.pageTransitionDuration,
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _submitMatch() async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;

    setState(() => _isSubmitting = true);
    HapticFeedback.mediumImpact();

    try {
      final startTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final match = Match(
        id: '', // Will be set by Supabase
        organizerId: currentUser.id,
        locationName: _locationName,
        locationAddress: _locationAddress.isNotEmpty ? _locationAddress : null,
        latitude: _latitude,
        longitude: _longitude,
        startTime: startTime,
        durationMinutes: _duration,
        priceCents: _priceCents,
        maxPlayers: _maxPlayers,
        status: MatchStatus.open,
        description: _description.isNotEmpty ? _description : null,
        recommendedSkillLevel: _skillLevel,
        isPrivate: _isPrivate,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final repository = ref.read(matchRepositoryProvider);
      final createdMatch = await repository.createMatch(match);

      HapticFeedback.heavyImpact();

      if (mounted) {
        // Show success and navigate to match details
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Match created successfully!'),
            backgroundColor: AppColors.successGreen,
          ),
        );
        context.go('/match/${createdMatch.id}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create match: $e'),
            backgroundColor: AppColors.warningRed,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepTurf,
      appBar: AppBar(
        backgroundColor: AppColors.deepTurf,
        title: Text('Host a Match', style: AppTypography.headlineMedium),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // Step indicator
          _buildStepIndicator(),

          // Page content
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildLocationStep(),
                _buildDateTimeStep(),
                _buildDetailsStep(),
              ],
            ),
          ),

          // Navigation buttons
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _StepDot(
            step: 0,
            currentStep: _currentStep,
            label: 'Location',
          ),
          Expanded(child: _StepConnector(isActive: _currentStep > 0)),
          _StepDot(
            step: 1,
            currentStep: _currentStep,
            label: 'Date & Time',
          ),
          Expanded(child: _StepConnector(isActive: _currentStep > 1)),
          _StepDot(
            step: 2,
            currentStep: _currentStep,
            label: 'Details',
          ),
        ],
      ),
    );
  }

  Widget _buildLocationStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Where will you play?',
            style: AppTypography.headlineLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Enter the pitch or venue details',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.grey400),
          ),
          const SizedBox(height: 24),

          // Location name
          Text('Venue Name *', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _locationController,
            decoration: const InputDecoration(
              hintText: 'e.g., Central Park Soccer Field',
              prefixIcon: Icon(Icons.sports_soccer),
            ),
            onChanged: (value) => setState(() => _locationName = value),
          ),

          const SizedBox(height: 20),

          // Address
          Text('Address', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _addressController,
            decoration: const InputDecoration(
              hintText: 'Street address (optional)',
              prefixIcon: Icon(Icons.location_on),
            ),
            onChanged: (value) => setState(() => _locationAddress = value),
          ),

          const SizedBox(height: 20),

          // Map placeholder
          GlassmorphicCard(
            height: 200,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.map,
                    size: 48,
                    color: AppColors.grey500,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap to select location on map',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.grey400,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Use current location button
          PitchButton(
            label: 'Use Current Location',
            icon: Icons.my_location,
            style: PitchButtonStyle.outline,
            isExpanded: true,
            onPressed: () async {
              final locationNotifier = ref.read(locationProvider.notifier);
              await locationNotifier.getCurrentLocation();
              final position = ref.read(locationProvider).position;
              if (position != null) {
                setState(() {
                  _latitude = position.latitude;
                  _longitude = position.longitude;
                });
                HapticFeedback.lightImpact();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDateTimeStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'When will you play?',
            style: AppTypography.headlineLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Set the date, time, and duration',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.grey400),
          ),
          const SizedBox(height: 24),

          // Date picker
          Text('Date *', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          GlassmorphicCard(
            padding: const EdgeInsets.all(16),
            child: InkWell(
              onTap: () => _selectDate(),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: AppColors.pitchGreen),
                  const SizedBox(width: 12),
                  Text(
                    DateFormat('EEEE, MMMM d, y').format(_selectedDate),
                    style: AppTypography.titleMedium,
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right, color: AppColors.grey400),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Time picker
          Text('Start Time *', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          GlassmorphicCard(
            padding: const EdgeInsets.all(16),
            child: InkWell(
              onTap: () => _selectTime(),
              child: Row(
                children: [
                  const Icon(Icons.access_time, color: AppColors.pitchGreen),
                  const SizedBox(width: 12),
                  Text(
                    _selectedTime.format(context),
                    style: AppTypography.titleMedium,
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right, color: AppColors.grey400),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Duration selector
          Text('Duration', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          Row(
            children: [60, 90, 120].map((mins) {
              final isSelected = _duration == mins;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _duration = mins);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.pitchGreen.withValues(alpha: 0.2)
                            : AppColors.surfaceSmokeSolid,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.pitchGreen
                              : AppColors.grey700,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '$mins min',
                          style: AppTypography.titleMedium.copyWith(
                            color: isSelected
                                ? AppColors.pitchGreen
                                : AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Match Details',
            style: AppTypography.headlineLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Set price, players, and preferences',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.grey400),
          ),
          const SizedBox(height: 24),

          // Max players
          Text('Number of Players *', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConstants.playerCountOptions.map((count) {
              final isSelected = _maxPlayers == count;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _maxPlayers = count);
                },
                child: Container(
                  width: 56,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.pitchGreen.withValues(alpha: 0.2)
                        : AppColors.surfaceSmokeSolid,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          isSelected ? AppColors.pitchGreen : AppColors.grey700,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$count',
                      style: AppTypography.titleMedium.copyWith(
                        color: isSelected
                            ? AppColors.pitchGreen
                            : AppColors.white,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          // Price
          Text('Price per Player *', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          GlassmorphicCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  '\$',
                  style: AppTypography.headlineLarge.copyWith(
                    color: AppColors.pitchGreen,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Slider(
                    value: _priceCents.toDouble(),
                    min: 500,
                    max: 5000,
                    divisions: 45,
                    onChanged: (value) {
                      setState(() => _priceCents = value.round());
                    },
                  ),
                ),
                Text(
                  '${(_priceCents / 100).toStringAsFixed(0)}',
                  style: AppTypography.headlineLarge.copyWith(
                    color: AppColors.pitchGreen,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Skill level
          Text('Recommended Skill Level', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [null, ...SkillLevel.values].map((level) {
              final isSelected = _skillLevel == level;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _skillLevel = level);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.pitchGreen.withValues(alpha: 0.2)
                        : AppColors.surfaceSmokeSolid,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color:
                          isSelected ? AppColors.pitchGreen : AppColors.grey700,
                    ),
                  ),
                  child: Text(
                    level?.displayName ?? 'Any',
                    style: AppTypography.labelMedium.copyWith(
                      color:
                          isSelected ? AppColors.pitchGreen : AppColors.white,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          // Description
          Text('Description (Optional)', style: AppTypography.labelMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Add any notes for players...',
            ),
            onChanged: (value) => setState(() => _description = value),
          ),

          const SizedBox(height: 24),

          // Private match toggle
          GlassmorphicCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  _isPrivate ? Icons.lock : Icons.public,
                  color: _isPrivate ? AppColors.accentOrange : AppColors.grey400,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Private Match', style: AppTypography.titleMedium),
                      Text(
                        'Only players with the code can join',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.grey400,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _isPrivate,
                  onChanged: (value) => setState(() => _isPrivate = value),
                  activeColor: AppColors.pitchGreen,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.surfaceSmokeSolid,
        border: Border(
          top: BorderSide(color: AppColors.grey700),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (_currentStep > 0)
              Expanded(
                child: PitchButton(
                  label: 'Back',
                  style: PitchButtonStyle.secondary,
                  onPressed: _previousStep,
                ),
              ),
            if (_currentStep > 0) const SizedBox(width: 16),
            Expanded(
              flex: _currentStep == 0 ? 1 : 1,
              child: PitchButton(
                label: _currentStep == 2 ? 'Create Match' : 'Continue',
                icon: _currentStep == 2 ? Icons.check : Icons.arrow_forward,
                isLoading: _isSubmitting,
                onPressed: () {
                  if (_currentStep == 2) {
                    if (_validateForm()) {
                      _submitMatch();
                    }
                  } else {
                    if (_validateCurrentStep()) {
                      _nextStep();
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        if (_locationName.isEmpty) {
          _showValidationError('Please enter a venue name');
          return false;
        }
        return true;
      case 1:
        if (_selectedDate.isBefore(DateTime.now())) {
          _showValidationError('Please select a future date');
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  bool _validateForm() {
    if (_locationName.isEmpty) {
      _showValidationError('Please enter a venue name');
      return false;
    }
    return true;
  }

  void _showValidationError(String message) {
    HapticFeedback.heavyImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.warningRed,
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.pitchGreen,
              surface: AppColors.surfaceSmokeSolid,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.pitchGreen,
              surface: AppColors.surfaceSmokeSolid,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }
}

class _StepDot extends StatelessWidget {
  final int step;
  final int currentStep;
  final String label;

  const _StepDot({
    required this.step,
    required this.currentStep,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = currentStep > step;
    final isActive = currentStep == step;

    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted || isActive
                ? AppColors.pitchGreen
                : AppColors.grey700,
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check, size: 18, color: AppColors.deepTurf)
                : Text(
                    '${step + 1}',
                    style: AppTypography.labelMedium.copyWith(
                      color: isActive ? AppColors.deepTurf : AppColors.grey400,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: isActive ? AppColors.white : AppColors.grey500,
          ),
        ),
      ],
    );
  }
}

class _StepConnector extends StatelessWidget {
  final bool isActive;

  const _StepConnector({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2,
      margin: const EdgeInsets.only(bottom: 20),
      color: isActive ? AppColors.pitchGreen : AppColors.grey700,
    );
  }
}
