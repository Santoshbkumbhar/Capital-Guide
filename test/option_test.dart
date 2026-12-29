import 'package:flutter_test/flutter_test.dart';
import 'package:capital_guide/explanation.dart';
void main(){
 final p=['Study','45000','18000','0','54000','250000','20000','12','3','High'];
 test('short horizon',()=>expect(optionFor(p),contains('deposits')));
 test('long flexible',()=>expect(optionFor([...p]..[7]='120'),contains('equity')));
 test('low tolerance',()=>expect(optionFor([...p]..[7]='120'..[9]='Low'),contains('deposits')));
 test('reserve first',()=>expect(optionFor([...p]..[4]='0'),contains('accessible')));
 test('shortfall',()=>expect(optionFor([...p]..[5]='900000'),contains('deadline')));
 test('deficit',()=>expect(optionFor([...p]..[1]='1000'),contains('cash flow')));
}
