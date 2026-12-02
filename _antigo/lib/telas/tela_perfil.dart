import 'package:flutter/material.dart';
import '../core/cores.dart';
import '../widgets/card_resumo.dart';
import '../widgets/mini_grafico.dart';

// ============================================
// TELA PERFIL
// ============================================
class TelaPerfil extends StatelessWidget {
  const TelaPerfil({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _topo(),
            const SizedBox(height: 18),
            _cardUsuario(),
            const SizedBox(height: 16),
            _resumo(),
            const SizedBox(height: 16),
            _meuProgresso(),
            const SizedBox(height: 16),
            _conquistas(),
            const SizedBox(height: 16),
            _configuracoes(),
          ],
        ),
      ),
    );
  }

  // ---------- TOPO ----------
  Widget _topo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PERFIL', style: estiloTitulao(cor: corVerde, tamanho: 30)),
            Text('SEU PROGRESSO, SUA MELHOR VERSÃO.',
                style: estiloTexto(cor: corCinza, tamanho: 10)),
          ],
        ),
        Row(
          children: const [
            Icon(Icons.settings_outlined, color: corVerde, size: 25),
            SizedBox(width: 14),
            Icon(Icons.notifications_none, color: Colors.white, size: 25),
          ],
        ),
      ],
    );
  }

  // ---------- CARD DO USUÁRIO ----------
  Widget _cardUsuario() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: corBorda),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _avatar(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nome + selo PRO
                    Row(
                      children: [
                        Flexible(
                          child: Text('Lucas Oliveira',
                              style: estiloTexto(
                                  tamanho: 19, peso: FontWeight.bold)),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: corVerde),
                          ),
                          child: Text('PRO',
                              style: estiloTexto(
                                  cor: corVerde,
                                  tamanho: 9,
                                  peso: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text('Foco • Disciplina • Consistência',
                        style: estiloTexto(cor: corCinza, tamanho: 11)),
                    const SizedBox(height: 10),
                    _barraXP(),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: corVerde),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: corBorda),
          const SizedBox(height: 14),
          // Idade / Altura / Peso
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _dadoPessoal(Icons.cake_outlined, 'Idade', '25 anos'),
              Container(width: 1, height: 34, color: corBorda),
              _dadoPessoal(Icons.straighten, 'Altura', '1,78 m'),
              Container(width: 1, height: 34, color: corBorda),
              _dadoPessoal(Icons.monitor_weight_outlined, 'Peso', '72,5 kg'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _avatar() {
    return Stack(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: corVerde, width: 2.5),
            boxShadow: [
              BoxShadow(color: corVerde.withOpacity(0.3), blurRadius: 14),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/imagens/perfil.png',
              fit: BoxFit.cover,
              errorBuilder: (context, erro, stack) =>
              const Icon(Icons.person, color: corCinza, size: 40),
            ),
          ),
        ),
        // Botãozinho da câmera
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: corVerde,
              shape: BoxShape.circle,
              border: Border.all(color: corFundo, width: 2),
            ),
            child: const Icon(Icons.camera_alt, color: Colors.black, size: 12),
          ),
        ),
      ],
    );
  }

  Widget _barraXP() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: corVerde),
              ),
              child: Text('NÍVEL 18',
                  style: estiloTexto(
                      cor: corVerde, tamanho: 10, peso: FontWeight.bold)),
            ),
            Text('3.250 / 4.500 XP',
                style: estiloTexto(cor: corVerde, tamanho: 10)),
          ],
        ),
        const SizedBox(height: 8),
        // A barrinha de progresso
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: 3250 / 4500,
            minHeight: 8,
            color: corVerde,
            backgroundColor: const Color(0xFF262626),
          ),
        ),
      ],
    );
  }

  Widget _dadoPessoal(IconData icone, String titulo, String valor) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icone, color: corVerde, size: 15),
            const SizedBox(width: 5),
            Text(titulo, style: estiloTexto(cor: corCinza, tamanho: 10)),
          ],
        ),
        const SizedBox(height: 4),
        Text(valor, style: estiloTexto(tamanho: 14, peso: FontWeight.bold)),
      ],
    );
  }

  // ---------- RESUMO (4 CARDS) ----------
  Widget _resumo() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: corBorda),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('RESUMO',
                  style: estiloTexto(tamanho: 15, peso: FontWeight.bold)),
              Row(
                children: [
                  Text('Ver tudo',
                      style: estiloTexto(cor: corVerde, tamanho: 11)),
                  const Icon(Icons.chevron_right, color: corVerde, size: 15),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Expanded(
                child: CardResumo(
                  icone: Icons.local_fire_department,
                  titulo: 'CALORIAS',
                  valor: '3.120',
                  unidade: 'kcal / dia',
                  rodape: 'Média da\nsemana',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: CardResumo(
                  icone: Icons.fitness_center,
                  titulo: 'TREINOS',
                  valor: '24',
                  unidade: 'concluídos',
                  rodape: 'Esta\nsemana',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: CardResumo(
                  icone: Icons.check_circle_outline,
                  titulo: 'DIAS ATIVOS',
                  valor: '6',
                  unidade: 'dias',
                  rodape: 'Sequência\natual',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: CardResumo(
                  icone: Icons.trending_up,
                  titulo: 'PROGRESSO',
                  valor: '87%',
                  unidade: 'da meta',
                  rodape: 'Este\nmês',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- MEU PROGRESSO ----------
  Widget _meuProgresso() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: corBorda),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('MEU PROGRESSO',
                  style: estiloTexto(tamanho: 15, peso: FontWeight.bold)),
              Row(
                children: [
                  Text('Ver evolução',
                      style: estiloTexto(cor: corVerde, tamanho: 11)),
                  const Icon(Icons.chevron_right, color: corVerde, size: 15),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          _linhaProgresso(
            Icons.monitor_weight_outlined,
            'Peso',
            '-2,6 kg',
            'Desde 01/04',
            const [0.75, 0.7, 0.85, 0.6, 0.55, 0.45, 0.4, 0.3],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: corBorda),
          const SizedBox(height: 12),
          _linhaProgresso(
            Icons.sports_martial_arts,
            'Massa muscular',
            '+1,8 kg',
            'Desde 01/04',
            const [0.2, 0.3, 0.35, 0.3, 0.5, 0.6, 0.7, 0.85],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: corBorda),
          const SizedBox(height: 12),
          _linhaProgresso(
            Icons.water_drop_outlined,
            'Gordura corporal',
            '-3,4 %',
            'Desde 01/04',
            const [0.85, 0.75, 0.7, 0.6, 0.5, 0.45, 0.35, 0.25],
          ),
        ],
      ),
    );
  }

  Widget _linhaProgresso(IconData icone, String nome, String valor,
      String desde, List<double> dados) {
    return Row(
      children: [
        Icon(icone, color: corVerde, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nome, style: estiloTexto(tamanho: 13)),
              Text(valor,
                  style: estiloTexto(
                      cor: corVerde, tamanho: 15, peso: FontWeight.bold)),
              Text(desde, style: estiloTexto(cor: corCinza, tamanho: 9)),
            ],
          ),
        ),
        MiniGrafico(valores: dados),
      ],
    );
  }

  // ---------- CONQUISTAS ----------
  Widget _conquistas() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: corBorda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('CONQUISTAS',
                  style: estiloTexto(tamanho: 15, peso: FontWeight.bold)),
              Row(
                children: [
                  Text('Ver todas',
                      style: estiloTexto(cor: corVerde, tamanho: 11)),
                  const Icon(Icons.chevron_right, color: corVerde, size: 15),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Lista que rola para o lado
          SizedBox(
            height: 130,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                BadgeConquista(
                  icone: Icons.looks_one_outlined,
                  titulo: '7 DIAS',
                  descricao: 'Conclua 7 dias\nseguidos',
                ),
                BadgeConquista(
                  icone: Icons.fitness_center,
                  titulo: '10 TREINOS',
                  descricao: 'Conclua 10\ntreinos',
                ),
                BadgeConquista(
                  icone: Icons.local_fire_department,
                  titulo: '2.500 KCAL',
                  descricao: 'Queime 2.500\ncalorias',
                ),
                BadgeConquista(
                  icone: Icons.my_location,
                  titulo: 'FOCADO',
                  descricao: 'Meta semanal\natingida',
                ),
                BadgeConquista(
                  icone: Icons.emoji_events,
                  titulo: 'DISCIPLINADO',
                  descricao: '30 dias\nconsecutivos',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- CONFIGURAÇÕES RÁPIDAS ----------
  Widget _configuracoes() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: corCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: corBorda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CONFIGURAÇÕES RÁPIDAS',
              style: estiloTexto(tamanho: 14, peso: FontWeight.bold)),
          const SizedBox(height: 14),
          Row(
            children: [
              _itemConfig(Icons.person_outline, 'Dados pessoais'),
              _itemConfig(Icons.flag_outlined, 'Metas'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _itemConfig(Icons.tune, 'Preferências'),
              _itemConfig(Icons.notifications_none, 'Notificações'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _itemConfig(IconData icone, String nome) {
    return Expanded(
      child: Row(
        children: [
          Icon(icone, color: corVerde, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(nome,
                style: estiloTexto(tamanho: 12),
                overflow: TextOverflow.ellipsis),
          ),
          const Icon(Icons.chevron_right, color: corCinza, size: 16),
          const SizedBox(width: 6),
        ],
      ),
    );
  }
}