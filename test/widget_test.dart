import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:alpha/logic/game_logic.dart';
import 'package:alpha/security/auth_service.dart';
import 'package:alpha/api/game_state_provider.dart';
import 'package:alpha/main.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    if (!GetIt.I.isRegistered<GameManager>()) {
      GetIt.I.registerSingleton<GameManager>(GameManager());
    }
    if (!GetIt.I.isRegistered<AuthService>()) {
      GetIt.I.registerSingleton<AuthService>(AuthService.instance);
    }
    if (!GetIt.I.isRegistered<GameStateProvider>()) {
      GetIt.I.registerSingleton<GameStateProvider>(GameStateProvider());
    }
  });

  testWidgets('Equinomix smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const EquinomixApp());
    expect(find.byType(EquinomixApp), findsOneWidget);
  });
}
