class Viagem {
  DateTime data;
  String caminhao;
  String prefixo;
  String horaInicio;
  String horaFim;
  double hIni;
  double hFim;
  String tipo;
  int quantidade;
  String obs;
  List<String> fotos;

  Viagem({
    required this.data,
    this.caminhao = '',
    this.prefixo = '',
    this.horaInicio = '',
    this.horaFim = '',
    this.hIni = 0,
    this.hFim = 0,
    this.tipo = '',
    this.quantidade = 0,
    this.obs = '',
    required this.fotos,
  });

  Map<String, dynamic> toJson() {
    return {
      'data': data.toIso8601String(),
      'caminhao': caminhao,
      'destino': tipo,
      'quantidade': quantidade.toString(),
      'inicio': horaInicio,
      'fim': horaFim,
      'horimetro_inicio': hIni.toString(),
      'horimetro_fim': hFim.toString(),
      'fotos': fotos.toString(),
    };
  }
}
