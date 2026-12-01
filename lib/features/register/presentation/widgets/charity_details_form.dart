import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocode/geocode.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/lang/app_strings.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../../../core/widgets/auth_button.dart';
import '../../../../core/widgets/auth_text_field.dart';
import '../../../../core/widgets/wasl_toast.dart';
import '../cubit/register_cubit.dart';
import '../state/register_draft.dart';
import '../states/register_state.dart';

/// Step 3: charity identity, image and address/location. Publication number,
/// bank details and the website/Facebook link live on the following page.
class CharityDetailsForm extends StatefulWidget {
  const CharityDetailsForm({required this.draft, super.key});

  final RegisterDraft draft;

  @override
  State<CharityDetailsForm> createState() => _CharityDetailsFormState();
}

class _CharityDetailsFormState extends State<CharityDetailsForm> {
  final _formKey = GlobalKey<FormState>();
  String? _locationMessage;
  bool _locationMessageIsError = false;
  XFile? _pickedImage;
  RegisterDraft get _draft => widget.draft;

  Future<void> _pickImage(RegisterState state) async {
    if (state.isLoading) return;
    final strings = context.stringsNow;
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file != null && mounted) {
      setState(() => _pickedImage = file);
      final cubit = context.read<RegisterCubit>();
      final previousUrl = cubit.state.organizationImageUrl;
      await cubit.uploadOrganizationImage(file);
      if (mounted &&
          cubit.state.organizationImageUrl != null &&
          cubit.state.organizationImageUrl != previousUrl) {
        showWaslToast(context, strings.imageUploadedHint);
      }
    }
  }

  Future<void> _useCurrentLocation() async {
    final strings = context.stringsNow;
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        _showMessage(strings.locationUnavailable, isError: true);
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showMessage(strings.locationDenied, isError: true);
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      _draft.setLocation(position.latitude, position.longitude);
      var address =
          '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
      try {
        final resolved = await GeoCode().reverseGeocoding(
          latitude: position.latitude,
          longitude: position.longitude,
        );
        final parts = <String>[
          resolved.streetAddress ?? '',
          resolved.city ?? '',
          resolved.region ?? '',
          resolved.countryName ?? '',
        ]..removeWhere((part) => part.trim().isEmpty);
        if (parts.isNotEmpty) {
          address = parts.join(', ');
          _draft.detailedAddress.text = address;
        }
      } catch (_) {
        // Coordinates are still valid when reverse geocoding is unavailable.
      }
      _showMessage(strings.locationFilled);
    } catch (_) {
      _showMessage(strings.locationUnavailable, isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    setState(() {
      _locationMessage = message;
      _locationMessageIsError = isError;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegisterCubit, RegisterState>(
      builder: (context, state) {
        final strings = context.stringsNow;
        final cubit = context.read<RegisterCubit>();
        final isArabic = strings.isArabic;

        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.charityDetailsTitle,
                style: const TextStyle(
                  color: Color(0xFFFFF7E4),
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                strings.charityDetailsHint,
                style: const TextStyle(
                  color: Color(0xAFD7E3D6),
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              _ImagePickerTile(
                file: _pickedImage,
                url: state.organizationImageUrl,
                isLoading: state.status == RegisterStatus.uploadingImage,
                onTap: () => _pickImage(state),
                strings: strings,
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _draft.organizationNameAr,
                label: strings.organizationNameAr,
                icon: Icons.account_balance_outlined,
                textInputAction: TextInputAction.next,
                validator: (value) => value == null || value.trim().isEmpty
                    ? strings.requiredOrgName
                    : null,
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _draft.organizationNameEn,
                label: strings.organizationNameEn,
                icon: Icons.translate_outlined,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _draft.organizationContactEmail,
                label: strings.organizationContactEmail,
                icon: Icons.alternate_email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  return value.contains('@') ? null : strings.invalidEmail;
                },
              ),
              const SizedBox(height: 14),
              AuthTextField(
                controller: _draft.detailedAddress,
                label: strings.detailedAddress,
                icon: Icons.home_outlined,
                keyboardType: TextInputType.streetAddress,
                textInputAction: TextInputAction.next,
                validator: (_) {
                  final hasAddress = _draft.detailedAddress.text
                      .trim()
                      .isNotEmpty;
                  final hasCoordinates =
                      _draft.latitude != null && _draft.longitude != null;
                  return hasAddress || hasCoordinates
                      ? null
                      : strings.requiredAddressOrLocation;
                },
              ),
              const SizedBox(height: 6),
              Text(
                strings.detailedAddressHint,
                style: const TextStyle(color: Color(0x8FD7E3D6), fontSize: 11),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  onPressed: state.isLoading ? null : _useCurrentLocation,
                  icon: const Icon(Icons.my_location, size: 17),
                  label: Text(strings.useCurrentLocation),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: WaslColors.accent,
                    side: BorderSide(
                      color: WaslColors.accent.withValues(alpha: 0.5),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              if (_locationMessage != null) ...[
                const SizedBox(height: 6),
                Text(
                  _locationMessage!,
                  style: TextStyle(
                    color: _locationMessageIsError
                        ? const Color(0xFFFFB4AB)
                        : WaslColors.secondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              AuthButton(
                label: strings.continueLabel,
                icon: Icons.arrow_forward_rounded,
                isLoading: state.isLoading,
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  cubit.continueToDonationDetails(
                    _draft.toRequest(state, isArabic: isArabic),
                  );
                },
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: state.isLoading ? null : cubit.backToDetails,
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
                label: Text(strings.backToDetails),
                style: TextButton.styleFrom(foregroundColor: WaslColors.accent),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ImagePickerTile extends StatelessWidget {
  const _ImagePickerTile({
    this.file,
    required this.url,
    required this.isLoading,
    required this.onTap,
    required this.strings,
  });

  final XFile? file;
  final String? url;
  final bool isLoading;
  final VoidCallback onTap;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final label = strings.organizationImage;
    final hasImage = file != null || url != null;
    final action = hasImage
        ? strings.changeOrganizationImage
        : strings.uploadOrganizationImage;

    Widget preview;
    if (file != null) {
      preview = kIsWeb
          ? Image.network(file!.path, width: 88, height: 88, fit: BoxFit.cover)
          : Image.file(File(file!.path), width: 88, height: 88, fit: BoxFit.cover);
    } else if (url != null) {
      preview = Image.network(
        url!,
        width: 88,
        height: 88,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Icon(
          Icons.broken_image_outlined,
          color: WaslColors.accent,
        ),
      );
    } else {
      preview = Container(
        width: 88,
        height: 88,
        color: Colors.white.withValues(alpha: 0.06),
        child: const Icon(
          Icons.add_photo_alternate_outlined,
          color: WaslColors.accent,
          size: 30,
        ),
      );
    }

    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 116,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: WaslColors.accent.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: preview,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFFFFF7E4),
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (isLoading)
                    const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: WaslColors.accent,
                      ),
                    )
                  else
                    Text(
                      action,
                      style: const TextStyle(
                        color: WaslColors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  if (hasImage && !isLoading) ...[
                    const SizedBox(height: 4),
                    const Text(
                      '✓',
                      style: TextStyle(
                        color: WaslColors.secondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
