import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// The official YouTube mobile site, shown inside the app.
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
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (value) {
          if (mounted) setState(() => progress = value);
        },
        // Links that try to open other apps are ignored.
        onNavigationRequest: (request) =>
            request.url.startsWith('https://')
                ? NavigationDecision.navigate
                : NavigationDecision.prevent,
      ))
      ..loadRequest(Uri.https(
          'm.youtube.com', '/results', {'search_query': widget.query}));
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
