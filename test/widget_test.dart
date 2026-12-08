import 'package:baybayingo/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void setViewport(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  testWidgets('desktop keeps the home menu and lesson pages centered', (
    tester,
  ) async {
    setViewport(tester, const Size(1440, 900));
    await tester.pumpWidget(const BaybayinApp());
    await tester.pumpAndSettle();

    final learn = find.widgetWithText(ElevatedButton, 'Learn Baybayin');
    expect(tester.getSize(learn).width, 500);
    expect(tester.getCenter(learn).dx, 720);

    await tester.tap(learn);
    await tester.pumpAndSettle();

    expect(find.text('Baybayin Chart'), findsOneWidget);
    final lesson = find.byType(Scaffold);
    expect(tester.getSize(lesson).width, 800);
    expect(tester.getCenter(lesson).dx, 720);

    tester.view.physicalSize = const Size(390, 760);
    await tester.pumpAndSettle();

    expect(find.text('Baybayin Chart'), findsOneWidget);
    expect(tester.getSize(lesson).width, 390);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the home menu scrolls without a scrollbar in a short viewport', (
    tester,
  ) async {
    setViewport(tester, const Size(390, 400));
    await tester.pumpWidget(const BaybayinApp());
    await tester.pumpAndSettle();

    final about = find.widgetWithText(ElevatedButton, 'About App');
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scroll.position.maxScrollExtent, greaterThan(0));
    expect(find.byType(Scrollbar), findsNothing);
    expect(tester.getSize(about).width, 350);

    await tester.ensureVisible(about);
    await tester.pumpAndSettle();
    await tester.tap(about);
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}
