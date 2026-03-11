import 'package:image_picker/image_picker.dart';

class OcrEngine {
  final ImagePicker _picker = ImagePicker();

  Future<String> extractTextFromGallery() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return '';

    // Placeholder OCR output until ML OCR plugin is wired.
    return 'Screenshot selected: ${picked.name}\n[OCR text extraction placeholder]';
  }
}
