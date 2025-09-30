// chat_screen.dart
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// ChatScreen: real-time chat via WebSocket
/// - chatWithUserId: id of the other participant (server room is keyed by that)
/// - friendName: display name
class ChatScreen extends StatefulWidget {
  final int chatWithUserId;
  final String friendName;

  const ChatScreen({
    super.key,
    required this.chatWithUserId,
    required this.friendName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _storage = const FlutterSecureStorage();
  final _textCtrl = TextEditingController();
  final _scrollController = ScrollController();

  // socket
  WebSocketChannel? _channel;
  StreamSubscription? _channelSub;

  // UI state
  final List<Map<String, dynamic>> _messages = []; // each: { "sender": "alice", "text": "hi", "ts": "..."}
  bool _connected = false;
  bool _connecting = false;
  bool _typing = false;
  int _reconnectAttempts = 0;
  Timer? _reconnectTimer;

  // simple backoff config
  static const int maxReconnectAttempts = 6;
  static const Duration baseReconnectDelay = Duration(seconds: 1);

  @override
  void initState() {
    super.initState();
    _openConnection();
  }

  @override
  void dispose() {
    _reconnectTimer?.cancel();
    _channelSub?.cancel();
    _channel?.sink.close(status.goingAway);
    _textCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<String?> _getToken() async {
    return await _storage.read(key: "access");
  }

  Uri _buildWsUri(String token) {
    // Use ws or wss depending on environment. For local dev usually ws.
    final scheme = kIsWeb ? (Uri.base.scheme == "https" ? "wss" : "ws") : "ws";
    // If your server runs on different host or uses port, change host/port accordingly.
    // Example local: ws://127.0.0.1:8000/ws/community/private/<user_id>/?token=<token>
    final host = "127.0.0.1:8000";
    return Uri(
      scheme: scheme,
      host: host.split(":")[0],
      port: int.parse(host.split(":")[1]),
      path: "/ws/community/private/${widget.chatWithUserId}/",
      queryParameters: {"token": token},
    );
  }

  void _openConnection() async {
    if (_connecting || _connected) return;
    _connecting = true;
    final token = await _getToken();
    if (token == null) {
      // not logged in
      setState(() {
        _connecting = false;
        _connected = false;
      });
      return;
    }

    try {
      final uri = _buildWsUri(token);
      // web_socket_channel supports web & io via the same API
      _channel = WebSocketChannel.connect(uri);
      _channelSub = _channel!.stream.listen(
        _onSocketData,
        onDone: _onSocketDone,
        onError: _onSocketError,
        cancelOnError: true,
      );

      setState(() {
        _connected = true;
        _connecting = false;
        _reconnectAttempts = 0;
      });
    } catch (e) {
      _connecting = false;
      _connected = false;
      _scheduleReconnect();
    }
  }

  void _onSocketData(dynamic raw) {
    // Expecting JSON messages from server
    try {
      final data = raw is String ? jsonDecode(raw) : raw;
      if (data is Map<String, dynamic>) {
        // server can send { type: "...", payload: {...} }
        final type = data["type"] ?? "message";
        if (type == "message") {
          final payload = data["payload"] ?? data;
          setState(() {
            _messages.insert(0, {
              "sender": payload["sender_username"] ?? payload["sender"] ?? "unknown",
              "text": payload["text"] ?? payload["message"] ?? "",
              "timestamp": payload["timestamp"] ?? DateTime.now().toIso8601String(),
            });
          });
          _scrollToBottom();
        } else if (type == "presence") {
          // handle presence updates (optional)
        } else {
          // unknown type -> ignore or log
        }
      }
    } catch (e) {
      // malformed message
      debugPrint("WS parse error: $e raw=$raw");
    }
  }

  void _onSocketDone() {
    debugPrint("WebSocket closed. will try reconnect.");
    setState(() {
      _connected = false;
      _channel = null;
    });
    _scheduleReconnect();
  }

  void _onSocketError(error) {
    debugPrint("WebSocket error: $error");
    setState(() {
      _connected = false;
      _channel = null;
    });
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_reconnectAttempts >= maxReconnectAttempts) {
      debugPrint("Max reconnect attempts reached.");
      return;
    }
    _reconnectAttempts++;
    final backoff = baseReconnectDelay * (_reconnectAttempts * 2);
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(backoff, () {
      debugPrint("Reconnecting attempt $_reconnectAttempts...");
      _openConnection();
    });
  }

  Future<void> _sendTextMessage(String text) async {
    if (text.trim().isEmpty) return;

    final localMsg = {
      "sender": "me",
      "text": text,
      "timestamp": DateTime.now().toIso8601String(),
      "local": true, // mark optimistic
    };

    setState(() => _messages.insert(0, localMsg));
    _scrollToBottom();

    final payload = jsonEncode({
      "type": "message",
      "message": text,
    });

    try {
      if (_connected && _channel != null) {
        _channel!.sink.add(payload);
      } else {
        // If not connected, optionally call fallback HTTP send (server has REST endpoint).
        // For now we will still keep optimistic message and schedule reconnect.
        _scheduleReconnect();
      }
    } catch (e) {
      debugPrint("Send failed: $e");
    }
  }

  void _scrollToBottom() {
    // small delay to ensure list updated
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Widget _buildMessageBubble(Map<String, dynamic> msg) {
    final isMe = msg["sender"] == "me" || msg["sender"] == "current_user";
    final text = msg["text"] ?? "";
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe ? Colors.blue.shade300 : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 6),
            bottomRight: Radius.circular(isMe ? 6 : 16),
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6),
          ],
        ),
        child: Text(
          text,
          style: TextStyle(color: isMe ? Colors.white : Colors.black87, fontSize: 15),
        ),
      ),
    );
  }

  // UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade50,
      appBar: AppBar(
        title: Text("👶 Chat • ${widget.friendName}"),
        backgroundColor: Colors.pink.shade300,
        actions: [
          if (!_connected)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _openConnection,
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // connection status
          Container(
            width: double.infinity,
            color: _connected ? Colors.green.shade50 : Colors.red.shade50,
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            child: Row(
              children: [
                Icon(_connected ? Icons.check_circle : Icons.signal_cellular_connected_no_internet_4_bar,
                    size: 16, color: _connected ? Colors.green : Colors.red),
                const SizedBox(width: 8),
                Text(
                  _connected ? "Connected (real-time)" : (_connecting ? "Connecting..." : "Disconnected"),
                  style: TextStyle(color: _connected ? Colors.green.shade700 : Colors.red.shade700),
                ),
              ],
            ),
          ),

          // messages
          Expanded(
            child: _messages.isEmpty
                ? const Center(child: Text("No messages yet 🍼 Say hi!"))
                : ListView.builder(
                    controller: _scrollController,
                    reverse: true,
                    itemCount: _messages.length,
                    itemBuilder: (ctx, idx) => _buildMessageBubble(_messages[idx]),
                  ),
          ),

          // composer
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              color: Colors.white,
              child: Row(
                children: [
                  // optional attachments / emoji
                  IconButton(
                    icon: const Text("🍼", style: TextStyle(fontSize: 22)),
                    onPressed: () {
                      // optionally insert emoji
                      final cur = _textCtrl.text;
                      _textCtrl.text = "$cur 🍼";
                      _textCtrl.selection = TextSelection.fromPosition(TextPosition(offset: _textCtrl.text.length));
                    },
                  ),

                  // input
                  Expanded(
                    child: TextField(
                      controller: _textCtrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (v) {
                        _sendAndClear();
                      },
                      decoration: InputDecoration(
                        hintText: "Type a message...",
                        filled: true,
                        fillColor: Colors.blue.shade50,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // send
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(12),
                      backgroundColor: Colors.pink.shade300,
                    ),
                    onPressed: _sendAndClear,
                    child: const Icon(Icons.send, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _sendAndClear() {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;
    _textCtrl.clear();
    _sendTextMessage(text);
  }
}
