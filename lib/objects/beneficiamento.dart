class Beneficiamento {
  DateTime data;
  String planta;
  String turno;
  int conchas;
  String origem;
  String origemN;
  List<String> fotos;

  Beneficiamento({
    required this.data,
    this.planta = 'Linha 01',
    this.turno = 'Diurno',
    this.conchas = 0,
    this.origem = '',
    this.origemN = '',
    required this.fotos,
  });

  Map<String, dynamic> toJson() {
    return {
      'data': data.toIso8601String(),
      'linha': planta,
      'turno': turno,
      'origem': origem == 'Filão' ? '$origem $origemN' : origem,
      'quantidade': conchas.toString(),
      'fotos': fotos.toString(),
    };
  }
}
