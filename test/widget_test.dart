import 'package:aicv_pj/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('CAIIO renders Home, switches to Live Scan and shows multi-food tags',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CaiioApp()));
    await tester.pumpAndSettle();

    // Verify CAIIO dashboard renders in Vietnamese by default
    expect(find.text('CAIIO'), findsOneWidget);
    expect(find.text('Calo hôm nay'), findsOneWidget);

    // Switch to Live Scan tab
    await tester.tap(find.text('Quét AI').last);
    await tester.pumpAndSettle();

    // Run Demo Live Scan and verify detected food tags appear
    await tester.tap(find.text('Chạy Quét Live mẫu').first);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.textContaining('Total:'), findsOneWidget);
  });

  testWidgets('Settings toggles Dark Mode and switches language to English',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CaiioApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cài đặt'));
    await tester.pumpAndSettle();

    expect(find.text('Chế độ tối'), findsOneWidget);

    // Switch language to English
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Dark Mode'), findsOneWidget);
    expect(find.text('Settings & Profile'), findsOneWidget);
  });

  testWidgets('Uses NavigationRail on Tablet width (>= 700px)', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const ProviderScope(child: CaiioApp()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
