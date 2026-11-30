import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';

/// Standard leading action for screens opened with `Navigator.push`.
class WaslBackButton extends StatelessWidget {
  const WaslBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.strings.back,
      icon: const Icon(Icons.arrow_back_rounded),
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }
}
