import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class Yellow_Pages2 extends StatefulWidget {
  const Yellow_Pages2({super.key});

  @override
  State<Yellow_Pages2> createState() => _Yellow_Pages2State();
}

class _Yellow_Pages2State extends State<Yellow_Pages2> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..enableZoom(false)
      ..loadRequest(Uri.parse('https://hamarahathras.com/hathras-391487-2/'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Scrollbar(
        thumbVisibility: true,
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          primary: true,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            primary: true,
            child: SizedBox(
              width: MediaQuery.of(context).size.width, // Wider than screen for horizontal scroll
              height: MediaQuery.of(context).size.height, // Adjust height as needed
              child: WebViewWidget(
                controller: _controller,
                gestureRecognizers: {
                  Factory<VerticalDragGestureRecognizer>(() => VerticalDragGestureRecognizer()),
                  Factory<HorizontalDragGestureRecognizer>(() => HorizontalDragGestureRecognizer()),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
