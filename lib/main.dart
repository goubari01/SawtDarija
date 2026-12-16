import 'dart:io';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

void main() => runApp(MaterialApp(debugShowCheckedModeBanner: false, home: Home()));

class Home extends StatefulWidget {
  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String status = 'ورك على بحث تلقائي ولا كتب IP';
  final ipCtrl = TextEditingController();
  Socket? socket;
  final stt = SpeechToText();
  bool listening = false;

  void send(String key) {
    try {
      socket?.writeln('KEY:$key');
      setState(() => status = 'صيفطت: $key');
    } catch (_) {}
  }

  void autoScan() async {
    setState(() => status = 'كنقلب على TV Box...');
    for (int i = 1; i < 255; i++) {
      String ip = '192.168.1.$i';
      try {
        Socket s = await Socket.connect(ip, 6466, timeout: Duration(milliseconds: 200));
        socket = s;
        ipCtrl.text = ip;
        setState(() => status = 'لقيتو! متصل بـ $ip');
        return;
      } catch (_) {}
    }
    setState(() => status = 'ما لقيتش، كتب IP يدويا');
  }

  void connectManual() async {
    try {
      socket = await Socket.connect(ipCtrl.text.trim(), 6466, timeout: Duration(seconds: 5));
      setState(() => status = 'متصل بـ ${ipCtrl.text}');
    } catch (e) {
      setState(() => status = 'ما تصايبش، تأكد من IP');
    }
  }

  void voice() async {
    bool ok = await stt.initialize();
    if (!ok) {
      setState(() => status = 'الميكروفون ما خدامش');
      return;
    }
    setState(() {
      listening = true;
      status = 'كنسمعك... قول: زيد الصوت';
    });
    stt.listen(
      localeId: 'ar_MA',
      listenFor: Duration(seconds: 6),
      onResult: (r) {
        String t = r.recognizedWords.toLowerCase();
        if (t.contains('زيد')) {
          send('VOLUME_UP');
        } else if (t.contains('نقص')) {
          send('VOLUME_DOWN');
        } else if (t.contains('طفي') || t.contains('شعل')) {
          send('POWER');
        } else if (t.contains('رجع')) {
          send('BACK');
        } else if (t.contains('اوكي')) {
          send('ENTER');
        } else if (t.contains('سكت')) {
          send('MUTE');
        }
        setState(() {
          listening = false;
          status = 'سمعتك: $t';
        });
      },
    );
  }

  Widget btn(String label, String key) {
    return ElevatedButton(
      onPressed: () => send(key),
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('SawtDarija'),
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text(status, style: Text
