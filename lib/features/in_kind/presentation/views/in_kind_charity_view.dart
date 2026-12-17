import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/catalog/egypt_locations.dart';
import 'package:wasl/core/di/service_locator.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/in_kind/data/models/in_kind_offer.dart';
import 'package:wasl/core/lang/in_kind_strings.dart';
import 'package:wasl/core/services/link_opener.dart';
import 'package:wasl/core/services/phone_dialer.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/core/widgets/app_toast.dart';

/// For the donor: the full profile of the charity that claimed or received
/// their in-kind donation (INK-10), as copied with the claim.
class InKindCharityView extends StatelessWidget {
  const InKindCharityView({
    required this.charity,
    this.dialer,
    this.links,
    super.key,
  });

  final InKindClaimer charity;
  final PhoneDialer? dialer;
  final LinkOpener? links;

  static Route<void> route(InKindClaimer charity) => MaterialPageRoute<void>(
    builder: (_) => InKindCharityView(charity: charity),
  );

  Future<void> _call(BuildContext context) async {
    final strings = context.stringsNow;
    final ok = await (dialer ?? sl<PhoneDialer>()).dial(charity.phone);
    if (!ok && context.mounted) {
      AppToast.error(context, message: strings.inKindCallFailed);
    }
  }

  Future<void> _open(BuildContext context, Uri url) async {
    final strings = context.stringsNow;
    final ok = await (links ?? sl<LinkOpener>()).open(url);
    if (!ok && context.mounted) {
      AppToast.error(context, message: strings.inKindCharityOpenFailed);
    }
  }

  static Uri? _website(String raw) {
    if (raw.isEmpty) return null;
    final withScheme = raw.contains('://') ? raw : 'https://$raw';
    final url = Uri.tryParse(withScheme);
    return url == null || url.host.isEmpty ? null : url;
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final isArabic = strings.isArabic;
    final place = [
      EgyptLocations.city(charity.governorate, charity.area)?.label(isArabic),
      EgyptLocations.governorate(charity.governorate)?.label(isArabic),
    ].whereType<String>().join(isArabic ? '، ' : ', ');
    final website = _website(charity.websiteUrl);
    final logo = charity.logoUrl;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(strings.inKindCharityProfile),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.r, 4.r, 16.r, 32.r),
        children: [
          Center(
            child: CircleAvatar(
              radius: 44.r,
              backgroundColor: AppColors.surfaceMuted,
              foregroundImage: logo == null ? null : NetworkImage(logo),
              child: Icon(
                Icons.apartment_rounded,
                color: AppColors.primary,
                size: 40.r,
              ),
            ),
          ),
          SizedBox(height: 12.r),
          Text(
            charity.orgName,
            key: const ValueKey('in-kind-charity-name'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 19.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (charity.nameEn.isNotEmpty && charity.nameEn != charity.orgName)
            Padding(
              padding: EdgeInsets.only(top: 4.r),
              child: Text(
                charity.nameEn,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, fontSize: 13.sp),
              ),
            ),
          if (charity.about.isNotEmpty)
            _Section(
              title: strings.inKindCharityAbout,
              children: [
                Text(
                  charity.about,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 13.sp,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          _Section(
            title: strings.inKindCharityContact,
            children: [
              if (charity.contactName.isNotEmpty)
                _Row(
                  icon: Icons.person_outline_rounded,
                  text: charity.contactName,
                ),
              if (charity.phone.isNotEmpty)
                _Row(
                  icon: Icons.phone_rounded,
                  text: charity.phone,
                  action: TextButton.icon(
                    key: const ValueKey('in-kind-charity-call'),
                    onPressed: () => _call(context),
                    icon: const Icon(Icons.call_rounded, size: 18),
                    label: Text(strings.inKindCall),
                  ),
                ),
              if (charity.contactEmail.isNotEmpty)
                _Row(
                  icon: Icons.alternate_email_rounded,
                  text: charity.contactEmail,
                  onTap: () => _open(
                    context,
                    Uri(scheme: 'mailto', path: charity.contactEmail),
                  ),
                ),
              if (website != null)
                _Row(
                  icon: Icons.language_rounded,
                  text: charity.websiteUrl,
                  onTap: () => _open(context, website),
                ),
            ],
          ),
          if (place.isNotEmpty ||
              charity.addressDetails.isNotEmpty ||
              charity.hasCoordinates)
            _Section(
              title: strings.inKindCharityLocation,
              children: [
                if (place.isNotEmpty)
                  _Row(icon: Icons.map_outlined, text: place),
                if (charity.addressDetails.isNotEmpty)
                  _Row(
                    icon: Icons.place_outlined,
                    text: charity.addressDetails,
                  ),
                if (charity.hasCoordinates)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      key: const ValueKey('in-kind-charity-map'),
                      onPressed: () => _open(
                        context,
                        Uri.https('www.google.com', '/maps/search/', {
                          'api': '1',
                          'query': '${charity.latitude},${charity.longitude}',
                        }),
                      ),
                      icon: const Icon(Icons.directions_rounded, size: 18),
                      label: Text(strings.inKindCharityOpenMap),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: EdgeInsets.only(top: 14.r),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 13.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 6.r),
          ...children,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.text, this.action, this.onTap});

  final IconData icon;
  final String text;
  final Widget? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.symmetric(vertical: 6.r),
      child: Row(
        children: [
          Icon(icon, size: 18.r, color: AppColors.muted),
          SizedBox(width: 10.r),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: onTap == null ? AppColors.text : AppColors.primary,
                fontSize: 13.sp,
              ),
            ),
          ),
          ?action,
        ],
      ),
    );
    return onTap == null ? content : InkWell(onTap: onTap, child: content);
  }
}
