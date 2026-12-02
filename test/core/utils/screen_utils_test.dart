import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/utils/screen_utils.dart';

void main() {
  testWidgets('uses the design scale on a reference phone', (tester) async {
    late ScreenUtils screen;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: Builder(
          builder: (context) {
            screen = ScreenUtils.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(screen.factor, 1);
    expect(screen.w(24), 24);
    expect(screen.pagePadding, 24);
    expect(screen.isTablet, isFalse);
  });

  testWidgets('clamps the scale on very small and very large screens', (
    tester,
  ) async {
    Future<ScreenUtils> resolve(Size size) async {
      late ScreenUtils screen;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: size),
          child: Builder(
            builder: (context) {
              screen = ScreenUtils.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      return screen;
    }

    final compact = await resolve(const Size(280, 500));
    final tablet = await resolve(const Size(1200, 1600));

    expect(compact.factor, lessThan(1));
    expect(tablet.factor, greaterThan(1));
    expect(tablet.pagePadding, greaterThan(compact.pagePadding));
  });
}
