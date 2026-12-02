import 'package:balamo/config/fonctionnalites.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test("l'indice d'origine est désactivé par défaut", () {
    expect(Fonctionnalites.indiceOrigine, isFalse);
  });
}
