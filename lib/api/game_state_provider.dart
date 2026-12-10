import 'dart:async';
import 'package:alpha/api/api_models.dart';
import 'package:alpha/api/rest_api_client.dart';
import 'package:alpha/api/websocket_service.dart';
import 'package:alpha/logic/accounts_logic.dart';
import 'package:alpha/logic/economy_logic.dart';
import 'package:alpha/logic/financial_market_logic.dart';
import 'package:alpha/logic/data/world_event.dart';
import 'package:alpha/logic/loan_logic.dart';
import 'package:alpha/logic/players_logic.dart';
import 'package:alpha/services.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

class GameStateProvider extends ChangeNotifier {
  final Logger _log = Logger("GameStateProvider");

  final IRestApiClient restClient;
  final IGameWebSocketService wsService;

  MarketTradeResponse? _lastTradeResult;
  LoanApplyResponse? _lastLoanResult;
  WsMessage? _lastWsMessage;
  bool _isBusy = false;
  String? _errorMessage;

  StreamSubscription<WsMessage>? _wsSubscription;

  GameStateProvider({
    IRestApiClient? restClient,
    IGameWebSocketService? wsService,
  })  : restClient = restClient ?? DecoupledRestApiClient(),
        wsService = wsService ?? DecoupledWebSocketService() {
    _initializeWebSocketConnection();
  }

  // Getters
  MarketTradeResponse? get lastTradeResult => _lastTradeResult;
  LoanApplyResponse? get lastLoanResult => _lastLoanResult;
  WsMessage? get lastWsMessage => _lastWsMessage;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;
  bool get isWsConnected => wsService.isConnected;

  // Reactive Domain Engine Getters (Safely evaluated)
  bool get hasActiveGame => playerManager.getPlayerCount() > 0;

  Player? get currentActivePlayer {
    try {
      if (playerManager.getPlayerCount() > 0) {
        return activePlayer;
      }
    } catch (_) {}
    return null;
  }

  PlayerAccount? get currentAccounts {
    final p = currentActivePlayer;
    if (p == null) return null;
    try {
      return accountsManager.getPlayerAccount(p);
    } catch (_) {
      return null;
    }
  }

  PlayerDebt? get currentDebt {
    final p = currentActivePlayer;
    if (p == null) return null;
    try {
      return loanManager.getPlayerDebt(p);
    } catch (_) {
      return null;
    }
  }

  EconomicCycle get currentCycle => economyManager.currentCycle;
  WorldEvent get currentWorldEvent => worldEventManager.currentEvent;
  List<Stock> get stocks => marketManager.stocks;
  int get round => gameManager.round;
  int get turn => gameManager.turn;

  void _initializeWebSocketConnection() {
    wsService.connect("unesco_room_2030").then((_) {
      _wsSubscription = wsService.eventStream.listen((message) {
        _lastWsMessage = message;
        _log.info("Received reactive WebSocket event: [${message.type.code}]");
        notifyListeners();
      });
      notifyListeners();
    });
  }

  /// REST: POST /api/v1/games/start
  Future<GameStartResponse> startGame({
    String roomId = "unesco_room_2030",
    List<String> playerNames = const [],
  }) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await restClient.startGame(GameStartRequest(
        roomId: roomId,
        playerNames: playerNames,
      ));

      wsService.broadcastEvent(WsEventType.syncState, {
        "event": "GAME_INITIALIZED",
        "roomId": roomId,
        "round": response.round,
        "activePlayer": response.activePlayerName,
      });

      _isBusy = false;
      notifyListeners();
      return response;
    } catch (e) {
      _isBusy = false;
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// REST: POST /api/v1/market/trade
  Future<MarketTradeResponse> executeMarketTrade(MarketTradeRequest request) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await restClient.executeMarketTrade(request);
      _lastTradeResult = response;

      if (response.success) {
        wsService.broadcastEvent(WsEventType.tradeExecuted, {
          "symbol": response.symbol,
          "units": response.units,
          "action": response.action.label,
          "executedPrice": response.executedPrice,
          "newBalance": response.newBalance,
          "newPortfolioValue": response.newPortfolioValue,
        });
      }

      _isBusy = false;
      notifyListeners();
      return response;
    } catch (e) {
      _isBusy = false;
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// REST: POST /api/v1/loan/apply
  Future<LoanApplyResponse> applyLoan(LoanApplyRequest request) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await restClient.applyLoan(request);
      _lastLoanResult = response;

      if (response.approved) {
        wsService.broadcastEvent(WsEventType.loanUpdated, {
          "loanId": response.loanId,
          "amount": response.amount,
          "repaymentPerRound": response.repaymentPerRound,
          "totalDebt": response.totalDebt,
        });
      }

      _isBusy = false;
      notifyListeners();
      return response;
    } catch (e) {
      _isBusy = false;
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// REST: POST /api/v1/turns/next
  Future<TurnAdvanceResponse> advanceTurn() async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await restClient.nextTurn(TurnAdvanceRequest(
        roomId: wsService.currentRoomId ?? "unesco_room_2030",
        currentRound: gameManager.round,
        currentTurn: gameManager.turn,
      ));

      wsService.broadcastEvent(WsEventType.turnAdvanced, {
        "round": response.round,
        "turn": response.turn,
        "activePlayer": response.activePlayerName,
        "cycle": response.economicCycle,
      });

      _isBusy = false;
      notifyListeners();
      return response;
    } catch (e) {
      _isBusy = false;
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Manually trigger a reactive presentation refresh across listening UI components
  void notifyStateChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _wsSubscription?.cancel();
    super.dispose();
  }
}
