import '../../../../core/network/api_client.dart';
import '../../../../core/network/result.dart';
import '../dtos/activity_dto.dart';

class ActivityRepository {
  const ActivityRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<Result<List<ActivityDto>>> fetchActivities({int limit = 100}) async {
    try {
      final response = await _apiClient.instance.get<Map<String, dynamic>>(
        '/activities',
        queryParameters: {'limit': limit},
      );
      final items =
          (response.data?['items'] as List? ?? const [])
              .whereType<Map>()
              .map(
                (item) => ActivityDto.fromJson(Map<String, dynamic>.from(item)),
              )
              .where((item) => item.id.isNotEmpty)
              .toList();
      return Success(items);
    } catch (error) {
      return Failure(ApiClient.normalizeError(error));
    }
  }

  Future<Result<void>> markRead(String id) => _send('/activities/$id/read');

  Future<Result<void>> markAllRead() => _send('/activities/read-all');

  Future<Result<void>> _send(String path) async {
    try {
      await _apiClient.instance.post<void>(path);
      return const Success(null);
    } catch (error) {
      return Failure(ApiClient.normalizeError(error));
    }
  }
}
