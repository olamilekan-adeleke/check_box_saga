import 'package:image_picker/image_picker.dart';

class FilePicker {
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> pickVideo() async {
    return await _picker.pickVideo(source: ImageSource.gallery);
  }

  Future<XFile?> pickImage() async {
    return await _picker.pickImage(source: ImageSource.gallery);
  }
}

