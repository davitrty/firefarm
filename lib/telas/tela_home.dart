import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../core/chama_quadros.dart';
import '../core/cores.dart';
import 'tela_agua.dart';
import 'tela_dieta.dart';
import 'tela_livro.dart';
import 'tela_meditacao.dart';
import 'tela_sono.dart';
import 'tela_treino.dart';

// ============================================
// TELA HOME
// Botão TREINO no canto superior direito e,
// embaixo, a lista de cards do app.
// ============================================
class TelaHome extends StatelessWidget {
  const TelaHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Topo: nome do app na esquerda, botão na direita
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _MarcaApp(),
                  _BotaoTreino(),
                ],
              ),

              const SizedBox(height: 26),

              // ---- CARDS ----
              // Quadrados com o ícone. Para colocar mais um,
              // é só acrescentar outro _CardMenu nesta lista:
              // eles se arrumam sozinhos, lado a lado.
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _CardMenu(
                      icone: const Icon(
                        Icons.self_improvement,
                        color: corVermelho,
                        size: 44,
                      ),
                      nome: 'Meditação',
                      abrir: (context) => const TelaMeditacao(),
                    ),
                    _CardMenu(
                      icone: const Icon(Icons.local_drink, color: corVermelho, size: 44),
                      nome: 'Água',
                      abrir: (context) => const TelaAgua(),
                    ),
                    _CardMenu(
                      icone: const Icon(
                        Icons.menu_book,
                        color: corVermelho,
                        size: 44,
                      ),
                      nome: 'Livro',
                      abrir: (context) => const TelaLivro(),
                    ),
                    _CardMenu(
                      icone: const Icon(
                        Icons.bedtime,
                        color: corVermelho,
                        size: 44,
                      ),
                      nome: 'Sono',
                      abrir: (context) => const TelaSono(),
                    ),
                    _CardMenu(
                      icone: const _IconeTigela(lado: 50, cor: corVermelho),
                      nome: 'Dieta',
                      abrir: (context) => const TelaDieta(),
                    ),
                  ],
                ),
              ),

              // Espaço livre para os próximos cards
              const Expanded(child: SizedBox()),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================
// MARCA DO APP (canto superior esquerdo)
// Chama vermelha + o nome, na fonte de título.
// ============================================
class _MarcaApp extends StatelessWidget {
  const _MarcaApp();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('FIREFARM', style: estiloMarca(tamanho: 18)),
        const SizedBox(width: 7),
        const _IconeChama(altura: 20, cor: corVermelho),
      ],
    );
  }
}

// ============================================
// BOTÃO TREINO (pequeno, no canto)
// Fundo preto, borda vermelha, conteúdo vermelho.
// ============================================
class _BotaoTreino extends StatelessWidget {
  const _BotaoTreino();

  @override
  Widget build(BuildContext context) {
    return _MolduraVermelha(
      aoTocar: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const TelaTreino()),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _IconeHalter(largura: 24, cor: corVermelho),
            const SizedBox(width: 9),
            Text(
              'TREINO',
              style: estiloTexto(
                cor: corVermelho,
                tamanho: 13,
                peso: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// CARD DO MENU (quadrado, só o ícone)
// O nome não aparece na tela: serve para o
// leitor de tela dizer o que é o botão.
// ============================================
class _CardMenu extends StatelessWidget {
  final Widget icone;
  final String nome;
  final Widget Function(BuildContext) abrir;

  static const double _lado = 100;

  const _CardMenu({
    required this.icone,
    required this.nome,
    required this.abrir,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: nome,
      button: true,
      child: SizedBox(
        width: _lado,
        height: _lado,
        child: _MolduraVermelha(
          aoTocar: () => Navigator.of(context).push(
            MaterialPageRoute(builder: abrir),
          ),
          child: Center(child: icone),
        ),
      ),
    );
  }
}

// ============================================
// A MOLDURA: preto com borda vermelha.
// Tudo que é clicável na Home usa ela, para o
// visual ficar igual em todo lugar.
// ============================================
class _MolduraVermelha extends StatelessWidget {
  final Widget child;
  final VoidCallback aoTocar;

  const _MolduraVermelha({required this.child, required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: corVermelho, width: 1.6),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          splashColor: corVermelho.withValues(alpha: 0.18),
          highlightColor: corVermelho.withValues(alpha: 0.10),
          onTap: aoTocar,
          child: child,
        ),
      ),
    );
  }
}

// ============================================
// ÍCONE DA CHAMA (desenhado, não é imagem)
// Fogo animado: 10 quadros que se alternam,
// um a cada 40 ms, igual ao GIF de referência.
// Os contornos vêm de core/chama_quadros.dart.
// ============================================
class _IconeChama extends StatefulWidget {
  final double altura;
  final Color cor;

