import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';

/// One case document, full screen on black, with pinch-to-zoom.
class CaseDocumentView extends StatelessWidget {
  const CaseDocumentView({required this.title, required this.url, super.key});

  final String title;
  final String url;

  static Route<void> route({required String title, required String url}) =>
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => CaseDocumentView(title: title, url: url),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(title, style: TextStyle(fontSize: 15.sp)),
      ),
      body: InteractiveViewer(
        minScale: 1,
        maxScale: 5,
        child: Center(
          child: Hero(
            tag: url,
            child: Image.network(
              url,
              fit: BoxFit.contain,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : const CircularProgressIndicator(color: AppColors.accent),
              errorBuilder: (context, _, _) => Text(
                context.strings.caseDetailsImageFailed,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
