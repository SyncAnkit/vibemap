import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../core/theme.dart';
import '../models/travel_models.dart';
import '../services/api_client.dart';
import '../widgets/report_ai_button.dart';

class ItineraryMapScreen extends StatefulWidget {
  final void Function(ItineraryModel itinerary) onItineraryCreated;
  const ItineraryMapScreen({super.key, required this.onItineraryCreated});

  @override
  State<ItineraryMapScreen> createState() => _ItineraryMapScreenState();
}

class _ItineraryMapScreenState extends State<ItineraryMapScreen> {
  final _promptCtrl = TextEditingController(
    text: '4 hours near Old Delhi, historic architecture & street chai, no crowded malls',
  );
  final _api = ApiClient();
  final _mapCtrl = MapController();

  ItineraryModel? _itinerary;
  bool _loading = false;
  bool _offlineCached = false;

  Future<void> _generate() async {
    setState(() => _loading = true);
    try {
      final result = await _api.generateItinerary(
        prompt: _promptCtrl.text.trim(),
        city: 'New Delhi',
      );
      setState(() {
        _itinerary = result;
        _offlineCached = false;
      });
      widget.onItineraryCreated(result);
      if (result.waypoints.isNotEmpty) {
        final first = result.waypoints.first;
        _mapCtrl.move(LatLng(first.lat, first.lng), 14.5);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final waypoints = _itinerary?.waypoints ?? [];
    final center = waypoints.isNotEmpty
        ? LatLng(waypoints.first.lat, waypoints.first.lng)
        : const LatLng(28.6562, 77.2410);
    final routePoints = waypoints.map((w) => LatLng(w.lat, w.lng)).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
      children: [
        // Hero Map with Floating Prompt Overlay
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                height: 310,
                child: FlutterMap(
                  mapController: _mapCtrl,
                  options: MapOptions(initialCenter: center, initialZoom: 14.0),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.baseankit.vibemap',
                    ),
                    if (routePoints.length >= 2)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: routePoints,
                            strokeWidth: 4.5,
                            color: VibeTheme.accentCyan,
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: waypoints.asMap().entries.map((entry) {
                        final idx = entry.key + 1;
                        final w = entry.value;
                        return Marker(
                          point: LatLng(w.lat, w.lng),
                          width: 38,
                          height: 38,
                          child: Container(
                            decoration: BoxDecoration(
                              color: VibeTheme.bgObsidian,
                              shape: BoxShape.circle,
                              border: Border.all(color: VibeTheme.accentCyan, width: 2.5),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '$idx',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            // Floating Glass Prompt Bar over bottom of map
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: GlassPanel(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                borderRadius: 18,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _promptCtrl,
                        style: const TextStyle(fontSize: 13),
                        maxLines: 1,
                        decoration: const InputDecoration(
                          hintText: 'What is your vibe today?',
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _loading ? null : _generate,
                      style: FilledButton.styleFrom(
                        backgroundColor: VibeTheme.accentCyan,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: _loading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                            )
                          : const Text('Go', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (_itinerary != null) ...[
          const SizedBox(height: 14),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${_itinerary!.city} • ${_itinerary!.totalDurationMins} min loop',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                    ),
                    ReportAiButton(
                      contentType: 'itinerary',
                      referenceId: _itinerary!.itineraryId,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(_itinerary!.summary, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => setState(() => _offlineCached = true),
                  icon: Icon(_offlineCached ? Icons.offline_pin : Icons.download_rounded, size: 18),
                  label: Text(
                    _offlineCached
                        ? 'Offline Pack Ready (${_itinerary!.offlineSizeMb} MB)'
                        : 'Save Offline Map (${_itinerary!.offlineSizeMb} MB)',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ..._itinerary!.waypoints.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final w = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GestureDetector(
                onTap: () => _mapCtrl.move(LatLng(w.lat, w.lng), 16.0),
                child: GlassPanel(
                  padding: const EdgeInsets.all(14),
                  borderRadius: 18,
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: VibeTheme.accentCyan.withOpacity(0.18),
                        foregroundColor: VibeTheme.accentCyan,
                        child: Text('$idx', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(w.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(
                              '${w.vibeMatch} • ${w.estimatedMins} mins',
                              style: const TextStyle(color: VibeTheme.accentCyan, fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Text(w.description, style: const TextStyle(color: Colors.white60, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}