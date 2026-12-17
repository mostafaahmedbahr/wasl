import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/catalog/egypt_locations.dart';
import 'package:wasl/core/config/app_config.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/lang/in_kind_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_image_source_sheet.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/core/widgets/inputs/app_dropdown_field.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';
import 'package:wasl/core/widgets/inputs/app_text_field.dart';
import 'package:wasl/features/in_kind/data/models/in_kind_offer_draft.dart';
import 'package:wasl/features/in_kind/data/repos/in_kind_repository.dart';
import 'package:wasl/features/in_kind/presentation/view_model/cubit/in_kind_form_cubit.dart';
import 'package:wasl/features/in_kind/presentation/view_model/states/in_kind_form_state.dart';
import 'package:wasl/features/in_kind/presentation/widgets/in_kind_photos_field.dart';

/// Picks a photo; injectable for tests.
typedef InKindPhotoPicker = Future<XFile?> Function(ImageSource source);

/// The donor offers goods (INK-1, INK-2). Pops `true` once published.
class InKindFormView extends StatelessWidget {
  const InKindFormView({
    required this.user,
    this.repository,
    this.picker,
    this.photosEnabled,
    super.key,
  });

  final AppUser user;

  /// Photos need Cloudinary (dart-defines); off, the form says so instead
  /// of failing the whole offer on upload. Defaults to the build's config.
  final bool? photosEnabled;

  /// Optional injection for tests; the app resolves from `sl`.
  final InKindRepository? repository;
  final InKindPhotoPicker? picker;

  static Route<bool> route(
    AppUser user, {
    InKindRepository? repository,
    InKindPhotoPicker? picker,
  }) => MaterialPageRoute<bool>(
    builder: (_) =>
        InKindFormView(user: user, repository: repository, picker: picker),
  );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InKindFormCubit(
        repository ?? sl<InKindRepository>(),
        governorate: user.governorate,
        area: user.area,
      )..loadLastContact(),
      child: _InKindFormScreen(
        user: user,
        photosEnabled: photosEnabled ?? AppConfig.cloudinaryConfigured,
        picker:
            picker ??
            (source) => ImagePicker().pickImage(
              source: source,
              imageQuality: 80,
              maxWidth: 1600,
            ),
      ),
    );
  }
}

class _InKindFormScreen extends StatefulWidget {
  const _InKindFormScreen({
    required this.user,
    required this.picker,
    required this.photosEnabled,
  });

  final AppUser user;
  final InKindPhotoPicker picker;
  final bool photosEnabled;

  @override
  State<_InKindFormScreen> createState() => _InKindFormScreenState();
}

