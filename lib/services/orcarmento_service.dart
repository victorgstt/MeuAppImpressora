class OrcamentoService {
  /// Calcula o subtotal de um item validando peso e preço unitário positivos (RF01)
  double calcularSubtotalItem({required double pesoKg, required double precoKg}) {
    if (pesoKg <= 0 || precoKg <= 0) {
      throw ArgumentError('Peso e preco por quilo devem ser maiores que zero.');
    }
    return double.parse((pesoKg * precoKg).toStringAsFixed(2));
  }

  /// Soma o valor total de todos os materiais lançados no lote
  double calcularTotalLote(List> itens) {
    final soma = itens.fold<double>(
      0.0,
      (acumulado, item) => acumulado + (item['subtotal'] as double),
    );
    return double.parse(soma.toStringAsFixed(2));
  }
}