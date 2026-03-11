import 'package:url_launcher/url_launcher.dart';

class PanicRedirect {
  static final Uri _bananaBread = Uri.parse('https://www.google.com/search?q=banana+bread');

  static Future<void> launchDecoy() async {
    await launchUrl(_bananaBread, mode: LaunchMode.externalApplication);
  }
}
