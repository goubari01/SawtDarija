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

void main() => runApp(MaterialApp(debugShowCheckedModeBanner: false, home: Home()));

class Home extends StatefulWidget {
  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String status = 'قلب على TV Box...';
  List<TvMdnsDevice> devices = [];
  final stt = SpeechToText();
  @override
  void initState() {
    super.initState();
    TvService.discover().listen((d) {
      if (!devices.any((e) => e.host == d.host)) {
        setState(() { devices.add(d); status = 'لقيت ${devices.length} جهاز'; });
      }
    });
  }
  void doPair(TvMdnsDevice d) async {
    final codeCtrl = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('كتب الكود اللي في التلفازة'),
        content: TextField(controller: codeCtrl, keyboardType: TextInputType.number),
        actions: [TextButton(onPressed: () => Navigator.pop(c, codeCtrl.text), child: Text('OK'))],
      ),
    );
    if (code == null || code.isEmpty) return;
    setState(() => status = 'كنتصل...');
    final fp = await TvService.pair(d.host, code);
    setState(() => status = fp != null ? 'متصل - قول: زيد الصوت' : 'الكود غالط، عاود');
  }
  void voice() async {
    bool ok = await stt.initialize(localeId: 'ar_MA');
    if (!ok) return;
    stt.listen(
      localeId: 'ar_MA',
      partialResults: true,
      pauseFor: Duration(milliseconds: 800),
      listenFor: Duration(seconds: 6),
      onResult: (r) {
        final t = r.recognizedWords.toLowerCase();
        for (var k in darijaCommands.keys) {
          if (t.contains(k)) {
            TvService.send(darijaCommands[k]!);
            setState(() => status = 'سمعتك: $t');
            break;
          }
        }
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text('SawtDarija - سريع'), backgroundColor: Colors.amber, foregroundColor: Colors.black),
      body: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: Text(status, style: TextStyle(color: Colors.white, fontSize: 18), textAlign: TextAlign.center)),
        Expanded(child: ListView.builder(
          itemCount: devices.length,
          itemBuilder: (c, i) => Card(color: Colors.grey[900], child: ListTile(title: Text(devices[i].name, style: TextStyle(color: Colors.white)), subtitle: Text(devices[i].host, style: TextStyle(color: Colors.grey)), onTap: () => doPair(devices[i]))),
        )),
        ElevatedButton(onPressed: voice, style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16)), child: Text('هضر بالدارجة', style: TextStyle(fontSize: 22, color: Colors.black))),
        SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          ElevatedButton(onPressed: () => TvService.send('VOLUME_UP'), child: Text('زيد +')),
          SizedBox(width: 8),
          ElevatedButton(onPressed: () => TvService.send('VOLUME_DOWN'), child: Text('نقص -')),
          SizedBox(width: 8),
          ElevatedButton(onPressed: () => TvService.send('ENTER'), child: Text('OK')),
        ]),
        SizedBox(height: 20),
      ]),
    );
  }
}
