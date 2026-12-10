enum TradeAction {
  buy,
  sell;

  String get label => this == TradeAction.buy ? "BUY" : "SELL";

  static TradeAction fromString(String val) {
    return val.toUpperCase() == "SELL" ? TradeAction.sell : TradeAction.buy;
  }
}

class MarketTradeRequest {
  final String symbol;
  final int units;
  final TradeAction action;
  final double price;
  final DateTime timestamp;

  MarketTradeRequest({
    required this.symbol,
    required this.units,
    required this.action,
    required this.price,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        "symbol": symbol,
        "units": units,
        "action": action.label,
        "price": price,
        "timestamp": timestamp.toIso8601String(),
      };

  factory MarketTradeRequest.fromJson(Map<String, dynamic> json) {
    return MarketTradeRequest(
      symbol: json['symbol'] as String,
      units: json['units'] as int,
      action: TradeAction.fromString(json['action'] as String),
      price: (json['price'] as num).toDouble(),
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class MarketTradeResponse {
  final bool success;
  final String transactionId;
  final String symbol;
  final int units;
  final TradeAction action;
  final double executedPrice;
  final double totalValue;
  final double newBalance;
  final double newPortfolioValue;
  final String message;

  MarketTradeResponse({
    required this.success,
    required this.transactionId,
    required this.symbol,
    required this.units,
    required this.action,
    required this.executedPrice,
    required this.totalValue,
    required this.newBalance,
    required this.newPortfolioValue,
    required this.message,
  });

  Map<String, dynamic> toJson() => {
        "success": success,
        "transactionId": transactionId,
        "symbol": symbol,
        "units": units,
        "action": action.label,
        "executedPrice": executedPrice,
        "totalValue": totalValue,
        "newBalance": newBalance,
        "newPortfolioValue": newPortfolioValue,
        "message": message,
      };

  factory MarketTradeResponse.fromJson(Map<String, dynamic> json) {
    return MarketTradeResponse(
      success: json['success'] as bool,
      transactionId: json['transactionId'] as String,
      symbol: json['symbol'] as String,
      units: json['units'] as int,
      action: TradeAction.fromString(json['action'] as String),
      executedPrice: (json['executedPrice'] as num).toDouble(),
      totalValue: (json['totalValue'] as num).toDouble(),
      newBalance: (json['newBalance'] as num).toDouble(),
      newPortfolioValue: (json['newPortfolioValue'] as num).toDouble(),
      message: json['message'] as String,
    );
  }
}

class GameStartRequest {
  final String roomId;
  final List<String> playerNames;
  final DateTime timestamp;

  GameStartRequest({
    required this.roomId,
    required this.playerNames,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        "roomId": roomId,
        "playerNames": playerNames,
        "timestamp": timestamp.toIso8601String(),
      };

  factory GameStartRequest.fromJson(Map<String, dynamic> json) {
    return GameStartRequest(
      roomId: json['roomId'] as String,
      playerNames: List<String>.from(json['playerNames'] ?? []),
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class GameStartResponse {
  final bool success;
  final String roomId;
  final int totalPlayers;
  final int round;
  final String activePlayerName;
  final String cycle;
  final String message;

  GameStartResponse({
    required this.success,
    required this.roomId,
    required this.totalPlayers,
    required this.round,
    required this.activePlayerName,
    required this.cycle,
    required this.message,
  });

  Map<String, dynamic> toJson() => {
        "success": success,
        "roomId": roomId,
        "totalPlayers": totalPlayers,
        "round": round,
        "activePlayerName": activePlayerName,
        "cycle": cycle,
        "message": message,
      };

  factory GameStartResponse.fromJson(Map<String, dynamic> json) {
    return GameStartResponse(
      success: json['success'] as bool,
      roomId: json['roomId'] as String,
      totalPlayers: json['totalPlayers'] as int,
      round: json['round'] as int,
      activePlayerName: json['activePlayerName'] as String,
      cycle: json['cycle'] as String,
      message: json['message'] as String,
    );
  }
}

class LoanApplyRequest {
  final double amount;
  final String reason;
  final int repaymentPeriod;

  LoanApplyRequest({
    required this.amount,
    required this.reason,
    required this.repaymentPeriod,
  });

  Map<String, dynamic> toJson() => {
        "amount": amount,
        "reason": reason,
        "repaymentPeriod": repaymentPeriod,
      };

  factory LoanApplyRequest.fromJson(Map<String, dynamic> json) {
    return LoanApplyRequest(
      amount: (json['amount'] as num).toDouble(),
      reason: json['reason'] as String,
      repaymentPeriod: json['repaymentPeriod'] as int,
    );
  }
}

class LoanApplyResponse {
  final bool approved;
  final String loanId;
  final double amount;
  final double repaymentPerRound;
  final double totalDebt;
  final String? rejectionReason;

  LoanApplyResponse({
    required this.approved,
    required this.loanId,
    required this.amount,
    required this.repaymentPerRound,
    required this.totalDebt,
    this.rejectionReason,
  });

  Map<String, dynamic> toJson() => {
        "approved": approved,
        "loanId": loanId,
        "amount": amount,
        "repaymentPerRound": repaymentPerRound,
        "totalDebt": totalDebt,
        "rejectionReason": rejectionReason,
      };

  factory LoanApplyResponse.fromJson(Map<String, dynamic> json) {
    return LoanApplyResponse(
      approved: json['approved'] as bool,
      loanId: json['loanId'] as String,
      amount: (json['amount'] as num).toDouble(),
      repaymentPerRound: (json['repaymentPerRound'] as num).toDouble(),
      totalDebt: (json['totalDebt'] as num).toDouble(),
      rejectionReason: json['rejectionReason'] as String?,
    );
  }
}

class TurnAdvanceRequest {
  final String roomId;
  final int currentRound;
  final int currentTurn;

  TurnAdvanceRequest({
    required this.roomId,
    required this.currentRound,
    required this.currentTurn,
  });

  Map<String, dynamic> toJson() => {
        "roomId": roomId,
        "currentRound": currentRound,
        "currentTurn": currentTurn,
      };

  factory TurnAdvanceRequest.fromJson(Map<String, dynamic> json) {
    return TurnAdvanceRequest(
      roomId: json['roomId'] as String,
      currentRound: json['currentRound'] as int,
      currentTurn: json['currentTurn'] as int,
    );
  }
}

class TurnAdvanceResponse {
  final int round;
  final int turn;
  final String activePlayerName;
  final String economicCycle;
  final String? activeWorldEvent;

  TurnAdvanceResponse({
    required this.round,
    required this.turn,
    required this.activePlayerName,
    required this.economicCycle,
    this.activeWorldEvent,
  });

  Map<String, dynamic> toJson() => {
        "round": round,
        "turn": turn,
        "activePlayerName": activePlayerName,
        "economicCycle": economicCycle,
        "activeWorldEvent": activeWorldEvent,
      };

  factory TurnAdvanceResponse.fromJson(Map<String, dynamic> json) {
    return TurnAdvanceResponse(
      round: json['round'] as int,
      turn: json['turn'] as int,
      activePlayerName: json['activePlayerName'] as String,
      economicCycle: json['economicCycle'] as String,
      activeWorldEvent: json['activeWorldEvent'] as String?,
    );
  }
}

enum WsEventType {
  connect,
  disconnect,
  tradeExecuted,
  loanUpdated,
  turnAdvanced,
  cycleShifted,
  worldEventTriggered,
  syncState;

  String get code {
    switch (this) {
      case WsEventType.connect:
        return "WS_CONNECT";
      case WsEventType.disconnect:
        return "WS_DISCONNECT";
      case WsEventType.tradeExecuted:
        return "TRADE_EXECUTED";
      case WsEventType.loanUpdated:
        return "LOAN_UPDATED";
      case WsEventType.turnAdvanced:
        return "TURN_ADVANCED";
      case WsEventType.cycleShifted:
        return "CYCLE_SHIFTED";
      case WsEventType.worldEventTriggered:
        return "WORLD_EVENT_TRIGGERED";
      case WsEventType.syncState:
        return "SYNC_STATE";
    }
  }

  static WsEventType fromCode(String code) {
    switch (code) {
      case "TRADE_EXECUTED":
        return WsEventType.tradeExecuted;
      case "LOAN_UPDATED":
        return WsEventType.loanUpdated;
      case "TURN_ADVANCED":
        return WsEventType.turnAdvanced;
      case "CYCLE_SHIFTED":
        return WsEventType.cycleShifted;
      case "WORLD_EVENT_TRIGGERED":
        return WsEventType.worldEventTriggered;
      case "WS_CONNECT":
        return WsEventType.connect;
      case "WS_DISCONNECT":
        return WsEventType.disconnect;
      case "SYNC_STATE":
      default:
        return WsEventType.syncState;
    }
  }
}

class WsMessage {
  final WsEventType type;
  final String roomId;
  final String senderId;
  final Map<String, dynamic> payload;
  final DateTime timestamp;

  WsMessage({
    required this.type,
    required this.roomId,
    required this.senderId,
    required this.payload,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        "type": type.code,
        "roomId": roomId,
        "senderId": senderId,
        "payload": payload,
        "timestamp": timestamp.toIso8601String(),
      };

  factory WsMessage.fromJson(Map<String, dynamic> json) {
    return WsMessage(
      type: WsEventType.fromCode(json['type']?.toString() ?? 'SYNC_STATE'),
      roomId: json['roomId']?.toString() ?? 'default_room',
      senderId: json['senderId']?.toString() ?? 'system',
      payload: Map<String, dynamic>.from(json['payload'] ?? {}),
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
