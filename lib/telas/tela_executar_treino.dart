import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/cores.dart';
import '../core/moldura.dart';
import '../core/treinos.dart';
import '../core/treinos_feitos.dart';

// ============================================
// FAZENDO O TREINO
// Um exercício de cada vez. Você marca cada série
// feita e o descanso começa a contar sozinho.
// No fim, o treino vira registro.
// ============================================
class TelaExecutarTreino extends StatefulWidget {
  final Treino treino;

  const TelaExecutarTreino({super.key, required this.treino});

  @override
  State<TelaExecutarTreino> createState() => _TelaExecutarTreinoState();
}

class _TelaExecutarTreinoState extends State<TelaExecutarTreino> {
  int _qual = 0; // qual exercício
  int _feitas = 0; // séries feitas deste exercício
  int _totalDeSeries = 0; // para o registro do fim

  bool _descansando = false;
  int _faltam = 0;
  Timer? _relogio;

  final DateTime _comecou = DateTime.now();
  bool _terminou = false;

  List<Exercicio> get _lista => widget.treino.exercicios;
  Exercicio get _agora => _lista[_qual];
  bool get _ultimoExercicio => _qual >= _lista.length - 1;

  @override
  void dispose() {
    // Sem isso o descanso continua correndo depois que
    // a tela fecha, e o app reclama de setState em tela morta.
    _relogio?.cancel();
    super.dispose();
  }

  // ---- marcar uma série ----
  void _serieFeita() {
    setState(() {
      _feitas++;
      _totalDeSeries++;
    });

    final bool acabouOExercicio = _feitas >= _agora.series;
    if (acabouOExercicio && _ultimoExercicio) {
      _terminar();
      return;
    }

    if (_agora.descanso > 0) {
      _descansar();
    } else {
      _avancar();
    }
  }

  void _descansar() {
    setState(() {
      _descansando = true;
      _faltam = _agora.descanso;
    });
    _relogio?.cancel();
    _relogio = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (_faltam <= 1) {
        t.cancel();
        // Chama a atenção sem precisar de som próprio: o toque
        // de alerta do sistema mais uma vibrada.
        SystemSound.play(SystemSoundType.alert);
        HapticFeedback.heavyImpact();
        _avancar();
      } else {
        setState(() => _faltam--);
      }
    });
  }

  void _pularDescanso() {
    _relogio?.cancel();
    _avancar();
  }

  // Sai do descanso e, se o exercício acabou, passa ao próximo.
  void _avancar() {
    if (!mounted) return;
    setState(() {
      _descansando = false;
      if (_feitas >= _agora.series) {
        _qual++;
        _feitas = 0;
      }
    });
  }

  // ---- fim ----
  Future<void> _terminar() async {
    _relogio?.cancel();
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.heavyImpact();

    await GuardaTreinosFeitos.acrescentar(
      TreinoFeito(
        treinoId: widget.treino.id,
        nome: widget.treino.nome,
        quando: DateTime.now(),
        segundos: DateTime.now().difference(_comecou).inSeconds,
        series: _totalDeSeries,
      ),
    );
    if (!mounted) return;
    setState(() => _terminou = true);
  }

  // ---- sair no meio ----
  Future<bool> _podeSair() async {
    if (_terminou) return true;
    final bool? sim = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: corCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: corVermelho, width: 1.6),
        ),
        title: Text(
          'Parar o treino?',
          style: estiloTexto(tamanho: 17).copyWith(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'O que você já fez não vai ser guardado.',
          style: estiloTexto(cor: corCinza, tamanho: 14),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'CONTINUAR TREINANDO',
              style: estiloTexto(cor: corCinza, tamanho: 14),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'PARAR',
              style: estiloTexto(cor: corVermelho, tamanho: 14)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    return sim ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool saiu, Object? _) async {
        if (saiu) return;
        // Pega o navegador ANTES de esperar a resposta: depois
        // do await a tela pode já não estar mais de pé.
        final NavigatorState navegador = Navigator.of(context);
        if (await _podeSair()) navegador.pop();
      },
      child: Scaffold(
        backgroundColor: corFundo,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.white,
          title: Text(widget.treino.nome, style: estiloTitulao(tamanho: 20)),
        ),
        body: _terminou
            ? _Fim(
                treino: widget.treino,
                segundos: DateTime.now().difference(_comecou).inSeconds,
                series: _totalDeSeries,
                aoSair: () => Navigator.of(context).pop(),
              )
            : _descansando
                ? _Descanso(
                    faltam: _faltam,
                    total: _agora.descanso,
                    aSeguir: _feitas >= _agora.series
                        ? _lista[_qual + 1].nome
                        : 'série ${_feitas + 1} de ${_agora.series}',
                    aoPular: _pularDescanso,
                  )
                : _Fazendo(
                    exercicio: _agora,
                    feitas: _feitas,
                    qual: _qual,
                    deQuantos: _lista.length,
                    aoMarcar: _serieFeita,
                  ),
      ),
    );
  }
}

// ============================================
// FAZENDO A SÉRIE
// ============================================
class _Fazendo extends StatelessWidget {
  final Exercicio exercicio;
  final int feitas;
  final int qual;
  final int deQuantos;
  final VoidCallback aoMarcar;

