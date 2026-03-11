class MediaSequester {
  /// Placeholder policy object.
  ///
  /// Production implementation should store evidence media in app-private
  /// directories and disable gallery indexing metadata.
  static String appPrivateHint(String fileName) {
    return 'private://lens_sequestered/$fileName';
  }
}
