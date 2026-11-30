import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/wasl_colors.dart';
import '../../data/models/organization.dart';

class OrganizationCard extends StatelessWidget {
  const OrganizationCard({
    required this.organization,
    required this.canApprove,
    required this.canSuspend,
    required this.onApprove,
    required this.onSuspend,
    super.key,
  });

  final Organization organization;
  final bool canApprove;
  final bool canSuspend;
  final VoidCallback onApprove;
  final VoidCallback onSuspend;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final status = organization.status;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: WaslColors.secondary.withValues(alpha: 0.35),
              child: const Icon(Icons.apartment_outlined,
                  color: WaslColors.text),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    organization.nameAr,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text('${organization.governorate} · ${organization.area}'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _StatusChip(status: status),
                      if (status == OrganizationStatus.pending && canApprove)
                        FilledButton.tonal(
                          onPressed: onApprove,
                          child: Text(strings.approve),
                        ),
                      if (status == OrganizationStatus.approved && canSuspend)
                        OutlinedButton(
                          onPressed: onSuspend,
                          child: Text(strings.suspend),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final OrganizationStatus status;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final label = switch (status) {
      OrganizationStatus.approved => strings.approved,
      OrganizationStatus.pending => strings.pending,
      OrganizationStatus.suspended => strings.suspended,
    };
    final color = switch (status) {
      OrganizationStatus.approved => WaslColors.primary,
      OrganizationStatus.pending => WaslColors.accent,
      OrganizationStatus.suspended => WaslColors.error,
    };
    return Chip(
      label: Text(label, style: TextStyle(color: color, fontSize: 12)),
      backgroundColor: color.withValues(alpha: 0.08),
    );
  }
}
