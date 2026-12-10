import 'dart:async';
import 'package:alpha/api/api_models.dart';
import 'package:alpha/logic/data/careers.dart';
import 'package:alpha/logic/data/player.dart';
import 'package:alpha/logic/loan_logic.dart';
import 'package:alpha/security/auth_service.dart';
import 'package:alpha/services.dart';
import 'package:logging/logging.dart';

abstract class IRestApiClient {
  Future<GameStartResponse> startGame(GameStartRequest request);
  Future<MarketTradeResponse> executeMarketTrade(MarketTradeRequest request);
  Future<LoanApplyResponse> applyLoan(LoanApplyRequest request);
  Future<TurnAdvanceResponse> nextTurn(TurnAdvanceRequest request);
  Future<Map<String, dynamic>> getGameState(String roomId);
}

class DecoupledRestApiClient implements IRestApiClient {
  final Logger _log = Logger("RestApiClient");
  final String? remoteBaseUrl;

  DecoupledRestApiClient({this.remoteBaseUrl});

  @override
  Future<GameStartResponse> startGame(GameStartRequest request) async {
    _log.info("POST /api/v1/games/start -> roomId: ${request.roomId}");
    await Future.delayed(const Duration(milliseconds: 150));

    // Non-invasively initialize the game engine if players are present
    if (playerManager.getPlayerCount() == 0) {
      final user = AuthService.instance.currentUser;
      final name = request.playerNames.isNotEmpty
          ? request.playerNames.first
          : (user?.displayName ?? "UNESCO Scholar");

      playerManager.createPlayer(
        name,
        PlayerAvatar.avatar1,
        PlayerColor.blue,
        PlayerGoals.career,
        Job.marketingAssistant,
      );
    }

    gameManager.startGame();

    return GameStartResponse(
      success: true,
      roomId: request.roomId,
      totalPlayers: playerManager.getPlayerCount(),
      round: gameManager.round,
      activePlayerName: activePlayer.name,
      cycle: economyManager.currentCycle.name,
      message: "Simulation engine initialized for room ${request.roomId}",
    );
  }

  @override
  Future<MarketTradeResponse> executeMarketTrade(MarketTradeRequest request) async {
    _log.info(
        "POST /api/v1/market/trade -> ${request.action.label} ${request.units}x ${request.symbol} @ \$${request.price.toStringAsFixed(2)}");
    await Future.delayed(const Duration(milliseconds: 120));

    final stock = marketManager.stocks.firstWhere(
      (s) =>
          s.code.toUpperCase() == request.symbol.toUpperCase() ||
          s.name.toUpperCase() == request.symbol.toUpperCase(),
      orElse: () => marketManager.stocks.first,
    );

    final player = activePlayer;
    final investmentAccount = accountsManager.getInvestmentAccount(player);

    if (request.action == TradeAction.buy) {
      final totalCost = stock.price * request.units;
      if (investmentAccount.balance < totalCost) {
        return MarketTradeResponse(
          success: false,
          transactionId: "err_${DateTime.now().millisecondsSinceEpoch}",
          symbol: request.symbol,
          units: request.units,
          action: request.action,
          executedPrice: stock.price,
          totalValue: totalCost,
          newBalance: investmentAccount.balance,
          newPortfolioValue: investmentAccount.getPortfolioValue(),
          message: "Transaction rejected: Insufficient investment cash balance.",
        );
      }
      accountsManager.purchaseShare(player, stock, request.units);
    } else {
      final ownedUnits = investmentAccount.getStockUnits(stock.item);
      if (ownedUnits < request.units) {
        return MarketTradeResponse(
          success: false,
          transactionId: "err_${DateTime.now().millisecondsSinceEpoch}",
          symbol: request.symbol,
          units: request.units,
          action: request.action,
          executedPrice: stock.price,
          totalValue: stock.price * request.units,
          newBalance: investmentAccount.balance,
          newPortfolioValue: investmentAccount.getPortfolioValue(),
          message: "Transaction rejected: Insufficient owned shares to liquidate.",
        );
      }
      accountsManager.sellShare(player, stock, request.units);
    }

    final updatedBalance = investmentAccount.balance;
    final updatedPortfolio = investmentAccount.getPortfolioValue();

    return MarketTradeResponse(
      success: true,
      transactionId: "tx_${DateTime.now().millisecondsSinceEpoch}",
      symbol: stock.code,
      units: request.units,
      action: request.action,
      executedPrice: stock.price,
      totalValue: stock.price * request.units,
      newBalance: updatedBalance,
      newPortfolioValue: updatedPortfolio,
      message: "Order executed successfully via Geometric Brownian Motion pricing engine.",
    );
  }

  @override
  Future<LoanApplyResponse> applyLoan(LoanApplyRequest request) async {
    _log.info(
        "POST /api/v1/loan/apply -> Amount: \$${request.amount}, Reason: ${request.reason}");
    await Future.delayed(const Duration(milliseconds: 100));

    final player = activePlayer;
    LoanReason reason = LoanReason.mortgage;
    if (request.reason.toLowerCase().contains("car")) {
      reason = LoanReason.car;
    }

    final double repaymentPerRound = request.amount / request.repaymentPeriod;
    final outcome = loanManager.canPlayerTakeLoan(
      player,
      newLoanRepaymentPerRound: repaymentPerRound,
      reason: reason,
    );

    if (!outcome.isApproved) {
      return LoanApplyResponse(
        approved: false,
        loanId: "rejected_${DateTime.now().millisecondsSinceEpoch}",
        amount: request.amount,
        repaymentPerRound: repaymentPerRound,
        totalDebt: loanManager.getTotalDebt(player),
        rejectionReason: outcome.rejectReason.name,
      );
    }

    loanManager.issueLoan(
      player,
      amount: request.amount,
      repaymentPeriod: request.repaymentPeriod,
      reason: reason,
    );

    return LoanApplyResponse(
      approved: true,
      loanId: "ln_${DateTime.now().millisecondsSinceEpoch}",
      amount: request.amount,
      repaymentPerRound: repaymentPerRound,
      totalDebt: loanManager.getTotalDebt(player),
    );
  }

  @override
  Future<TurnAdvanceResponse> nextTurn(TurnAdvanceRequest request) async {
    _log.info("POST /api/v1/turns/next -> Advance from Rnd ${request.currentRound} Turn ${request.currentTurn}");
    await Future.delayed(const Duration(milliseconds: 80));

    gameManager.nextTurn();

    return TurnAdvanceResponse(
      round: gameManager.round,
      turn: gameManager.turn,
      activePlayerName: activePlayer.name,
      economicCycle: economyManager.currentCycle.name,
      activeWorldEvent: worldEventManager.currentEvent.title,
    );
  }

  @override
  Future<Map<String, dynamic>> getGameState(String roomId) async {
    _log.info("GET /api/v1/games/$roomId/state");
    return {
      "roomId": roomId,
      "round": gameManager.round,
      "turn": gameManager.turn,
      "activePlayer": activePlayer.name,
      "cycle": economyManager.currentCycle.name,
      "cashBalance": accountsManager.getAvailableBalance(activePlayer),
      "investmentBalance": accountsManager.getInvestmentAccount(activePlayer).balance,
      "portfolioValue": accountsManager.getInvestmentAccount(activePlayer).getPortfolioValue(),
      "totalDebt": loanManager.getTotalDebt(activePlayer),
      "worldEvent": worldEventManager.currentEvent.title,
    };
  }
}
