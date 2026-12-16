import 'dart:io';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

void main() {
  runApp(MaterialApp(debugShowCheckedModeBanner: false, home: Home()));
}

class Home extends StatefulWidget {
  @override
  State<Home> createState() => _H();
}

class _H extends State<Home> {
  String status = 'ورك بحث ولا كتب IP';
  var ipCtrl = TextEditingController();
  Socket? socket;
  var stt = SpeechToText();
  bool listening = false;

  void send(String k) {
    socket?.writeln('KEY:$k');
    setState(() { status = 'صيفطت: $k'; });
  }

  void connectManual() async {
    try {
      socket = await Socket.connect(ipCtrl.text.trim(), 6466, timeout: Duration(seconds: 5));
      setState(() { status = 'متصل'; });
    } catch (e) {
      setState(() { status = 'ما تصايبش'; });
    }
  }

  void autoScan() async {
    setState(() { status = 'كنقلب...'; });
    for (int i = 1; i < 255; i++) {
      try {
        var s = await Socket.connect('192.168.1.$i', 6466, timeout: Duration(milliseconds: 200));
        socket = s;
        setState(() { status = 'لقيتو 192.168.1.$i'; });
        return;
      } catch (_) {}
    }
    setState(() { status = 'ما لقيتش'; });
  }

  void voice() async {
    bool ok = await stt.initialize();
    if (!ok) return;
    setState(() { listening = true; });
    stt.listen(
      localeId: 'ar_MA',
      listenFor: Duration(seconds: 6),
      onResult: (r) {
        String t = r.recognizedWords.toLowerCase();
        if (t.contains('زيد')) send('VOLUME_UP');
        if (t.contains('نقص')) send('VOLUME_DOWN');
        if (t.contains('طفي')) send('POWER');
        if (t.contains('رجع')) send('BACK');
        if (t.contains('سكت')) send('MUTE');
        setState(() { listening = false; status = 'سمعتك: $t'; });
      },
    );
  }

  Widget b(String txt, String key) {
    return ElevatedButton(onPressed: () => send(key), child: Text(txt));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text('SawtDarija'), backgroundColor: Colors.amber),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Text(status, style: TextStyle(color: Colors.white), textAlign: TextAlign.center),
          SizedBox(height: 12),
          TextField(controller: ipCtrl, style: TextStyle(color: Colors.white), decoration: InputDecoration(hintText: '192.168.1.50', hintStyle: TextStyle(color: Colors.grey), border: OutlineInputBorder())),
          SizedBox(height: 8),
          ElevatedButton(onPressed: connectManual, child: Text('اتصل')),
          ElevatedButton(onPressed: autoScan, child: Text('بحث تلقائي')),
          SizedBox(height: 16),
          Center(child: GestureDetector(onTap: voice, child: CircleAvatar(radius: 45, backgroundColor: listening ? Colors.red : Colors.amber, child: Icon(Icons.mic, size: 50, color: Colors.black)))),
          Center(child: Text('ورك وهضر بالدارجة', style: TextStyle(color: Colors.white))),
          SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
            b('الفوق', 'DPAD_UP'),
            b('التحت', 'DPAD_DOWN'),
            b('اليسار', 'DPAD_LEFT'),
            b('اليمين', 'DPAD_RIGHT'),
            b('OK', 'ENTER'),
            b('طفي', 'POWER'),
            b('رجع', 'BACK'),
            b('Home', 'HOME'),
            b('سكت', 'MUTE'),
            b('زيد +', 'VOLUME_UP'),
            b('نقص -', 'VOLUME_DOWN'),
          ]),
        ],
      ),
    );
  }
}
