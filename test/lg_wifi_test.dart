import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:test2/lg_wifi.dart';

void main() {
  test('registerMessage: có khóa thì gửi khóa, chưa có thì xin ghép đôi', () {
    final a = jsonDecode(LgWifi.registerMessage(null)) as Map;
    expect(a['type'], 'register');
    expect(a['payload']['pairingType'], 'PROMPT');
    expect(a['payload'].containsKey('client-key'), isFalse);
    expect(a['payload']['manifest']['permissions'], contains('CONTROL_AUDIO'));
    final b = jsonDecode(LgWifi.registerMessage('abc')) as Map;
    expect(b['payload']['client-key'], 'abc');
  });

  test('muteOf đọc được cả hai dạng trả lời của webOS', () {
    expect(LgWifi.muteOf({'mute': true}), isTrue);
    expect(LgWifi.muteOf({'volumeStatus': {'muteStatus': true}}), isTrue);
    expect(LgWifi.muteOf({'volumeStatus': {'muteStatus': false}}), isFalse);
    expect(LgWifi.muteOf({}), isFalse);
  });

  test('magicPacket dài 102 byte, MAC sai thì báo lỗi', () {
    final p = LgWifi.magicPacket('AA:BB:CC:DD:EE:FF');
    expect(p.length, 102);
    expect(p.take(6), everyElement(255));
    expect(p.sublist(6, 12), [0xAA, 0xBB, 0xCC, 0xDD, 0xEE, 0xFF]);
    expect(p.sublist(96), [0xAA, 0xBB, 0xCC, 0xDD, 0xEE, 0xFF]);
    expect(() => LgWifi.magicPacket('AA:BB'), throwsFormatException);
  });
}
