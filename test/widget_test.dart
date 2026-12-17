import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ai_expense_tracker/features/add_expense/presentation/review_screen.dart';
import 'package:smart_ai_expense_tracker/generated/l10n/app_localizations.dart';

void main() {
  testWidgets('review form respects Arabic RTL layout', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const ReviewScreen(parsed: null),
        ),
      ),
    );

    expect(Directionality.of(tester.element(find.byType(Scaffold))), TextDirection.rtl);
    expect(find.text('مراجعة المصروف'), findsOneWidget);
    expect(find.text('المبلغ'), findsOneWidget);
  });
}
