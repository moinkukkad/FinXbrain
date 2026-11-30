import 'dart:convert';
import 'dart:math';
import 'dart:async';
import 'package:web_socket_channel/web_socket_channel.dart';

class TradingViewService {
  WebSocketChannel? _channel;
  final StreamController<Map<String, dynamic>> _streamController = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get priceStream => _streamController.stream;
  String _session = '';

  String _generateSession() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random();
    return 'qs_' + List.generate(12, (index) => chars[random.nextInt(chars.length)]).join('');
  }

  String _constructMessage(String func, List<dynamic> args) {
    final msg = jsonEncode({"m": func, "p": args});
    return "~m~${msg.length}~m~$msg";
  }

  void connect(List<String> symbols) {
    _session = _generateSession();

    try {
      // Connect to TradingView WebSocket
      _channel = WebSocketChannel.connect(
        Uri.parse('wss://data.tradingview.com/socket.io/websocket'),
      );

      _channel!.stream.listen(
        (message) {
          _handleMessage(message.toString());
        },
        onError: (error) {
          print('TradingView WS Error: $error');
        },
        onDone: () {
          print('TradingView WS Closed');
        },
      );

      // 1. Authenticate (as guest)
      _channel!.sink.add(_constructMessage("set_auth_token", ["unauthorized_user_token"]));
      
      // 2. Create quote session
      _channel!.sink.add(_constructMessage("quote_create_session", [_session]));
      
      // 3. Set requested fields
      _channel!.sink.add(_constructMessage("quote_set_fields", [
        _session, "ch", "chp", "lp", "short_name", "description"
      ]));
      
      // 4. Add symbols to listen to
      _channel!.sink.add(_constructMessage("quote_add_symbols", [_session, ...symbols]));

    } catch (e) {
      print('Failed to connect to TradingView: $e');
    }
  }

  void _handleMessage(String payload) {
    // TradingView wraps payloads like ~m~123~m~{...JSON...}
    // A single payload might contain multiple messages
    final regex = RegExp(r'~m~\d+~m~(\{.*\})');
    final matches = regex.allMatches(payload);
    
    for (final match in matches) {
      if (match.groupCount >= 1) {
        try {
          final jsonString = match.group(1)!;
          final data = jsonDecode(jsonString);
          
          if (data['m'] == 'qsd' && data['p'] != null) {
            final p = data['p'];
            if (p is List && p.length > 1) {
              final symbolData = p[1];
              if (symbolData['v'] != null) {
                final symbol = symbolData['n'] as String;
                final values = symbolData['v'];
                
                // Only broadcast if the message contains a last price update
                if (values['lp'] != null || values['ch'] != null || values['chp'] != null) {
                   _streamController.add({
                     'symbol': symbol,
                     'price': values['lp'],
                     'change': values['ch'],
                     'changePercent': values['chp'],
                     'name': values['short_name'] ?? values['description'] ?? symbol,
                   });
                }
              }
            }
          }
        } catch (e) {
          // Silent catch for parse errors
        }
      }
    }
    
    // TradingView sends heartbeat pings (~m~X~m~Y). We must respond to keep the connection alive.
    if (payload.contains('~h~')) {
       _channel?.sink.add(payload);
    }
  }

  void disconnect() {
    _channel?.sink.close();
    _streamController.close();
  }
}
