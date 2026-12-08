import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lokkha/di/video_class_provider.dart';
import '../../data/models/video_class_model.dart';
import '../../domain/usecases/get_video_classes_usecase.dart';

class VideoClassState {
  final bool isLoading;
  final bool isRefreshing;
  final VideoClassDataModel? data;
  final String? errorMessage;
  final String searchQuery;

  const VideoClassState({
    this.isLoading = true,
    this.isRefreshing = false,
    this.data,
    this.errorMessage,
    this.searchQuery = '',
  });

  List<VideoClassItem> get videos => data?.videos ?? const [];

  List<VideoClassItem> get filteredVideos {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return videos;
    return videos.where((item) {
      final nameMatch = item.name.toLowerCase().contains(q);
      final reviewMatch = item.reviewText?.toLowerCase().contains(q) ?? false;
      return nameMatch || reviewMatch;
    }).toList();
  }

  VideoClassState copyWith({
    bool? isLoading,
    bool? isRefreshing,
    VideoClassDataModel? data,
    String? errorMessage,
    String? searchQuery,
  }) {
    return VideoClassState(
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      data: data ?? this.data,
      errorMessage: errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class VideoClassNotifier extends Notifier<VideoClassState> {
  GetVideoClassesUseCase? _getVideoClassesUseCase;

  VideoClassNotifier({GetVideoClassesUseCase? getVideoClassesUseCase})
      : _getVideoClassesUseCase = getVideoClassesUseCase;

  @override
  VideoClassState build() {
    _getVideoClassesUseCase ??= ref.watch(getVideoClassesUseCaseProvider);
    Future.microtask(() => fetchVideoClasses());
    return const VideoClassState(isLoading: true);
  }

  Future<void> fetchVideoClasses({bool isRefresh = false}) async {
    if (isRefresh) {
      state = state.copyWith(isRefreshing: true, errorMessage: null);
    } else {
      state = state.copyWith(isLoading: true, errorMessage: null);
    }

    try {
      final GetVideoClassesUseCase useCase =
          _getVideoClassesUseCase ?? ref.read(getVideoClassesUseCaseProvider);
      final result = await useCase.call();
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        data: result,
        errorMessage: null,
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(
      searchQuery: query,
      errorMessage: state.errorMessage,
    );
  }
}

final videoClassNotifierProvider =
    NotifierProvider<VideoClassNotifier, VideoClassState>(
  () => VideoClassNotifier(),
);
