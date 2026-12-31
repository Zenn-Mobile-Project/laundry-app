import 'package:flutter_test/flutter_test.dart';

import 'package:laundry_on_demand/features/services/data/repositories/services_repository.dart';

import '../../support/test_api_client.dart';

void main() {
  test('loads the service catalogue', () async {
    final client = TestApiClient({
      'services': [
        {'name': 'Ironing Only', 'price': 8}
      ]
    });
    final services = await ServicesRepository(client).fetchServices();
    expect(client.request, 'GET /services');
    expect(services.single.name, 'Ironing Only');
    expect(services.single.price, 8.0);
  });
}
