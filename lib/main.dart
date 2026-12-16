import 'dart:io';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(MaterialApp(debugShowCheckedModeBanner: false, home: Home()));
}

class Home extends StatefulWidget {
  @override
  State<Home> createState() => _H();
}

class _H extends State<Home> {
  String status = 'ورك قلب في WiFi';
  String heard = 'هضر معايا... مثال: زيد الصوت';
  var ipCtrl = TextEditingController(text: '192.168.1.118');
  Socket? sock;
  bool connected = false;
  var stt = SpeechToText();
  bool listening = false;

  Future<void> autoScan() async {
    setState(() { status = 'كنقلب في WiFi...'; connected = false; });
    for (int i = 1; i < 255; i++) {
      String ip = '192.168.1.$i';
      try {
        var s = await Socket.connect(ip, 8888, timeout: Duration(milliseconds: 120));
        sock = s;
        ipCtrl.text = ip;
        setState(() { status = 'لقيتو! متصل مع $ip'; connected = true; });
        return;
      } catch (_) {}
    }
    setState(() { status = 'ما لقيتش TV، تأكد أن تطبيق TV محلول'; });
  }

  Future<void> connectManual() async {
    try {
      sock = await Socket.connect(ipCtrl.text.trim(), 8888, timeout: Duration(seconds: 2));
      setState(() { status = 'متصل مع ${ipCtrl.text}'; connected = true; });
    } catch (e) {
      setState(() { status = 'ما تصايبش، تأكد من IP'; connected = false; });
    }
  }

  void send(String cmd) {
    if (sock == null || !connected) {
      setState(() { status = 'اتصل أولا قبل ما تورك'; });
      return;
    }
    sock!.write(cmd);
    setState(() { status = 'صيفطت: $cmd'; });
  }

  // المساعد الصوتي
  void voice() async {
    var p = await Permission.microphone.request();
    if (!p.isGranted) {
      setState(() { heard = 'عطيني إذن الميكرو'; });
      return;
    }
    bool ok = await stt.initialize();
    if (!ok) {
      setState(() { heard = 'الميكرو ما خدامش'; });
      return;
    }
    setState(() { listening = true; heard = 'كنسمعك... هضر دابا'; });
    stt.listen(
      localeId: 'ar_MA',
      listenFor: Duration(seconds: 8),
      onResult: (r) {
        String t = r.recognizedWords.toLowerCase();
        setState(() { heard = 'سمعتك: $t'; });
        // أوامر الدارجة
        if (t.contains('زيد') || t.contains('علي')) send('VOL_UP');
        else if (t.contains('نقص') || t.contains('هبط')) send('VOL_DOWN');
        else if (t.contains('طفي') || t.contains('سد')) send('POWER');
        else if (t.contains('شعل') || t.contains('حل')) send('POWER');
        else if (t.contains('رجع') || t.contains('ورا')) send('BACK');
        else if (t.contains('سكت') || t.contains('حبس')) send('MUTE');
        else if (t.contains('الفوق') || t.contains('طلع')) send('UP');
        else if (t.contains('التحت') || t.contains('هبط لتحت')) send('DOWN');
        else if (t.contains('ليمن') || t.contains('يمين')) send('RIGHT');
        else if (t.contains('ليسر') || t.contains('يسار')) send('LEFT');
        else if (t.contains('اوكي') || t.contains('واخا') || t.contains('دخل')) send('OK');
        else if (t.contains('دار') || t.contains('home')) send('HOME');
        setState(() { listening = false; });
      },
    );
  }

  Widget b(String txt, String cmd) {
    return ElevatedButton(onPressed: () => send(cmd), child: Text(txt));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text('SawtDarija - مساعد صوتي'), backgroundColor: Colors.amber),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(color: connected ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
            child: Text(status, style: TextStyle(color: Colors.white), textAlign: TextAlign.center),
          ),
          SizedBox(height: 12),
          ElevatedButton(onPressed: autoScan, style: ElevatedButton.styleFrom(backgroundColor: Colors.amber), child: Text('قلب أوتوماتيك في WiFi', style: TextStyle(color: Colors.black))),
          SizedBox(height: 8),
          Row(children: [
            Expanded(child: TextField(controller: ipCtrl, style: TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'IP ديال TV', labelStyle: TextStyle(color: Colors.grey), border: OutlineInputBorder()))),
            SizedBox(width: 8),
            ElevatedButton(onPressed: connectManual, child: Text('اتصل')),
          ]),
          SizedBox(height: 20),
          // المساعد الصوتي - الميكروفون
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.grey[900], borderRadius: BorderRadius.circular(20), border: Border.all(color: listening ? Colors.red : Colors.amber, width: 2)),
            child: Column(children: [
              Text('المساعد الصوتي', style: TextStyle(color: Colors.amber, fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(heard, style: TextStyle(color: Colors.white), textAlign: TextAlign.center),
              SizedBox(height: 12),
              GestureDetector(
                onTap: voice,
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: listening ? Colors.red : Colors.amber,
                  child: Icon(listening ? Icons.hearing : Icons.mic, size: 60, color: Colors.black),
                ),
              ),
              SizedBox(height: 8),
              Text(listening ? 'كنسمعك...' : 'ورك على الميكرو وهضر', style: TextStyle(color: Colors.grey)),
              SizedBox(height: 10),
              Text('قول: زيد الصوت - نقص - طفي - رجع - الفوق - التحت - OK - سكت', style: TextStyle(color: Colors.grey[400], fontSize: 12), textAlign: TextAlign.center),
            ]),
          ),
          SizedBox(height: 16),
          Text('أزرار يدوية', style: TextStyle(color: Colors.white), textAlign: TextAlign.center),
          SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
            b('الفوق', 'UP'), b('التحت', 'DOWN'), b('اليسار', 'LEFT'), b('اليمين', 'RIGHT'),
            b('OK', 'OK'), b('طفي', 'POWER'), b('رجع', 'BACK'), b('Home', 'HOME'),
            b('سكت', 'MUTE'), b('زيد +', 'VOL_UP'), b('نقص -', 'VOL_DOWN'),
          ]),
        ],
      ),
    );
  }
}
