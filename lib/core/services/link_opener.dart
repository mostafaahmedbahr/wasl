import 'package:url_launcher/url_launcher.dart';

/// Opens a web page in the phone's browser. An interface so widget tests
/// can record the opened links instead.
abstract interface class LinkOpener {
  /// `false` when no app can open the link.
  Future<bool> open(Uri url);
}

class UrlLauncherLinkOpener implements LinkOpener {
  const UrlLauncherLinkOpener();

  @override
  Future<bool> open(Uri url) async {
    try {
      return await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
