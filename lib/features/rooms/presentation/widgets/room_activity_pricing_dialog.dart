import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_colors.dart';
import '../../domain/entities/room_activity_pricing.dart';
import '../cubit/room_activity_pricing_cubit.dart';

class RoomActivityPricingDialog extends StatefulWidget {
  const RoomActivityPricingDialog({super.key});
  @override
  State<RoomActivityPricingDialog> createState() =>
      _RoomActivityPricingDialogState();
}

class _RoomActivityPricingDialogState extends State<RoomActivityPricingDialog> {
  final form = GlobalKey<FormState>();
  final controllers = <String, TextEditingController>{};
  final enabled = <String, bool>{};
  String mode = 'unified';
  @override
  void initState() {
    super.initState();
    context.read<RoomActivityPricingCubit>().load();
  }

  @override
  void dispose() {
    for (final c in controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void initialize(RoomActivityPricing p) {
    for (final c in controllers.values) {
      c.dispose();
    }
    controllers.clear();
    enabled.clear();
    mode = p.mode;
    for (final a in p.activities) {
      controllers[a.id] = TextEditingController(
        text: a.overrideMinor == null
            ? ''
            : (a.overrideMinor! / 100).toStringAsFixed(2),
      );
      enabled[a.id] = a.enabled;
    }
  }

  String? validate(String? value, bool active) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return mode == 'activity_specific' && active
          ? AppStrings.activityRateRequired
          : null;
    }
    final amount = double.tryParse(text);
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text) ||
        amount == null ||
        !amount.isFinite ||
        amount <= 0 ||
        amount > 1000000) {
      return AppStrings.activityRateInvalid;
    }
    return null;
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<RoomActivityPricingCubit, RoomActivityPricingState>(
    listener: (context, state) {
      if (state.saved) {
        Navigator.of(context).pop(true);
        return;
      }
      if (state.pricing != null && !state.busy) {
        setState(() => initialize(state.pricing!));
      }
    },
    builder: (context, state) => AlertDialog(
      backgroundColor: AppColors.cardBackground,
      title: Text(AppStrings.activityPricing),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.busy) const LinearProgressIndicator(),
                if (state.error != null) ...[
                  Text(
                    state.error!.tr(),
                    style: const TextStyle(color: AppColors.danger),
                  ),
                  TextButton(
                    onPressed: state.busy
                        ? null
                        : context.read<RoomActivityPricingCubit>().load,
                    child: Text(AppStrings.retry),
                  ),
                ],
                if (state.pricing case final pricing?) ...[
                  if (!pricing.canConfigure)
                    Text(AppStrings.activityPricingOwnerOnly),
                  DropdownButtonFormField<String>(
                    key: const ValueKey('activity-mode'),
                    itemHeight: null,
                    initialValue: mode,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: AppStrings.activityPricingMode,
                    ),
                    items: [
                      for (final v in ['unified', 'activity_specific', 'mixed'])
                        DropdownMenuItem(
                          value: v,
                          child: Text('activity_mode_$v'.tr()),
                        ),
                    ],
                    onChanged: state.busy || !pricing.canConfigure
                        ? null
                        : (v) => setState(() => mode = v ?? mode),
                  ),
                  const SizedBox(height: 12),
                  Text(AppStrings.activityPricingExplanation),
                  for (final a in pricing.activities)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: Text(a.label),
                            value: enabled[a.id] ?? a.enabled,
                            onChanged: state.busy || !pricing.canConfigure
                                ? null
                                : (v) => setState(() => enabled[a.id] = v),
                          ),
                          if (a.singleRate != null)
                            Text(
                              '${AppStrings.activitySavedHourlyRate}: ${a.singleRate!.toStringAsFixed(2)} ${AppStrings.egp}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          if (mode != 'unified')
                            TextFormField(
                              key: ValueKey('activity-rate-${a.id}'),
                              controller: controllers[a.id],
                              onChanged: (_) => setState(() {}),
                              enabled: !state.busy && pricing.canConfigure,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]'),
                                ),
                              ],
                              decoration: InputDecoration(
                                labelText: AppStrings.activityOverrideRate,
                                errorMaxLines: 3,
                                hintText: AppStrings.activityRateInherited,
                                suffixText: AppStrings.egp,
                              ),
                              validator: (s) =>
                                  validate(s, enabled[a.id] ?? a.enabled),
                            ),
                          if (mode == 'unified' ||
                              controllers[a.id]?.text.trim().isEmpty == true)
                            Text(
                              AppStrings.activityRateInherited,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: state.busy ? null : () => Navigator.pop(context),
          child: Text(AppStrings.cancel),
        ),
        FilledButton(
          key: const ValueKey('activity-save'),
          onPressed: state.busy || state.pricing?.canConfigure != true
              ? null
              : () {
                  if (form.currentState?.validate() != true) return;
                  final entries = [
                    for (final a in state.pricing!.activities)
                      a.copyWith(
                        enabled: enabled[a.id],
                        inherit:
                            mode != 'unified' &&
                            controllers[a.id]!.text.trim().isEmpty,
                        overrideMinor: mode == 'unified'
                            ? a.overrideMinor
                            : controllers[a.id]!.text.trim().isEmpty
                            ? null
                            : (double.parse(controllers[a.id]!.text) * 100)
                                  .round(),
                      ),
                  ];
                  context.read<RoomActivityPricingCubit>().save(mode, entries);
                },
          child: Text(AppStrings.saveChanges),
        ),
      ],
    ),
  );
}
