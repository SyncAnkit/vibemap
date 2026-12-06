import 'package:flutter/material.dart';

/// Mandatory Google Play Store Prominent In-App Location Disclosure
/// displayed BEFORE invoking Android's system background location permission dialog.
class LocationDisclosureDialog extends StatelessWidget {
  const LocationDisclosureDialog({super.key});

  static Future<bool> show(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const LocationDisclosureDialog(),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.location_on, color: Color(0xFF38BDF8)),
          SizedBox(width: 8),
          Expanded(child: Text('Background Location Usage')),
        ],
      ),
      content: const Text(
        'This app collects location data to enable automatic audio tour narration '
        'and nearby landmark alerts even when the app is closed or not in use.\n\n'
        'You can pause or stop an active tour at any time from the persistent '
        'notification bar.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('No Thanks'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Accept'),
        ),
      ],
    );
  }
}

