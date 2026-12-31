import '../../../../core/network/api_client.dart';
import '../models/service_model.dart';

class ServicesRepository {
  const ServicesRepository(this._client);
  final ApiClient _client;
  static final instance = ServicesRepository(ApiClient.instance);

  Future<List<LaundryService>> fetchServices() async {
    final data = await _client.get('/services');
    final list = (data['services'] as List?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(LaundryService.fromApi)
        .toList();
  }
}
