import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../domain/service_coverage.dart';
import 'marketplace_tracking.dart';

class LocationOptions extends StatefulWidget {
  const LocationOptions({super.key});
  @override
  State<LocationOptions> createState() => _LocationOptionsState();
}

class _LocationOptionsState extends State<LocationOptions> {
  bool busy = false, failed = false;
  Future<void> locate() async {
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      final fix = await const MethodChannel('sabsudhrega/service_area')
          .invokeListMethod<double>('locate');
      final city = fix?.length == 2
          ? ServiceArea.nearbyCity(fix![0], fix[1])
          : null;
      if (!mounted) return;
      if (city != null) {
        Navigator.pop(context, city);
        return;
      }
    } on PlatformException {
      /* Manual selection remains available. */
    } on MissingPluginException {
      /* Other platforms. */
    }
    if (mounted) {
      setState(() {
        busy = false;
        failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext c) {
    String t(String en, String hi) => marketText(c, en, hi);
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.edit_location_alt_outlined),
          title: Text(
            t('Enter city, locality or PIN', 'शहर, इलाका या पिन लिखें'),
          ),
          onTap: () async {
            String value = '';
            final result = await showDialog<String>(
              context: c,
              builder: (d) => AlertDialog(
                scrollable: true,
                title: Text(t('Service location', 'सेवा स्थान')),
                content: TextField(
                  autofocus: true,
                  maxLength: 160,
                  onChanged: (v) => value = v,
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(d),
                    child: Text(MaterialLocalizations.of(d).cancelButtonLabel),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(d, value.trim()),
                    child: Text(t('Use location', 'स्थान चुनें')),
                  ),
                ],
              ),
            );
            if (result != null && result.isNotEmpty && c.mounted) {
              Navigator.pop(c, result);
            }
          },
        ),
        ListTile(
          enabled: !busy,
          leading: const Icon(Icons.my_location),
          title: Text(t('Use current location', 'वर्तमान स्थान चुनें')),
          subtitle: Text(
            busy
                ? t('Finding service city…', 'शहर खोज रहे हैं…')
                : failed
                ? t(
                    'Location unavailable or outside a supported city. Enter a location instead.',
                    'स्थान उपलब्ध नहीं या समर्थित शहर से बाहर है। स्थान दर्ज करें।',
                  )
                : t('One-time approximate location', 'एक बार अनुमानित स्थान'),
          ),
          onTap: busy ? null : locate,
        ),
      ],
    );
  }
}
