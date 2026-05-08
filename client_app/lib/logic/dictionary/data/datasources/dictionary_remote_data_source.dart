import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../models/dictionary_model.dart';

class DictionaryRemoteDataSource {
  final DioClient _dioClient;

  DictionaryRemoteDataSource(this._dioClient);

  Future<List<DictionaryModel>> getDictionaries() async {
    try {
      final response = await _dioClient.dio.get('/dictionaries');
      
      // Response data is already extracted in DioClient interceptor if success
      if (response.data is List) {
        return (response.data as List)
            .map((json) => DictionaryModel.fromJson(json))
            .toList();
      } else if (response.data is Map && response.data['data'] is List) {
        return (response.data['data'] as List)
            .map((json) => DictionaryModel.fromJson(json))
            .toList();
      }
      
      return [];
    } on DioException catch (e) {
      throw Exception('Failed to load dictionaries: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
}
