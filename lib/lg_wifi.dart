import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Điều khiển TV LG webOS qua Wi-Fi (giao thức SSAP, WebSocket): điện thoại không cần đèn IR.
/// Chưa thử trên TV thật. Lần đầu TV hiện hộp thoại xin ghép đôi, chọn Đồng ý.
class LgWifi {
  LgWifi(this.host, {this.clientKey});

  final String host;
  String? clientKey; // TV cấp sau khi bấm Đồng ý, lưu lại để lần sau không hỏi nữa
  WebSocket? _ws, _ptr;
  int _n = 0;
  final _wait = <String, Completer<Map<String, dynamic>>>{};

  static const _permissions = [
    'LAUNCH', 'CONTROL_AUDIO', 'CONTROL_POWER', 'CONTROL_INPUT_TV', 'CONTROL_INPUT_JOYSTICK',
    'CONTROL_MOUSE_AND_KEYBOARD', 'CONTROL_INPUT_TEXT', 'READ_INPUT_DEVICE_LIST',
    'READ_NETWORK_STATE', 'READ_TV_CHANNEL_LIST', 'READ_INSTALLED_APPS',
  ];

  /// Thông điệp đăng ký. Chưa có khóa thì TV hiện hộp thoại ghép đôi.
  static String registerMessage(String? key) => jsonEncode({
        'type': 'register',
        'id': 'register_0',
        'payload': {
          'forcePairing': false,
          'pairingType': 'PROMPT',
          if (key != null) 'client-key': key,
          'manifest': {'manifestVersion': 1, 'appVersion': '1.0', 'permissions': _permissions},
        },
      });

  /// Trạng thái tắt tiếng từ audio/getStatus (webOS cũ trả `mute`, mới trả `volumeStatus.muteStatus`).
  static bool muteOf(Map<String, dynamic> p) {
    final v = p['mute'] ?? (p['volumeStatus'] as Map?)?['muteStatus'];
    return v == true;
  }

  /// Gói Wake-on-LAN: 6 byte 0xFF rồi địa chỉ MAC lặp 16 lần.
  static List<int> magicPacket(String mac) {
    final b = mac.split(RegExp('[:-]')).map((h) => int.parse(h, radix: 16)).toList();
    if (b.length != 6) throw const FormatException('MAC phải có 6 cặp ký tự, ví dụ AA:BB:CC:DD:EE:FF');
    return [...List.filled(6, 255), for (var i = 0; i < 16; i++) ...b];
  }

  static Future<void> wake(String mac) async {
    final s = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    s.broadcastEnabled = true;
    s.send(magicPacket(mac), InternetAddress('255.255.255.255'), 9);
    s.close();
  }

  // shortcut: bỏ qua kiểm tra chứng chỉ vì TV dùng chứng chỉ tự ký; chỉ dùng trong mạng nhà, nâng cấp khi cần an toàn hơn.
  static Future<WebSocket> _open(String url) => WebSocket
      .connect(url, customClient: HttpClient()..badCertificateCallback = (cert, host, port) => true)
      .timeout(const Duration(seconds: 3));

  bool get connected => _ws != null;

  Future<void> connect() async {
    Object? last;
    for (final url in ['wss://$host:3001', 'ws://$host:3000']) {
      try {
        _ws = await _open(url);
        break;
      } catch (e) {
        last = e;
      }
    }
    final ws = _ws;
    if (ws == null) throw 'không kết nối được tới $host ($last)';
    ws.listen(_onMsg, onDone: close, onError: (_) => close());
    final c = Completer<Map<String, dynamic>>();
    _wait['register_0'] = c;
    ws.add(registerMessage(clientKey));
    final p = await c.future.timeout(const Duration(seconds: 60),
        onTimeout: () => throw 'hết thời gian chờ, hãy bấm Đồng ý trên TV');
    clientKey = p['client-key'] as String? ?? clientKey;
  }

  void _onMsg(dynamic raw) {
    final m = jsonDecode(raw as String) as Map<String, dynamic>;
    final id = m['id'] as String?;
    final c = _wait[id];
    if (c == null) return;
    final p = (m['payload'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    if (m['type'] == 'error') {
      _wait.remove(id);
      c.completeError('${m['error'] ?? 'TV báo lỗi'}');
    } else if (id == 'register_0') {
      // 'response' là TV đang hiện hộp thoại xin ghép đôi: chờ tiếp tới 'registered'.
      if (m['type'] == 'registered') {
        _wait.remove(id);
        c.complete(p);
      }
    } else {
      _wait.remove(id);
      c.complete(p);
    }
  }

  Future<Map<String, dynamic>> request(String uri, [Map<String, dynamic>? payload]) {
    final id = 'r${_n++}';
    final c = Completer<Map<String, dynamic>>();
    _wait[id] = c;
    _ws!.add(jsonEncode({'type': 'request', 'id': id, 'uri': uri, if (payload != null) 'payload': payload}));
    return c.future.timeout(const Duration(seconds: 6)).whenComplete(() => _wait.remove(id));
  }

  /// Gửi một phím điều khiển (UP, DOWN, LEFT, RIGHT, ENTER, BACK, MENU...) qua ổ cắm con trỏ của TV.
  Future<void> button(String name) async {
    if (_ptr == null) {
      final p = await request('ssap://com.webos.service.networkinput/getPointerInputSocket');
      final ws = await _open(p['socketPath'] as String);
      ws.done.then((_) => _ptr = null);
      _ptr = ws;
    }
    _ptr!.add('type:button\nname:$name\n\n');
  }

  void close() {
    _ws?.close();
    _ptr?.close();
    _ws = _ptr = null;
    for (final c in _wait.values) {
      if (!c.isCompleted) c.completeError('TV đã ngắt kết nối');
    }
    _wait.clear();
  }
}
