import 'package:flutter_test/flutter_test.dart';
import 'package:citizen_fix/config/constants.dart';

void main() {
  test('App constants are defined', () {
    expect(AppConstants.appName, 'Citizen Fix');
    expect(AppConstants.reportCategories.isNotEmpty, true);
    expect(AppConstants.statusLabels.length, 3);
  });
}
