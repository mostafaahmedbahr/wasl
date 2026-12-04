import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/cases/data/models/public_case.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/public_cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_image_source_sheet.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/features/donate/data/repos/donate_repository.dart';
import 'package:wasl/features/donate/presentation/view_model/cubit/donate_cubit.dart';
import 'package:wasl/features/donate/presentation/view_model/states/donate_state.dart';

/// Picks an image; injectable so tests need no platform channel.
typedef ReceiptPicker = Future<XFile?> Function(ImageSource source);

/// The donor tells how much they sent and uploads the receipt (DONOR-12).
class DonateView extends StatelessWidget {
  const DonateView({
    required this.publicCase,
    required this.user,
    this.repository,
    this.picker,
    super.key,
  });

  final PublicCase publicCase;
  final AppUser user;

  /// Optional injections for tests; the app resolves from `sl`.
  final DonateRepository? repository;
  final ReceiptPicker? picker;

  static Route<void> route({
    required PublicCase publicCase,
    required AppUser user,
    DonateRepository? repository,
    ReceiptPicker? picker,
  }) => MaterialPageRoute<void>(
    builder: (_) => DonateView(
      publicCase: publicCase,
      user: user,
      repository: repository,
      picker: picker,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DonateCubit(
        repository ?? sl<DonateRepository>(),
        publicCase: publicCase,
        user: user,
      ),
      child: _DonateScreen(
        picker:
            picker ??
            (source) => ImagePicker().pickImage(
              source: source,
              imageQuality: 85,
              maxWidth: 2000,
            ),
      ),
    );
  }
}

class _DonateScreen extends StatefulWidget {
  const _DonateScreen({required this.picker});

  final ReceiptPicker picker;

  @override
  State<_DonateScreen> createState() => _DonateScreenState();
}

/// Stateful only to own the text controllers and the form key.
class _DonateScreenState extends State<_DonateScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final cubit = context.read<DonateCubit>();
    final choice = await showAppImageSourceSheet(context);
    final source = choice?.source;
    if (source == null || !mounted || !cubit.startPicking()) return;
    try {
      await cubit.setReceipt(await widget.picker(source));
    } catch (_) {
      cubit.pickFailed();
    }
  }

  void _submit() {
    final cubit = context.read<DonateCubit>();
    final validForm = _form.currentState?.validate() ?? false;
    final hasReceipt = cubit.attemptSubmit();
    if (!validForm || !hasReceipt) return;
    cubit.submit(amount: num.parse(_amount.text.trim()), note: _note.text);
  }

  void _onResult(BuildContext context, DonateState state) {
    final strings = context.stringsNow;
    if (state.donationId != null) {
      AppToast.show(context, message: strings.donateSentToast);
      Navigator.of(context).pop();
      return;
    }
    AppToast.error(
      context,
      message: state.errorCode == 'image_pick_failed'
          ? strings.donateImagePickFailed
          : strings.donateError(state.errorCode),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final cubit = context.read<DonateCubit>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(strings.donateTitle),
      ),
      body: BlocConsumer<DonateCubit, DonateState>(
        listenWhen: (previous, current) => previous.serial != current.serial,
        listener: _onResult,
        builder: (context, state) => Form(
          key: _form,
          child: ListView(
            padding: EdgeInsets.fromLTRB(16.r, 4.r, 16.r, 32.r),
            children: [
              Text(
                cubit.publicCase.title,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 14.r),
              AppTextField(
                key: const ValueKey('donate-amount'),
                tone: AppInputTone.light,
                controller: _amount,
                label: strings.donateAmount,
                prefixIcon: Icons.payments_rounded,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                ltr: true,
                enabled: !state.isSubmitting,
                validator: (v) {
                  final amount = num.tryParse((v ?? '').trim());
                  return amount == null || amount <= 0
                      ? strings.donateAmountInvalid
                      : null;
                },
              ),
              SizedBox(height: 14.r),
              _ReceiptBox(
                state: state,
                showError: state.showReceiptError,
                onPick: state.isSubmitting ? null : _pick,
              ),
              SizedBox(height: 14.r),
              AppTextField(
                key: const ValueKey('donate-note'),
                tone: AppInputTone.light,
                controller: _note,
                label: strings.donateNote,
                prefixIcon: Icons.edit_note_rounded,
                maxLines: 3,
                enabled: !state.isSubmitting,
                validator: (v) => (v ?? '').trim().length > 300
                    ? strings.publishLength(0, 300)
                    : null,
              ),
              SizedBox(height: 10.r),
              Text(
                cubit.donorName.isEmpty
                    ? strings.donateNameHidden
                    : strings.donateNameShown(cubit.donorName),
                style: TextStyle(color: AppColors.muted, fontSize: 12.sp),
              ),
              SizedBox(height: 18.r),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14.r),
                ),
                onPressed: state.isSubmitting ? null : _submit,
                icon: state.isSubmitting
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  state.isSubmitting
                      ? strings.donateSending
                      : strings.donateSubmit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptBox extends StatelessWidget {
  const _ReceiptBox({
    required this.state,
    required this.showError,
    required this.onPick,
  });

  final DonateState state;
  final bool showError;
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final bytes = state.receiptBytes;
    final borderColor = showError ? AppColors.error : AppColors.border;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.donateReceipt,
          style: TextStyle(
            color: AppColors.text,
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 8.r),
        InkWell(
          key: const ValueKey('donate-receipt'),
          borderRadius: BorderRadius.circular(16.r),
          onTap: onPick,
          child: Container(
            height: 180.r,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: borderColor, width: 1.4),
            ),
            clipBehavior: Clip.antiAlias,
            child: state.isPicking
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : bytes == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_rounded,
                        size: 36.r,
                        color: AppColors.primary,
                      ),
                      SizedBox(height: 6.r),
                      Text(
                        strings.donateReceiptPick,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(
                        bytes,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.receipt_long_rounded,
                          size: 48.r,
                          color: AppColors.muted,
                        ),
                      ),
                      PositionedDirectional(
                        bottom: 8.r,
                        end: 8.r,
                        child: Chip(
                          avatar: const Icon(Icons.edit_rounded, size: 16),
                          label: Text(strings.donateReceiptChange),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        if (showError) ...[
          SizedBox(height: 6.r),
          Text(
            strings.donateReceiptRequired,
            style: TextStyle(color: AppColors.error, fontSize: 12.sp),
          ),
        ],
      ],
    );
  }
}
