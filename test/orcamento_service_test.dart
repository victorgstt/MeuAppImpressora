import 'package:flutter_test/flutter_test.dart';
import 'package:meu_app_impressora/services/auth_service.dart';
import 'package:meu_app_impressora/services/orcamento_service.dart';
import 'package:meu_app_impressora/services/printer_service.dart';

void main() {
  test('Calcula corretamente subtotal e total do lote de materiais', () {
    final service = OrcamentoService();
    final subCobre = service.calcularSubtotalItem(pesoKg: 4.5, precoKg: 38.0);
    final subAluminio = service.calcularSubtotalItem(pesoKg: 12.0, precoKg: 6.5);

    expect(subCobre, 171.00);
    expect(subAluminio, 78.00);
    expect(
      service.calcularTotalLote([
        {'subtotal': subCobre},
        {'subtotal': subAluminio},
      ]),
      249.00,
    );
  });

  test('Valida PIN operacional com hash SHA-256 e sanitiza texto ESC/POS', () {
    final auth = AuthService();
    final hash = auth.gerarHashPin('482910');
    expect(auth.validarPinOperacional('482910', hash), isTrue);
    expect(auth.validarPinOperacional('000000', hash), isFalse);

    final printer = PrinterService();
    expect(printer.sanitizarTextoEscPos('Carlos\x1B\x00 Mendes'), 'Carlos Mendes');
  });
}