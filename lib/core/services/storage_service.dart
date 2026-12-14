/// Image upload boundary.
///
/// Real uploads need a Cloudflare Worker + storage bucket (Phase 5). Until then
/// this returns the bundled project-owned cover placeholder so the UI never falls
/// back to an unlicensed remote image.
class StorageService {
  static const String placeholderImage =
      'assets/images/placeholders/recipe-cover.jpg';

  Future<String> uploadImage(String localPath) async {
    await Future.delayed(const Duration(milliseconds: 600)); // Simulate upload
    return placeholderImage;
  }
}
