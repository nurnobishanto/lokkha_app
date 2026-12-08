import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lokkha/app/router/routes.dart';
import 'package:lokkha/core/core.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/video_class_model.dart';
import '../providers/video_class_notifier.dart';
import '../widgets/video_class_card.dart';
import 'video_class_player_view.dart';

class VideoClassView extends ConsumerStatefulWidget {
  const VideoClassView({super.key});

  @override
  ConsumerState<VideoClassView> createState() => _VideoClassViewState();
}

class _VideoClassViewState extends ConsumerState<VideoClassView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openVideo(
    BuildContext context,
    VideoClassItem video,
    List<VideoClassItem> playlist,
  ) async {
    final ytId = video.resolvedYoutubeId;
    if (ytId != null && ytId.isNotEmpty) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VideoClassPlayerView(
            initialVideo: video,
            playlist: playlist,
          ),
        ),
      );
      return;
    }

    final url = video.externalWatchUrl;
    if (url != null && url.isNotEmpty) {
      final uri = Uri.tryParse(url);
      if (uri != null && await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(videoClassNotifierProvider);
    final notifier = ref.read(videoClassNotifierProvider.notifier);
    final isDark = context.isDark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006A4E),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else if (GoRouter.maybeOf(context) != null) {
              context.go(Routes.home);
            }
          },
        ),
        title: Text(
          'ভিডিও ক্লাস',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => notifier.fetchVideoClasses(isRefresh: true),
        color: const Color(0xFF006A4E),
        child: _buildBody(context, state, notifier, isDark),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    VideoClassState state,
    VideoClassNotifier notifier,
    bool isDark,
  ) {
    // 1. Initial Loading Skeleton
    if (state.isLoading && state.videos.isEmpty) {
      return _buildSkeletonList(isDark);
    }

    // 2. Error State
    if (state.errorMessage != null && state.videos.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 110.h),
          Padding(
            padding: EdgeInsets.all(24.r),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.wifi_off_rounded,
                  size: 52.sp,
                  color: context.textMuted,
                ),
                SizedBox(height: 12.h),
                Text(
                  'ভিডিও ক্লাস লোড করা যায়নি',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: context.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  state.errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    color: context.textSecondary,
                  ),
                ),
                SizedBox(height: 18.h),
                ElevatedButton.icon(
                  onPressed: () => notifier.fetchVideoClasses(),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('আবার চেষ্টা করুন'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF006A4E),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 10.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    // 3. Empty API State
    if (state.videos.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 110.h),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.ondemand_video_outlined,
                  size: 58.sp,
                  color: context.textMuted.withValues(alpha: 0.6),
                ),
                SizedBox(height: 14.h),
                Text(
                  'কোনো ভিডিও ক্লাস পাওয়া যায়নি',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: context.textPrimary,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'নতুন ভিডিও ক্লাস শীঘ্রই যুক্ত করা হবে',
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    color: context.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    // 4. Video List with Search Bar & Count Header
    final allVideos = state.videos;
    final filtered = state.filteredVideos;

    return Column(
      children: [
        // Search + Count Header
        Padding(
          padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 6.h),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: notifier.updateSearchQuery,
                style: TextStyle(
                  fontSize: 13.5.sp,
                  color: context.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'ভিডিও ক্লাস খুঁজুন...',
                  hintStyle: TextStyle(
                    fontSize: 13.sp,
                    color: context.textMuted,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20.sp,
                    color: context.textMuted,
                  ),
                  suffixIcon: state.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18.sp,
                            color: context.textMuted,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            notifier.updateSearchQuery('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 10.h,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(
                      color: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(
                      color: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: const BorderSide(
                      color: Color(0xFF006A4E),
                      width: 1.2,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 4.w,
                          height: 15.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFF006A4E),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ),
                        SizedBox(width: 7.w),
                        Expanded(
                          child: Text(
                            'সকল ভিডিও ক্লাস',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Flexible(
                    flex: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 9.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF006A4E)
                            .withValues(alpha: isDark ? 0.22 : 0.1),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        'মোট ${filtered.length}টি ভিডিও',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? const Color(0xFF34D399)
                              : const Color(0xFF006A4E),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Filtered Video Feed
        Expanded(
          child: filtered.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: 80.h),
                    Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 48.sp,
                            color: context.textMuted,
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            'আপনার খোঁজা ভিডিও ক্লাস পাওয়া যায়নি',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: context.textPrimary,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              notifier.updateSearchQuery('');
                            },
                            child: const Text('সার্চ মুছে ফেলুন'),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(12.w, 6.h, 12.w, 20.h),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => SizedBox(height: 14.h),
                  itemBuilder: (context, index) {
                    final video = filtered[index];
                    return VideoClassCard(
                      video: video,
                      index: index,
                      onTap: () => _openVideo(context, video, allVideos),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSkeletonList(bool isDark) {
    final baseColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      separatorBuilder: (_, __) => SizedBox(height: 14.h),
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF334155)
                  : const Color(0xFFF1F5F9),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(color: baseColor),
              ),
              Padding(
                padding: EdgeInsets.all(12.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: baseColor,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      height: 14.h,
                      width: 210.w,
                      decoration: BoxDecoration(
                        color: baseColor,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          height: 20.h,
                          width: 90.w,
                          decoration: BoxDecoration(
                            color: baseColor,
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                        ),
                        Container(
                          height: 16.h,
                          width: 75.w,
                          decoration: BoxDecoration(
                            color: baseColor,
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
