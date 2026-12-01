import 'package:flutter/material.dart';

import '../models/cep.dart';
import '../services/cep_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _service = CepService();
  final _controller = TextEditingController();
  final List<Cep> _lista = [];

  bool _carregando = false;
  String? _erro;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _consultar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final cep = await _service.buscar(_controller.text);
      setState(() {
        // Evita duplicados e mantém o resultado mais recente no topo.
        _lista.removeWhere((c) => c.cep == cep.cep);
        _lista.insert(0, cep);
      });
      _controller.clear();
    } on CepException catch (e) {
      setState(() => _erro = e.mensagem);
    } finally {
      setState(() => _carregando = false);
    }
  }

  /// Consulta novamente todos os CEPs da lista.
  /// Se um deles falhar, mantém o dado antigo.
  Future<void> _atualizar() async {
    final atualizados = await Future.wait(
      _lista.map((c) => _service.buscar(c.cep).catchError((_) => c)),
    );
    setState(() {
      _lista
        ..clear()
        ..addAll(atualizados);
    });
  }

  void _remover(Cep cep) {
    setState(() => _lista.remove(cep));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Consulta de CEP')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Digite o CEP',
                      hintText: '01001-000',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _consultar(),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: _carregando ? null : _consultar,
                  child: const Text('Buscar'),
                ),
              ],
            ),
          ),
          if (_carregando) const LinearProgressIndicator(),
          if (_erro != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_erro!, style: TextStyle(color: Colors.red.shade900)),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _atualizar,
              child: _lista.isEmpty
                  // AlwaysScrollable permite puxar mesmo com a lista vazia.
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 120),
                        Center(
                          child: Text('Nenhum CEP consultado ainda.'),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: _lista.length,
                      itemBuilder: (context, i) {
                        final c = _lista[i];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.location_on),
                            title: Text('${c.logradouro}, ${c.bairro}'),
                            subtitle: Text('${c.localidade} - ${c.uf}\nCEP ${c.cep}'),
                            isThreeLine: true,
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _remover(c),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}