/// Stateful only to own the text controllers and the form key.
class _InKindFormScreenState extends State<_InKindFormScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _quantity = TextEditingController();
  final TextEditingController _description = TextEditingController();
  late final TextEditingController _name = TextEditingController(
    text: widget.user.displayName,
  );
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _address = TextEditingController();

  /// The last result already shown (see the listener).
  int _lastSerial = 0;

  @override
  void dispose() {
    for (final controller in [
      _title,
      _quantity,
      _description,
      _name,
      _phone,
      _address,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pick() async {
    final cubit = context.read<InKindFormCubit>();
    final choice = await showAppImageSourceSheet(context);
    final source = choice?.source;
    if (source == null || !mounted || !cubit.startPicking()) return;
    try {
      await cubit.addPhoto(await widget.picker(source));
    } catch (_) {
      cubit.pickFailed();
    }
  }

  void _publish() {
    if (!(_form.currentState?.validate() ?? false)) return;
    context.read<InKindFormCubit>().publish(
      title: _title.text,
      quantity: _quantity.text,
      description: _description.text,
      donorName: _name.text,
      phone: _phone.text,
      addressDetails: _address.text,
    );
  }

  /// Fills phone and address from the previous offer, unless typed already.
  void _onLastContact(BuildContext context, InKindFormState state) {
    final contact = state.lastContact;
    if (contact == null) return;
    if (_phone.text.trim().isEmpty) _phone.text = contact.phone;
    if (_address.text.trim().isEmpty) _address.text = contact.addressDetails;
  }

  void _onResult(BuildContext context, InKindFormState state) {
    final strings = context.stringsNow;
    if (state.saved) {
      AppToast.show(context, message: strings.inKindPublished);
      Navigator.of(context).pop(true);
      return;
    }
    AppToast.error(
      context,
      message: state.errorCode == 'image_pick_failed'
          ? strings.inKindImagePickFailed
          : strings.inKindError(state.errorCode),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    final cubit = context.read<InKindFormCubit>();

    String? length(String? text, int min, int max) {
      final size = (text ?? '').trim().length;
      if (min > 0 && size == 0) return strings.inKindRequired;
      if (size < min || size > max) return strings.inKindLength(min, max);
      return null;
    }

    String? atMost(String? text, int max) =>
        (text ?? '').trim().length > max ? strings.inKindMaxLength(max) : null;

    SizedBox gap() => SizedBox(height: 12.r);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(strings.inKindFormTitle),
      ),
      body: BlocConsumer<InKindFormCubit, InKindFormState>(
        listenWhen: (previous, current) =>
            previous.serial != current.serial ||
            previous.lastContact != current.lastContact,
        listener: (context, state) {
          // The prefill arrives on its own; only a new result toasts.
          if (_lastSerial != state.serial) {
            _lastSerial = state.serial;
            _onResult(context, state);
          } else {
            _onLastContact(context, state);
          }
        },
        builder: (context, state) => Form(
          key: _form,
          child: ListView(
            padding: EdgeInsets.fromLTRB(16.r, 4.r, 16.r, 32.r),
            children: [
              _Section(
                title: strings.inKindSectionItem,
                children: [
                  AppDropdownField<InKindCategory>(
                    tone: AppInputTone.light,
                    initialValue: state.category,
                    label: strings.inKindFieldCategory,
                    prefixIcon: Icons.category_rounded,
                    items: [
                      for (final category in InKindCategory.values)
                        DropdownMenuItem(
                          value: category,
                          child: Text(strings.inKindCategory(category)),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) cubit.setCategory(value);
                    },
                  ),
                  gap(),
                  AppDropdownField<InKindCondition>(
                    tone: AppInputTone.light,
                    initialValue: state.condition,
                    label: strings.inKindFieldCondition,
                    prefixIcon: Icons.auto_awesome_rounded,
                    items: [
                      for (final condition in InKindCondition.values)
                        DropdownMenuItem(
                          value: condition,
                          child: Text(strings.inKindCondition(condition)),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) cubit.setCondition(value);
                    },
                  ),
                  gap(),
                  AppTextField(
                    key: const ValueKey('in-kind-title'),
                    tone: AppInputTone.light,
                    controller: _title,
                    label: strings.inKindFieldTitle,
                    hint: strings.inKindFieldTitleHint,
                    prefixIcon: Icons.title_rounded,
                    validator: (v) => length(v, 3, 80),
                  ),
                  gap(),
                  AppTextField(
                    key: const ValueKey('in-kind-quantity'),
                    tone: AppInputTone.light,
                    controller: _quantity,
                    label: strings.inKindFieldQuantity,
                    prefixIcon: Icons.straighten_rounded,
                    validator: (v) => atMost(v, 60),
                  ),
                  gap(),
                  AppTextField(
                    key: const ValueKey('in-kind-description'),
                    tone: AppInputTone.light,
                    controller: _description,
                    label: strings.inKindFieldDescription,
                    prefixIcon: Icons.notes_rounded,
                    maxLines: 3,
                    validator: (v) => atMost(v, 500),
                  ),
                  gap(),
                  InKindPhotosField(
                    enabled: widget.photosEnabled,
                    photos: state.photoBytes,
                    canAdd: state.canAddPhoto && !state.isSaving,
                    isPicking: state.isPicking,
                    onAdd: _pick,
                    onRemove: state.isSaving ? null : cubit.removePhoto,
                  ),
                ],
              ),
              SizedBox(height: 16.r),
              _Section(
                title: strings.inKindSectionPlace,
                children: [
                  AppDropdownField<String>(
                    key: const ValueKey('in-kind-governorate'),
                    tone: AppInputTone.light,
                    initialValue: state.governorate,
                    label: strings.inKindFieldGovernorate,
                    prefixIcon: Icons.map_outlined,
                    items: [
                      for (final governorate in EgyptLocations.governorates)
                        DropdownMenuItem(
                          value: governorate.id,
                          child: Text(governorate.label(isArabic)),
                        ),
                    ],
                    validator: (v) => v == null ? strings.inKindRequired : null,
                    onChanged: cubit.setGovernorate,
                  ),
                  gap(),
                  AppDropdownField<String>(
                    // A new governorate starts a fresh city field.
                    key: ValueKey('in-kind-city-${state.governorate}'),
                    tone: AppInputTone.light,
                    initialValue: state.area,
                    label: strings.inKindFieldCity,
                    prefixIcon: Icons.location_city_rounded,
                    enabled: state.governorate != null,
                    items: [
                      for (final city in EgyptLocations.citiesOf(
                        state.governorate,
                      ))
                        DropdownMenuItem(
                          value: city.id,
                          child: Text(city.label(isArabic)),
                        ),
                    ],
                    onChanged: cubit.setArea,
                  ),
                  gap(),
                  AppDropdownField<InKindHandover>(
                    tone: AppInputTone.light,
                    initialValue: state.handover,
                    label: strings.inKindFieldHandover,
                    prefixIcon: Icons.local_shipping_outlined,
                    items: [
                      for (final handover in InKindHandover.values)
                        DropdownMenuItem(
                          value: handover,
                          child: Text(strings.inKindHandover(handover)),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) cubit.setHandover(value);
                    },
                  ),
                ],
              ),
              SizedBox(height: 16.r),
              _Section(
                title: strings.inKindSectionContact,
                children: [
                  AppTextField(
                    key: const ValueKey('in-kind-name'),
                    tone: AppInputTone.light,
                    controller: _name,
                    label: strings.inKindFieldName,
                    prefixIcon: Icons.person_outline_rounded,
                    validator: (v) => length(v, 2, 120),
                  ),
                  gap(),
                  AppTextField(
                    key: const ValueKey('in-kind-phone'),
                    tone: AppInputTone.light,
                    controller: _phone,
                    label: strings.inKindFieldPhone,
                    hint: '01xxxxxxxxx',
                    helperText: widget.user.phoneLast4 == null
                        ? null
                        : strings.inKindPhoneFromProfile(
                            widget.user.phoneLast4!,
                          ),
                    prefixIcon: Icons.phone_rounded,
                    keyboardType: TextInputType.phone,
                    ltr: true,
                    validator: (v) => InKindOfferDraft.isValidPhone(v ?? '')
                        ? null
                        : strings.inKindPhoneInvalid,
                  ),
                  gap(),
                  AppTextField(
                    key: const ValueKey('in-kind-address'),
                    tone: AppInputTone.light,
                    controller: _address,
                    label: strings.inKindFieldAddress,
                    prefixIcon: Icons.home_outlined,
                    maxLines: 2,
                    validator: (v) => atMost(v, 200),
                  ),
                  gap(),
                  _Note(
                    icon: Icons.lock_outline_rounded,
                    text: strings.inKindPrivacyNote,
                  ),
                ],
              ),
              SizedBox(height: 12.r),
              _Note(
                icon: Icons.schedule_rounded,
                text: strings.inKindAvailabilityNote,
              ),
              SizedBox(height: 20.r),
              FilledButton.icon(
                key: const ValueKey('in-kind-publish'),
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14.r),
                ),
                onPressed: state.isSaving ? null : _publish,
                icon: state.isSaving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.volunteer_activism_rounded),
                label: Text(strings.inKindPublish),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});

  final IconData icon;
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
          Icon(icon, color: AppColors.primary, size: 18.r),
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

/// A titled white block of form fields.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(start: 4.r, bottom: 8.r),
          child: Text(
            title,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 14.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
  }
}
