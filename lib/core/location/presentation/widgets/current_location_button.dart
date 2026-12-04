import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/app_strings.dart';
import 'package:wasl/core/location/data/models/device_location.dart';
import 'package:wasl/core/location/presentation/cubit/location_cubit.dart';
import 'package:wasl/core/location/presentation/states/location_state.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_error_banner.dart';
import 'package:wasl/core/widgets/inputs/app_input_style.dart';

/// "Use my current location" action for an address field.
///
/// Needs a [LocationCubit] above it. [onLocated] fires once per successful
/// lookup so the host form can fill its address and coordinates.
class CurrentLocationButton extends StatelessWidget {
  const CurrentLocationButton({
    required this.onLocated,
    this.tone = AppInputTone.dark,
    super.key,
  });

  final ValueChanged<DeviceLocation> onLocated;
  final AppInputTone tone;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isDark = tone == AppInputTone.dark;
    final foreground = isDark ? AppColors.accent : AppColors.primary;

    return BlocConsumer<LocationCubit, LocationState>(
      listenWhen: (previous, current) =>
          current.status == LocationStatus.success &&
          previous.status != LocationStatus.success,
      listener: (_, state) => onLocated(state.location!),
      builder: (context, state) {
        final cubit = context.read<LocationCubit>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: state.isLoading
                    ? null
                    : () => cubit.locate(isArabic: strings.isArabic),
                style: TextButton.styleFrom(
                  foregroundColor: foreground,
                  padding: EdgeInsets.symmetric(horizontal: 8.r, vertical: 6.r),
                  textStyle: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                icon: state.isLoading
                    ? SizedBox(
                        width: 16.r,
                        height: 16.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: foreground,
                        ),
                      )
                    : Icon(Icons.my_location_rounded, size: 18.r),
                label: Text(
                  state.isLoading
                      ? strings.locationLoading
                      : strings.locationUseCurrent,
                ),
              ),
            ),
            if (state.hasLocation && state.errorCode == null)
              Padding(
                padding: EdgeInsetsDirectional.only(start: 8.r),
                child: Text(
                  strings.locationSaved(state.location!),
                  style: TextStyle(
                    color: isDark
                        ? AppColors.onSplashMuted.withValues(alpha: 0.75)
                        : AppColors.muted,
                    fontSize: 11.sp,
                  ),
                ),
              ),
            if (state.errorCode != null) ...[
              SizedBox(height: 6.r),
              AppErrorBanner(
                tone: tone,
                message: strings.locationError(state.errorCode!),
                onDismiss: cubit.clearError,
              ),
              if (state.needsAppSettings || state.needsLocationSettings)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: cubit.openSettings,
                    style: TextButton.styleFrom(foregroundColor: foreground),
                    icon: Icon(Icons.settings_outlined, size: 16.r),
                    label: Text(
                      state.needsLocationSettings
                          ? strings.locationOpenLocationSettings
                          : strings.locationOpenAppSettings,
                      style: TextStyle(fontSize: 12.sp),
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

/// Bilingual copy for the location action.
extension LocationStrings on AppStrings {
  String get locationUseCurrent =>
      isArabic ? 'استخدم موقعي الحالي' : 'Use my current location';
  String get locationLoading =>
      isArabic ? 'جارٍ تحديد الموقع…' : 'Finding your location…';
  String locationSaved(DeviceLocation location) {
    final coordinates =
        '${location.latitude.toStringAsFixed(5)}, '
        '${location.longitude.toStringAsFixed(5)}';
    return isArabic
        ? 'تم حفظ الإحداثيات ($coordinates)'
        : 'Coordinates saved ($coordinates)';
  }

  String get locationOpenAppSettings =>
      isArabic ? 'فتح إعدادات التطبيق' : 'Open app settings';
  String get locationOpenLocationSettings =>
      isArabic ? 'فتح إعدادات الموقع' : 'Open location settings';

  String locationError(String code) => switch (code) {
    'location_service_disabled' =>
      isArabic
          ? 'خدمة الموقع مغلقة على الجهاز. فعّلها ثم حاول مجدداً.'
          : 'Location services are off. Turn them on and try again.',
    'location_permission_denied' =>
      isArabic
          ? 'لم يُسمح بالوصول للموقع. اضغط الزر مرة أخرى واسمح بالإذن، أو اكتب العنوان يدوياً.'
          : 'Location access was not allowed. Tap again and allow it, or type the address.',
    'location_permission_denied_forever' =>
      isArabic
          ? 'إذن الموقع مرفوض نهائياً. فعّله من إعدادات التطبيق أو اكتب العنوان يدوياً.'
          : 'Location permission is permanently denied. Enable it in app settings or type the address.',
    _ =>
      isArabic
          ? 'تعذّر تحديد موقعك الآن. حاول مجدداً أو اكتب العنوان يدوياً.'
          : 'Could not get your location. Try again or type the address.',
  };
}
