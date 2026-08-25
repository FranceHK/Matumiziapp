import 'package:flutter/material.dart';

import '../../../core/widgets/app_page.dart';

/// Simple in-app text page for Terms/Privacy/Source-code — no backend, kept
/// consistent with the app's offline-first, no-analytics behaviour.
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.title, required this.body});

  static const String termsRoutePath = '/settings/terms';
  static const String privacyRoutePath = '/settings/privacy';
  static const String sourceRoutePath = '/settings/source';

  final String title;
  final List<String> body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppPage(
      appBar: AppBar(title: Text(title)),
      children: [
        for (final paragraph in body) ...[
          Text(paragraph, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

const List<String> termsBody = [
  'App hii (Matumizi Leo) ni kwa ajili ya matumizi yako binafsi ya kufuatilia '
      'mapato na matumizi yako.',
  'Taarifa zote unazoweka — miamala, bajeti, akaunti za pesa — zinahifadhiwa '
      'ndani ya kifaa chako pekee. Wewe pekee ndiye unayehusika na usahihi wa '
      'taarifa unazoweka.',
  'Tunaweza kuboresha au kubadilisha vipengele vya app hii wakati wowote.',
];

const List<String> privacyBody = [
  'Hatukusanyi wala kuuza taarifa zako binafsi kwa mtu yeyote.',
  'Data zote (miamala, bajeti, wasifu wako) zinahifadhiwa kwenye hifadhidata '
      'ya ndani ya kifaa chako (offline-first) — hazitumwi kwenye seva yoyote '
      'ya nje.',
  'App hii haina huduma ya uchambuzi wa matumizi (analytics) inayofuatilia '
      'tabia zako.',
  'Ukifuta app kwenye kifaa chako, taarifa zote zinafutika pia.',
];

const List<String> sourceBody = [
  'Msimbo wa chanzo (source code) wa app hii bado haujachapishwa hadharani.',
  'Kiungo cha hazina (repository) kitaongezwa hapa endapo kitapatikana siku '
      'zijazo.',
];
