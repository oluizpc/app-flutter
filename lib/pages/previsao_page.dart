import 'package:flutter/material.dart';

import '../models/cidade.dart';
import '../models/previsao.dart';
import '../services/tempo_service.dart';

class PrevisaoPage extends StatefulWidget {
  final Cidade cidade;

  const PrevisaoPage({super.key, required this.cidade});

  @override
  State<PrevisaoPage> createState() => _PrevisaoPageState();
}

class _PrevisaoPageState extends State<PrevisaoPage> {
  final _service = TempoService();
  late Future<Previsao> _previsao = _service.buscarPrevisao(widget.cidade);

  void _recarregar() {
    setState(() {
      _previsao = _service.buscarPrevisao(widget.cidade);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.cidade.nome),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
            onPressed: _recarregar,
          ),
        ],
      ),
      body: FutureBuilder<Previsao>(
        future: _previsao,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Não foi possível carregar a previsão.'),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _recarregar,
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            );
          }
          final previsao = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _atual(previsao.atual),
              _titulo('Próximas 24 horas'),
              _horas(previsao.horas),
              _titulo('Próximos dias'),
              for (final dia in previsao.dias) _dia(dia),
            ],
          );
        },
      ),
    );
  }

  Widget _titulo(String texto) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(texto, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  Widget _atual(Atual atual) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(widget.cidade.local),
            Text(
              '${atual.temperatura.round()}°C',
              style: Theme.of(context).textTheme.displayLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _info(Icons.water_drop, 'Umidade', '${atual.umidade.round()}%'),
                _info(Icons.air, 'Vento', '${atual.vento.round()} km/h'),
                _info(Icons.umbrella, 'Chuva', '${atual.chuva} mm'),
                _info(Icons.grain, 'Precip.', '${atual.precipitacao} mm'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(IconData icone, String nome, String valor) {
    return Expanded(
      child: Column(
        children: [
          Icon(icone, color: Colors.blue),
          Text(nome),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _horas(List<Hora> horas) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final hora in horas)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Text('${_doisDigitos(hora.data.hour)}h'),
                    const SizedBox(height: 4),
                    Text(
                      '${hora.temperatura.round()}°C',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text('${hora.chance.round()}%'),
                    Text('${hora.precipitacao} mm'),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _dia(Dia dia) {
    const semana = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
    final data =
        '${semana[dia.data.weekday - 1]}, '
        '${_doisDigitos(dia.data.day)}/${_doisDigitos(dia.data.month)}';
    final vaiChover = dia.chance >= 50;
    return Card(
      child: ListTile(
        leading: Icon(
          vaiChover ? Icons.umbrella : Icons.wb_sunny,
          color: vaiChover ? Colors.blue : Colors.orange,
        ),
        title: Text(data),
        subtitle: Text(
          'Chuva: ${dia.chance.round()}% (${dia.precipitacao} mm)',
        ),
        trailing: Text(
          '${dia.minima.round()}° / ${dia.maxima.round()}°',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }

  String _doisDigitos(int n) => n.toString().padLeft(2, '0');
}
