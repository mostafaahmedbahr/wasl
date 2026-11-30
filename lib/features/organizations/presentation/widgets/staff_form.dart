import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/permissions.dart';

class StaffForm extends StatefulWidget {
  const StaffForm({
    required this.orgId,
    required this.onAssign,
    super.key,
  });

  final String orgId;
  final void Function({
    required String uid,
    required String orgId,
    required OrgRole role,
    required Set<AppScope> scopes,
  }) onAssign;

  @override
  State<StaffForm> createState() => _StaffFormState();
}

class _StaffFormState extends State<StaffForm> {
  final _uidController = TextEditingController();
  OrgRole _role = OrgRole.orgStaff;
  final Set<AppScope> _scopes = {AppScope.registryViewer};

  static const _allScopes = AppScope.values;

  @override
  void dispose() {
    _uidController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _uidController,
              decoration: InputDecoration(labelText: strings.uidLabel),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<OrgRole>(
              initialValue: _role,
              items: OrgRole.values
                  .map(
                    (role) => DropdownMenuItem(
                      value: role,
                      child: Text(strings.roleLabel(role.backendValue)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _role = value);
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: _allScopes.map((scope) {
                return FilterChip(
                  label: Text(scope.backendValue),
                  selected: _scopes.contains(scope),
                  onSelected: (selected) => setState(() {
                    if (selected) {
                      _scopes.add(scope);
                    } else {
                      _scopes.remove(scope);
                    }
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                final uid = _uidController.text.trim();
                if (uid.isEmpty) return;
                widget.onAssign(
                  uid: uid,
                  orgId: widget.orgId,
                  role: _role,
                  scopes: Set<AppScope>.from(_scopes),
                );
                _uidController.clear();
              },
              child: Text(strings.assign),
            ),
          ],
        ),
      ),
    );
  }
}
