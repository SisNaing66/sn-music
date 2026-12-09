import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'l10n.dart';
import 'main.dart';
import 'youtube.dart';

/// The Online tab: a search box above the official YouTube site.
class OnlinePage extends StatefulWidget {
  const OnlinePage({super.key, required this.visible});
  final bool visible;
  @override
  State<OnlinePage> createState() => _OnlinePageState();
}

class _OnlinePageState extends State<OnlinePage> {
  /// Created on the first visit, so YouTube is not loaded before that.
  WebViewController? controller;
  int progress = 0;
  bool canGoBack = false;

  @override
  void initState() {
    super.initState();
    if (widget.visible) _create();
  }

  @override
  void didUpdateWidget(OnlinePage old) {
    super.didUpdateWidget(old);
    if (widget.visible && controller == null) _create();
    // A hidden video must not keep playing.
    if (!widget.visible && old.visible) pauseVideos(controller);
  }

  void _create() {
    controller = youTubeController(
      Uri.https('m.youtube.com', '/'),
      onProgress: (value) {
        if (mounted) setState(() => progress = value);
      },
      onUrlChange: () async {
        final value = await controller!.canGoBack();
        if (mounted) setState(() => canGoBack = value);
      },
    );
  }

  void search(String query) {
    if (query.trim().isEmpty) return;
    controller?.loadRequest(youTubeSearch(query.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final web = controller;
    if (web == null) return const SizedBox.shrink();
    return PopScope(
      canPop: !(widget.visible && canGoBack),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.visible) web.goBack();
      },
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            textInputAction: TextInputAction.search,
            onSubmitted: search,
            decoration: InputDecoration(
              filled: true,
              fillColor: surface,
              prefixIcon: const Icon(Icons.smart_display_rounded,
                  color: Colors.redAccent),
              hintText: tr('youtube'),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none),
            ),
          ),
        ),
        if (progress < 100) LinearProgressIndicator(value: progress / 100),
        Expanded(child: WebViewWidget(controller: web)),
      ]),
    );
  }
}
