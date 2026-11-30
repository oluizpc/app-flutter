import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cidade.dart';
import '../models/previsao.dart';

class TempoService {
  Future<List<Cidade>> buscarCidades(String nome) async {
    final json = await _get(
      Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
        'name': nome,
        'count': '10',
        'language': 'pt',
        'format': 'json',
      }),
    );
    // Quando nada é encontrado, a API não envia o campo "results".
    final resultados = json['results'] as List? ?? [];
    return resultados.map((c) => Cidade.fromJson(c)).toList();
  }

  Future<Previsao> buscarPrevisao(Cidade cidade) async {
    final json = await _get(
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': '${cidade.latitude}',
        'longitude': '${cidade.longitude}',
        'current': 'temperature_2m,relative_humidity_2m,precipitation,rain,wind_speed_10m',
        'hourly': 'temperature_2m,precipitation_probability,precipitation,rain',
        'daily': 'temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max',
        'timezone': cidade.timezone,
      }),
    );
    return Previsao.fromJson(json);
  }

  Future<Map<String, dynamic>> _get(Uri url) async {
    final resposta = await http.get(url).timeout(const Duration(seconds: 15));
    if (resposta.statusCode != 200) {
      throw Exception('Erro ${resposta.statusCode} ao acessar a API');
    }
    return jsonDecode(utf8.decode(resposta.bodyBytes));
  }
}
