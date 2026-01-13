import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late final WebViewController _controller;
  String totalFromJS = '';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'FlutterChannel',
        onMessageReceived: (JavaScriptMessage message) {
          setState(() {
            totalFromJS = message.message;
          });
        },
      )
      ..loadHtmlString(htmlContent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WebView 3')),
      body: Column(
        children: [
          Expanded(child: WebViewWidget(controller: _controller)),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: const Color(0xFFEFEFEF),
            child: Text('Received from JS: $totalFromJS'),
          ),
        ],
      ),
    );
  }
}

const String htmlContent = '''
<!DOCTYPE html>
<html>
  <head>
    <meta charset="utf-8" />
    <title>My Cart</title>
    <style>
      body { font-family: Arial, sans-serif; padding: 20px; }
      h1 { font-size: 28px; margin: 0 0 20px 0; }
      p { font-size: 24px; font-weight: bold; margin: 0 0 18px 0; }
      button { width: 100%; padding: 14px; font-size: 16px; border: none; border-radius: 10px; background: #E0E0E0; }
      button:active { opacity: 0.8; }
    </style>
  </head>
  <body>
    <h1>My Cart</h1>
    <p id="total">Total: \$120</p>
    <button onclick="sendTotalFlutter()">Send Total to Flutter</button>

    <script>
      function sendTotalFlutter() {
        var totalPrice = document.getElementById('total').innerText;
        FlutterChannel.postMessage(totalPrice);
      }
    </script>
  </body>
</html>
''';