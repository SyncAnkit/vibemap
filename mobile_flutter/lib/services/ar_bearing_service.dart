class ArBearingService {
  /// Returns normalized horizontal screen offset [-1.0, 1.0] for a POI given compass heading.
  static double? computeHorizontalOffset({
    required double deviceHeading,
    required double poiBearing,
    double cameraHorizontalFov = 65.0,
  }) {
    double diff = (poiBearing - deviceHeading + 180.0) % 360.0 - 180.0;
    if (diff.abs() > cameraHorizontalFov / 2) return null;
    return diff / (cameraHorizontalFov / 2);
  }
}
