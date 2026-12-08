import 'package:lokkha/core/network/endpoints.dart';

class VideoClassResponseModel {
  final bool success;
  final String message;
  final VideoClassDataModel? data;

  const VideoClassResponseModel({
    this.success = false,
    this.message = '',
    this.data,
  });

  factory VideoClassResponseModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    VideoClassDataModel? parsedData;

    if (rawData is Map<String, dynamic>) {
      final testimonialsNode = rawData['testimonials'];
      if (testimonialsNode is Map<String, dynamic>) {
        parsedData = VideoClassDataModel.fromJson(testimonialsNode);
      } else {
        parsedData = VideoClassDataModel.fromJson(rawData);
      }
    } else if (json['testimonials'] is Map<String, dynamic>) {
      parsedData = VideoClassDataModel.fromJson(
        json['testimonials'] as Map<String, dynamic>,
      );
    }

    return VideoClassResponseModel(
      success: json['success'] == true || json['status'] == true,
      message: json['message']?.toString() ?? '',
      data: parsedData,
    );
  }
}

class VideoClassDataModel {
  final String heading;
  final String subheading;
  final List<VideoClassItem> videos;
  final VideoClassCounts counts;

  const VideoClassDataModel({
    this.heading = '',
    this.subheading = '',
    this.videos = const [],
    this.counts = const VideoClassCounts(),
  });

  factory VideoClassDataModel.fromJson(Map<String, dynamic> json) {
    final videoList = (json['video_testimonials'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(VideoClassItem.fromJson)
            .toList() ??
        const <VideoClassItem>[];

    final countsJson = json['counts'];
    final counts = countsJson is Map<String, dynamic>
        ? VideoClassCounts.fromJson(countsJson, fallbackVideoCount: videoList.length)
        : VideoClassCounts(
            text: 0,
            video: videoList.length,
            total: videoList.length,
          );

    return VideoClassDataModel(
      heading: json['heading']?.toString() ?? '',
      subheading: json['subheading']?.toString() ?? '',
      videos: videoList,
      counts: counts,
    );
  }
}

class VideoClassCounts {
  final int text;
  final int video;
  final int total;

  const VideoClassCounts({
    this.text = 0,
    this.video = 0,
    this.total = 0,
  });

  factory VideoClassCounts.fromJson(
    Map<String, dynamic> json, {
    int fallbackVideoCount = 0,
  }) {
    final textCount = _parseInt(json['text']);
    final videoCount = _parseInt(json['video'], fallback: fallbackVideoCount);
    final totalCount = _parseInt(json['total'], fallback: textCount + videoCount);
    return VideoClassCounts(
      text: textCount,
      video: videoCount,
      total: totalCount,
    );
  }

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }
}

class VideoClassItem {
  final int id;
  final String type;
  final String name;
  final String designation;
  final String? institution;
  final double rating;
  final String? reviewText;
  final String avatarUrl;
  final String? videoUrl;
  final String? videoEmbedUrl;
  final String? videoDuration;
  final String? youtubeId;

  const VideoClassItem({
    required this.id,
    this.type = 'video',
    this.name = '',
    this.designation = '',
    this.institution,
    this.rating = 5.0,
    this.reviewText,
    this.avatarUrl = '',
    this.videoUrl,
    this.videoEmbedUrl,
    this.videoDuration,
    this.youtubeId,
  });

  factory VideoClassItem.fromJson(Map<String, dynamic> json) {
    final rawReview = json['review_text']?.toString().trim();
    final rawDuration = json['video_duration']?.toString().trim();
    final rawInstitution = json['institution']?.toString().trim();
    final rawYoutubeId = json['youtube_id']?.toString().trim();

    return VideoClassItem(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      type: json['type']?.toString() ?? 'video',
      name: json['name']?.toString().trim() ?? '',
      designation: json['designation']?.toString().trim() ?? '',
      institution: (rawInstitution != null && rawInstitution.isNotEmpty)
          ? rawInstitution
          : null,
      rating: json['rating'] is num
          ? (json['rating'] as num).toDouble()
          : double.tryParse(json['rating']?.toString() ?? '') ?? 5.0,
      reviewText: (rawReview != null && rawReview.isNotEmpty) ? rawReview : null,
      avatarUrl: Endpoints.resolveUrl(json['avatar_url']?.toString()),
      videoUrl: json['video_url']?.toString().trim(),
      videoEmbedUrl: json['video_embed_url']?.toString().trim(),
      videoDuration: (rawDuration != null && rawDuration.isNotEmpty)
          ? rawDuration
          : null,
      youtubeId: (rawYoutubeId != null && rawYoutubeId.isNotEmpty)
          ? rawYoutubeId
          : null,
    );
  }

  /// Resolves the YouTube video ID from `youtubeId`, `videoUrl`, or `videoEmbedUrl`.
  String? get resolvedYoutubeId {
    if (youtubeId != null && youtubeId!.isNotEmpty) {
      return youtubeId;
    }
    return extractYoutubeId(videoUrl) ?? extractYoutubeId(videoEmbedUrl);
  }

  /// Primary thumbnail URL with YouTube `hqdefault.jpg` fallback when `avatarUrl` is empty.
  String get thumbnailUrl {
    if (avatarUrl.isNotEmpty) return avatarUrl;
    final ytId = resolvedYoutubeId;
    if (ytId != null && ytId.isNotEmpty) {
      return 'https://img.youtube.com/vi/$ytId/hqdefault.jpg';
    }
    return '';
  }

  /// Secondary lower-resolution YouTube thumbnail in case `maxresdefault.jpg` returns 404.
  String? get fallbackThumbnailUrl {
    final ytId = resolvedYoutubeId;
    if (ytId == null || ytId.isEmpty) return null;
    final hq = 'https://img.youtube.com/vi/$ytId/hqdefault.jpg';
    return thumbnailUrl == hq ? null : hq;
  }

  /// Whether this video is a YouTube Shorts link.
  bool get isShort =>
      videoUrl != null && videoUrl!.toLowerCase().contains('/shorts/');

  /// Best external URL for opening in YouTube or sharing.
  String? get externalWatchUrl {
    if (videoUrl != null && videoUrl!.isNotEmpty) return videoUrl;
    final ytId = resolvedYoutubeId;
    if (ytId != null && ytId.isNotEmpty) {
      return 'https://www.youtube.com/watch?v=$ytId';
    }
    if (videoEmbedUrl != null && videoEmbedUrl!.isNotEmpty) {
      return videoEmbedUrl;
    }
    return null;
  }

  /// Extracts a YouTube ID from watch, shorts, embed, or youtu.be URLs.
  static String? extractYoutubeId(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return null;

    final host = uri.host.toLowerCase();
    if (host.contains('youtu.be') && uri.pathSegments.isNotEmpty) {
      return uri.pathSegments.first;
    }

    if (host.contains('youtube.com') || host.contains('youtube-nocookie.com')) {
      final vParam = uri.queryParameters['v'];
      if (vParam != null && vParam.isNotEmpty) return vParam;

      final segments = uri.pathSegments;
      if (segments.length >= 2 &&
          (segments[0] == 'shorts' ||
              segments[0] == 'embed' ||
              segments[0] == 'live')) {
        return segments[1];
      }
    }

    return null;
  }
}
