// ============================================
// MODELOS
// Aqui definimos o "formato" dos nossos dados.
// ============================================

class ExercicioModelo {
  String nome;
  int series;
  String repeticoes; // texto porque pode ser "8-12"

  ExercicioModelo({
    required this.nome,
    required this.series,
    required this.repeticoes,
  });

  Map<String, dynamic> paraMapa() {
    return {
      'nome': nome,
      'series': series,
      'repeticoes': repeticoes,
    };
  }

  factory ExercicioModelo.doMapa(Map<String, dynamic> mapa) {
    return ExercicioModelo(
      nome: mapa['nome'] ?? '',
      series: mapa['series'] ?? 3,
      repeticoes: mapa['repeticoes'] ?? '10',
    );
  }
}

class TreinoModelo {
  String id;
  String nome;
  String objetivo;            // Hipertrofia, Força, Emagrecimento, Resistência
  String nivel;               // Iniciante, Intermediário, Avançado
  List<String> dias;          // ['SEG', 'QUA', 'SEX']
  List<String> grupos;        // ['Peito', 'Tríceps']
  List<ExercicioModelo> exercicios;
  int descanso;               // segundos de descanso entre séries
  String observacoes;

  TreinoModelo({
    required this.id,
    required this.nome,
    required this.objetivo,
    required this.nivel,
    required this.dias,
    required this.grupos,
    required this.exercicios,
    required this.descanso,
    required this.observacoes,
  });

  // Cria um treino novo e vazio
  factory TreinoModelo.novo() {
    return TreinoModelo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nome: '',
      objetivo: 'Hipertrofia',
      nivel: 'Intermediário',
      dias: [],
      grupos: [],
      exercicios: [],
      descanso: 90,
      observacoes: '',
    );
  }

  Map<String, dynamic> paraMapa() {
    return {
      'id': id,
      'nome': nome,
      'objetivo': objetivo,
      'nivel': nivel,
      'dias': dias,
      'grupos': grupos,
      'exercicios': exercicios.map((e) => e.paraMapa()).toList(),
      'descanso': descanso,
      'observacoes': observacoes,
    };
  }

  factory TreinoModelo.doMapa(Map<String, dynamic> mapa) {
    final listaEx = (mapa['exercicios'] as List?) ?? [];

    return TreinoModelo(
      id: mapa['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      nome: mapa['nome'] ?? '',
      // o "?? mapa['grupo']" serve para ler treinos salvos na versão antiga
      objetivo: mapa['objetivo'] ?? mapa['grupo'] ?? 'Hipertrofia',
      nivel: mapa['nivel'] ?? 'Intermediário',
      dias: List<String>.from(mapa['dias'] ?? []),
      grupos: List<String>.from(mapa['grupos'] ?? []),
      exercicios: listaEx
          .map((e) => ExercicioModelo.doMapa(Map<String, dynamic>.from(e)))
          .toList(),
      descanso: mapa['descanso'] ?? 90,
      observacoes: mapa['observacoes'] ?? '',
    );
  }
}