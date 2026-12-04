import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import 'package:wasl/core/auth/data/models/app_user.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/org_profile_strings.dart';
import 'package:wasl/core/location/data/repos/location_repository.dart';
import 'package:wasl/core/location/presentation/cubit/location_cubit.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_toast.dart';
import 'package:wasl/features/org_profile/data/repos/org_profile_repository.dart';
import 'package:wasl/features/org_profile/presentation/view_model/cubit/org_profile_cubit.dart';
import 'package:wasl/features/org_profile/presentation/view_model/states/org_profile_state.dart';
import 'package:wasl/features/org_profile/presentation/widgets/org_profile_form.dart';

/// Lets a charity change everything about itself except its review status.
class OrgProfileEditView extends StatelessWidget {
  const OrgProfileEditView({this.onSaved, this.repository, super.key});

  /// Called with the refreshed user after every successful save.
  final ValueChanged<AppUser>? onSaved;

  /// Optional injection for tests; the app resolves from `sl`.
  final OrgProfileRepository? repository;

  static Route<void> route({ValueChanged<AppUser>? onSaved}) =>
      MaterialPageRoute<void>(
        builder: (_) => OrgProfileEditView(onSaved: onSaved),
      );

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              OrgProfileCubit(repository ?? sl<OrgProfileRepository>())..load(),
        ),
        BlocProvider(create: (_) => LocationCubit(sl<LocationRepository>())),
      ],
      child: _OrgProfileScreen(onSaved: onSaved),
    );
  }
}

class _OrgProfileScreen extends StatelessWidget {
  const _OrgProfileScreen({required this.onSaved});

  final ValueChanged<AppUser>? onSaved;

  Future<void> _pickLogo(BuildContext context) async {
    final cubit = context.read<OrgProfileCubit>();
    final XFile? file;
    try {
      file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );
    } catch (_) {
      cubit.logoPickFailed();
      return;
    }
    if (file != null) await cubit.uploadLogo(file);
  }

  void _onNotice(BuildContext context, OrgProfileState state) {
    final strings = context.stringsNow;
    switch (state.notice!) {
      case OrgProfileNotice.saved:
        AppToast.show(context, message: strings.orgProfileSaved);
        final user = state.savedUser;
        if (user != null) onSaved?.call(user);
      case OrgProfileNotice.saveFailed:
      case OrgProfileNotice.logoFailed:
        AppToast.error(
          context,
          message: strings.orgProfileError(state.errorCode),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(strings.orgProfileTitle)),
      body: BlocConsumer<OrgProfileCubit, OrgProfileState>(
        listenWhen: (previous, current) =>
            current.notice != null &&
            previous.noticeSerial != current.noticeSerial,
        listener: _onNotice,
        builder: (context, state) => switch (state.step) {
          OrgProfileStep.loading => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          OrgProfileStep.failure => _LoadError(
            message: strings.orgProfileError(state.errorCode),
            onRetry: context.read<OrgProfileCubit>().load,
          ),
          _ => OrgProfileForm(
            initial: state.profile!,
            logoUrl: state.profile!.logoUrl,
            isUploadingLogo: state.isUploadingLogo,
            isSaving: state.isSaving,
            onPickLogo: () => _pickLogo(context),
            onRemoveLogo: context.read<OrgProfileCubit>().removeLogo,
            onSave: (profile, newPhone) => context.read<OrgProfileCubit>().save(
              profile,
              newPhone: newPhone,
            ),
          ),
        },
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 42.r, color: AppColors.muted),
            SizedBox(height: 12.r),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.text, fontSize: 14.sp),
            ),
            SizedBox(height: 16.r),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.strings.retry),
            ),
          ],
        ),
      ),
    );
  }
}
