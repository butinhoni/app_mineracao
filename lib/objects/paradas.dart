class Parada {
  DateTime data;
  String planta;
  String equipamento;
  String turno;
  String horaInicio;
  String horaFinal;
  String tipo;
  String motivo;
  List<String> fotos;

  Parada({
    required this.data,
    this.planta = 'Linha 01',
    this.equipamento = '',
    this.turno = 'Diurno',
    this.horaInicio = '',
    this.horaFinal = '',
    this.tipo = '',
    this.motivo = '',
    required this.fotos,
  });

  Map<String, dynamic> toJson() {
    return {
      "data": data.toIso8601String(),
      "linha": planta,
      'tipo': tipo,
      "motivo": motivo,
      "turno": turno,
      "hora_inicio": horaInicio,
      "hora_fim": horaFinal,
      "fotos": fotos.toString(),
      'equipamento': equipamento,
    };
  }
}
