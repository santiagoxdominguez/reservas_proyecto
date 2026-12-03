import 'package:flutter_test/flutter_test.dart';
import 'package:reservas_proyecto/app/routes/app_routes.dart';
import 'package:reservas_proyecto/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(initialRoute: AppRoutes.login));
    expect(find.byType(MyApp), findsOneWidget);
  });
}