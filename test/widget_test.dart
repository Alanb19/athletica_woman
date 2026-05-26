import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:athletica_woman/main.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es', null);
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App boots and shows brand title', (WidgetTester tester) async {
    await tester.pumpWidget(const AthleticaWomanApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Athletica Woman'), findsOneWidget);
  });
}
