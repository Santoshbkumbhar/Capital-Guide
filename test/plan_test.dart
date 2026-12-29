import 'package:flutter_test/flutter_test.dart';
import 'package:capital_guide/planner.dart';

void main() {
  final v = [
    'Study',
    '45000',
    '18000',
    '0',
    '30000',
    '250000',
    '20000',
    '12',
    '3',
    'Moderate'
  ];
  test('Reserve first', () {
    expect(evaluate(v)['Monthly action'], contains('21,167'));
  });
  test('Deficit', () {
    expect(evaluate([...v]..[1] = '10000')['Prioritise cash flow'],
        contains('8,000'));
  });
  test('Goal covered', () {
    expect(evaluate([...v]..[6] = '250000').values.join(),
        contains('Goal funded'));
  });
  test('Short timeline', () {
    expect(
        evaluate([...v]..[7] = '5')['Monthly action'], contains('10 months'));
  });
}
