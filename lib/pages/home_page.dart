import 'package:flutter/material.dart';

import '../models/cidade.dart';
import '../services/tempo_service.dart';
import 'previsao_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _service = TempoService();
  final _controller = TextEditingController();

  List<Cidade> _cidades = [];
  bool _carregando = false;
  String _mensagem = 'Digite o nome de uma cidade';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _buscar() async {
    final nome = _controller.text.trim();
    if (nome.isEmpty || _carregando) return;

    setState(() {
      _carregando = true;
      _cidades = [];
    });

    var cidades = <Cidade>[];
    var mensagem = 'Nenhuma cidade encontrada';
    try {
      cidades = await _service.buscarCidades(nome);
    } catch (_) {
      mensagem = 'Erro ao buscar. Verifique sua conexão.';
    }

    if (!mounted) return;
    setState(() {
      _cidades = cidades;
      _mensagem = mensagem;
      _carregando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Previsão do Tempo'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _buscar(),
              decoration: InputDecoration(
                labelText: 'Cidade',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  tooltip: 'Buscar',
                  onPressed: _buscar,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(child: _resultado()),
          ],
        ),
      ),
    );
  }

  Widget _resultado() {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_cidades.isEmpty) {
      return Center(child: Text(_mensagem));
    }
    return ListView.builder(
      itemCount: _cidades.length,
      itemBuilder: (context, i) {
        final cidade = _cidades[i];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.location_on),
            title: Text(cidade.nome),
            subtitle: Text(cidade.local),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => PrevisaoPage(cidade: cidade)),
            ),
          ),
        );
      },
    );
  }
}
