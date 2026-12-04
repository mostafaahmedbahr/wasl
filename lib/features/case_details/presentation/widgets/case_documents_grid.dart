import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:wasl/core/cases/data/models/case_documents.dart';
import 'package:wasl/core/extensions/context_extensions.dart';
import 'package:wasl/core/lang/add_case_strings.dart';
import 'package:wasl/core/lang/cases_strings.dart';
import 'package:wasl/core/theme/app_colors.dart';
import 'package:wasl/features/case_details/presentation/views/case_document_view.dart';

/// The case's uploaded images, two per row. Tapping one opens it full
/// screen; a missing document shows as "not attached".
class CaseDocumentsGrid extends StatelessWidget {
  const CaseDocumentsGrid({required this.documents, super.key});

  final CaseDocumentUrls documents;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final entries = [
      (strings.addCaseIdFront, documents.idCardFrontUrl),
      (strings.addCaseIdBack, documents.idCardBackUrl),
      (strings.addCaseMedicalDocument, documents.medicalDocumentUrl),
      (strings.addCaseSocialResearch, documents.socialResearchUrl),
      // Older cases may still carry the removed personal photo.
      if ((documents.personalPhotoUrl ?? '').isNotEmpty)
        (
          strings.isArabic ? 'صورة شخصية' : 'Personal photo',
          documents.personalPhotoUrl,
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = 10.r;
        final width = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (label, url) in entries)
              SizedBox(
                width: width,
                child: _DocumentTile(label: label, url: url),
              ),
          ],
        );
      },
    );
  }
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({required this.label, required this.url});

  final String label;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final link = url?.trim() ?? '';
    final radius = BorderRadius.circular(14.r);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 4 / 3,
          child: ClipRRect(
            borderRadius: radius,
            child: link.isEmpty
                ? _Placeholder(
                    icon: Icons.image_not_supported_outlined,
                    text: strings.addCaseNotAttached,
                  )
                : Material(
                    color: AppColors.surfaceMuted,
                    child: InkWell(
                      onTap: () => Navigator.of(
                        context,
                      ).push(CaseDocumentView.route(title: label, url: link)),
                      child: Hero(
                        tag: link,
                        child: Image.network(
                          link,
                          fit: BoxFit.cover,
                          semanticLabel: label,
                          loadingBuilder: (context, child, progress) =>
                              progress == null
                              ? child
                              : const Center(
                                  child: SizedBox.square(
                                    dimension: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                          errorBuilder: (context, _, _) => _Placeholder(
                            icon: Icons.broken_image_outlined,
                            text: strings.caseDetailsImageFailed,
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        SizedBox(height: 5.r),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColors.text,
            fontSize: 11.5.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surfaceMuted,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.muted, size: 24.r),
            SizedBox(height: 4.r),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 10.5.sp),
            ),
          ],
        ),
      ),
    );
  }
}
