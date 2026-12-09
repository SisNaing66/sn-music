import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'store.dart';

Uri youTubeSearch(String query) =>
    Uri.https('m.youtube.com', '/results', {'search_query': query});

/// A web view for the official YouTube mobile site.
WebViewController youTubeController(
  Uri start, {
  required void Function(int) onProgress,
  VoidCallback? onUrlChange,
}) {
  late final WebViewController controller;
  controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(Colors.black)
    // Pauses the app's own player when a video starts with sound.
    ..addJavaScriptChannel('SnMusic',
        onMessageReceived: (_) => player.pause())
    ..setNavigationDelegate(NavigationDelegate(
      onProgress: onProgress,
      onUrlChange: (_) => onUrlChange?.call(),
      onPageFinished: (_) => controller.runJavaScript(
          "if(!window.snHooked){window.snHooked=true;"
          "document.addEventListener('play',function(e){"
          "if(!e.target.muted)SnMusic.postMessage('play')},true)}"),
      // Links that try to open other apps are ignored.
      onNavigationRequest: (request) => request.url.startsWith('https://')
          ? NavigationDecision.navigate
          : NavigationDecision.prevent,
    ))
    ..loadRequest(start);
  return controller;
}

void pauseVideos(WebViewController? controller) => controller?.runJavaScript(
    "document.querySelectorAll('video').forEach(function(v){v.pause()})");

/// YouTube results opened from the Search tab.
class YouTubePage extends StatefulWidget {
  const YouTubePage(this.query, {super.key});
  final String query;
  @override
  State<YouTubePage> createState() => _YouTubePageState();
}

class _YouTubePageState extends State<YouTubePage> {
  late final WebViewController controller;
  int progress = 0;

  @override
  void initState() {
    super.initState();
    controller = youTubeController(youTubeSearch(widget.query),
        onProgress: (value) {
      if (mounted) setState(() => progress = value);
    });
  }

  @override
  void dispose() {
    // Stops the video when the page is closed.
    controller.loadRequest(Uri.parse('about:blank'));
    super.dispose();
  }

  /// Back goes through web pages first, then leaves.
  Future<void> back() async {
    final navigator = Navigator.of(context);
    if (await controller.canGoBack()) {
      await controller.goBack();
    } else if (mounted) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) back();
        },
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text('YouTube'),
          ),
          body: Column(children: [
            if (progress < 100) LinearProgressIndicator(value: progress / 100),
            Expanded(child: WebViewWidget(controller: controller)),
          ]),
        ),
      );
}
