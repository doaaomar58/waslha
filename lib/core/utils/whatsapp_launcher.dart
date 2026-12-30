import 'package:url_launcher/url_launcher.dart';

class WhatsappLauncher {
  static Future<bool> open({required String phone, required String message}) {
    var number = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (number.startsWith('00')) {
      number = number.substring(2);
    } else if (number.startsWith('0')) {
      number = '963${number.substring(1)}';
    }

    final url = Uri.parse(
      'https://wa.me/$number?text=${Uri.encodeComponent(message)}',
    );
    return launchUrl(url, mode: LaunchMode.externalApplication);
  }
}