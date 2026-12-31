import 'package:laundry_on_demand/core/network/api_client.dart';

class TestApiClient implements ApiClient {
  TestApiClient(this.response);
  final Map<String, dynamic> response;
  late String request;
  Map<String, dynamic>? body;

  @override
  Future<Map<String, dynamic>> get(String path) async {
    request = 'GET $path';
    return response;
  }

  @override
  Future<Map<String, dynamic>> post(String path,
      {Map<String, dynamic>? data}) async {
    request = 'POST $path';
    body = data;
    return response;
  }
}
