import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

int _frameCounter = 0;

class WordPressWebFrame extends StatefulWidget {
  const WordPressWebFrame({super.key, required this.url});

  final String url;

  @override
  State<WordPressWebFrame> createState() => _WordPressWebFrameState();
}

class _WordPressWebFrameState extends State<WordPressWebFrame> {
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _viewType = 'wordpress-category-frame-${_frameCounter++}';
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      return html.IFrameElement()
        ..src = widget.url
        ..title = 'WordPress category'
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.overflow = 'auto'
        ..setAttribute('loading', 'lazy')
        ..setAttribute('scrolling', 'yes');
    });
  }

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _viewType);
}
