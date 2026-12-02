import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ============================================
// TELA DE TESTE - TOGGLE "ART MODE"
// SÓ PARA DEMONSTRAÇÃO. Para remover:
//   1) apague este arquivo e a pasta shaders/
//   2) em main.dart: mostrarDemoToggle = false
//   3) em pubspec.yaml apague as 2 linhas do shaders:
// ============================================
class TelaTesteToggle extends StatefulWidget {
  const TelaTesteToggle({super.key});

  @override
  State<TelaTesteToggle> createState() => _TelaTesteToggleState();
}

class _TelaTesteToggleState extends State<TelaTesteToggle>
    with TickerProviderStateMixin {
  // Relógio que faz a tinta escorrer sem parar
  late final AnimationController _fluxo;
  // Transição entre desligado (BEFORE) e ligado (AFTER)
  late final AnimationController _troca;

  // O programinha que roda na placa de vídeo.
  // Fica nulo até terminar de carregar.
  ui.FragmentShader? _shader;

  bool ligado = false;

  static const double _larg = 212;
  static const double _alt = 104;
  static const double _margem = 7;

  @override
  void initState() {
    super.initState();
    _fluxo = AnimationController(
      vsync: this,
      duration: const Duration(minutes: 10),
    )..repeat();
    _troca = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _carregarShader();
  }

  Future<void> _carregarShader() async {
    try {
      final programa = await ui.FragmentProgram.fromAsset(
        'shaders/fluido.frag',
      );
      if (!mounted) return;
      setState(() => _shader = programa.fragmentShader());
    } catch (e) {
      // Se o shader não carregar, o botão continua funcionando
      // com o degradê simples (ver _fluidoSimples).
      debugPrint('Shader não carregou: $e');
    }
  }

  @override
  void dispose() {
    _fluxo.dispose();
    _troca.dispose();
    _shader?.dispose();
    super.dispose();
  }

  void _alternar() {
    setState(() {
      ligado = !ligado;
      if (ligado) {
        _troca.forward();
      } else {
        _troca.reverse();
      }
    });
  }

  // Segundos corridos, para o shader
  double get _tempo => _fluxo.value * 600.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070707),
      body: SafeArea(
        child: Center(
          child: AnimatedBuilder(
            animation: Listenable.merge([_fluxo, _troca]),
            builder: (context, _) {
              final double t = Curves.easeInOut.transform(_troca.value);
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _rotulo(t),
                  const SizedBox(height: 30),
                  GestureDetector(
                    onTap: _alternar,
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _pilula(t),
                        const SizedBox(height: 5),
                        _reflexo(t),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _legenda(t),
                  const SizedBox(height: 60),
                  Text(
                    'toque no botão',
                    style: GoogleFonts.saira(
                      color: Colors.white24,
                      fontSize: 12,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ---------- BEFORE / AFTER ----------
  Widget _rotulo(double t) {
    return SizedBox(
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Opacity(opacity: 1 - t, child: _titulo('BEFORE', 0)),
          Opacity(opacity: t, child: _titulo('AFTER', t)),
        ],
      ),
    );
  }

  Widget _titulo(String texto, double brilho) {
    return Text(
      texto,
      style: GoogleFonts.saira(
        color: Colors.white,
        fontSize: 32,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.5,
        shadows: [
          Shadow(
            color: Colors.white.withValues(alpha: 0.38 * brilho),
            blurRadius: 14 * brilho,
          ),
        ],
      ),
    );
  }

  Widget _legenda(double t) {
    return Text(
      'ART MODE',
      style: GoogleFonts.saira(
        color: Color.lerp(Colors.white24, Colors.white60, t),
        fontSize: 13,
        letterSpacing: 7,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  // ---------- A PÍLULA ----------
  // brilho=false é usado no reflexo: sem o glow, senão
  // a luz do reflexo vaza e borra a tela inteira.
  Widget _pilula(double t, {bool brilho = true}) {
    return Container(
      width: _larg,
      height: _alt,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_alt / 2),
        color: Color.lerp(const Color(0xFF101010), const Color(0xFF1C0A18), t),
        border: Border.all(
          color: Color.lerp(
            const Color(0xFF3C3C3C),
            const Color(0xFFFF4FB0),
            t,
          )!,
          width: 1.4,
        ),
        boxShadow: (t < 0.01 || !brilho)
            ? null
            : [
                // Amarelo colado na borda: o miolo quente
                BoxShadow(
                  color: const Color(0xFFFFD75E).withValues(alpha: 0.50 * t),
                  blurRadius: 26 * t,
                  spreadRadius: 1 * t,
                ),
                BoxShadow(
                  color: const Color(0xFFFF8A00).withValues(alpha: 0.48 * t),
                  blurRadius: 52 * t,
                  spreadRadius: 5 * t,
                ),
                BoxShadow(
                  color: const Color(0xFFFF2D9B).withValues(alpha: 0.52 * t),
                  blurRadius: 78 * t,
                  spreadRadius: 11 * t,
                ),
                BoxShadow(
                  color: const Color(0xFF7B2BFF).withValues(alpha: 0.30 * t),
                  blurRadius: 110 * t,
                  spreadRadius: 20 * t,
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_alt / 2),
        child: Stack(
          children: [
            // A tinta
            Positioned.fill(
              child: Opacity(opacity: t, child: _tinta()),
            ),
            // Cópia borrada por cima = brilho interno
            Positioned.fill(
              child: Opacity(
                opacity: 0.40 * t,
                child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: _tinta(),
                ),
              ),
            ),
            // A bolinha
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(_margem),
                child: Align(
                  alignment: Alignment(-1.0 + 2.0 * t, 0),
                  child: _bolinha(t),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- A TINTA (shader, com plano B) ----------
  Widget _tinta() {
    final shader = _shader;
    if (shader == null) return _fluidoSimples();
    return CustomPaint(painter: _PinturaFluido(shader, _tempo));
  }

  // Plano B: degradê animado, caso o shader não carregue
  Widget _fluidoSimples() {
    final double d = math.sin(_fluxo.value * 100 * math.pi);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-1.0 + d * 0.5, -1.0),
          end: Alignment(1.0 + d * 0.5, 1.0),
          colors: const [
            Color(0xFF8A2BE2),
            Color(0xFFFF2D9B),
            Color(0xFFFF7A00),
            Color(0xFFFFE259),
            Color(0xFFFF2D9B),
          ],
          stops: [0.0, 0.22 + 0.08 * d, 0.45 + 0.10 * d, 0.62 + 0.08 * d, 1.0],
        ),
      ),
    );
  }

  // ---------- A BOLINHA ----------
  Widget _bolinha(double t) {
    final double d = _alt - _margem * 2;
    return Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 0.95,
          colors: [
            Color.lerp(Colors.white, const Color(0xFF2E2E2E), t)!,
            Color.lerp(const Color(0xFFDDDDDD), Colors.black, t)!,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }

  // ---------- REFLEXO ----------
  // A pílula de cabeça para baixo, cortada, borrada
  // e sumindo aos poucos para baixo.
  Widget _reflexo(double t) {
    return SizedBox(
      width: _larg,
      height: 58,
      child: ShaderMask(
        shaderCallback: (rect) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Colors.transparent],
          stops: [0.0, 0.82],
        ).createShader(rect),
        blendMode: BlendMode.dstIn,
        child: ClipRect(
          child: Opacity(
            opacity: 0.18 + 0.26 * t,
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 7, sigmaY: 7),
              child: OverflowBox(
                alignment: Alignment.topCenter,
                maxHeight: _alt,
                minHeight: _alt,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..scaleByDouble(1.0, -1.0, 1.0, 1.0),
                  child: _pilula(t, brilho: false),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================
// Entrega o tamanho e o tempo para o shader
// e manda ele pintar o retângulo todo.
// ============================================
class _PinturaFluido extends CustomPainter {
  final ui.FragmentShader shader;
  final double tempo;

  _PinturaFluido(this.shader, this.tempo);

  @override
  void paint(Canvas canvas, Size size) {
    shader.setFloat(0, size.width);
    shader.setFloat(1, size.height);
    shader.setFloat(2, tempo);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant _PinturaFluido antigo) =>
      antigo.tempo != tempo || antigo.shader != shader;
}
