double _numero(dynamic valor) => (valor as num?)?.toDouble() ?? 0;

class Previsao {
  final Atual atual;
  final List<Hora> horas;
  final List<Dia> dias;

  const Previsao({
    required this.atual,
    required this.horas,
    required this.dias,
  });

  factory Previsao.fromJson(Map<String, dynamic> json) {
    final hourly = json['hourly'];
    final daily = json['daily'];
    final atual = Atual.fromJson(json['current']);

    final horas = <Hora>[];
    for (var i = 0; i < hourly['time'].length; i++) {
      horas.add(
        Hora(
          data: DateTime.parse(hourly['time'][i]),
          temperatura: _numero(hourly['temperature_2m'][i]),
          chance: _numero(hourly['precipitation_probability'][i]),
          precipitacao: _numero(hourly['precipitation'][i]),
        ),
      );
    }

    final dias = <Dia>[];
    for (var i = 0; i < daily['time'].length; i++) {
      dias.add(
        Dia(
          data: DateTime.parse(daily['time'][i]),
          maxima: _numero(daily['temperature_2m_max'][i]),
          minima: _numero(daily['temperature_2m_min'][i]),
          precipitacao: _numero(daily['precipitation_sum'][i]),
          chance: _numero(daily['precipitation_probability_max'][i]),
        ),
      );
    }

    // A API retorna a partir da meia-noite; mostra só as próximas 24 horas.
    final inicio = atual.data.subtract(Duration(minutes: atual.data.minute));
    return Previsao(
      atual: atual,
      horas: horas.where((h) => !h.data.isBefore(inicio)).take(24).toList(),
      dias: dias,
    );
  }
}

class Atual {
  final DateTime data;
  final double temperatura;
  final double umidade;
  final double precipitacao;
  final double chuva;
  final double vento;

  const Atual({
    required this.data,
    required this.temperatura,
    required this.umidade,
    required this.precipitacao,
    required this.chuva,
    required this.vento,
  });

  factory Atual.fromJson(Map<String, dynamic> json) {
    return Atual(
      data: DateTime.parse(json['time']),
      temperatura: _numero(json['temperature_2m']),
      umidade: _numero(json['relative_humidity_2m']),
      precipitacao: _numero(json['precipitation']),
      chuva: _numero(json['rain']),
      vento: _numero(json['wind_speed_10m']),
    );
  }
}

class Hora {
  final DateTime data;
  final double temperatura;
  final double chance;
  final double precipitacao;

  const Hora({
    required this.data,
    required this.temperatura,
    required this.chance,
    required this.precipitacao,
  });
}

class Dia {
  final DateTime data;
  final double maxima;
  final double minima;
  final double precipitacao;
  final double chance;

  const Dia({
    required this.data,
    required this.maxima,
    required this.minima,
    required this.precipitacao,
    required this.chance,
  });
}