  const _IconeChama({required this.altura, required this.cor});

  @override
  State<_IconeChama> createState() => _IconeChamaState();
}

class _IconeChamaState extends State<_IconeChama>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    // 10 quadros de 40 ms = uma volta completa a cada 0,4 s
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 40 * chamaQuadros.length),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final int quadro =
            (_ctrl.value * chamaQuadros.length).floor() % chamaQuadros.length;
        return CustomPaint(
          size: Size(widget.altura * chamaLargura / 100, widget.altura),
          painter: _PintorChama(widget.cor, quadro),
        );
      },
    );
  }
}

class _PintorChama extends CustomPainter {
  final Color cor;
  final int quadro;

  _PintorChama(this.cor, this.quadro);

  static const Color _laranja = Color(0xFFFF9500);

  @override
  void paint(Canvas canvas, Size size) {
    // Os contornos vivem num espaço de altura 100
    final double esc = size.height / 100;
    final List<List<List<double>>> camadas = chamaQuadros[quadro];

    // Monta um caminho com todos os pedaços de uma camada
    // (os pedaços pequenos são as fagulhas soltas).
    Path caminho(List<List<double>> camada) {
      final Path p = Path();
      for (final List<double> pedaco in camada) {
        p.moveTo(pedaco[0] * esc, pedaco[1] * esc);
        for (int i = 2; i < pedaco.length; i += 2) {
          p.lineTo(pedaco[i] * esc, pedaco[i + 1] * esc);
        }
        p.close();
      }
      return p;
    }

    canvas.drawPath(caminho(camadas[0]), Paint()..color = cor);
    canvas.drawPath(caminho(camadas[1]), Paint()..color = _laranja);

    // O miolo: borrado por baixo para brilhar, firme por cima
    final Path miolo = caminho(camadas[2]);
    canvas.drawPath(
      miolo,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3.2 * esc),
    );
    canvas.drawPath(miolo, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _PintorChama antigo) =>
      antigo.quadro != quadro || antigo.cor != cor;
}

// ============================================
// ÍCONE DA TIGELA DE FRUTAS (desenhado)
// Feito em contorno, não maciço: tigela com
// maçã, banana e pera atrás.
// ============================================
class _IconeTigela extends StatelessWidget {
  final double lado;
  final Color cor;

  const _IconeTigela({required this.lado, required this.cor});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(lado, lado),
      painter: _PintorTigela(cor),
    );
  }
}

class _PintorTigela extends CustomPainter {
  final Color cor;

  _PintorTigela(this.cor);

  // Tudo abaixo e desenhado numa grade de 100x100 e depois
  // esticado para o tamanho real do icone.
  static const double _borda = 62; // altura da borda da tigela

  // --- as frutas ---
  static Path _maca() =>
      Path()..addOval(Rect.fromCircle(center: const Offset(26, 46), radius: 15));

  static Path _macaTalo() => Path()
    ..moveTo(26, 31)
    ..cubicTo(26, 26, 27, 24, 30, 21);

  static Path _pera() => Path()
    ..moveTo(79, 20)
    ..cubicTo(85, 21, 87, 28, 87, 35)
    ..cubicTo(87, 41, 93, 45, 93, 52)
    ..cubicTo(93, 60, 87, 66, 79, 66)
    ..cubicTo(71, 66, 65, 60, 65, 52)
    ..cubicTo(65, 45, 71, 41, 71, 35)
    ..cubicTo(71, 28, 73, 21, 79, 20)
    ..close();

