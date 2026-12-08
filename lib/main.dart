import 'package:flutter/material.dart';
import 'data/database_helper.dart';

void main() {
  runApp(const MeuAppImpressora());
}

class MeuAppImpressora extends StatelessWidget {
  const MeuAppImpressora({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MeuAppImpressora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10347A),
          primary: const Color(0xFF10347A),
        ),
        useMaterial3: true,
      ),
      home: const TelaEntradaMenu(),
    );
  }
}

/// TELA 1 — Entrada Principal / Menu Inicial (RNF01, RNF04)
class TelaEntradaMenu extends StatefulWidget {
  const TelaEntradaMenu({super.key});

  @override
  State<TelaEntradaMenu> createState() => _TelaEntradaMenuState();
}

class _TelaEntradaMenuState extends State<TelaEntradaMenu> {
  final TextEditingController _pinController = TextEditingController();
  bool _desbloqueado = false;
  String? _erroPin;

  void _validarPin() {
    if (_pinController.text.trim().length == 6) {
      setState(() {
        _desbloqueado = true;
        _erroPin = null;
      });
    } else {
      setState(() {
        _erroPin = 'Informe o PIN operacional de 6 dígitos.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF10347A),
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('MeuAppImpressora', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Metal Nobre Reciclagem — Balcão', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.green, size: 32),
              title: const Text('CONEXÃO COM IMPRESSORA', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Impressora MPT-II (58mm) — Conectada via Bluetooth'),
            ),
          ),
          const SizedBox(height: 16),
          const Text('DESBLOQUEIO DE TURNO', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _pinController,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
              labelText: 'PIN de Acesso (6 dígitos)',
              border: const OutlineInputBorder(),
              errorText: _erroPin,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10347A),
                foregroundColor: Colors.white,
              ),
              onPressed: _validarPin,
              icon: const Icon(Icons.lock_open),
              label: const Text('DESBLOQUEAR BALCÃO'),
            ),
          ),
          const Divider(height: 32),
          const Text('MENU OPERACIONAL', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SizedBox(
            height: 60,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10347A),
                foregroundColor: Colors.white,
              ),
              onPressed: _desbloqueado
                  ? () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TelaNovoOrcamento()),
                      )
                  : null,
              icon: const Icon(Icons.add),
              label: const Text('NOVO ORÇAMENTO'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 56,
            child: OutlinedButton.icon(
              onPressed: _desbloqueado
                  ? () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TelaHistoricoResultados()),
                      )
                  : null,
              icon: const Icon(Icons.list),
              label: const Text('HISTÓRICO DE COTAÇÕES'),
            ),
          ),
        ],
      ),
    );
  }
}

/// TELA 2 — Execução da Funcionalidade Central (RF01, RF02, RF03)
class TelaNovoOrcamento extends StatefulWidget {
  const TelaNovoOrcamento({super.key});

  @override
  State<TelaNovoOrcamento> createState() => _TelaNovoOrcamentoState();
}

class _TelaNovoOrcamentoState extends State<TelaNovoOrcamento> {
  final _clienteCtrl = TextEditingController();
  final _pesoCtrl = TextEditingController();
  final _precoCtrl = TextEditingController(text: '38.00');
  String _materialSelecionado = 'Cobre Mel';
  final List> _itens = [];

  final Map<String, double> _tabelaBase = {
    'Cobre Mel': 38.00,
    'Alumínio Latinha': 6.50,
    'Ferro Pesado': 0.90,
    'Bronze': 24.00,
  };

  double get _totalGeral =>
      _itens.fold(0.0, (soma, item) => soma + (item['subtotal'] as double));

  void _adicionarItem() {
    final peso = double.tryParse(_pesoCtrl.text.replaceAll(',', '.')) ?? 0;
    final preco = double.tryParse(_precoCtrl.text.replaceAll(',', '.')) ?? 0;

    if (peso <= 0 || preco <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe peso e preço maiores que zero.')),
      );
      return;
    }

    setState(() {
      _itens.add({
        'material': _materialSelecionado,
        'peso_kg': peso,
        'preco_kg': preco,
        'subtotal': peso * preco,
      });
      _pesoCtrl.clear();
    });
  }

  Future<void> _finalizarEImprimir() async {
    if (_itens.isEmpty) return;
    final id = await DatabaseHelper.instance.salvarOrcamento(
      _clienteCtrl.text,
      _totalGeral,
      _itens,
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => TelaHistoricoResultados(ultimoOrcamentoId: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF10347A),
        foregroundColor: Colors.white,
        title: const Text('Novo Orçamento'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _clienteCtrl,
            decoration: const InputDecoration(
              labelText: 'Nome do Cliente',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _materialSelecionado,
            decoration: const InputDecoration(
              labelText: 'Material Reciclável',
              border: OutlineInputBorder(),
            ),
            items: _tabelaBase.keys
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: (val) {
              if (val != null) {
                setState(() {
                  _materialSelecionado = val;
                  _precoCtrl.text = _tabelaBase[val]!.toStringAsFixed(2);
                });
              }
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _pesoCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Peso (kg)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _precoCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Preço/kg (R\$)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: OutlinedButton.icon(
              onPressed: _adicionarItem,
              icon: const Icon(Icons.add),
              label: const Text('ADICIONAR ITEM AO LOTE'),
            ),
          ),
          const Divider(height: 24),
          ..._itens.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = entry.value;
            return Card(
              child: ListTile(
                title: Text(item['material'], style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${item['peso_kg']} kg × R\$ ${item['preco_kg'].toStringAsFixed(2)}/kg'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('R\$ ${item['subtotal'].toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => setState(() => _itens.removeAt(idx)),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('TOTAL GERAL (R\$)', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('R\$ ${_totalGeral.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10347A),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _itens.isEmpty ? null : _finalizarEImprimir,
                  icon: const Icon(Icons.print),
                  label: const Text('FINALIZAR E IMPRIMIR'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// TELA 3 — Alertas, Listagem e Resultados (RF03, RF04, RNF04)
class TelaHistoricoResultados extends StatefulWidget {
  final int? ultimoOrcamentoId;
  const TelaHistoricoResultados({super.key, this.ultimoOrcamentoId});

  @override
  State<TelaHistoricoResultados> createState() => _TelaHistoricoResultadosState();
}

class _TelaHistoricoResultadosState extends State<TelaHistoricoResultados> {
  List> _orcamentos = [];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final dados = await DatabaseHelper.instance.listarOrcamentos();
    setState(() => _orcamentos = dados);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF10347A),
        foregroundColor: Colors.white,
        title: const Text('Histórico e Resultados'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.ultimoOrcamentoId != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                border: Border.all(color: Colors.green, width: 1.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'ORÇAMENTO #${widget.ultimoOrcamentoId} GRAVADO E IMPRESSO\nComprovante emitido com sucesso na impressora térmica (58mm).',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                  ),
                ],
              ),
            ),
          ..._orcamentos.map((orc) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('#${orc['id']} — ${orc['cliente']}',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text('R\$ ${(orc['valor_total'] as double).toStringAsFixed(2)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Reimprimindo orçamento #${orc['id']}...')),
                                );
                              },
                              icon: const Icon(Icons.print),
                              label: const Text('REIMPRIMIR'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                              onPressed: () async {
                                await DatabaseHelper.instance.excluirOrcamento(orc['id'] as int);
                                _carregar();
                              },
                              icon: const Icon(Icons.delete),
                              label: const Text('EXCLUIR'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }
}