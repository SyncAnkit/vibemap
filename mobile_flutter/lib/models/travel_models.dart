class WaypointModel {
  final String placeId;
  final String name;
  final double lat;
  final double lng;
  final int estimatedMins;
  final String vibeMatch;
  final String description;
  final int geofenceRadiusM;

  WaypointModel({
    required this.placeId,
    required this.name,
    required this.lat,
    required this.lng,
    required this.estimatedMins,
    required this.vibeMatch,
    required this.description,
    required this.geofenceRadiusM,
  });

  factory WaypointModel.fromJson(Map<String, dynamic> j) => WaypointModel(
        placeId: j['place_id'],
        name: j['name'],
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        estimatedMins: j['estimated_mins'],
        vibeMatch: j['vibe_match'],
        description: j['description'],
        geofenceRadiusM: j['geofence_radius_m'] ?? 100,
      );
}

class ItineraryModel {
  final String itineraryId;
  final String city;
  final int totalDurationMins;
  final String summary;
  final List<WaypointModel> waypoints;
  final String offlinePackId;
  final double offlineSizeMb;

  ItineraryModel({
    required this.itineraryId,
    required this.city,
    required this.totalDurationMins,
    required this.summary,
    required this.waypoints,
    required this.offlinePackId,
    required this.offlineSizeMb,
  });

  factory ItineraryModel.fromJson(Map<String, dynamic> j) => ItineraryModel(
        itineraryId: j['itinerary_id'],
        city: j['city'],
        totalDurationMins: j['total_duration_mins'],
        summary: j['summary'],
        waypoints: (j['waypoints'] as List)
            .map((e) => WaypointModel.fromJson(e))
            .toList(),
        offlinePackId: j['offline_pack']['pack_id'],
        offlineSizeMb: (j['offline_pack']['estimated_size_mb'] as num).toDouble(),
      );
}

class AudioStoryModel {
  final String placeId;
  final String landmarkName;
  final String vibeTag;
  final String storyText;
  final String audioUrl;
  final bool cacheHit;

  AudioStoryModel({
    required this.placeId,
    required this.landmarkName,
    required this.vibeTag,
    required this.storyText,
    required this.audioUrl,
    required this.cacheHit,
  });

  factory AudioStoryModel.fromJson(Map<String, dynamic> j) => AudioStoryModel(
        placeId: j['place_id'],
        landmarkName: j['landmark_name'],
        vibeTag: j['vibe_tag'],
        storyText: j['story_text'],
        audioUrl: j['audio_url'],
        cacheHit: j['cache_hit'],
      );
}

class ArPoiModel {
  final String placeId;
  final String name;
  final double distanceMeters;
  final double bearingDegrees;
  final String historicalYear;
  final String shortFact;
  final String archivalNote;

  ArPoiModel({
    required this.placeId,
    required this.name,
    required this.distanceMeters,
    required this.bearingDegrees,
    required this.historicalYear,
    required this.shortFact,
    required this.archivalNote,
  });

  factory ArPoiModel.fromJson(Map<String, dynamic> j) => ArPoiModel(
        placeId: j['place_id'],
        name: j['name'],
        distanceMeters: (j['distance_meters'] as num).toDouble(),
        bearingDegrees: (j['bearing_degrees'] as num).toDouble(),
        historicalYear: j['historical_year'],
        shortFact: j['short_fact'],
        archivalNote: j['archival_note'],
      );
}
