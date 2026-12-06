import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/travel_models.dart';
import 'ar_landmark_screen.dart';
import 'audio_guide_screen.dart';
import 'commute_weather_screen.dart';
import 'itinerary_map_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;
  List<WaypointModel> _activeWaypoints = [];

  static const _tabs = [
    (icon: Icons.explore_rounded, label: 'Explore'),
    (icon: Icons.bolt_rounded, label: 'Commute'),
    (icon: Icons.headphones_rounded, label: 'Audio'),
    (icon: Icons.view_in_ar_rounded, label: 'AR'),
  ];

  @override
  Widget build(BuildContext context) {
    final screens = [
      ItineraryMapScreen(
        onItineraryCreated: (itin) => setState(() => _activeWaypoints = itin.waypoints),
      ),
      const CommuteWeatherScreen(),
      AudioGuideScreen(activeWaypoints: _activeWaypoints),
      ArLandmarkScreen(isActiveTab: _tabIndex == 3),
    ];

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // Ambient obsidian background with subtle cyan & violet glows
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.8, -0.9),
                radius: 1.4,
                colors: [Color(0xFF132038), VibeTheme.bgObsidian],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Minimalist VibeMap top bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [VibeTheme.accentCyan, VibeTheme.accentViolet],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.radar_rounded, size: 20, color: Colors.black),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'VibeMap',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const Spacer(),
                      GlassPanel(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        borderRadius: 20,
                        child: Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: VibeTheme.accentEmerald,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text('LIVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: IndexedStack(index: _tabIndex, children: screens),
                ),
              ],
            ),
          ),
          // Floating Glass Pill Navigation Dock
          Positioned(
            left: 18,
            right: 18,
            bottom: 18,
            child: GlassPanel(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              borderRadius: 30,
              blur: 24,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: _tabs.asMap().entries.map((entry) {
                  final i = entry.key;
                  final tab = entry.value;
                  final selected = _tabIndex == i;
                  return GestureDetector(
                    onTap: () => setState(() => _tabIndex = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: selected ? VibeTheme.accentCyan.withOpacity(0.18) : Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                        border: selected
                            ? Border.all(color: VibeTheme.accentCyan.withOpacity(0.45))
                            : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            tab.icon,
                            size: 20,
                            color: selected ? VibeTheme.accentCyan : Colors.white60,
                          ),
                          if (selected) ...[
                            const SizedBox(width: 6),
                            Text(
                              tab.label,
                              style: const TextStyle(
                                color: VibeTheme.accentCyan,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}