  const _Fazendo({
    required this.exercicio,
    required this.feitas,
    required this.qual,
    required this.deQuantos,
    required this.aoMarcar,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            children: <Widget>[
              Text(
                'EXERCÍCIO ${qual + 1} DE $deQuantos',
                style: estiloEtiqueta(),
              ),
              const SizedBox(height: 10),
              Text(
                exercicio.nome,
                style: estiloTexto(tamanho: 26)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              _FotoGrande(caminho: exercicio.imagem),
              const SizedBox(height: 22),

              // As bolinhas: cheias são as séries já feitas.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (int i = 0; i < exercicio.series; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < feitas ? corVermelho : Colors.transparent,
                          border: Border.all(color: corVermelho, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'SÉRIE ${feitas + 1} DE ${exercicio.series}',
                  style: estiloEtiqueta(),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    Text(
                      '${exercicio.repeticoes}',
                      style: estiloNumero(tamanho: 56),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'repetições',
                      style: estiloTexto(cor: corCinza, tamanho: 16),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Moldura(
            aoTocar: aoMarcar,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 22),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(Icons.check, color: corVermelho, size: 26),
                  const SizedBox(width: 10),
                  Text(
                    'SÉRIE FEITA',
                    style: estiloTexto(cor: corVermelho, tamanho: 16)
                        .copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================
// DESCANSANDO
// ============================================
class _Descanso extends StatelessWidget {
  final int faltam;
  final int total;
  final String aSeguir;
  final VoidCallback aoPular;

  const _Descanso({
    required this.faltam,
    required this.total,
    required this.aSeguir,
    required this.aoPular,
  });

  @override
  Widget build(BuildContext context) {
    final int mm = faltam ~/ 60;
    final int ss = faltam % 60;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        children: <Widget>[
          const Spacer(),
          Text('DESCANSANDO', style: estiloEtiqueta()),
          const SizedBox(height: 24),
          SizedBox(
            width: 240,
            height: 240,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox(
                  width: 240,
                  height: 240,
                  child: CircularProgressIndicator(
                    value: total == 0 ? 0 : faltam / total,
                    strokeWidth: 9,
                    backgroundColor: corBorda,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(corVermelho),
                  ),
                ),
                Text(
                  '${mm.toString().padLeft(2, '0')}:'
                  '${ss.toString().padLeft(2, '0')}',
                  style: estiloNumero(tamanho: 58),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'a seguir: $aSeguir',
            textAlign: TextAlign.center,
            style: estiloTexto(cor: corCinza, tamanho: 15),
          ),
          const Spacer(),
          Moldura(
            aoTocar: aoPular,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(Icons.skip_next, color: corVermelho, size: 26),
                  const SizedBox(width: 10),
                  Text(
                    'PULAR DESCANSO',
                    style: estiloTexto(cor: corVermelho, tamanho: 15)
                        .copyWith(fontWeight: FontWeight.w700, letterSpacing: 1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================
// ACABOU
// ============================================
class _Fim extends StatelessWidget {
  final Treino treino;
  final int segundos;
  final int series;
  final VoidCallback aoSair;

  const _Fim({
    required this.treino,
    required this.segundos,
    required this.series,
    required this.aoSair,
  });

  @override
  Widget build(BuildContext context) {
    final int m = segundos ~/ 60;
    final String tempo =
        m < 60 ? '$m min' : '${m ~/ 60} h ${(m % 60).toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        children: <Widget>[
          const Spacer(),
          const Icon(Icons.check_circle, color: corVerde, size: 86),
          const SizedBox(height: 20),
          Text(
            'TREINO FEITO',
            style: estiloTitulao(tamanho: 32),
          ),
          const SizedBox(height: 26),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              _Numero(valor: tempo, rotulo: 'de treino'),
              _Numero(valor: '$series', rotulo: 'séries feitas'),
              _Numero(
                valor: '${treino.exercicios.length}',
                rotulo: 'exercícios',
              ),
            ],
          ),
          const Spacer(),
          Moldura(
            aoTocar: aoSair,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'PRONTO',
                  style: estiloTexto(cor: corVermelho, tamanho: 16)
                      .copyWith(fontWeight: FontWeight.w700, letterSpacing: 2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Numero extends StatelessWidget {
  final String valor;
  final String rotulo;

  const _Numero({required this.valor, required this.rotulo});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(valor, style: estiloNumero(tamanho: 26)),
        const SizedBox(height: 4),
        Text(rotulo, style: estiloTexto(cor: corCinza, tamanho: 12)),
      ],
    );
  }
}

// ============================================
// A FOTO DO EXERCÍCIO, GRANDE
// ============================================
class _FotoGrande extends StatelessWidget {
  final String? caminho;

  const _FotoGrande({required this.caminho});

  @override
  Widget build(BuildContext context) {
    final String? c = caminho;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 210,
        width: double.infinity,
        child: c == null
            ? ColoredBox(
                color: corCardClaro,
                child: Icon(
                  Icons.fitness_center,
                  color: corCinza.withValues(alpha: 0.4),
                  size: 56,
                ),
              )
            : Image.file(
                File(c),
                fit: BoxFit.cover,
                // Se o arquivo sumir, mostra o quadro vazio em
                // vez de deixar a tela quebrar no meio do treino.
                errorBuilder: (_, _, _) => ColoredBox(
                  color: corCardClaro,
                  child: Icon(
                    Icons.broken_image,
                    color: corCinza.withValues(alpha: 0.4),
                    size: 56,
                  ),
                ),
              ),
      ),
    );
  }
}
