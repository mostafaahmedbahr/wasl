import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wasl/core/cubits/toggle_cubit.dart';

/// Owns the "show / hide" flag of one secret field through a [ToggleCubit].
///
/// [builder] receives whether the text is currently obscured and a callback
/// that flips it, so password fields need no `setState`.
class ObscureToggleBuilder extends StatelessWidget {
  const ObscureToggleBuilder({required this.builder, super.key});

  final Widget Function(BuildContext context, bool obscure, VoidCallback toggle)
  builder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ToggleCubit(initialValue: true),
      child: BlocBuilder<ToggleCubit, bool>(
        builder: (context, obscure) =>
            builder(context, obscure, context.read<ToggleCubit>().toggle),
      ),
    );
  }
}
