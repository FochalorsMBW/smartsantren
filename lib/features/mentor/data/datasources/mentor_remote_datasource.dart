import 'package:dio/dio.dart';
import '../models/santri_model.dart';
import '../../../../core/network/api_client.dart';

/// Datasource for communicating with backend specifically for Mentor actions.
class MentorRemoteDataSource {
  final ApiClient apiClient;

  MentorRemoteDataSource(this.apiClient);

  /// Fetch list santri based on currently assigned mentor
  Future<List<SantriModel>> getAssignedSantriList() async {
    try {
      final response = await apiClient.instance.get('/mentor/santri');

      // Parse JSON array to List<SantriModel>
      final List<dynamic> data = response.data['data'];
      return data.map((json) => SantriModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception('Failed to fetch Santri list: ${e.message}');
    }
  }

  /// Send newly inputted Setoran from Mentor to DB
  Future<void> submitSetoran({
    required String santriId,
    required String hafalan,
    required String nilai,
    required String catatan,
  }) async {
    try {
      await apiClient.instance.post(
        '/mentor/santri/$santriId/setoran',
        data: {'hafalan': hafalan, 'nilai': nilai, 'catatan': catatan},
      );
    } on DioException catch (e) {
      throw Exception('Failed to submit Setoran: ${e.message}');
    }
  }
}
