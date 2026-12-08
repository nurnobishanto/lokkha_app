import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lokkha/core/core.dart';
import 'package:lokkha/core/utils/device_orientation_helper.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../data/models/video_class_model.dart';

class VideoClassPlayerView extends StatefulWidget {
  final VideoClassItem initialVideo;
  final List<VideoClassItem> playlist;

  const VideoClassPlayerView({
    super.key,
    required this.initialVideo,
    this.playlist = const [],
  });

  @override
  State<VideoClassPlayerView> createState() => _VideoClassPlayerViewState();
}

class _VideoClassPlayerViewState extends State<VideoClassPlayerView> {
  late YoutubePlayerController _controller;
  late VideoClassItem _currentVideo;
  bool _isFullScreen = false;
  bool _isTogglingOrientation = false;

  List<VideoClassItem> get _videos =>
      widget.playlist.isNotEmpty ? widget.playlist : [_currentVideo];

  int get _currentIndex {
    final idx = _videos.indexWhere((v) => v.id == _currentVideo.id);
    return idx >= 0 ? idx : 0;
  }

  bool get _hasPrev => _currentIndex > 0;
  bool get _hasNext => _currentIndex < _videos.length - 1;

  @override
  void initState() {
    super.initState();
    _currentVideo = widget.initialVideo;
    final initialVideoId = _currentVideo.resolvedYoutubeId ?? '';

    _controller = YoutubePlayerController(
      initialVideoId: initialVideoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        enableCaption: false,
        forceHD: false,
      ),
    );
  }

  Future<void> _setFullScreen(bool enable) async {
    if (_isTogglingOrientation || _isFullScreen == enable) return;
    _isTogglingOrientation = true;

    try {
      if (enable) {
        if (mounted) setState(() => _isFullScreen = true);
        _controller.updateValue(_controller.value.copyWith(isFullScreen: true));
        await DeviceOrientationHelper.enterLandscapeFullScreen();
      } else {
        await DeviceOrientationHelper.exitLandscapeFullScreen();
        if (mounted) {
          setState(() => _isFullScreen = false);
          _controller
              .updateValue(_controller.value.copyWith(isFullScreen: false));
        }
      }
    } finally {
      _isTogglingOrientation = false;
    }
  }

  void _selectVideo(VideoClassItem video) {
    if (video.id == _currentVideo.id) return;
    final ytId = video.resolvedYoutubeId;
    if (ytId == null || ytId.isEmpty) {
      _openExternally(video);
      return;
    }

    setState(() {
      _currentVideo = video;
    });
    _controller.load(ytId);
  }

  void _playPrev() {
    if (!_hasPrev) {
      CustomSnackBar.showCustomToast(message: 'এটিই প্রথম ভিডিও ক্লাস');
      return;
    }
    _selectVideo(_videos[_currentIndex - 1]);
  }

  void _playNext() {
    if (!_hasNext) {
      CustomSnackBar.showCustomToast(message: 'সব ভিডিও ক্লাস দেখা শেষ হয়েছে');
      return;
    }
    _selectVideo(_videos[_currentIndex + 1]);
  }

  Future<void> _openExternally(VideoClassItem video) async {
    final target = video.externalWatchUrl;
    if (target == null || target.isEmpty) return;
    final uri = Uri.tryParse(target);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _shareCurrentVideo(BuildContext context) async {
    final url = _currentVideo.externalWatchUrl ?? '';
    final shareText = url.isNotEmpty
        ? '${_currentVideo.name}\n$url\n\n— লক্ষ্য অ্যাপ ভিডিও ক্লাস'
        : '${_currentVideo.name}\n\n— লক্ষ্য অ্যাপ ভিডিও ক্লাস';
    await ShareHelper.share(
      shareText,
      context: context,
      subject: _currentVideo.name,
    );
  }

  @override
  void dispose() {
    final wasFullScreen = _isFullScreen;
    _controller.dispose();
    DeviceOrientationHelper.restoreOnDispose(wasFullScreen: wasFullScreen);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    final player = YoutubePlayer(
      controller: _controller,
      showVideoProgressIndicator: true,
      progressIndicatorColor: const Color(0xFFFF0000),
      progressColors: const ProgressBarColors(
        playedColor: Color(0xFFFF0000),
        handleColor: Colors.redAccent,
      ),
      bottomActions: [
        const SizedBox(width: 14.0),
        const CurrentPosition(),
        const SizedBox(width: 8.0),
        const ProgressBar(
          isExpanded: true,
          colors: ProgressBarColors(
            playedColor: Color(0xFFFF0000),
            handleColor: Colors.redAccent,
          ),
        ),
        const RemainingDuration(),
        const PlaybackSpeedButton(),
        IconButton(
          icon: Icon(
            _isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen,
            color: Colors.white,
          ),
          onPressed: () => _setFullScreen(!_isFullScreen),
        ),
      ],
      onEnded: (_) {
        if (_hasNext) {
          _playNext();
        }
      },
    );

    return PopScope(
      canPop: !_isFullScreen,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_isFullScreen) {
          _setFullScreen(false);
        }
      },
      child: Scaffold(
        backgroundColor: _isFullScreen
            ? Colors.black
            : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC)),
        appBar: _isFullScreen
            ? null
            : AppBar(
                backgroundColor: const Color(0xFF006A4E),
                elevation: 0,
                centerTitle: true,
                leading: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                title: Text(
                  'ভিডিও ক্লাস',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                actions: [
                  IconButton(
                    tooltip: 'শেয়ার করুন',
                    icon: const Icon(
                      Icons.share_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () => _shareCurrentVideo(context),
                  ),
                ],
              ),
        body: Column(
          children: [
            // 1. Embedded YouTube Video Player
            ConstrainedBox(
              key: const ValueKey('video_class_youtube_player_box'),
              constraints: _isFullScreen
                  ? BoxConstraints.tightFor(
                      width: MediaQuery.sizeOf(context).width,
                      height: MediaQuery.sizeOf(context).height,
                    )
                  : BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width,
                      maxHeight: MediaQuery.sizeOf(context).height * 0.55,
                    ),
              child: player,
            ),

            // 2. Details & Up Next Playlist
            if (!_isFullScreen)
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 24.h),
                  children: [
                    // Active Video Title & Metadata Card
                    Container(
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF334155)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 3.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF006A4E)
                                      .withValues(alpha: isDark ? 0.25 : 0.1),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: Text(
                                  'ভিডিও ${_currentIndex + 1} / ${_videos.length}',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? const Color(0xFF34D399)
                                        : const Color(0xFF006A4E),
                                  ),
                                ),
                              ),
                              if (_currentVideo.isShort) ...[
                                SizedBox(width: 6.w),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 7.w,
                                    vertical: 3.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF0000)
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Text(
                                    'Shorts',
                                    style: TextStyle(
                                      fontSize: 10.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFFF0000),
                                    ),
                                  ),
                                ),
                              ],
                              const Spacer(),
                              Icon(
                                Icons.star_rounded,
                                size: 16.sp,
                                color: const Color(0xFFF59E0B),
                              ),
                              SizedBox(width: 3.w),
                              Text(
                                _currentVideo.rating ==
                                        _currentVideo.rating.roundToDouble()
                                    ? _currentVideo.rating.toInt().toString()
                                    : _currentVideo.rating.toStringAsFixed(1),
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: context.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            _currentVideo.name,
                            style: TextStyle(
                              fontSize: 15.5.sp,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                              height: 1.4,
                            ),
                          ),
                          if (_currentVideo.reviewText != null &&
                              _currentVideo.reviewText!.isNotEmpty) ...[
                            SizedBox(height: 6.h),
                            Text(
                              _currentVideo.reviewText!,
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                color: context.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                          if (_videos.length > 1) ...[
                            SizedBox(height: 14.h),

                            // Quick Action Bar (Prev / Next)
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _hasPrev ? _playPrev : null,
                                    icon: Icon(
                                      Icons.skip_previous_rounded,
                                      size: 18.sp,
                                    ),
                                    label: Text(
                                      'আগেরটি',
                                      style: TextStyle(fontSize: 12.sp),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF006A4E),
                                      side: BorderSide(
                                        color: _hasPrev
                                            ? const Color(0xFF006A4E)
                                            : context.borderColor,
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        vertical: 8.h,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(9.r),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: _hasNext ? _playNext : null,
                                    icon: Icon(
                                      Icons.skip_next_rounded,
                                      size: 18.sp,
                                    ),
                                    label: Text(
                                      'পরবর্তী',
                                      style: TextStyle(fontSize: 12.sp),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF006A4E),
                                      foregroundColor: Colors.white,
                                      disabledBackgroundColor:
                                          context.borderColor,
                                      padding: EdgeInsets.symmetric(
                                        vertical: 8.h,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(9.r),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Playlist / Up Next Section
                    if (_videos.length > 1) ...[
                      SizedBox(height: 18.h),
                      Row(
                        children: [
                          Container(
                            width: 4.w,
                            height: 16.h,
                            decoration: BoxDecoration(
                              color: const Color(0xFF006A4E),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              'সকল ভিডিও ক্লাস (${_videos.length})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.5.sp,
                                fontWeight: FontWeight.w700,
                                color: context.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      ...List.generate(_videos.length, (idx) {
                        final item = _videos[idx];
                        final isPlaying = item.id == _currentVideo.id;
                        return Padding(
                          padding: EdgeInsets.only(bottom: 10.h),
                          child: _buildPlaylistTile(
                            context,
                            item: item,
                            index: idx,
                            isPlaying: isPlaying,
                            isDark: isDark,
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaylistTile(
    BuildContext context, {
    required VideoClassItem item,
    required int index,
    required bool isPlaying,
    required bool isDark,
  }) {
    final thumbUrl = item.thumbnailUrl;
    final fallbackUrl = item.fallbackThumbnailUrl;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _selectVideo(item),
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            color: isPlaying
                ? const Color(0xFF006A4E)
                    .withValues(alpha: isDark ? 0.24 : 0.08)
                : (isDark ? const Color(0xFF1E293B) : Colors.white),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isPlaying
                  ? const Color(0xFF006A4E)
                  : (isDark
                      ? const Color(0xFF334155)
                      : const Color(0xFFE2E8F0)),
              width: isPlaying ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              // Compact 16:9 Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: SizedBox(
                  width: 112.w,
                  height: 64.h,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (thumbUrl.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: thumbUrl,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => fallbackUrl != null
                              ? CachedNetworkImage(
                                  imageUrl: fallbackUrl,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) =>
                                      _buildMiniPlaceholder(isDark),
                                )
                              : _buildMiniPlaceholder(isDark),
                        )
                      else
                        _buildMiniPlaceholder(isDark),
                      Container(
                        color: Colors.black.withValues(
                          alpha: isPlaying ? 0.4 : 0.2,
                        ),
                      ),
                      Center(
                        child: Icon(
                          isPlaying
                              ? Icons.equalizer_rounded
                              : Icons.play_circle_filled_rounded,
                          color: Colors.white,
                          size: 24.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight:
                            isPlaying ? FontWeight.w700 : FontWeight.w600,
                        color: isPlaying
                            ? (isDark
                                ? const Color(0xFF34D399)
                                : const Color(0xFF006A4E))
                            : context.textPrimary,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Row(
                      children: [
                        Text(
                          isPlaying ? 'এখন চলছে' : 'ক্লাস #${index + 1}',
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: isPlaying
                                ? (isDark
                                    ? const Color(0xFF34D399)
                                    : const Color(0xFF006A4E))
                                : context.textMuted,
                          ),
                        ),
                        if (item.videoDuration != null &&
                            item.videoDuration!.isNotEmpty) ...[
                          Text(
                            ' · ${item.videoDuration!}',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: context.textMuted,
                            ),
                          ),
                        ],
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

  Widget _buildMiniPlaceholder(bool isDark) {
    return Container(
      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
      child: Icon(
        Icons.smart_display_rounded,
        color: const Color(0xFF006A4E).withValues(alpha: 0.6),
      ),
    );
  }
}
