import 'package:flutter_test/flutter_test.dart';
import 'package:keeto_poss/core/di/app_dependencies.dart';
import 'package:keeto_poss/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('KeetoPosApp boots into login screen when no token exists',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(KeetoPosApp(dependencies: AppDependencies.create()));
    await tester.pumpAndSettle();

    expect(find.text('Keeto POS'), findsOneWidget);
  });
}
