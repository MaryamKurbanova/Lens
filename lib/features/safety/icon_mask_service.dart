class IconMaskService {
  /// iOS/Android launcher icon masking requires platform channels.
  /// This service is a facade where native calls should be attached.
  Future<void> applyMask(String profile) async {
    // Example profiles: "Weather", "Calculator", "Growth Tracker".
    await Future<void>.delayed(const Duration(milliseconds: 120));
  }
}
