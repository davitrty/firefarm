import 'package:flutter/material.dart';
import '../core/chama_quadros.dart';
import '../core/cores.dart';
import '../core/missoes.dart';
import '../core/moldura.dart';
import '../core/tigela_contornos.dart';
import 'atualizar.dart';
import 'missao.dart';
import 'tela_agua.dart';
import 'tela_anotacoes.dart';
import 'tela_banho_gelado.dart';
import 'tela_dieta.dart';
import 'tela_gatilho.dart';
import 'tela_livro.dart';
import 'tela_meditacao.dart';
import 'tela_sono.dart';
import 'tela_treino.dart';
import 'tela_videogame.dart';

// ============================================
// TELA HOME
// Botão TREINO no canto superior direito e,
// embaixo, a lista de cards do app.
// ============================================
class TelaHome extends StatefulWidget {
  const TelaHome({super.key});

  @override
  State<TelaHome> createState() => _TelaHomeState();
}

class _TelaHomeState extends State<TelaHome> {
  // Os dias em que a missão foi cumprida. Vem do card
  // de missão e desce para o calendário marcar o check.
  Set<String> _cumpridos = <String>{};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Rola a tela toda: em celular baixo o calendário
        // nao cabe junto com os cards.
        child: SingleChildScrollView(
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

              const SizedBox(height: 20),

              // ---- MISSÃO DO DIA ----
              CardMissao(
                aoMudar: (Set<String> dias) =>
                    setState(() => _cumpridos = dias),
              ),

              const SizedBox(height: 14),

              // ---- CARDS ----
              // Quadrados com o ícone. Para colocar mais um,
              // é só acrescentar outro _CardMenu nesta lista:
              // eles se arrumam sozinhos, lado a lado.
              _GradeCards(
                children: [
                  _CardMenu(
                    icone: const Icon(
                      Icons.self_improvement,
                      color: corVermelho,
                      size: 52,
                    ),
                    nome: 'Meditação',
                    abrir: (context) => const TelaMeditacao(),
                  ),
                  _CardMenu(
                    icone: const Icon(Icons.local_drink, color: corVermelho, size: 52),
                    nome: 'Água',
                    abrir: (context) => const TelaAgua(),
                  ),
                  _CardMenu(
                    icone: const Icon(
                      Icons.menu_book,
                      color: corVermelho,
                      size: 52,
                    ),
                    nome: 'Livro',
                    abrir: (context) => const TelaLivro(),
                  ),
                  _CardMenu(
                    icone: const Icon(
                      Icons.bedtime,
                      color: corVermelho,
                      size: 52,
                    ),
                    nome: 'Sono',
                    abrir: (context) => const TelaSono(),
                  ),
                  _CardMenu(
                    icone: const _IconeTigela(lado: 68, cor: corVermelho),
                    nome: 'Dieta',
                    abrir: (context) => const TelaDieta(),
                  ),
                  _CardMenu(
                    icone: const Icon(
                      Icons.sports_esports,
                      color: corVermelho,
                      size: 54,
                    ),
                    nome: 'Video game',
                    abrir: (context) => const TelaVideoGame(),
                  ),
                  _CardMenu(
                    icone: const IconeBanhoGelado(tamanho: 56),
                    nome: 'Banho gelado',
                    abrir: (context) => const TelaBanhoGelado(),
                  ),
                  _CardMenu(
                    icone: const Icon(
                      Icons.front_hand,
                      color: corVermelho,
                      size: 52,
                    ),
                    nome: 'Gatilho',
                    abrir: (context) => const TelaGatilho(),
                  ),
                  _CardMenu(
                    icone: const Icon(
                      Icons.sticky_note_2,
                      color: corVermelho,
                      size: 52,
                    ),
                    nome: 'Anotações',
                    abrir: (context) => const TelaAnotacoes(),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // ---- CALENDÁRIO ----
              _Calendario(cumpridos: _cumpridos),

              const SizedBox(height: 10),

              // ---- ATUALIZAR ----
              const BotaoAtualizar(),

              const SizedBox(height: 8),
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
    return Moldura(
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
// ============================================
// A GRADE DOS CARDS
// Três por fileira, dividindo a largura da tela
// entre eles: assim não sobra espaço na direita.
// Pôr mais um card é só acrescentar na lista.
// ============================================
class _GradeCards extends StatelessWidget {
  static const int _porFileira = 3;
  static const double _vao = 12;

  final List<Widget> children;

  const _GradeCards({required this.children});

  @override
  Widget build(BuildContext context) {
    final List<Widget> fileiras = <Widget>[];

    for (int i = 0; i < children.length; i += _porFileira) {
      final int fim =
          i + _porFileira > children.length ? children.length : i + _porFileira;
      final List<Widget> daVez = children.sublist(i, fim);

      final List<Widget> colunas = <Widget>[];
      for (int k = 0; k < _porFileira; k++) {
        if (k > 0) colunas.add(const SizedBox(width: _vao));
        // A última fileira pode vir incompleta: o lugar que
        // sobra fica vazio, mas continua ocupando a coluna,
        // senão os cards esticariam para preencher.
        colunas.add(
          Expanded(child: k < daVez.length ? daVez[k] : const SizedBox()),
        );
      }

      if (fileiras.isNotEmpty) fileiras.add(const SizedBox(height: _vao));
      fileiras.add(
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: colunas),
      );
    }

    return Column(children: fileiras);
  }
}

class _CardMenu extends StatelessWidget {
  final Widget icone;
  final String nome;
  final Widget Function(BuildContext) abrir;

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
      // Quadrado: a largura vem da fileira, a altura segue ela.
      child: AspectRatio(
        aspectRatio: 1,
        child: Moldura(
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
// CALENDÁRIO DO MÊS
// Mostra o mês de hoje, com o dia de hoje marcado.
// Ainda não guarda nada: é só o calendário na tela.
// ============================================
class _Calendario extends StatelessWidget {
  // Os dias com a missão cumprida, como "2026-12-10".
  final Set<String> cumpridos;

  const _Calendario({required this.cumpridos});

  static const List<String> _meses = [
    'JANEIRO', 'FEVEREIRO', 'MARÇO', 'ABRIL', 'MAIO', 'JUNHO',
    'JULHO', 'AGOSTO', 'SETEMBRO', 'OUTUBRO', 'NOVEMBRO', 'DEZEMBRO',
  ];

  // A semana começa no domingo, como nos calendários daqui.
  static const List<String> _semana = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final DateTime hoje = DateTime.now();
    final DateTime primeiro = DateTime(hoje.year, hoje.month, 1);

    // weekday vem com segunda = 1 e domingo = 7.
    // O resto por 7 joga o domingo para a coluna 0.
    final int vazios = primeiro.weekday % 7;

    // O dia 0 do mês seguinte é o último dia deste mês.
    final int diasNoMes = DateTime(hoje.year, hoje.month + 1, 0).day;

    final List<Widget> celulas = <Widget>[
      for (int i = 0; i < vazios; i++) const SizedBox(height: _Dia.altura),
      for (int d = 1; d <= diasNoMes; d++)
        _Dia(
          numero: d,
          ehHoje: d == hoje.day,
          cumprido: cumpridos.contains(
            GuardaMissoes.chaveDoDia(DateTime(hoje.year, hoje.month, d)),
          ),
        ),
    ];
    while (celulas.length % 7 != 0) {
      celulas.add(const SizedBox(height: _Dia.altura));
    }

    final List<Widget> linhas = <Widget>[];
    for (int i = 0; i < celulas.length; i += 7) {
      linhas.add(
        Row(
          children: <Widget>[
            for (final Widget c in celulas.sublist(i, i + 7))
              Expanded(child: c),
          ],
        ),
      );
    }

    return Moldura(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
        child: Column(
          children: <Widget>[
            Text(
              '${_meses[hoje.month - 1]} ${hoje.year}',
              style: estiloTitulao(tamanho: 20),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                for (final String s in _semana)
                  Expanded(
                    child: Text(
                      s,
                      textAlign: TextAlign.center,
                      style: estiloTexto(cor: corCinza, tamanho: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            ...linhas,
          ],
        ),
      ),
    );
  }
}

class _Dia extends StatelessWidget {
  static const double altura = 40;
  static const double bola = 27;

  final int numero;
  final bool ehHoje;

  // Missão cumprida neste dia: ganha o risquinho verde.
  final bool cumprido;

  const _Dia({
    required this.numero,
    required this.ehHoje,
    this.cumprido = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: altura,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: bola,
            height: bola,
            alignment: Alignment.center,
            decoration: ehHoje
                ? const BoxDecoration(
                    color: corVermelho,
                    shape: BoxShape.circle,
                  )
                : null,
            child: Text(
              '$numero',
              style: estiloTexto(
                cor: ehHoje ? Colors.black : Colors.white,
                tamanho: 14,
              ).copyWith(fontWeight: ehHoje ? FontWeight.w700 : FontWeight.w500),
            ),
          ),
          // O espaço fica reservado mesmo sem o check, senão
          // os dias marcados empurrariam a linha para baixo.
          SizedBox(
            height: 11,
            child: cumprido
                ? const Icon(Icons.check, color: corVerde, size: 11)
                : null,
          ),
        ],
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

  // As frutas nao sao desenhadas a mao: os contornos em
  // tigelaContornos foram tirados da propria imagem de
  // referencia, entao o desenho sai igual ao original.
  static Path _frutas() {
    final Path caminho = Path()..fillType = PathFillType.evenOdd;
    for (final List<double> c in tigelaContornos) {
      caminho.moveTo(c[0], c[1]);
      for (int k = 2; k < c.length; k += 2) {
        caminho.lineTo(c[k], c[k + 1]);
      }
      caminho.close();
    }
    return caminho;
  }

  static const double _borda = 44; // altura da borda da tigela

  static Path _tigela() => Path()
    ..moveTo(3, _borda)
    ..cubicTo(4, 68, 18, 88, 50, 88)
    ..cubicTo(82, 88, 96, 68, 97, _borda)
    ..close();

  // O pe fica vazado, so o contorno.
  static final RRect _pe = RRect.fromLTRBR(36, 88, 64, 96, const Radius.circular(2));

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);

    final Paint cheio = Paint()
      ..color = cor
      ..style = PaintingStyle.fill;
    final Paint traco = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // As frutas, que ficam atras da tigela.
    canvas.drawPath(_frutas(), cheio);

    // O corpo da tigela e macico. Pinta duas vezes de proposito:
    // o preenchimento enche o corpo, e o traco por fora leva a
    // silhueta ate onde antes ficava a linha de contorno.
    // Ja o pe, logo abaixo, fica so em contorno.
    final Path tigela = _tigela();
    canvas.drawPath(tigela, cheio);
    canvas.drawPath(tigela, traco);
    canvas.drawRRect(_pe, traco);

    canvas.restore();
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
