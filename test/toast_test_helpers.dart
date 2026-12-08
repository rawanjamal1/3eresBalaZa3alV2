import 'package:flutter_test/flutter_test.dart';

Future<void> closeToast(WidgetTester tester) async {
  final closeButton = find.byTooltip('سكّر الإشعار');
  expect(closeButton, findsOneWidget);
  await tester.tap(closeButton);
  await tester.pump(const Duration(milliseconds: 250));
  await tester.pumpAndSettle();
  expect(closeButton, findsNothing);
}
