import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staff_track/core/error/app_exception.dart';
import 'package:staff_track/core/utils/app_colors.dart';
import 'package:staff_track/core/widgets/app_snackbar.dart';
import '../../../attendence/data/ds/location_ds.dart';
import '../../../auth/presentation/widgets/app_button.dart';
import '../../../auth/presentation/widgets/logout_button.dart';
import '../../domain/entities/work_settings.dart';
import '../providers/admin_providers.dart';
import '../widgets/settings_section.dart';
import '../widgets/time_picker_tile.dart';

class AdminSettingsScreen extends ConsumerWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.paddingOf(context).top + 4,
                8,
                10,
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Text(
                      'Settings',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  LogoutButton(color: AppColors.red),
                ],
              ),
            ),
            Expanded(
              child: settings.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
                error: (e, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          e is ServerException
                              ? e.message
                              : 'Something went wrong',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => ref.invalidate(settingsProvider),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                          ),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (s) => _SettingsForm(initial: s),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsForm extends ConsumerStatefulWidget {
  final WorkSettings initial;
  const _SettingsForm({required this.initial});

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  final _formKey = GlobalKey<FormState>();
  late TimeOfDay _start = _parse(widget.initial.workStart);
  late TimeOfDay _end = _parse(widget.initial.workEnd);
  late double _grace = widget.initial.graceMinutes.toDouble().clamp(0, 240);
  late final _lat = TextEditingController(
    text: widget.initial.officeLat.toString(),
  );
  late final _lng = TextEditingController(
    text: widget.initial.officeLng.toString(),
  );
  late final _radius = TextEditingController(
    text: widget.initial.radiusM.toString(),
  );
  bool _locating = false;

  @override
  void dispose() {
    _lat.dispose();
    _lng.dispose();
    _radius.dispose();
    super.dispose();
  }

  static TimeOfDay _parse(String value) {
    final p = value.split(':');
    return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
  }

  static String _format(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}:00';

  int _minutes(TimeOfDay t) => t.hour * 60 + t.minute;

  String get _lateAfter {
    final total = _minutes(_start) + _grace.round();
    final t = TimeOfDay(hour: (total ~/ 60) % 24, minute: total % 60);
    return MaterialLocalizations.of(context).formatTimeOfDay(t);
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    try {
      final p = await LocationDsImpl().getCurrent();
      _lat.text = p.latitude.toStringAsFixed(6);
      _lng.text = p.longitude.toStringAsFixed(6);
    } on ServerException catch (e) {
      AppSnackBar.error(e.message);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_minutes(_end) <= _minutes(_start)) {
      AppSnackBar.error('Work end must be after work start');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();

    final ok = await ref
        .read(saveSettingsControllerProvider.notifier)
        .save(
          WorkSettings(
            workStart: _format(_start),
            workEnd: _format(_end),
            graceMinutes: _grace.round(),
            officeLat: double.parse(_lat.text.trim()),
            officeLng: double.parse(_lng.text.trim()),
            radiusM: int.parse(_radius.text.trim()),
          ),
        );
    if (ok) AppSnackBar.success('Settings saved');
  }

  InputDecoration _decoration(String label, IconData icon, {String? suffix}) =>
      InputDecoration(
        labelText: label,
        suffixText: suffix,
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      );

  String? _number(String? v, double min, double max) {
    final n = double.tryParse((v ?? '').trim());
    if (n == null) return 'Enter a number';
    if (n < min || n > max) return 'Between $min and $max';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(saveSettingsControllerProvider, (_, next) {
      if (next is AsyncError) {
        final e = next.error;
        AppSnackBar.error(
          e is ServerException ? e.message : 'Something went wrong',
        );
      }
    });

    final saving = ref.watch(saveSettingsControllerProvider).isLoading;
    const decimal = TextInputType.numberWithOptions(
      decimal: true,
      signed: true,
    );

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SettingsSection(
            icon: Icons.schedule_rounded,
            title: 'Work hours',
            subtitle: 'One fixed shift for all employees',
            child: Row(
              children: [
                TimePickerTile(
                  label: 'Start',
                  value: _start,
                  onChanged: (t) => setState(() => _start = t),
                ),
                const SizedBox(width: 12),
                TimePickerTile(
                  label: 'End',
                  value: _end,
                  onChanged: (t) => setState(() => _end = t),
                ),
              ],
            ),
          ),
          SettingsSection(
            icon: Icons.timer_outlined,
            title: 'Grace period',
            subtitle: 'Late after $_lateAfter',
            child: Column(
              children: [
                Slider(
                  value: _grace,
                  min: 0,
                  max: 240,
                  divisions: 48,
                  activeColor: AppColors.primary,
                  label: '${_grace.round()} min',
                  onChanged: (v) => setState(() => _grace = v),
                ),
                Text(
                  '${_grace.round()} minutes',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          SettingsSection(
            icon: Icons.location_on_outlined,
            title: 'Office location',
            subtitle: 'Employees must be inside this radius to check in',
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: _locating ? null : _useCurrentLocation,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: _locating
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location_rounded, size: 20),
                    label: const Text('Use my current location'),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _lat,
                        keyboardType: decimal,
                        decoration: _decoration('Latitude', Icons.public),
                        validator: (v) => _number(v, -90, 90),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _lng,
                        keyboardType: decimal,
                        decoration: _decoration('Longitude', Icons.public),
                        validator: (v) => _number(v, -180, 180),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _radius,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: _decoration(
                    'Allowed radius',
                    Icons.radar_rounded,
                    suffix: 'meters',
                  ),
                  validator: (v) => _number(v, 1, 50000),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          AppButton(text: 'Save settings', isLoading: saving, onPressed: _save),
        ],
      ),
    );
  }
}
