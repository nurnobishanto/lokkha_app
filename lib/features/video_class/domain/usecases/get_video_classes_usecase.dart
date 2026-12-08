import '../../data/models/video_class_model.dart';
import '../repositories/video_class_repository.dart';

class GetVideoClassesUseCase {
  final VideoClassRepository repository;

  GetVideoClassesUseCase(this.repository);

  Future<VideoClassDataModel> call() async {
    return await repository.getVideoClasses();
  }
}
