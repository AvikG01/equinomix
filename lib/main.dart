import 'dart:developer';
import 'package:alpha/api/game_state_provider.dart';
import 'package:alpha/logic/benchmarks/stock_benchmark.dart';
import 'package:alpha/logic/game_logic.dart';
import 'package:alpha/security/auth_service.dart';
import 'package:alpha/services.dart';
import 'package:alpha/styles.dart';
import 'package:alpha/ui/screens/main_menu/main_menu_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:logging/logging.dart';
import 'package:provider/provider.dart';

const String version = "EQUINOMIX 2030 (v1.0.0 UNESCO Edition)";

void main() {
  /// Configure logging
  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen((record) {
    log(record.message,
        name: record.loggerName, time: record.time, level: record.level.value);
  });

  // runStockBenchmark();

  GetIt.instance.registerSingleton<GameManager>(GameManager());
  GetIt.instance.registerSingleton<AuthService>(AuthService.instance);
  GetIt.instance.registerSingleton<GameStateProvider>(GameStateProvider());
  WidgetsFlutterBinding.ensureInitialized();

  /// Hide the status bar on supported devices
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

  runApp(const EquinomixApp());
}

class EquinomixApp extends StatelessWidget {
  const EquinomixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: AuthService.instance),
        ChangeNotifierProvider.value(value: GetIt.I.get<GameStateProvider>()),
      ],
      child: MaterialApp(
        title: 'EQUINOMIX 2030 | UNESCO Global Financial Literacy Sandbox',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: EquinomixColors.bgVoid,
        fontFamily: "MazzardH",
        colorScheme: const ColorScheme.dark(
          primary: EquinomixColors.cyan,
          secondary: EquinomixColors.emerald,
          surface: EquinomixColors.bgSurfaceGlass,
          error: EquinomixColors.coral,
        ),
      ),
        home: const MainMenuScreen(),
      ),
    );
  }
}

void runStockBenchmark() {
  final StockBenchmark benchmark = StockBenchmark(seed: 1234);
  GetIt.instance.registerSingleton<GameManager>(benchmark.gameManager);
  gameManager.marketManager = benchmark.financialMarketManager;
  gameManager.economyManager = benchmark.economyManager;
  gameManager.worldEventManager = benchmark.worldEventManager;

  benchmark.runBenchmark();
}
