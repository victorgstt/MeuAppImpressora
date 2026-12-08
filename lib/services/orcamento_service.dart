class OrcamentoService {
  double calcularSubtotalItem({required double pesoKg, required double precoKg}) {
    if (pesoKg <= 0 || precoKg <= 0) {
      throw ArgumentError('Peso e preco por quilo devem ser maiores que zero.');
    }
    return double.parse((pesoKg * precoKg).toStringAsFixed(2));
  }

  double calcularTotalLote(List itens) {
    final soma = itens.fold<double>(
      0.0,
      (acumulado, item) => acumulado + (item['subtotal'] as num).toDouble(),
    );
    return double.parse(soma.toStringAsFixed(2));
  }
}