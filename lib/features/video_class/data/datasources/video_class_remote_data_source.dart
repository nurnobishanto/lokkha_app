import 'package:dio/dio.dart';
import 'package:lokkha/core/errors/exceptions.dart';
import 'package:lokkha/core/network/rest_client.dart';
import '../models/video_class_model.dart';

abstract class VideoClassRemoteDataSource {
  Future<VideoClassDataModel> getVideoClasses();
}

class VideoClassRemoteDataSourceImpl implements VideoClassRemoteDataSource {
  final RestClient client;

  VideoClassRemoteDataSourceImpl({required this.client});

  @override
  Future<VideoClassDataModel> getVideoClasses() async {
    try {
      final response = await client.get<Map<String, dynamic>>(
        Endpoints.testimonials,
      );
      var data = response.data;

      // Public endpoint fallback: if expired session returns status: false, retry once as guest
      if (data != null && (data['status'] == false || data['success'] == false)) {
        final msg = data['message']?.toString().toLowerCase() ?? '';
        if (msg.contains('session') ||
            msg.contains('device') ||
            msg.contains('limit') ||
            msg.contains('unauthenticated') ||
            msg.contains('token')) {
          final guestResponse = await client.get<Map<String, dynamic>>(
            Endpoints.testimonials,
            options: Options(extra: {'skipAuth': true}),
          );
          data = guestResponse.data;
        }
      }

      if (data == null) {
        throw const ServerException('ভিডিও ক্লাসের তথ্য পাওয়া যায়নি');
      }

      final parsed = VideoClassResponseModel.fromJson(data);
      if (!parsed.success && parsed.data == null) {
        throw ServerException(
          parsed.message.isNotEmpty
              ? parsed.message
              : 'ভিডিও ক্লাস লোড করা যায়নি',
        );
      }

      return parsed.data ?? const VideoClassDataModel();
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException(e.toString());
    }
  }
}
