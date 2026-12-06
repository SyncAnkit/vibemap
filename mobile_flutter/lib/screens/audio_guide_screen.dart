import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/travel_models.dart';
import '../services/api_client.dart';
import '../services/audio_tour_service.dart';
import '../services/location_geofence_service.dart';
import '../widgets/location_disclosure_dialog.dart';
import '../widgets/report_ai_button.dart';

class AudioGuideScreen extends StatefulWidget {
  final List<WaypointModel> activeWaypoints;
  const AudioGuideScreen({super.key, required this.activeWaypoints});

  @override
  State<AudioGuideScreen> createState() => _AudioGuideScreenState();
}

class _AudioGuideScreenState extends State<AudioGuideScreen> {
  final _api = ApiClient();
  final _audio = AudioTourService();
  final _geofence = LocationGeofenceService();
  final _qaCtrl = TextEditingController();

  bool _tourRunning = false;
  bool _isPlaying = false;
  bool _loadingStory = false;
  bool _asking = false;
  String _gpsStatus = 'GPS Idle • Battery Saver';
  AudioStoryModel? _currentStory;
  String? _qaAnswer;

  @override
  void initState() {
    super.initState();
    _audio.init();
  }

  @override
  void dispose() {
    _geofence.stopTourMonitoring();
    _audio.stop();
    _qaCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleTour() async {
    if (_tourRunning) {
      _geofence.stopTourMonitoring();
      await _audio.stop();
      setState(() {
        _tourRunning = false;
        _isPlaying = false;
        _gpsStatus = 'Tour Stopped • GPS Released';
      });
      return;
    }

    // Play Store mandatory prominent disclosure before background location
    final accepted = await LocationDisclosureDialog.show(context);
    if (!accepted) return;

    setState(() => _tourRunning = true);
    _geofence.startTourMonitoring(
      waypoints: widget.activeWaypoints,
      onEnterGeofence: (wp) => _playLandmarkStory(wp.placeId, wp.name, wp.lat, wp.lng),
      onStatusChanged: (s) {
        if (mounted) setState(() => _gpsStatus = s);
      },
    );
  }

  Future<void> _playLandmarkStory(String id, String name, double lat, double lng) async {
    setState(() => _loadingStory = true);
    try {
      final story = await _api.fetchAudioStory(
        placeId: id,
        landmarkName: name,
        lat: lat,
        lng: lng,
      );
      setState(() {
        _currentStory = story;
        _isPlaying = true;
      });
      await _audio.speak(story.storyText);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _loadingStory = false);
    }
  }

  Future<void> _togglePlayPause() async {
    if (_currentStory == null) return;
    if (_isPlaying) {
      await _audio.stop();
      setState(() => _isPlaying = false);
    } else {
      setState(() => _isPlaying = true);
      await _audio.speak(_currentStory!.storyText);
    }
  }

  Future<void> _askQuestion() async {
    if (_qaCtrl.text.trim().isEmpty) return;
    setState(() => _asking = true);
    try {
      await _audio.stop();
      setState(() => _isPlaying = false);
      final ans = await _api.stopAndAsk(
        landmarkName: _currentStory?.landmarkName ?? 'Red Fort (Lal Qila)',
        question: _qaCtrl.text.trim(),
      );
      setState(() => _qaAnswer = ans);
      _qaCtrl.clear();
      await _audio.speak(ans);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _asking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: [
        // Top Status & Hands-Free Geofence Toggle
        GlassPanel(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: (_tourRunning ? VibeTheme.accentEmerald : VibeTheme.accentCyan)
                      .withOpacity(0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _tourRunning ? Icons.sensors_rounded : Icons.headphones_rounded,
                  color: _tourRunning ? VibeTheme.accentEmerald : VibeTheme.accentCyan,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Geofenced Audio Tour',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _gpsStatus,
                      style: const TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: _toggleTour,
                style: FilledButton.styleFrom(
                  backgroundColor: _tourRunning ? Colors.redAccent : VibeTheme.accentCyan,
                  foregroundColor: _tourRunning ? Colors.white : Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  _tourRunning ? 'Stop' : 'Start',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Spotify-Style Now Playing Glass Card
        GlassPanel(
          padding: const EdgeInsets.all(18),
          borderRadius: 26,
          tint: const Color(0xFF0E172A),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cover Art Banner
              Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1D4ED8), Color(0xFF0F766E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _currentStory == null
                                ? 'READY TO EXPLORE'
                                : (_currentStory!.cacheHit ? 'CACHED • \$0 AI' : 'LIVE AI STORY'),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        if (_currentStory != null)
                          ReportAiButton(
                            contentType: 'audio_story',
                            referenceId: _currentStory!.placeId,
                          ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _currentStory?.landmarkName ?? 'No Landmark Playing',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        Text(
                          _currentStory != null
                              ? '${_currentStory!.vibeTag} • Hands-Free Narration'
                              : 'Walk near a stop or simulate one below',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Transcript preview
              if (_loadingStory)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_currentStory != null)
                Text(
                  _currentStory!.storyText,
                  style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.45),
                ),

              const SizedBox(height: 16),

              // Player Controls Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _playLandmarkStory(
                      'poi_red_fort',
                      'Red Fort (Lal Qila)',
                      28.6562,
                      77.2410,
                    ),
                    icon: const Icon(Icons.bolt_rounded, size: 16),
                    label: const Text('Demo: Red Fort', style: TextStyle(fontSize: 12)),
                  ),
                  GestureDetector(
                    onTap: _togglePlayPause,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: VibeTheme.accentCyan,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: VibeTheme.accentCyan.withOpacity(0.4),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: Icon(
                        _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.black,
                        size: 30,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        const Text(
          'STOP & ASK VOICE Q&A',
          style: TextStyle(fontSize: 11, letterSpacing: 1.2, color: Colors.white54),
        ),
        const SizedBox(height: 8),

        // Floating Glass Q&A Input
        GlassPanel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          borderRadius: 18,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _qaCtrl,
                  style: const TextStyle(fontSize: 13),
                  decoration: const InputDecoration(
                    hintText: 'Ask about this monument or nearby street food...',
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _askQuestion(),
                ),
              ),
              IconButton(
                onPressed: _asking ? null : _askQuestion,
                icon: _asking
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.mic_rounded, color: VibeTheme.accentCyan),
              ),
            ],
          ),
        ),

        if (_qaAnswer != null) ...[
          const SizedBox(height: 10),
          GlassPanel(
            padding: const EdgeInsets.all(14),
            borderRadius: 18,
            tint: const Color(0xFF102235),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.auto_awesome, color: VibeTheme.accentCyan, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _qaAnswer!,
                    style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}