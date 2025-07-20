import 'package:image_picker/image_picker.dart';

class FilePicker {
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> pickVideo() async {
    final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
    return video;
  }
}