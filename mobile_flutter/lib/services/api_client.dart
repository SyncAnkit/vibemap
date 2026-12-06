import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/config.dart';
import '../models/travel_models.dart';

class ApiClient {
  final String baseUrl;
  ApiClient({this.baseUrl = AppConfig.apiBaseUrl});

  Future<ItineraryModel> generateItinerary({
    required String prompt,
    required String city,
    int durationMins = 240,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/v1/itinerary/generate'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'prompt': prompt,
        'city': city,
        'duration_mins': durationMins,
      }),
    );
    if (res.statusCode != 200) throw Exception('Itinerary error: ${res.body}');
    return ItineraryModel.fromJson(jsonDecode(res.body));
  }

  Future<Map<String, dynamic>> fetchCommuteAdvice({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/v1/commute/advice'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'origin_lat': originLat,
        'origin_lng': originLng,
        'dest_lat': destLat,
        'dest_lng': destLng,
      }),
    );
    if (res.statusCode != 200) throw Exception('Commute error: ${res.body}');
    return jsonDecode(res.body);
  }

  Future<void> postLiveAlert({
    required double lat,
    required double lng,
    required String alertType,
    required String description,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/v1/commute/alerts'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'lat': lat,
        'lng': lng,
        'alert_type': alertType,
        'description': description,
      }),
    );
    if (res.statusCode != 200) throw Exception('Alert error: ${res.body}');
  }

  Future<AudioStoryModel> fetchAudioStory({
    required String placeId,
    required String landmarkName,
    required double lat,
    required double lng,
    String vibeTag = 'History',
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/v1/audio-guide/story'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'place_id': placeId,
        'landmark_name': landmarkName,
        'lat': lat,
        'lng': lng,
        'vibe_tag': vibeTag,
      }),
    );
    if (res.statusCode != 200) throw Exception('Audio story error: ${res.body}');
    return AudioStoryModel.fromJson(jsonDecode(res.body));
  }

  Future<String> stopAndAsk({
    required String landmarkName,
    required String question,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/v1/audio-guide/stop-and-ask'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'landmark_name': landmarkName,
        'question': question,
      }),
    );
    if (res.statusCode != 200) throw Exception('Q&A error: ${res.body}');
    return jsonDecode(res.body)['answer'];
  }

  Future<List<ArPoiModel>> fetchNearbyArPois({
    required double lat,
    required double lng,
    required double heading,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/v1/ar/nearby?lat=$lat&lng=$lng&heading=$heading&radius_m=5000&fov_degrees=180',
    );
    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('AR error: ${res.body}');
    final data = jsonDecode(res.body);
    return (data['visible_pois'] as List)
        .map((e) => ArPoiModel.fromJson(e))
        .toList();
  }

  Future<void> reportAiInaccuracy({
    required String contentType,
    required String referenceId,
    required String reason,
  }) async {
    await http.post(
      Uri.parse('$baseUrl/api/v1/moderation/report'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'content_type': contentType,
        'reference_id': referenceId,
        'reason': reason,
      }),
    );
  }
}
