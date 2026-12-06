import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/api_client.dart';

class CommuteWeatherScreen extends StatefulWidget {
  const CommuteWeatherScreen({super.key});

  @override
  State<CommuteWeatherScreen> createState() => _CommuteWeatherScreenState();
}

class _CommuteWeatherScreenState extends State<CommuteWeatherScreen> {
  final _api = ApiClient();
  Map<String, dynamic>? _data;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadAdvice();
  }

  Future<void> _loadAdvice() async {
    setState(() => _loading = true);
    try {
      final res = await _api.fetchCommuteAdvice(
        originLat: 28.6562,
        originLng: 77.2410,
        destLat: 28.6507,
        destLng: 77.2334,
      );
      setState(() => _data = res);
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _reportRoadAlert() async {
    await _api.postLiveAlert(
      lat: 28.6520,
      lng: 77.2340,
      alertType: 'waterlogging',
      description: 'Minor waterlogging near intersection.',
    );
    await _loadAdvice();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _data == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final weather = _data?['weather'];
    final options = (_data?['options'] as List?) ?? [];
    final alerts = (_data?['nearby_alerts'] as List?) ?? [];

    return RefreshIndicator(
      onRefresh: _loadAdvice,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          if (weather != null)
            GlassPanel(
              child: Row(
                children: [
                  const Icon(Icons.wb_cloudy_rounded, color: VibeTheme.accentCyan, size: 40),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${weather['temp_c']}°C • ${weather['condition']}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(weather['advisory'], style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          const Text('SMART MODES', style: TextStyle(fontSize: 11, letterSpacing: 1.2, color: Colors.white54)),
          const SizedBox(height: 8),
          ...options.map((o) {
            final rec = o['recommended'] == true;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassPanel(
                padding: const EdgeInsets.all(14),
                borderRadius: 18,
                tint: rec ? const Color(0xFF0E2926) : null,
                child: Row(
                  children: [
                    Icon(
                      rec ? Icons.verified_rounded : Icons.directions_rounded,
                      color: rec ? VibeTheme.accentEmerald : Colors.white54,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${o['mode'].toString().toUpperCase()} • ${o['eta_mins']} mins',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(o['reason'], style: const TextStyle(color: Colors.white60, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('LIVE ROAD ALERTS', style: TextStyle(fontSize: 11, letterSpacing: 1.2, color: Colors.white54)),
              TextButton.icon(
                onPressed: _reportRoadAlert,
                icon: const Icon(Icons.add_alert_rounded, size: 16),
                label: const Text('Report'),
              ),
            ],
          ),
          ...alerts.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassPanel(
                padding: const EdgeInsets.all(14),
                borderRadius: 18,
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.amber),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a['alert_type'].toString().toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          Text(a['description'], style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                    Chip(label: Text('▲ ${a['upvotes']}')),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