  static Path _peraTalo() => Path()
    ..moveTo(79, 20)
    ..cubicTo(79, 16, 80, 14, 83, 11);

  static Path _banana() => Path()
    ..moveTo(36, 48)
    ..cubicTo(31, 20, 48, 8, 64, 20)
    ..cubicTo(52, 23, 42, 32, 36, 48)
    ..close();

  static Path _peDaTigela() => Path()
    ..moveTo(40, 90)
    ..lineTo(37, 96)
    ..lineTo(63, 96)
    ..lineTo(60, 90);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);

    final Paint traco = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Estas duas tintas nao pintam: elas apagam o que ja foi
    // desenhado. E assim que a fruta da frente "tampa" a de tras,
    // deixando um vao limpo entre os tracos.
    final Paint apagarDentro = Paint()
      ..blendMode = BlendMode.clear
      ..style = PaintingStyle.fill;
    final Paint apagarVolta = Paint()
      ..blendMode = BlendMode.clear
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void tampar(Path forma) {
      canvas.drawPath(forma, apagarDentro);
      canvas.drawPath(forma, apagarVolta);
    }

    // Precisa de uma camada propria para o apagar funcionar.
    canvas.saveLayer(const Rect.fromLTWH(0, 0, 100, 100), Paint());

    // De tras para a frente: banana, pera, maca, tigela.
    canvas.drawPath(_banana(), traco);

    tampar(_pera());
    canvas.drawPath(_pera(), traco);
    canvas.drawPath(_peraTalo(), traco);

    tampar(_maca());
    canvas.drawPath(_maca(), traco);
    canvas.drawPath(_macaTalo(), traco);

    // Apaga o que de fruta passou da borda: o resto esta dentro da tigela.
    canvas.drawRect(const Rect.fromLTRB(0, _borda, 100, 100), apagarDentro);

    // A tigela por cima.
    canvas.drawLine(const Offset(8, _borda), const Offset(92, _borda), traco);
    canvas.drawArc(
      Rect.fromCenter(
        center: const Offset(50, _borda),
        width: 84,
        height: 60,
      ),
      0,
      math.pi,
      false,
      traco,
    );
    canvas.drawPath(_peDaTigela(), traco);

    canvas.restore(); // fecha a camada
    canvas.restore(); // fecha a escala
  }

  @override
  bool shouldRepaint(covariant _PintorTigela antigo) => antigo.cor != cor;
}

// ============================================
// ÍCONE DO HALTER (desenhado, não é imagem)
// Barra central + 2 discos de cada lado,
// deitado na horizontal.
// ============================================
class _IconeHalter extends StatelessWidget {
  final double largura;
  final Color cor;

  const _IconeHalter({required this.largura, required this.cor});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(largura, largura * 0.58),
      painter: _PintorHalter(cor),
    );
  }
}

class _PintorHalter extends CustomPainter {
  final Color cor;

  _PintorHalter(this.cor);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double meio = h / 2;

    // Desenha um retângulo arredondado deitado no centro
    void peca(Paint tinta, double de, double ate, double altura) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            de * w,
            meio - altura * h / 2,
            ate * w,
            meio + altura * h / 2,
          ),
          Radius.circular(h * 0.14),
        ),
        tinta,
      );
    }

    final Paint tinta = Paint()..color = cor;
    peca(tinta, 0.00, 0.11, 0.60); // disco de fora, esquerda
    peca(tinta, 0.16, 0.31, 1.00); // disco de dentro, esquerda
    peca(tinta, 0.31, 0.69, 0.22); // barra do meio
    peca(tinta, 0.69, 0.84, 1.00); // disco de dentro, direita
    peca(tinta, 0.89, 1.00, 0.60); // disco de fora, direita
  }

  @override
  bool shouldRepaint(covariant _PintorHalter antigo) => antigo.cor != cor;
}
