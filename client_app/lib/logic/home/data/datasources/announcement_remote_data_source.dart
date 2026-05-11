import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../models/announcement_model.dart';

class AnnouncementRemoteDataSource {
  final DioClient _dioClient;

  AnnouncementRemoteDataSource(this._dioClient);

  Future<List<AnnouncementModel>> getActiveAnnouncements() async {
    try {
      final response = await _dioClient.dio.get('/backend/v1/announcements/active');
      if (response.data is List) {
        return (response.data as List)
            .map((e) => AnnouncementModel.fromJson(e))
            .toList();
      }
      return [];
    } on DioException {
      rethrow;
    } catch (e) {
      throw Exception('Failed to get active announcements: $e');
    }
  }
}
