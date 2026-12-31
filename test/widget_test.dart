import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_on_demand/app.dart';

void main() {
  testWidgets('App shows splash screen', (tester) async {
    await tester.pumpWidget(const LaundryOnDemandApp());
    expect(find.text('Laundry'), findsOneWidget);
    expect(find.text('On Demand'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
