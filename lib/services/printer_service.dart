class PrinterService {
  /// Sanitiza entradas de texto para evitar injeção de comandos ESC/POS (RNF02)
  String sanitizarTextoEscPos(String texto) {
    return texto
        .replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '')
        .trim();
  }

  /// Formata o layout do recibo térmico para bobina de 58mm (32 colunas)
  String formatarRecibo58mm({
    required int orcamentoId,
    required String cliente,
    required List> itens,
    required double total,
  }) {
    final buffer = StringBuffer();
    final clienteSeguro = sanitizarTextoEscPos(cliente);

    buffer.writeln('================================');
    buffer.writeln('    METAL NOBRE RECICLAGEM      ');
    buffer.writeln('   Taguatinga - DF | Recibo     ');
    buffer.writeln('================================');
    buffer.writeln('Orcamento: #$orcamentoId');
    buffer.writeln('Cliente: $clienteSeguro');
    buffer.writeln('--------------------------------');

    for (final item in itens) {
      final mat = sanitizarTextoEscPos(item['material'].toString());
      final peso = (item['peso_kg'] as double).toStringAsFixed(2);
      final sub = (item['subtotal'] as double).toStringAsFixed(2);
      buffer.writeln('$mat ($peso kg) - R\$ $sub');
    }

    buffer.writeln('--------------------------------');
    buffer.writeln('TOTAL GERAL: R\$ ${total.toStringAsFixed(2)}');
    buffer.writeln('================================');
    return buffer.toString();
  }
}