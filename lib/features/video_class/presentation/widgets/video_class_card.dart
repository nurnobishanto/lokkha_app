import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lokkha/core/core.dart';
import '../../data/models/video_class_model.dart';

class VideoClassCard extends StatelessWidget {
  final VideoClassItem video;
  final int index;
  final VoidCallback onTap;

  const VideoClassCard({
    super.key,
    required this.video,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final thumbnail = video.thumbnailUrl;
    final fallbackThumb = video.fallbackThumbnailUrl;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF334155)
                  : const Color(0xFFE2E8F0),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.02),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. 16:9 YouTube Thumbnail with Play Button & Badges
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildThumbnailImage(
                      context,
                      primaryUrl: thumbnail,
                      fallbackUrl: fallbackThumb,
                      isDark: isDark,
                    ),
                    // Subtle dark scrim for play button legibility
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.12),
                            Colors.black.withValues(alpha: 0.32),
                          ],
                        ),
                      ),
                    ),
                    // Center Play Button
                    Center(
                      child: Container(
                        width: 50.r,
                        height: 50.r,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF0000).withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 30.sp,
                        ),
                      ),
                    ),
                    // Top-Left Shorts Badge (when video is a YouTube Short)
                    if (video.isShort)
                      Positioned(
                        top: 10.h,
                        left: 10.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF0000),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.bolt_rounded,
                                color: Colors.white,
                                size: 12.sp,
                              ),
                              SizedBox(width: 2.w),
                              Text(
                                'Shorts',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Bottom-Right Duration Badge
                    if (video.videoDuration != null &&
                        video.videoDuration!.isNotEmpty)
                      Positioned(
                        bottom: 8.h,
                        right: 10.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 7.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          child: Text(
                            video.videoDuration!,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // 2. Video Info Section
              Padding(
                padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.name.isNotEmpty
                          ? video.name
                          : 'ভিডিও ক্লাস #${index + 1}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                        height: 1.35,
                      ),
                    ),
                    if (video.reviewText != null &&
                        video.reviewText!.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        video.reviewText!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: context.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ],
                    SizedBox(height: 10.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Left Tag & Rating
                        Expanded(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8.w,
                                    vertical: 3.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF006A4E)
                                        .withValues(alpha: isDark ? 0.22 : 0.09),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.ondemand_video_rounded,
                                        size: 13.sp,
                                        color: isDark
                                            ? const Color(0xFF34D399)
                                            : const Color(0xFF006A4E),
                                      ),
                                      SizedBox(width: 4.w),
                                      Flexible(
                                        child: Text(
                                          'ক্লাস #${index + 1}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.w600,
                                            color: isDark
                                                ? const Color(0xFF34D399)
                                                : const Color(0xFF006A4E),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Icon(
                                Icons.star_rounded,
                                size: 15.sp,
                                color: const Color(0xFFF59E0B),
                              ),
                              SizedBox(width: 2.w),
                              Text(
                                video.rating == video.rating.roundToDouble()
                                    ? video.rating.toInt().toString()
                                    : video.rating.toStringAsFixed(1),
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: context.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8.w),

                        // Right CTA pill
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'ভিডিও দেখুন',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? const Color(0xFF34D399)
                                    : const Color(0xFF006A4E),
                              ),
                            ),
                            SizedBox(width: 3.w),
                            Icon(
                              Icons.play_circle_fill_rounded,
                              size: 17.sp,
                              color: isDark
                                  ? const Color(0xFF34D399)
                                  : const Color(0xFF006A4E),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnailImage(
    BuildContext context, {
    required String primaryUrl,
    required String? fallbackUrl,
    required bool isDark,
  }) {
    if (primaryUrl.isEmpty) {
      return _buildPlaceholderThumbnail(isDark);
    }

    return CachedNetworkImage(
      imageUrl: primaryUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(
        color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      errorWidget: (context, url, error) {
        if (fallbackUrl != null && fallbackUrl.isNotEmpty) {
          return CachedNetworkImage(
            imageUrl: fallbackUrl,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => _buildPlaceholderThumbnail(isDark),
          );
        }
        return _buildPlaceholderThumbnail(isDark);
      },
    );
  }

  Widget _buildPlaceholderThumbnail(bool isDark) {
    return Container(
      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
      child: Center(
        child: Icon(
          Icons.smart_display_rounded,
          size: 46.sp,
          color: const Color(0xFF006A4E).withValues(alpha: 0.65),
        ),
      ),
    );
  }
}
