import 'dart:io';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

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
  static Socket? socket;
  static String ip = '';
  static Future<bool> connect(String host) async {
    try {
      ip = host;
      socket = await Socket.connect(host, 6466, timeout: Duration(seconds: 5));
      return true;
    } catch (e) { return false; }
  }
  static void send(String key) {
    if (socket == null) return;
    try { socket!.writeln('KEY:$key'); } catch (_) {}
  }
}

void main() => runApp(MaterialApp(debugShowCheckedModeBanner: false, home: Home()));

class Home extends StatefulWidget {
  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String status = 'كتب IP ديال TV Box وورك اتصل';
  final ipCtrl = TextEditingController();
  final stt = SpeechToText();
  bool connected = false;

  void doConnect() async {
    if (ipCtrl.text.isEmpty) return;
    setState(() => status = 'كنتصل...');
    final ok = await TvService.connect(ipCtrl.text.trim());
    setState(() { connected = ok; status = ok ? 'متصل - قول: زيد الصوت' : 'ما تصايبش، تأكد من IP'; });
  }

  void voice() async {
    bool ok = await stt.initialize(localeId: 'ar_MA');
    if (!ok) return;
    stt.listen(localeId: 'ar_MA', partialResults: true, pauseFor: Duration(milliseconds: 800), listenFor: Duration(seconds: 6),
      onResult: (r) {
        final t = r.recognizedWords.toLowerCase();
        for (var k in darijaCommands.keys) {
          if (t.contains(k)) { TvService.send(darijaCommands[k]!); setState(() => status = 'سمعتك: $t'); break; }
        }
      });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text('SawtDarija'), backgroundColor: Colors.amber, foregroundColor: Colors.black),
      body: Padding(padding: EdgeInsets.all(16), child: Column(children: [
        Text(status, style: TextStyle(color: Colors.white, fontSize: 18), textAlign: TextAlign.center),
        SizedBox(height: 16),
        TextField(controller: ipCtrl, style: TextStyle(color: Colors.white), decoration: InputDecoration(hintText: 'مثال: 192.168.1.50', hintStyle: TextStyle(color: Colors.grey), border: OutlineInputBorder())),
        SizedBox(height: 12),
        ElevatedButton(onPressed: doConnect, style: ElevatedButton.styleFrom(backgroundColor: Colors.amber), child: Text('اتصل', style: TextStyle(color: Colors.black))),
        SizedBox(height: 20),
        ElevatedButton(onPressed: voice, style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16)), child: Text('هضر بالدارجة', style: TextStyle(fontSize: 22, color: Colors.black))),
        SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          ElevatedButton(onPressed: () => TvService.send('VOLUME_UP'), child: Text('زيد +')),
          SizedBox(width: 8),
          ElevatedButton(onPressed: () => TvService.send('VOLUME_DOWN'), child: Text('نقص -')),
          SizedBox(width: 8),
          ElevatedButton(onPressed: () => TvService.send('ENTER'), child: Text('OK')),
        ]),
      ])),
    );
  }
}
