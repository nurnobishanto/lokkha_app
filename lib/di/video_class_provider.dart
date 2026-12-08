import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lokkha/di/network_provider.dart';
import 'package:lokkha/features/video_class/data/datasources/video_class_remote_data_source.dart';
import 'package:lokkha/features/video_class/data/repositories/video_class_repository_impl.dart';
import 'package:lokkha/features/video_class/domain/repositories/video_class_repository.dart';
import 'package:lokkha/features/video_class/domain/usecases/get_video_classes_usecase.dart';

/// Video Class Remote Data Source Provider
final videoClassRemoteDataSourceProvider =
    Provider<VideoClassRemoteDataSource>((ref) {
  final client = ref.watch(restClientProvider);
  return VideoClassRemoteDataSourceImpl(client: client);
});

/// Video Class Repository Provider
final videoClassRepositoryProvider = Provider<VideoClassRepository>((ref) {
  final remoteDataSource = ref.watch(videoClassRemoteDataSourceProvider);
  return VideoClassRepositoryImpl(remoteDataSource: remoteDataSource);
});

/// Get Video Classes Use Case Provider
final getVideoClassesUseCaseProvider = Provider<GetVideoClassesUseCase>((ref) {
  final repository = ref.watch(videoClassRepositoryProvider);
  return GetVideoClassesUseCase(repository);
});
