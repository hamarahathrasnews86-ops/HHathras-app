import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'wordpress_web_frame_stub.dart'
    if (dart.library.html) 'wordpress_web_frame_web.dart';

/// Shows a WordPress page in the app and makes embedded tables usable on phones.
class ResponsiveWordPressWebView extends StatefulWidget {
  const ResponsiveWordPressWebView({
    super.key,
    required this.url,
    this.backgroundColor,
  });

  final String url;
  final Color? backgroundColor;

  @override
  State<ResponsiveWordPressWebView> createState() =>
      _ResponsiveWordPressWebViewState();
}

class _ResponsiveWordPressWebViewState
    extends State<ResponsiveWordPressWebView> {
  WebViewController? _controller;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..enableZoom(true)
        ..setNavigationDelegate(
          NavigationDelegate(onPageFinished: (_) => _applyMobileTableStyles()),
        )
        ..loadRequest(Uri.parse(widget.url));
    }
  }

  Future<void> _applyMobileTableStyles() async {
    try {
      final backgroundCss = widget.backgroundColor == null
          ? ''
          : '#${widget.backgroundColor!.toARGB32().toRadixString(16).substring(2)}';
      await _controller?.runJavaScript('''
        (() => {
          let viewport = document.querySelector('meta[name="viewport"]');
          if (!viewport) {
            viewport = document.createElement('meta');
            viewport.name = 'viewport';
            document.head.appendChild(viewport);
          }
          viewport.content = 'width=device-width, initial-scale=1, maximum-scale=5';

          let style = document.getElementById('hh-mobile-table-style');
          if (!style) {
            style = document.createElement('style');
            style.id = 'hh-mobile-table-style';
            document.head.appendChild(style);
          }
          style.textContent = `
            html, body {
              width: 100% !important;
              min-height: 100% !important;
              height: auto !important;
              max-width: 100% !important;
              overflow-x: hidden !important;
              overflow-y: auto !important;
              -webkit-overflow-scrolling: touch !important;
              touch-action: pan-y !important;
              ${backgroundCss.isEmpty ? '' : 'background-color: $backgroundCss !important;'}
            }
            ${backgroundCss.isEmpty ? '' : 'body, #page, .site, #content, .site-content, .content-area, .site-main, article, .post { background-color: $backgroundCss !important; }'}
            *, *::before, *::after { box-sizing: border-box; }
            img, iframe, video { max-width: 100% !important; }
            .hh-table-scroll {
              display: block !important;
              width: 100% !important;
              max-width: 100% !important;
              overflow-x: auto !important;
              -webkit-overflow-scrolling: touch;
              margin: 10px 0 18px;
            }
            .hh-table-scroll table {
              width: 100% !important;
              min-width: 560px !important;
              border-collapse: collapse !important;
              table-layout: auto !important;
            }
            .hh-table-scroll th, .hh-table-scroll td {
              white-space: normal !important;
              overflow-wrap: anywhere !important;
              word-break: break-word !important;
              padding: 8px 6px !important;
              font-size: 13px !important;
              line-height: 1.45 !important;
            }
          `;

          document.querySelectorAll('table').forEach((table) => {
            if (table.parentElement && table.parentElement.classList.contains('hh-table-scroll')) return;
            const wrapper = document.createElement('div');
            wrapper.className = 'hh-table-scroll';
            table.parentNode.insertBefore(wrapper, table);
            wrapper.appendChild(table);
          });
        })();
      ''');
    } catch (_) {
      // Some sites block injected JavaScript; the page remains usable normally.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return WordPressWebFrame(url: widget.url);
    return WebViewWidget(
      controller: _controller!,
      gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
        Factory<VerticalDragGestureRecognizer>(
          () => VerticalDragGestureRecognizer(),
        ),
      },
    );
  }
}
