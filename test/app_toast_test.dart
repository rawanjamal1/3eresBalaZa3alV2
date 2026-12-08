import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:eres_bala_zaal/components/toast.dart';
import 'package:eres_bala_zaal/models/wedding.dart';
import 'package:eres_bala_zaal/seating.dart';
import 'package:eres_bala_zaal/setup.dart';
import 'package:eres_bala_zaal/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'toast_test_helpers.dart';

void main() {
  Future<BuildContext> openScreen(
    WidgetTester tester, {
    double width = 393,
    bool dark = false,
    bool reducedMotion = false,
    Widget? body,
    Widget? screen,
  }) async {
    tester.view.physicalSize = Size(width, 950);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    late BuildContext toastContext;
    final theme = dark ? AppTheme.dark : AppTheme.light;
    await tester.pumpWidget(
      ThemeProvider(
        initTheme: theme,
        builder: (context, theme) => MaterialApp(
          theme: theme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(disableAnimations: reducedMotion),
            child: child!,
          ),
          home: Builder(
            builder: (context) {
              toastContext = context;
              return screen ?? Scaffold(body: body);
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return toastContext;
  }

  Future<void> tapText(WidgetTester tester, String label) async {
    final target = find.text(label);
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Each status has its own icon, Arabic direction and close control',
    (tester) async {
      final context = await openScreen(tester);
      for (final (show, icon) in [
        (AppToast.success, Icons.check_circle_outline),
        (AppToast.error, Icons.error_outline),
        (AppToast.warning, Icons.warning_amber_rounded),
        (AppToast.info, Icons.info_outline),
      ]) {
        show(context, 'إشعار للمعازيم');
        await tester.pumpAndSettle();
        final label = find.text('إشعار للمعازيم');
        expect(label, findsOneWidget);
        expect(Directionality.of(tester.element(label)), TextDirection.rtl);
        expect(find.byIcon(icon), findsOneWidget);
        expect(tester.widget<Text>(label).style!.fontFamily, 'Alexandria');
        await closeToast(tester);
      }
    },
  );

  for (final (width, dark) in [(320.0, false), (1440.0, true)]) {
    testWidgets(
      'Long text fits a ${width.toInt()} px viewport with theme colors',
      (tester) async {
        final context = await openScreen(tester, width: width, dark: dark);
        const message =
            'ما زبط تحميل الملف، جرّب مرة تانية! إذا ضلّت المشكلة تأكّد من الإعدادات.';
        AppToast.error(context, message);
        await tester.pumpAndSettle();
        final label = find.text(message);
        final material = find
            .ancestor(of: label, matching: find.byType(Material))
            .first;
        final theme = dark ? AppTheme.dark : AppTheme.light;
        expect(
          tester.widget<Material>(material).color,
          theme.colorScheme.surface,
        );
        expect(
          tester.widget<Text>(label).style!.color,
          theme.colorScheme.onSurface,
        );
        final bounds = tester.getRect(material);
        expect(bounds.left, greaterThanOrEqualTo(0));
        expect(bounds.right, lessThanOrEqualTo(width));
        expect(
          bounds.center.dx,
          dark ? greaterThan(width / 2) : closeTo(width / 2, 1),
        );
        expect(tester.takeException(), isNull);
        await closeToast(tester);
      },
    );
  }

  testWidgets(
    'Repeated requests keep one toast and leave keyboard focus in place',
    (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final context = await openScreen(
        tester,
        reducedMotion: true,
        body: TextField(focusNode: focusNode),
      );
      focusNode.requestFocus();
      await tester.pump();

      AppToast.success(context, 'انحجز الكرسي!');
      AppToast.success(context, 'انحجز الكرسي!');
      AppToast.warning(context, 'الطاولة فلّت!');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pumpAndSettle();
      expect(find.text('انحجز الكرسي!'), findsNothing);
      expect(find.text('الطاولة فلّت!'), findsOneWidget);
      expect(focusNode.hasFocus, isTrue);

      AppToast.warning(context, 'الطاولة فلّت!');
      await tester.pumpAndSettle();
      expect(find.byTooltip('سكّر الإشعار'), findsOneWidget);
      await closeToast(tester);
    },
  );

  testWidgets('Error stays visible until its longer timeout', (tester) async {
    final context = await openScreen(tester);
    const message = 'ما زبط تحميل الملف، جرّب مرة تانية!';
    AppToast.error(context, message);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    expect(find.text(message), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text(message), findsNothing);
  });

  testWidgets(
    'Booking validation and Smart Seating give feedback in the guest panel',
    (tester) async {
      final wedding = Wedding(totalGuests: 10, seatsPerTable: 5);
      await openScreen(
        tester,
        width: 1440,
        screen: Seating(wedding: wedding, openInitialPopup: true),
      );
      await tapText(tester, 'احجزله كرسي');
      expect(find.text('ضروري تكتب اسم المعزوم!'), findsOneWidget);
      final inputs = find.byType(TextFormField);
      final firstInput = find.descendant(
        of: inputs.first,
        matching: find.byType(EditableText),
      );
      expect(
        tester.widget<EditableText>(firstInput).focusNode.hasFocus,
        isTrue,
      );

      await tester.enterText(inputs.at(0), 'Ali');
      await tester.enterText(inputs.at(1), 'Haddad');
      await tapText(tester, 'اختارله مطرح بذكاء');
      expect(find.text('لقيناله مطرح وحجزناه!'), findsOneWidget);
      expect(wedding.totalSeated, 1);

      await tester.enterText(inputs.at(0), 'Ali');
      await tester.enterText(inputs.at(1), 'Haddad');
      await tapText(tester, 'احجزله كرسي');
      expect(find.textContaining('قاعد عالطاولة رقم'), findsOneWidget);
      expect(wedding.totalSeated, 1);
      await closeToast(tester);
    },
  );

  testWidgets(
    'Submitting invalid settings retains inline validation and shows a warning',
    (tester) async {
      final wedding = Wedding(totalGuests: 12, seatsPerTable: 4);
      await openScreen(tester, screen: Setup(wedding: wedding));
      final seats = find.byType(TextFormField).last;
      await tester.enterText(seats, '0');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(
        find.text('دخل عدد معازيم وعدد كراسي أكبر من صفر.'),
        findsNWidgets(2),
      );
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      expect(wedding.seatsPerTable, 4);
      await closeToast(tester);
    },
  );
}
