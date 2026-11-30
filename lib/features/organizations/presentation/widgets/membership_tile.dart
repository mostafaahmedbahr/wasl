import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/permissions.dart';
import '../../data/models/org_membership.dart';

class MembershipTile extends StatelessWidget {
  const MembershipTile({
    required this.membership,
    required this.canRevoke,
    required this.onRevoke,
    super.key,
  });

  final OrgMembership membership;
  final bool canRevoke;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Card(
      child: ListTile(
        leading: const Icon(Icons.person_outline),
        title: Text(membership.uid),
        subtitle: Text(
          '${strings.roleLabel(membership.role.backendValue)} · '
          '${membership.scopes.length} scopes',
        ),
        trailing: canRevoke && membership.active
            ? IconButton(
                tooltip: strings.suspend,
                icon: const Icon(Icons.person_remove_outlined),
                onPressed: onRevoke,
              )
            : null,
      ),
    );
  }
}
