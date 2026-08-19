// The destinations that leave the app: the legal PDFs the web serves out of
// /assets/clause/, and the social profiles.
//
// Web opens these with `window.open(..., "_blank")`; on mobile they hand off to
// the system browser.

import 'package:url_launcher/url_launcher.dart';

import '../config/env.dart';

abstract final class ExternalLinks {
  const ExternalLinks._();

  /// Clause PDFs are served from the same host as the API.
  static Uri _clause(String file) =>
      Uri.parse('${Env.apiBaseUrl}/assets/clause/$file');

  static Uri get termsAndConditions => _clause('terms-and-conditions.pdf');
  static Uri get privacyPolicy => _clause('privacy-policy.pdf');
  static Uri get sweepsRules => _clause('sweeps-rules.pdf');
  static Uri get responsibleGameplay =>
      _clause('responsible-social-gameplay.pdf');

  static final Uri facebook = Uri.parse('https://www.facebook.com/happymecasino');
  static final Uri instagram =
      Uri.parse('https://www.instagram.com/happymecasino');
  static final Uri discord = Uri.parse('https://discord.gg/happymecasino');

  /// Returns false when no handler could take the URL, so callers can tell the
  /// player instead of appearing to do nothing.
  static Future<bool> open(Uri url) async {
    try {
      return await launchUrl(url, mode: LaunchMode.externalApplication);
    } on Exception {
      return false;
    }
  }
}
