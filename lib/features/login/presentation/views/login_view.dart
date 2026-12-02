import '../../../../common_imports.dart';
import '../widgets/login_art_card.dart';
import '../widgets/login_brand_bar.dart';
import '../widgets/login_hero.dart';
import '../widgets/login_panel.dart';
import '../widgets/login_tagline.dart';

/// Premium sign-in surface, shared visual language with splash/onboarding.
class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WaslColors.authBackground,
      body: AuthBackdrop(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              if (wide) {
                return Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(48, 26, 24, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const LoginBrandBar(),
                            const SizedBox(height: 58),
                            const LoginHero(),
                            const SizedBox(height: 34),
                            const LoginArtCard(),
                            const SizedBox(height: 24),
                            const LoginTagline(),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(28, 20, 48, 32),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: const LoginPanel(),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const LoginBrandBar(),
                      const SizedBox(height: 34),
                      const LoginHero(),
                      const SizedBox(height: 28),
                      const LoginPanel(),
                      const SizedBox(height: 24),
                      const LoginTagline(),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
