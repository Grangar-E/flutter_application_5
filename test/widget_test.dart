import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_5/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_5/main.dart';

void main() {
  testWidgets('Проверка запуска приложения', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
    await tester.pumpWidget(const WeatherApp());
    expect(find.text('Прогноз погоды'), findsOneWidget);
  });
}
