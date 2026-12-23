import 'package:flutter_test/flutter_test.dart';

import 'package:lab_equipment_management/main.dart';

void main() {
  testWidgets('app loads the chemistry lab home page', (WidgetTester tester) async {
    await tester.pumpWidget(const LabApp());

    expect(find.textContaining('Lab Equipment'), findsWidgets);
  });
}
