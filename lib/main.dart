import 'dart:io';
import 'package:flutter/material.dart';

void main() => runApp(MaterialApp(debugShowCheckedModeBanner: false, home: Home()));

class Home extends StatefulWidget {
  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String status = 'كتب IP ديال TV Box وورك اتصل';
  final ipCtrl = TextEditingController();
  Socket? socket;

  void doConnect() async {
    try {
      socket = await Socket.connect(ipCtrl.text.trim(), 6466, timeout: Duration(seconds: 5));
      setState(() => status = 'متصل - دابا ورك على الأزرار');
    } catch (e) {
      setState(() => status = 'ما تصايبش، تأكد من IP');
    }
  }

  void send(String key) {
    try { socket?.writeln('KEY:$key'); } catch (_) {}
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
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          ElevatedButton(onPressed: () => send('VOLUME_UP'), child: Text('زيد +')),
          SizedBox(width: 8),
          ElevatedButton(onPressed: () => send('VOLUME_DOWN'), child: Text('نقص -')),
          SizedBox(width: 8),
          ElevatedButton(onPressed: () => send('ENTER'), child: Text('OK')),
        ]),
      ])),
    );
  }
}
