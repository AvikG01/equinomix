import 'dart:async';
import 'package:alpha/api/api_models.dart';
import 'package:logging/logging.dart';

abstract class IGameWebSocketService {
  Stream<WsMessage> get eventStream;
  bool get isConnected;
  String? get currentRoomId;
  Future<void> connect(String roomId);
  void send(WsMessage message);
  void broadcastEvent(WsEventType type, Map<String, dynamic> payload);
  void disconnect();
}

class DecoupledWebSocketService implements IGameWebSocketService {
  final Logger _log = Logger("GameWebSocketService");
  final StreamController<WsMessage> _streamController =
      StreamController<WsMessage>.broadcast();

  bool _isConnected = false;
  String? _currentRoomId;
  Timer? _heartbeatTimer;

  @override
  Stream<WsMessage> get eventStream => _streamController.stream;

  @override
  bool get isConnected => _isConnected;

  @override
  String? get currentRoomId => _currentRoomId;

  @override
  Future<void> connect(String roomId) async {
    _log.info("Connecting to WebSocket channel: /ws/game/$roomId");
    await Future.delayed(const Duration(milliseconds: 100));

    _isConnected = true;
    _currentRoomId = roomId;

    final joinEvent = WsMessage(
      type: WsEventType.connect,
      roomId: roomId,
      senderId: "client_${DateTime.now().millisecondsSinceEpoch % 10000}",
      payload: {
        "status": "CONNECTED",
        "channel": "/ws/game/$roomId",
        "transport": "WebSocket/WSS (RFC 6455)",
      },
    );

    _streamController.add(joinEvent);

    // Heartbeat monitoring every 20 seconds
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 20), (timer) {
      if (_isConnected && _currentRoomId != null) {
        broadcastEvent(WsEventType.syncState, {
          "heartbeat": true,
          "timestamp": DateTime.now().toIso8601String(),
        });
      }
    });

    _log.info("Connected to WebSocket room: $roomId");
  }

  @override
  void send(WsMessage message) {
    if (!_isConnected) {
      _log.warning("Cannot send message: WebSocket is not connected.");
      return;
    }
    _log.info("Sending WS frame [${message.type.code}] to room: ${message.roomId}");
    _streamController.add(message);
  }

  @override
  void broadcastEvent(WsEventType type, Map<String, dynamic> payload) {
    if (!_isConnected && _currentRoomId == null) return;
    final message = WsMessage(
      type: type,
      roomId: _currentRoomId ?? "default_room",
      senderId: "system_broadcaster",
      payload: payload,
    );
    _streamController.add(message);
  }

  @override
  void disconnect() {
    _log.info("Disconnecting from WebSocket channel for room: $_currentRoomId");
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;

    if (_isConnected && _currentRoomId != null) {
      final leaveEvent = WsMessage(
        type: WsEventType.disconnect,
        roomId: _currentRoomId!,
        senderId: "client",
        payload: {"status": "DISCONNECTED"},
      );
      _streamController.add(leaveEvent);
    }

    _isConnected = false;
    _currentRoomId = null;
  }

  void dispose() {
    disconnect();
    _streamController.close();
  }
}
