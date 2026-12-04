import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/cases/data/models/case_enums.dart';
import 'package:wasl/core/cases/data/models/household_case.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/lang/public_cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/inputs/app_dropdown_field.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/features/publish_case/data/models/publish_case_models.dart';
import 'package:wasl/features/publish_case/data/repos/publish_case_repository.dart';
import 'package:wasl/features/publish_case/presentation/view_model/cubit/publish_case_cubit.dart';
import 'package:wasl/features/publish_case/presentation/view_model/states/publish_case_state.dart';

/// The charity writes what donors see for one case and publishes, edits,
/// pauses or resumes it (DONOR-11).
class PublishCaseView extends StatelessWidget {
  const PublishCaseView({
    required this.householdCase,
    this.repository,
    super.key,
  });

  final HouseholdCase householdCase;

  /// Optional injection for tests; the app resolves from `sl`.
  final PublishCaseRepository? repository;

  static Route<void> route(
    HouseholdCase householdCase, {
    PublishCaseRepository? repository,
  }) => MaterialPageRoute<void>(
    builder: (_) =>
        PublishCaseView(householdCase: householdCase, repository: repository),
  );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PublishCaseCubit(
        repository ?? sl<PublishCaseRepository>(),
        householdCase,
      )..load(),
      child: const _PublishCaseScreen(),
    );
  }
}

class _PublishCaseScreen extends StatelessWidget {
  const _PublishCaseScreen();

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(strings.publishTitle),
        backgroundColor: AppColors.background,
      ),
      body: BlocConsumer<PublishCaseCubit, PublishCaseState>(
        listenWhen: (previous, current) =>
            current.notice != null &&
            previous.noticeSerial != current.noticeSerial,
        listener: _showNotice,
        builder: (context, state) => switch (state.step) {
          PublishCaseStep.loading => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          PublishCaseStep.failure => _Message(
            text: strings.publishError(state.errorCode),
            onRetry: context.read<PublishCaseCubit>().load,
          ),
          _ when state.context!.existing?.isClosed ?? false => _Message(
            text: strings.publishClosed,
          ),
          _ =>
            state.context!.isApproved
                ? _PublishForm(
                    key: ValueKey(state.context!.existing?.title),
                    data: state.context!,
                    saving: state.isSaving,
                  )
                : _Message(text: strings.publishNotApproved),
        },
      ),
    );
  }

  static void _showNotice(BuildContext context, PublishCaseState state) {
    final strings = context.stringsNow;
    switch (state.notice!) {
      case PublishCaseNotice.failed:
        AppToast.error(context, message: strings.publishError(state.errorCode));
      case PublishCaseNotice.published:
        AppToast.show(context, message: strings.publishedToast);
      case PublishCaseNotice.updated:
        AppToast.show(context, message: strings.publishUpdatedToast);
      case PublishCaseNotice.paused:
        AppToast.show(
          context,
          message: strings.publishPausedToast,
          icon: Icons.pause_circle_rounded,
        );
      case PublishCaseNotice.resumed:
        AppToast.show(context, message: strings.publishResumedToast);
    }
  }
}

class _PublishForm extends StatefulWidget {
  const _PublishForm({required this.data, required this.saving, super.key});

  final PublishCaseContext data;
  final bool saving;

  @override
  State<_PublishForm> createState() => _PublishFormState();
}

