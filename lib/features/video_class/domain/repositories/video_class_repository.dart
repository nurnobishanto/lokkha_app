import '../../data/models/video_class_model.dart';

abstract class VideoClassRepository {
  Future<VideoClassDataModel> getVideoClasses();
}
