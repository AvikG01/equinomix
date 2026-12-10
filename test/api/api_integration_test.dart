import 'package:alpha/api/api_models.dart';
import 'package:alpha/api/game_state_provider.dart';
import 'package:alpha/api/rest_api_client.dart';
import 'package:alpha/api/websocket_service.dart';
import 'package:alpha/logic/game_logic.dart';
import 'package:alpha/security/auth_service.dart';
import 'package:alpha/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  late DecoupledRestApiClient restClient;
  late DecoupledWebSocketService wsService;
  late GameStateProvider gameStateProvider;

  setUpAll(() {
    if (!GetIt.I.isRegistered<GameManager>()) {
      GetIt.I.registerSingleton<GameManager>(GameManager());
    }
    if (!GetIt.I.isRegistered<AuthService>()) {
      GetIt.I.registerSingleton<AuthService>(AuthService.instance);
    }
  });

  setUp(() {
    // Re-register fresh GameManager instance for test isolation
    GetIt.I.unregister<GameManager>();
    final gm = GameManager();
    GetIt.I.registerSingleton<GameManager>(gm);

    restClient = DecoupledRestApiClient();
    wsService = DecoupledWebSocketService();
    gameStateProvider = GameStateProvider(
      restClient: restClient,
      wsService: wsService,
    );
  });

  tearDown(() {
    wsService.dispose();
  });

  group('RESTful API & Domain Engine Integration', () {
    test('POST /api/v1/games/start initializes simulation room', () async {
      final response = await restClient.startGame(GameStartRequest(
        roomId: "unesco_test_room",
        playerNames: ["Alex Rivera", "Elena Vance"],
      ));

      expect(response.success, isTrue);
      expect(response.roomId, equals("unesco_test_room"));
      expect(response.round, equals(1));
      expect(response.totalPlayers, greaterThanOrEqualTo(1));
      expect(response.activePlayerName, isNotEmpty);
      expect(response.cycle, isNotEmpty);
    });

    test('POST /api/v1/market/trade executes BUY and SELL orders with GBM prices', () async {
      // Start game first
      await restClient.startGame(GameStartRequest(
        roomId: "unesco_trade_room",
        playerNames: ["Alex Rivera"],
      ));

      final player = activePlayer;
      final investmentAccount = accountsManager.getInvestmentAccount(player);
      // Give initial funds for test
      investmentAccount.add(50000.0);
      final initialBalance = investmentAccount.balance;

      final stock = marketManager.stocks.first;

      // 1. BUY trade
      final buyResponse = await restClient.executeMarketTrade(MarketTradeRequest(
        symbol: stock.code,
        units: 10,
        action: TradeAction.buy,
        price: stock.price,
      ));

      expect(buyResponse.success, isTrue);
      expect(buyResponse.units, equals(10));
      expect(buyResponse.action, equals(TradeAction.buy));
      expect(investmentAccount.balance, lessThan(initialBalance));
      expect(investmentAccount.getStockUnits(stock.item), equals(10));

      // 2. SELL trade
      final sellResponse = await restClient.executeMarketTrade(MarketTradeRequest(
        symbol: stock.code,
        units: 5,
        action: TradeAction.sell,
        price: stock.price,
      ));

      expect(sellResponse.success, isTrue);
      expect(sellResponse.units, equals(5));
      expect(sellResponse.action, equals(TradeAction.sell));
      expect(investmentAccount.getStockUnits(stock.item), equals(5));
    });

    test('POST /api/v1/turns/next advances turns and economic cycles', () async {
      await restClient.startGame(GameStartRequest(
        roomId: "unesco_turn_room",
        playerNames: ["Alex Rivera", "Dr. Vance"],
      ));

      final initialRound = gameManager.round;
      final initialTurn = gameManager.turn;

      final turnResponse = await restClient.nextTurn(TurnAdvanceRequest(
        roomId: "unesco_turn_room",
        currentRound: initialRound,
        currentTurn: initialTurn,
      ));

      expect(turnResponse.round, greaterThanOrEqualTo(initialRound));
      expect(turnResponse.economicCycle, isNotEmpty);
    });

    test('GET /api/v1/games/{roomId}/state returns comprehensive state snapshot', () async {
      await restClient.startGame(GameStartRequest(
        roomId: "unesco_snapshot_room",
        playerNames: ["Alex Rivera"],
      ));

      final state = await restClient.getGameState("unesco_snapshot_room");
      expect(state['roomId'], equals("unesco_snapshot_room"));
      expect(state['round'], equals(1));
      expect(state.containsKey('activePlayer'), isTrue);
      expect(state.containsKey('portfolioValue'), isTrue);
      expect(state.containsKey('cashBalance'), isTrue);
      expect(state.containsKey('cycle'), isTrue);
    });
  });

  group('WebSocket Service Channel: /ws/game/{room_id}', () {
    test('Connects, streams frames, and broadcasts events reactively', () async {
      final receivedMessages = <WsMessage>[];
      final subscription = wsService.eventStream.listen(receivedMessages.add);

      await wsService.connect("room_live_42");
      expect(wsService.isConnected, isTrue);
      expect(wsService.currentRoomId, equals("room_live_42"));

      // Broadcast an event
      wsService.broadcastEvent(WsEventType.tradeExecuted, {
        "symbol": "ECO",
        "units": 20,
        "action": "BUY",
      });

      await Future.delayed(const Duration(milliseconds: 50));

      expect(receivedMessages.isNotEmpty, isTrue);
      final lastMsg = receivedMessages.last;
      expect(lastMsg.type, equals(WsEventType.tradeExecuted));
      expect(lastMsg.payload['symbol'], equals("ECO"));

      await subscription.cancel();
    });
  });

  group('GameStateProvider Presentation Reactivity', () {
    test('Notifies listeners when market trade or turn advance occurs', () async {
      await gameStateProvider.startGame(
        roomId: "room_reactivity",
        playerNames: ["Alex Rivera"],
      );

      final investmentAccount =
          accountsManager.getInvestmentAccount(activePlayer);
      investmentAccount.add(20000.0);

      int notifyCount = 0;
      gameStateProvider.addListener(() {
        notifyCount++;
      });

      final stock = marketManager.stocks.first;
      await gameStateProvider.executeMarketTrade(MarketTradeRequest(
        symbol: stock.code,
        units: 2,
        action: TradeAction.buy,
        price: stock.price,
      ));

      expect(notifyCount, greaterThan(0));
      expect(gameStateProvider.lastTradeResult, isNotNull);
      expect(gameStateProvider.lastTradeResult!.success, isTrue);

      final prevCount = notifyCount;
      await gameStateProvider.advanceTurn();
      expect(notifyCount, greaterThan(prevCount));
    });
  });
}
