import '../models/api_exception.dart';

class ApiResponseHandler {
  static Map<String, dynamic> handle(dynamic responseData, int statusCode) {
    if (statusCode >= 200 && statusCode < 300) {
      if (responseData is List) return {'data': responseData};
      final map = responseData as Map<String, dynamic>;
      if (!map.containsKey('data')) return map;
      final data = map['data'];
      // Lists keep the pagination block so callers know if there are more pages.
      if (data is List) {
        return {'data': data, if (map['meta'] != null) 'meta': map['meta']};
      }
      return data as Map<String, dynamic>;
    }
    final map = responseData is Map<String, dynamic> ? responseData : null;
    throw ApiException(
      map?['message'] as String? ?? 'Error del servidor',
      statusCode: statusCode,
      code: map?['code'] as String?,
      body: map,
    );
  }
}
