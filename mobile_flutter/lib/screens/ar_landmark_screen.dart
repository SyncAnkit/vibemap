import 'package:flutter/material.dart';
import '../core/theme.dart';

class ArLandmarkScreen extends StatefulWidget {
  final bool isActiveTab;
  const ArLandmarkScreen({super.key, required this.isActiveTab});

  @override
  State<ArLandmarkScreen> createState() => _ArLandmarkScreenState();
}

class _ArLandmarkScreenState extends State<ArLandmarkScreen> {
  double _headingDeg = 45.0;
  bool _scanning = false;

  final _landmarks = [
    {
      'name': 'Red Fort (Lal Qila)',
      'distance_m': 320,
      'bearing_deg': 42,
      'fact': '17th-century Mughal fortress built by Emperor Shah Jahan.',
      'vibe': 'Heritage',
    },
    {
      'name': 'Jama Masjid',
      'distance_m': 680,
      'bearing_deg': 125,
      'fact': 'One of India\'s largest mosques with panoramic minaret views.',
      'vibe': 'Architecture',
    },
    {
      'name': 'Chandni Chowk Spice Lane',
      'distance_m': 450,
      'bearing_deg': 290,
      'fact': 'Historic bazaar famous for street chai, parathas, and spices.',
      'vibe': 'Street Food',
    },
  ];

  Future _scanNearby() async {
    setState(() => _scanning = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      setState(() => _scanning = false);
    }
  }

  String _compassLabel(double deg) {
    if (deg >= 337.5 || deg < 22.5) return 'N';
    if (deg < 67.5) return 'NE';
    if (deg < 112.5) return 'E';
    if (deg < 157.5) return 'SE';
    if (deg < 202.5) return 'S';
    if (deg < 247.5) return 'SW';
    if (deg < 292.5) return 'W';
    return 'NW';
  }

  bool _isInView(num bearing) {
    final diff = ((bearing - _headingDeg + 540) % 360) - 180;
    return diff.abs() <= 55;
  }

  @override
  Widget build(BuildContext context) {
    final visible = _landmarks
        .where((l) => _isInView((l['bearing_deg'] ?? 0) as num))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Container(
            height: 360,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0C1629), Color(0xFF070A12)],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Stack(
              children: [
                Center(
                  child: Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: VibeTheme.accentCyan.withValues(alpha: 0.28),
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.center_focus_weak_rounded,
                        size: 46,
                        color: VibeTheme.accentCyan.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 14,
                  left: 14,
                  right: 14,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GlassPanel(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        borderRadius: 20,
                        child: Row(
                          children: [
                            const Icon(Icons.explore_rounded, size: 15, color: VibeTheme.accentCyan),
                            const SizedBox(width: 6),
                            Text(
                              '${_headingDeg.round()}° ${_compassLabel(_headingDeg)}',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      GlassPanel(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        borderRadius: 20,
                        child: Text(
                          widget.isActiveTab ? 'AR LENS READY' : 'STANDBY',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: VibeTheme.accentEmerald,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 14,
                  child: visible.isNotEmpty
                      ? GlassPanel(
                          padding: const EdgeInsets.all(14),
                          borderRadius: 20,
                          tint: const Color(0xFF0B1F33),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: VibeTheme.accentCyan.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.location_on_rounded, color: VibeTheme.accentCyan),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${visible.first['name']}',
                                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${visible.first['distance_m']}m away • ${visible.first['vibe']}',
                                      style: const TextStyle(color: VibeTheme.accentCyan, fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${visible.first['fact']}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      : const GlassPanel(
                          padding: EdgeInsets.all(14),
                          borderRadius: 20,
                          child: Text(
                            'AR Camera Viewfinder Active\nPan heading slider below to lock onto nearby monuments',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        GlassPanel(
          padding: const EdgeInsets.all(14),
          borderRadius: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'SIMULATE COMPASS HEADING',
                    style: TextStyle(fontSize: 11, letterSpacing: 1.1, color: Colors.white54),
                  ),
                  FilledButton(
                    onPressed: _scanning ? null : _scanNearby,
                    style: FilledButton.styleFrom(
                      backgroundColor: VibeTheme.accentCyan,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      _scanning ? 'Scanning...' : 'Scan Skyline',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                    ),
                  ),
                ],
              ),
              Slider(
                value: _headingDeg,
                min: 0,
                max: 359,
                activeColor: VibeTheme.accentCyan,
                onChanged: (v) => setState(() => _headingDeg = v),
              ),
            ],
          ),
        ),
      ],
    );
  }
}