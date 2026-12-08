import '../../domain/repositories/video_class_repository.dart';
import '../datasources/video_class_remote_data_source.dart';
import '../models/video_class_model.dart';

class VideoClassRepositoryImpl implements VideoClassRepository {
  final VideoClassRemoteDataSource remoteDataSource;

  VideoClassRepositoryImpl({required this.remoteDataSource});

  @override
  Future<VideoClassDataModel> getVideoClasses() async {
    return await remoteDataSource.getVideoClasses();
  }
}