/// Stateful only to own the text controllers, the form key and the picked
/// category.
class _PublishFormState extends State<_PublishForm> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _story;
  late final TextEditingController _amount;
  late final TextEditingController _paymentNote;
  late NeedType _category;

  @override
  void initState() {
    super.initState();
    final existing = widget.data.existing;
    final suggested = widget.data.suggestedAmount;
    _title = TextEditingController(text: existing?.title ?? '');
    _story = TextEditingController(text: existing?.story ?? '');
    _amount = TextEditingController(
      text: existing != null
          ? _plain(existing.requiredAmount)
          : suggested > 0
          ? _plain(suggested)
          : '',
    );
    _paymentNote = TextEditingController(text: existing?.payment.note ?? '');
    _category = existing?.category ?? widget.data.suggestedCategory;
  }

  static String _plain(num value) =>
      value == value.roundToDouble() ? value.toInt().toString() : '$value';

  @override
  void dispose() {
    _title.dispose();
    _story.dispose();
    _amount.dispose();
    _paymentNote.dispose();
    super.dispose();
  }

  bool get _hasBank => widget.data.bankAccountNumber.isNotEmpty;

  void _submit() {
    if (!(_form.currentState?.validate() ?? false)) return;
    context.read<PublishCaseCubit>().publish(
      PublishCaseDraft(
        title: _title.text,
        story: _story.text,
        category: _category,
        requiredAmount: num.parse(_amount.text.trim()),
        paymentNote: _paymentNote.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final existing = widget.data.existing;

    String? length(String? value, int min, int max) {
      final size = (value ?? '').trim().length;
      return size < min || size > max ? strings.publishLength(min, max) : null;
    }

    return Form(
      key: _form,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16.r, 8.r, 16.r, 32.r),
        children: [
          if (existing != null) ...[
            _StatusCard(
              publicCase: existing,
              saving: widget.saving,
              onToggle: context.read<PublishCaseCubit>().togglePaused,
            ),
            SizedBox(height: 14.r),
          ],
          _Hint(text: strings.publishIntro),
          SizedBox(height: 14.r),
          AppTextField(
            key: const ValueKey('publish-title'),
            tone: AppInputTone.light,
            controller: _title,
            label: strings.publishFieldTitle,
            prefixIcon: Icons.title_rounded,
            validator: (v) =>
                length(v, PublicCase.titleMin, PublicCase.titleMax),
          ),
          SizedBox(height: 12.r),
          AppTextField(
            key: const ValueKey('publish-story'),
            tone: AppInputTone.light,
            controller: _story,
            label: strings.publishFieldStory,
            helperText: strings.publishStoryHelper,
            prefixIcon: Icons.notes_rounded,
            minLines: 4,
            maxLines: 8,
            validator: (v) =>
                length(v, PublicCase.storyMin, PublicCase.storyMax),
          ),
          SizedBox(height: 12.r),
          AppDropdownField<NeedType>(
            tone: AppInputTone.light,
            initialValue: _category,
            label: strings.publishFieldCategory,
            prefixIcon: Icons.category_rounded,
            items: [
              for (final type in NeedType.values)
                DropdownMenuItem(
                  value: type,
                  child: Text(type.label(strings.isArabic)),
                ),
            ],
            onChanged: (value) {
              if (value != null) _category = value;
            },
          ),
          SizedBox(height: 12.r),
          AppTextField(
            key: const ValueKey('publish-amount'),
            tone: AppInputTone.light,
            controller: _amount,
            label: strings.publishFieldAmount,
            prefixIcon: Icons.payments_rounded,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            ltr: true,
            validator: (v) {
              final amount = num.tryParse((v ?? '').trim());
              return amount == null || amount <= 0
                  ? strings.publishAmountInvalid
                  : null;
            },
          ),
          SizedBox(height: 16.r),
          _BankCard(data: widget.data, strings: strings),
          SizedBox(height: 12.r),
          AppTextField(
            key: const ValueKey('publish-payment-note'),
            tone: AppInputTone.light,
            controller: _paymentNote,
            label: strings.publishFieldPaymentNote,
            hint: strings.publishPaymentNoteHint,
            prefixIcon: Icons.account_balance_wallet_rounded,
            maxLines: 3,
            validator: (v) {
              final note = (v ?? '').trim();
              if (!_hasBank && note.isEmpty) {
                return strings.publishPaymentRequired;
              }
              return note.length > 300 ? strings.publishLength(0, 300) : null;
            },
          ),
          SizedBox(height: 20.r),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 14.r),
            ),
            onPressed: widget.saving ? null : _submit,
            icon: widget.saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(
                    existing == null
                        ? Icons.campaign_rounded
                        : Icons.save_rounded,
                  ),
            label: Text(
              existing == null ? strings.publishSubmit : strings.publishSave,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.publicCase,
    required this.saving,
    required this.onToggle,
  });

  final PublicCase publicCase;
  final bool saving;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final live = publicCase.isPublished;
    final color = live ? AppColors.primary : AppColors.warning;
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            live ? Icons.campaign_rounded : Icons.pause_circle_rounded,
            color: color,
          ),
          SizedBox(width: 10.r),
          Expanded(
            child: Text(
              live ? strings.publishStatusLive : strings.publishStatusPaused,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: saving ? null : onToggle,
            child: Text(live ? strings.publishPause : strings.publishResume),
          ),
        ],
      ),
    );
  }
}

class _BankCard extends StatelessWidget {
  const _BankCard({required this.data, required this.strings});

  final PublishCaseContext data;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final hasBank = data.bankAccountNumber.isNotEmpty;
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.publishPaymentFromProfile,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4.r),
          Text(
            hasBank
                ? '${data.bankName.isEmpty ? '' : '${data.bankName} · '}${data.bankAccountNumber}'
                : strings.publishNoBank,
            style: TextStyle(
              color: hasBank ? AppColors.text : AppColors.warning,
              fontSize: 13.sp,
            ),
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.privacy_tip_outlined,
            color: AppColors.primary,
            size: 18.r,
          ),
          SizedBox(width: 8.r),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 12.5.sp,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_clock_rounded, size: 44.r, color: AppColors.muted),
            SizedBox(height: 10.r),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 13.sp,
                height: 1.5,
              ),
            ),
            if (onRetry != null) ...[
              SizedBox(height: 14.r),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(context.strings.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
