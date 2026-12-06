import 'package:flutter/material.dart';
import '../services/api_client.dart';

/// Mandatory Google Play AI-Generated Content Moderation action.
class ReportAiButton extends StatelessWidget {
  final String contentType;
  final String referenceId;

  const ReportAiButton({
    super.key,
    required this.contentType,
    required this.referenceId,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Report / Flag AI Inaccuracy',
      icon: const Icon(Icons.flag_outlined, size: 20),
      onPressed: () async {
        await ApiClient().reportAiInaccuracy(
          contentType: contentType,
          referenceId: referenceId,
          reason: 'User flagged potential AI inaccuracy',
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Thanks — AI content flagged for review.')),
          );
        }
      },
    );
  }
}
