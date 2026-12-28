import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:doctor_in_hou/core/router/route_paths.dart';
import 'package:doctor_in_hou/core/theme/app_colors.dart';
import 'package:doctor_in_hou/core/theme/app_spacing.dart';
import 'package:doctor_in_hou/core/utils/extensions/build_context_ext.dart';
import 'package:doctor_in_hou/features/appointments/models/medical_specialty.dart';
import 'package:doctor_in_hou/features/appointments/viewmodels/appointments_viewmodel.dart';

/// Screen 3: Clean 3-step guided form to publish a shared medical appointment.
class ShareAppointmentScreen extends ConsumerStatefulWidget {
  const ShareAppointmentScreen({super.key});

  @override
  ConsumerState<ShareAppointmentScreen> createState() =>
      _ShareAppointmentScreenState();
}

class _ShareAppointmentScreenState
    extends ConsumerState<ShareAppointmentScreen> {
  static const List<String> _presetQualifications = <String>[
    'Board Certified',
    'ACLS Certified',
    '3+ Years Outpatient Experience',
    'EHR Access Ready',
    'Bilingual (EN/VI)',
    'PALS Certified',
  ];

  static const List<String> _cities = <String>[
    'Ho Chi Minh City',
    'Hanoi',
    'Da Nang',
    'Can Tho',
  ];

  int _currentStep = 0;
  MedicalSpecialty _selectedSpecialty = MedicalSpecialty.cardiology;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 2));
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 12, minute: 0);
  String _selectedCity = 'Ho Chi Minh City';
  int _patientCount = 6;
  bool _isUrgent = false;
  bool _isPublishing = false;

  final Set<String> _selectedQualifications = <String>{
    'Board Certified',
    '3+ Years Outpatient Experience',
  };

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _customQualController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationNameController = TextEditingController();
  final TextEditingController _locationAddressController =
      TextEditingController();
  final TextEditingController _compensationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _customQualController.dispose();
    _descriptionController.dispose();
    _locationNameController.dispose();
    _locationAddressController.dispose();
    _compensationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  bool _validateCurrentStep() {
    if (_currentStep == 0) {
      if (_titleController.text.trim().isEmpty) {
        context.showSnackBar('Please enter an appointment title.', isError: true);
        return false;
      }
      if (_descriptionController.text.trim().length < 10) {
        context.showSnackBar(
          'Please provide a brief clinical description (at least 10 characters).',
          isError: true,
        );
        return false;
      }
      return true;
    }

    if (_currentStep == 1) {
      final startMinutes = _startTime.hour * 60 + _startTime.minute;
      final endMinutes = _endTime.hour * 60 + _endTime.minute;
      if (endMinutes <= startMinutes) {
        context.showSnackBar(
          'End time must be later than start time.',
          isError: true,
        );
        return false;
      }
      if (_locationNameController.text.trim().isEmpty) {
        context.showSnackBar(
          'Please enter the clinic or hospital name.',
          isError: true,
        );
        return false;
      }
      return true;
    }

    return true;
  }

  void _nextStep() {
    if (!_validateCurrentStep()) {
      return;
    }
    if (_currentStep < 2) {
      setState(() => _currentStep += 1);
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  void _addCustomQualification() {
    final value = _customQualController.text.trim();
    if (value.isEmpty) {
      return;
    }
    setState(() {
      _selectedQualifications.add(value);
      _customQualController.clear();
    });
  }

  Future<void> _publish() async {
    final parsedComp = double.tryParse(_compensationController.text.trim());
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.publish_rounded,
          color: AppColors.primary,
          size: 32,
        ),
        title: const Text('Publish Shared Appointment?'),
        content: Text(
          'Your ${_selectedSpecialty.label} shift at '
          '${_locationNameController.text.trim()} on '
          '${DateFormat('EEE, MMM d').format(_selectedDate)} '
          'will be visible to verified doctors.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Review Again'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Publish Now'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() => _isPublishing = true);
    final result = await ref
        .read(appointmentsViewModelProvider.notifier)
        .publishAppointment(
          title: _titleController.text,
          specialty: _selectedSpecialty,
          date: _selectedDate,
          startTime: _startTime,
          endTime: _endTime,
          locationName: _locationNameController.text,
          locationAddress: _locationAddressController.text.trim().isEmpty
              ? _selectedCity
              : _locationAddressController.text,
          city: _selectedCity,
          requiredQualifications: _selectedQualifications.isEmpty
              ? <String>['MD ${_selectedSpecialty.label}']
              : _selectedQualifications.toList(),
          description: _descriptionController.text,
          compensationAmount: parsedComp,
          additionalNotes: _notesController.text,
          patientCount: _patientCount,
          isUrgent: _isUrgent,
        );

    if (!mounted) {
      return;
    }
    setState(() => _isPublishing = false);

    final created = result.when(
      success: (appointment) => appointment,
      failure: (error) {
        context.showSnackBar(error.message, isError: true);
        return null;
      },
    );

    if (created == null || !mounted) {
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppColors.success,
          size: 40,
        ),
        title: const Text('Appointment Published!'),
        content: const Text(
          'Verified doctors matching your specialty can now discover this '
          'case and submit coverage requests.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.go(RoutePaths.home);
            },
            child: const Text('Back to Home'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.go(RoutePaths.appointmentDetailLocation(created.id));
            },
            child: const Text('View Appointment'),
          ),
        ],
      ),
    );
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Share an Appointment'),
      ),
      body: Column(
        children: <Widget>[
          // Step Progress Indicator
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: _StepProgressHeader(currentStep: _currentStep),
          ),

          // Step Form Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.xl,
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: switch (_currentStep) {
                  0 => _buildStepClinical(context),
                  1 => _buildStepScheduleLocation(context),
                  _ => _buildStepCompensationReview(context),
                },
              ),
            ),
          ),

          // Sticky Navigation Buttons
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: context.colorScheme.surface,
              border: Border(
                top: BorderSide(color: context.colorScheme.outlineVariant),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: <Widget>[
                  if (_currentStep > 0) ...<Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousStep,
                        child: const Text('Back'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _isPublishing
                          ? null
                          : (_currentStep < 2 ? _nextStep : _publish),
                      icon: _isPublishing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              _currentStep < 2
                                  ? Icons.arrow_forward_rounded
                                  : Icons.publish_rounded,
                            ),
                      label: Text(
                        _isPublishing
                            ? 'Publishing...'
                            : (_currentStep < 2
                                ? 'Continue'
                                : 'Publish Appointment'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepClinical(BuildContext context) {
    return Column(
      key: const ValueKey<int>(0),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _FormSectionCard(
          title: 'Medical Specialty',
          subtitle: 'Select the clinical specialty required for this block.',
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final specialty in MedicalSpecialty.values)
                ChoiceChip(
                  avatar: Icon(specialty.icon, size: 16),
                  label: Text(specialty.label),
                  selected: _selectedSpecialty == specialty,
                  onSelected: (_) =>
                      setState(() => _selectedSpecialty = specialty),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _FormSectionCard(
          title: 'Appointment Details',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Appointment Title',
                  hintText: 'e.g., Morning Cardiology Follow-Up Clinic',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Clinical Description',
                  hintText:
                      'Summarize patient profile, case complexity, and EHR prep...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Estimated Patients: $_patientCount',
                      style: context.textTheme.titleSmall,
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: _patientCount > 1
                        ? () => setState(() => _patientCount -= 1)
                        : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  IconButton.filledTonal(
                    onPressed: _patientCount < 30
                        ? () => setState(() => _patientCount += 1)
                        : null,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Mark as Urgent Coverage'),
                subtitle: const Text('Highlight for faster peer response'),
                value: _isUrgent,
                onChanged: (value) => setState(() => _isUrgent = value),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _FormSectionCard(
          title: 'Required Qualifications',
          subtitle: 'Choose credentials expected from the covering doctor.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  for (final qual in <String>{
                    ..._presetQualifications,
                    ..._selectedQualifications,
                  })
                    FilterChip(
                      label: Text(qual),
                      selected: _selectedQualifications.contains(qual),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedQualifications.add(qual);
                          } else {
                            _selectedQualifications.remove(qual);
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _customQualController,
                      decoration: const InputDecoration(
                        hintText: 'Add custom qualification...',
                      ),
                      onSubmitted: (_) => _addCustomQualification(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  IconButton.filledTonal(
                    tooltip: 'Add',
                    onPressed: _addCustomQualification,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepScheduleLocation(BuildContext context) {
    return Column(
      key: const ValueKey<int>(1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _FormSectionCard(
          title: 'Date & Time Window',
          child: Column(
            children: <Widget>[
              _PickerTile(
                icon: Icons.calendar_today_rounded,
                label: 'Appointment Date',
                value: DateFormat('EEEE, MMM d, yyyy').format(_selectedDate),
                onTap: _pickDate,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _PickerTile(
                      icon: Icons.schedule_rounded,
                      label: 'Start Time',
                      value: _formatTime(_startTime),
                      onTap: () => _pickTime(isStart: true),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _PickerTile(
                      icon: Icons.schedule_outlined,
                      label: 'End Time',
                      value: _formatTime(_endTime),
                      onTap: () => _pickTime(isStart: false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _FormSectionCard(
          title: 'Clinic or Hospital Location',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: _locationNameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Hospital / Clinic Name',
                  hintText: 'e.g., University Medical Center — Wing B',
                  prefixIcon: Icon(Icons.local_hospital_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _locationAddressController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Street Address (Optional)',
                  hintText: 'e.g., 215 Hong Bang, District 5',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('City', style: context.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  for (final city in _cities)
                    ChoiceChip(
                      label: Text(city),
                      selected: _selectedCity == city,
                      onSelected: (_) => setState(() => _selectedCity = city),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepCompensationReview(BuildContext context) {
    final compText = _compensationController.text.trim();
    final compDisplay = compText.isEmpty ? 'Peer Exchange' : '\$$compText USD';

    return Column(
      key: const ValueKey<int>(2),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _FormSectionCard(
          title: 'Compensation & Notes',
          subtitle: 'Leave compensation blank for mutual peer shift exchange.',
          child: Column(
            children: <Widget>[
              TextField(
                controller: _compensationController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Compensation (USD)',
                  hintText: 'e.g., 380',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Additional Handoff Notes (Optional)',
                  hintText: 'Parking details, nurse support, dress code, EHR...',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Review Summary Card
        Card(
          color: context.colorScheme.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.fact_check_rounded,
                      color: context.colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Ready to Publish Summary',
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const Divider(height: AppSpacing.lg),
                _SummaryRow(label: 'Title', value: _titleController.text.trim()),
                _SummaryRow(
                  label: 'Specialty',
                  value: _selectedSpecialty.label,
                ),
                _SummaryRow(
                  label: 'Schedule',
                  value:
                      '${DateFormat('EEE, MMM d').format(_selectedDate)} • '
                      '${_formatTime(_startTime)} – ${_formatTime(_endTime)}',
                ),
                _SummaryRow(
                  label: 'Location',
                  value:
                      '${_locationNameController.text.trim()} ($_selectedCity)',
                ),
                _SummaryRow(label: 'Patients', value: '$_patientCount patients'),
                _SummaryRow(label: 'Compensation', value: compDisplay),
                _SummaryRow(
                  label: 'Qualifications',
                  value: _selectedQualifications.join(', '),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StepProgressHeader extends StatelessWidget {
  const _StepProgressHeader({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    const labels = <String>['Clinical', 'Schedule', 'Review'];

    return Row(
      children: <Widget>[
        for (var i = 0; i < labels.length; i++) ...<Widget>[
          Expanded(
            child: Column(
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: 6,
                  decoration: BoxDecoration(
                    color: i <= currentStep
                        ? context.colorScheme.primary
                        : context.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${i + 1}. ${labels[i]}',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: i <= currentStep
                        ? context.colorScheme.primary
                        : context.colorScheme.onSurfaceVariant,
                    fontWeight:
                        i == currentStep ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (i < labels.length - 1) const SizedBox(width: AppSpacing.xs),
        ],
      ],
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle != null) ...<Widget>[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            child,
          ],
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Ink(
        padding: const EdgeInsets.all(AppSpacing.sm + 2),
        decoration: BoxDecoration(
          color: context.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: context.colorScheme.outlineVariant),
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 20, color: context.colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
