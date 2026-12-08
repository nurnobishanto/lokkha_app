import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lokkha/app/router/routes.dart';
import 'package:lokkha/core/network/endpoints.dart';
import 'package:lokkha/di/video_class_provider.dart';
import 'package:lokkha/features/home/presentation/home/components/home_top_actions_grid.dart';
import 'package:lokkha/features/video_class/video_class.dart';

class _MockVideoClassRepository implements VideoClassRepository {
  VideoClassDataModel? dataToReturn;
  bool shouldThrow;

  _MockVideoClassRepository({
    this.dataToReturn,
    this.shouldThrow = false,
  });

  @override
  Future<VideoClassDataModel> getVideoClasses() async {
    if (shouldThrow) {
      throw Exception('Network connection failed');
    }
    return dataToReturn ?? const VideoClassDataModel();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final sampleApiJson = {
    "success": true,
    "message": "Testimonial page content retrieved successfully.",
    "data": {
      "testimonials": {
        "heading": "শিক্ষার্থীদের অভিজ্ঞতা ও মতামত",
        "subheading":
            "লক্ষ্য প্ল্যাটফর্ম ব্যবহার করে সফল শিক্ষার্থীদের সত্য ও অনুপ্রাণিত অভিজ্ঞতা।",
        "text_testimonials": [],
        "video_testimonials": [
          {
            "id": 5,
            "type": "video",
            "name":
                "ফারাক্কার ৫০ বছরের দীর্ঘশ্বাসের জবাব! বাংলাদেশের নতুন লাইফলাইন 'পদ্মা ব্যারেজ",
            "designation": "Student",
            "institution": null,
            "rating": 5,
            "review_text": null,
            "avatar_url": "",
            "video_url": "https://www.youtube.com/watch?v=rCDgkY-szPo",
            "video_embed_url":
                "https://www.youtube-nocookie.com/embed/rCDgkY-szPo?autoplay=1&rel=0",
            "video_duration": null,
            "youtube_id": "rCDgkY-szPo",
          },
          {
            "id": 4,
            "type": "video",
            "name":
                "খাসিয়া জনগোষ্ঠী—বাংলাদেশের একটি গুরুত্বপূর্ণ আদিবাসী সম্প্রদায়।",
            "designation": "Student",
            "institution": null,
            "rating": 5,
            "review_text": null,
            "avatar_url": "",
            "video_url": "https://www.youtube.com/shorts/HRH5YMws1UE",
            "video_embed_url":
                "https://www.youtube-nocookie.com/embed/HRH5YMws1UE?autoplay=1&rel=0",
            "video_duration": "00:59",
            "youtube_id": "HRH5YMws1UE",
          },
          {
            "id": 3,
            "type": "video",
            "name": "🎓 বাংলা একাডেমি সাহিত্য পুরস্কার ২০২৫–২৬ |",
            "designation": "Student",
            "institution": null,
            "rating": 5,
            "review_text": "গুরুত্বপূর্ণ সাম্প্রতিক সাধারণ জ্ঞান",
            "avatar_url": "",
            "video_url": "https://www.youtube.com/watch?v=wnd9SuGvZmg",
            "video_embed_url":
                "https://www.youtube-nocookie.com/embed/wnd9SuGvZmg?autoplay=1&rel=0",
            "video_duration": null,
            "youtube_id": null,
          },
        ],
        "counts": {
          "text": 0,
          "video": 3,
          "total": 3,
        },
      },
    },
  };

  group('VideoClassModel & Endpoint Tests', () {
    test('Endpoints & Routes are configured properly', () {
      expect(Endpoints.testimonials, '/api/v1/testimonials');
      expect(Endpoints.v1Testimonials, '/api/v1/testimonials');
      expect(Routes.videoClasses, '/video-classes');

      final videoClassAction = HomeTopActionsGrid.items.firstWhere(
        (item) => item.title == 'ভিডিও ক্লাস',
      );
      expect(videoClassAction.route, Routes.videoClasses);
    });

    test('Parses /v1/testimonials response accurately', () {
      final parsed = VideoClassResponseModel.fromJson(sampleApiJson);
      expect(parsed.success, isTrue);
      expect(parsed.data, isNotNull);

      final data = parsed.data!;
      expect(data.videos.length, 3);
      expect(data.counts.video, 3);
      expect(data.counts.total, 3);

      // First item: standard watch URL
      final first = data.videos[0];
      expect(first.id, 5);
      expect(first.resolvedYoutubeId, 'rCDgkY-szPo');
      expect(first.isShort, isFalse);
      expect(
        first.thumbnailUrl,
        'https://img.youtube.com/vi/rCDgkY-szPo/hqdefault.jpg',
      );

      // Second item: YouTube Shorts URL + duration
      final second = data.videos[1];
      expect(second.id, 4);
      expect(second.isShort, isTrue);
      expect(second.videoDuration, '00:59');
      expect(second.resolvedYoutubeId, 'HRH5YMws1UE');

      // Third item: fallback extraction from video_url when youtube_id is null
      final third = data.videos[2];
      expect(third.youtubeId, isNull);
      expect(third.resolvedYoutubeId, 'wnd9SuGvZmg');
      expect(third.reviewText, 'গুরুত্বপূর্ণ সাম্প্রতিক সাধারণ জ্ঞান');
    });

    test('extractYoutubeId handles watch, shorts, embed, and youtu.be URLs', () {
      expect(
        VideoClassItem.extractYoutubeId(
          'https://www.youtube.com/watch?v=rCDgkY-szPo',
        ),
        'rCDgkY-szPo',
      );
      expect(
        VideoClassItem.extractYoutubeId(
          'https://www.youtube.com/shorts/HRH5YMws1UE',
        ),
        'HRH5YMws1UE',
      );
      expect(
        VideoClassItem.extractYoutubeId(
          'https://www.youtube-nocookie.com/embed/wnd9SuGvZmg?autoplay=1&rel=0',
        ),
        'wnd9SuGvZmg',
      );
      expect(
        VideoClassItem.extractYoutubeId('https://youtu.be/RVY8pGy-Cd4'),
        'RVY8pGy-Cd4',
      );
    });
  });

  group('VideoClassNotifier Tests', () {
    test('Loads videos successfully and filters by search query', () async {
      final parsedData =
          VideoClassResponseModel.fromJson(sampleApiJson).data!;
      final mockRepo = _MockVideoClassRepository(dataToReturn: parsedData);
      final useCase = GetVideoClassesUseCase(mockRepo);

      final container = ProviderContainer(
        overrides: [
          videoClassRepositoryProvider.overrideWithValue(mockRepo),
          getVideoClassesUseCaseProvider.overrideWithValue(useCase),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(videoClassNotifierProvider.notifier);
      await notifier.fetchVideoClasses();

      final loaded = container.read(videoClassNotifierProvider);
      expect(loaded.isLoading, isFalse);
      expect(loaded.errorMessage, isNull);
      expect(loaded.videos.length, 3);
      expect(loaded.filteredVideos.length, 3);

      notifier.updateSearchQuery('খাসিয়া');
      final filtered = container.read(videoClassNotifierProvider);
      expect(filtered.filteredVideos.length, 1);
      expect(filtered.filteredVideos.first.id, 4);
    });

    test('Handles repository error gracefully', () async {
      final mockRepo = _MockVideoClassRepository(shouldThrow: true);
      final useCase = GetVideoClassesUseCase(mockRepo);

      final container = ProviderContainer(
        overrides: [
          videoClassRepositoryProvider.overrideWithValue(mockRepo),
          getVideoClassesUseCaseProvider.overrideWithValue(useCase),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(videoClassNotifierProvider.notifier);
      await notifier.fetchVideoClasses();

      final state = container.read(videoClassNotifierProvider);
      expect(state.isLoading, isFalse);
      expect(state.errorMessage, contains('Network connection failed'));
    });
  });

  group('VideoClassView Widget Tests', () {
    Widget buildTestApp(VideoClassRepository repo) {
      final useCase = GetVideoClassesUseCase(repo);
      return ProviderScope(
        overrides: [
          videoClassRepositoryProvider.overrideWithValue(repo),
          getVideoClassesUseCaseProvider.overrideWithValue(useCase),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          builder: (_, __) => const MaterialApp(
            home: VideoClassView(),
          ),
        ),
      );
    }

    testWidgets('Renders video classes list and supports local search',
        (tester) async {
      final parsedData = VideoClassDataModel(
        videos: [
          const VideoClassItem(
            id: 5,
            name: "বাংলাদেশের নতুন লাইফলাইন 'পদ্মা ব্যারেজ'",
            rating: 5,
            youtubeId: 'rCDgkY-szPo',
            videoUrl: 'https://www.youtube.com/watch?v=rCDgkY-szPo',
          ),
          const VideoClassItem(
            id: 4,
            name: 'খাসিয়া জনগোষ্ঠী—বাংলাদেশের আদিবাসী সম্প্রদায়',
            rating: 5,
            youtubeId: 'HRH5YMws1UE',
            videoUrl: 'https://www.youtube.com/shorts/HRH5YMws1UE',
            videoDuration: '00:59',
          ),
        ],
        counts: const VideoClassCounts(video: 2, total: 2),
      );

      await tester.pumpWidget(
        buildTestApp(_MockVideoClassRepository(dataToReturn: parsedData)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('ভিডিও ক্লাস'), findsOneWidget);
      expect(find.text('মোট 2টি ভিডিও'), findsOneWidget);
      expect(
        find.text("বাংলাদেশের নতুন লাইফলাইন 'পদ্মা ব্যারেজ'"),
        findsOneWidget,
      );

      // Search filters results
      await tester.enterText(find.byType(TextField), 'খাসিয়া');
      await tester.pump();

      expect(find.text('মোট 1টি ভিডিও'), findsOneWidget);
      expect(
        find.text('খাসিয়া জনগোষ্ঠী—বাংলাদেশের আদিবাসী সম্প্রদায়'),
        findsOneWidget,
      );
      expect(
        find.text("বাংলাদেশের নতুন লাইফলাইন 'পদ্মা ব্যারেজ'"),
        findsNothing,
      );
    });

    testWidgets('Renders empty state when no videos returned', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          _MockVideoClassRepository(
            dataToReturn: const VideoClassDataModel(videos: []),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('কোনো ভিডিও ক্লাস পাওয়া যায়নি'), findsOneWidget);
    });

    testWidgets('Renders error state with retry button on failure',
        (tester) async {
      await tester.pumpWidget(
        buildTestApp(_MockVideoClassRepository(shouldThrow: true)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('ভিডিও ক্লাস লোড করা যায়নি'), findsOneWidget);
      expect(find.text('আবার চেষ্টা করুন'), findsOneWidget);
    });
  });
}
