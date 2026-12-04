import 'package:url_launcher/url_launcher.dart';

/// Opens the phone's dialer with a number filled in (the user still taps
/// call). An interface so widget tests can record calls instead.
abstract interface class PhoneDialer {
  /// `false` when no app can handle the call (e.g. a tablet without phone).
  Future<bool> dial(String phone);
}

class UrlLauncherPhoneDialer implements PhoneDialer {
  const UrlLauncherPhoneDialer();

  @override
  Future<bool> dial(String phone) async {
    final number = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (number.isEmpty) return false;
    try {
      return await launchUrl(Uri(scheme: 'tel', path: number));
    } catch (_) {
      return false;
    }
  }
}
