import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:androidtv_direct/androidtv_direct.dart';

const Map<String, String> darijaCommands = {
  'زيد الصوت': 'VOLUME_UP',
  'زيد': 'VOLUME_UP',
  'نقص الصوت': 'VOLUME_DOWN',
  'نقص': 'VOLUME_DOWN',
  'طفي': 'POWER',
  'شعل': 'POWER',
  'رجع': 'BACK',
  'اوكي': 'ENTER',
  'الفوق': 'DPAD_UP',
  'التحت': 'DPAD_DOWN',
  'سكت': 'MUTE',
};

class TvService {
  static TvRemote? remote;
  static TvClientIdentity? identity;
  static String? fingerprint;
  static Stream<TvMdnsDevice> discover() => TvMdnsBrowser().discover();
  static Future<String?> pair(String host, String code) async {
    identity ??= await TvClientIdentity.generate();
    final pairing = await TvPairing.start(host, identity: identity!, clientName: 'SawtDarija');
    final ok = await pairing.submitCode(code);
    if (ok) {
      fingerprint = pairing.fingerprint;
      remote = await TvRemote.connect(host, identity: identity!, fingerprint: fingerprint);
      return fingerprint;
    }
    return null;
  }
  static void send(String keyName) {
    if (remote == null) return;
    remote!.sendKey(keyName);
  }
}
