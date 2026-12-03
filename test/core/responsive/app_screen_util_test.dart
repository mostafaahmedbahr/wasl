import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasl/core/responsive/app_screen_util.dart';

void main() {
  Future<void> pumpAt(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(AppScreenUtil.init(child: const SizedBox.shrink()));
  }

  testWidgets('uses the design scale on the reference phone', (tester) async {
    await pumpAt(tester, AppScreenUtil.designSize);

    expect(24.r, 24);
    expect(16.sp, 16);
  });

  testWidgets('clamps font scaling on very small and very large screens', (
    tester,
  ) async {
    await pumpAt(tester, const Size(280, 500));
    expect(10.sp, closeTo(8.2, 0.001));

    await pumpAt(tester, const Size(1200, 1600));
    expect(10.sp, closeTo(13, 0.001));
  });
}
