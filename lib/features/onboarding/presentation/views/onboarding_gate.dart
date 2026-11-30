import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/wasl_background.dart';
import '../../data/repos/onboarding_repository.dart';

/// Chooses the first screen after the splash animation.
class OnboardingGate extends StatefulWidget {
  const OnboardingGate({
    required this.onboardingBuilder,
    required this.homeBuilder,
    super.key,
  });

  final WidgetBuilder onboardingBuilder;
  final WidgetBuilder homeBuilder;

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  bool? _completed;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final completed = await context.read<OnboardingRepository>().isCompleted();
    if (!mounted) return;
    setState(() => _completed = completed);
  }

  @override
  Widget build(BuildContext context) {
    if (_completed == null) {
      return const Scaffold(
        body: WaslBackground(child: Center(child: CircularProgressIndicator())),
      );
    }

    return _completed!
        ? widget.homeBuilder(context)
        : widget.onboardingBuilder(context);
  }
}
