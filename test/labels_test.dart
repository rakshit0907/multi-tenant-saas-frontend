import 'package:flutter_test/flutter_test.dart';
import 'package:saas_app/utils/labels.dart';

void main() {
  test('turns database words into readable labels', () {
    expect(statusLabel('IN_PROGRESS'), 'In Progress');
    expect(statusLabel('PENDING'), 'Pending');
    expect(priorityLabel('HIGH'), 'High');
    expect(roleLabel('OWNER'), 'Owner');
  });

  test('handles empty and unusual values safely', () {
    expect(statusLabel(null), '');
    expect(statusLabel(''), '');
    expect(statusLabel('_on_hold_'), 'On Hold');
  });
}
