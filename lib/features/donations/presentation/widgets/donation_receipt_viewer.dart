import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/donations_strings.dart';

/// Full-screen receipt image with pinch-to-zoom, so the charity can read the
/// transfer details before deciding.
class DonationReceiptViewer extends StatelessWidget {
  const DonationReceiptViewer({required this.url, super.key});

  final String url;

  static Route<void> route(String url) => MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => DonationReceiptViewer(url: url),
  );

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(strings.donationReceiptTitle),
      ),
      body: InteractiveViewer(
        maxScale: 5,
        child: Center(
          child: Image.network(
            url,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, progress) => progress == null
                ? child
                : const CircularProgressIndicator(color: Colors.white),
            errorBuilder: (_, _, _) => Padding(
              padding: EdgeInsets.all(24.r),
              child: Text(
                strings.donationReceiptFailed,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 13.sp),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
