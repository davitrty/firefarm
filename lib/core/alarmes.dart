import 'dart:convert';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdados;
import 'package:timezone/timezone.dart' as tz;

// ============================================
// OS ALARMES
// Cada tela do app pode ter os seus. Um alarme é
// uma hora mais os dias da semana em que toca.
//
// Quem toca é o Android, não o app: ele continua
// tocando com o FireFarm fechado.
// ============================================

// 1 é segunda e 7 é domingo, igual ao DateTime.weekday.
const List<String> letrasDosDias = <String>['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
const List<int> ordemDosDias = <int>[1, 2, 3, 4, 5, 6, 7];

class Alarme {
  final String id;
  final String area; // 'agua', 'treino', ...
  final int numero; // usado para falar com o Android
  final int hora;
  final int minuto;
  final Set<int> dias;
  final bool ligado;

  const Alarme({
    required this.id,
    required this.area,
    required this.numero,
    required this.hora,
    required this.minuto,
    required this.dias,
    this.ligado = true,
  });

  String get horaEmTexto =>
      '${hora.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')}';

  String get diasEmTexto {
    if (dias.length == 7) return 'todo dia';
    if (dias.length == 5 && !dias.contains(6) && !dias.contains(7)) {
      return 'de segunda a sexta';
    }
    if (dias.length == 2 && dias.contains(6) && dias.contains(7)) {
      return 'fim de semana';
    }
    if (dias.isEmpty) return 'nenhum dia';
    const List<String> nomes = <String>[
      'seg', 'ter', 'qua', 'qui', 'sex', 'sáb', 'dom',
    ];
    return ordemDosDias
        .where(dias.contains)
        .map((int d) => nomes[d - 1])
        .join(', ');
  }

  Alarme com({Set<int>? dias, bool? ligado, int? hora, int? minuto}) => Alarme(
        id: id,
        area: area,
        numero: numero,
        hora: hora ?? this.hora,
        minuto: minuto ?? this.minuto,
        dias: dias ?? this.dias,
        ligado: ligado ?? this.ligado,
      );

  Map<String, dynamic> paraMapa() => <String, dynamic>{
        'id': id,
        'area': area,
        'numero': numero,
        'hora': hora,
        'minuto': minuto,
        'dias': dias.toList(),
        'ligado': ligado,
      };

  static Alarme doMapa(Map<String, dynamic> m) => Alarme(
        id: m['id'] as String,
        area: m['area'] as String,
        numero: m['numero'] as int,
        hora: m['hora'] as int,
        minuto: m['minuto'] as int,
        dias: (m['dias'] as List<dynamic>).map((dynamic e) => e as int).toSet(),
        ligado: m['ligado'] as bool,
      );
}

// ============================================
// QUEM FALA COM O ANDROID
// ============================================
class Alarmes {
  static const String _chave = 'alarmes';
  static const String _chaveContador = 'alarmes_contador';

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _pronto = false;

  // O aviso de sono usa o mesmo plugin.
  static FlutterLocalNotificationsPlugin get plugin => _plugin;

  // Quem é avisado quando o usuário toca num botão do aviso.
  // Quem liga isso é o main.dart.
  static void Function(NotificationResponse)? aoTocarNoAviso;

  // Chamado uma vez quando o app abre.
  static Future<void> comecar() async {
    if (_pronto) return;

    // O fuso horário do celular, para "às 7 da manhã" ser
    // 7 da manhã aqui e não em Londres.
    tzdados.initializeTimeZones();
    try {
      // A versão nova devolve um objeto, e o nome do fuso
      // está dentro dele.
      final TimezoneInfo info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Fuso desconhecido: fica no padrão em vez de quebrar.
    }

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (NotificationResponse r) =>
          aoTocarNoAviso?.call(r),
    );
    _pronto = true;
  }

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  // Pede as permissões na hora de ligar o primeiro alarme,
  // e não quando o app abre: assim o usuário entende por quê.
  static Future<bool> pedirPermissao() async {
    if (!Platform.isAndroid) return true;
    final AndroidFlutterLocalNotificationsPlugin? a = _android;
    if (a == null) return false;

    final bool? aviso = await a.requestNotificationsPermission();
    // Tocar na hora exata é outra permissão, e em alguns
    // celulares ela abre uma tela de ajustes.
    try {
      await a.requestExactAlarmsPermission();
    } catch (_) {
      // Nem todo Android tem essa: segue sem ela.
    }
    return aviso ?? false;
  }

  // ---- guardar ----
  static Future<List<Alarme>> ler() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final String? texto = caixa.getString(_chave);
    if (texto == null || texto.isEmpty) return <Alarme>[];
    try {
      final List<dynamic> lista = jsonDecode(texto) as List<dynamic>;
      return lista
          .map((dynamic e) => Alarme.doMapa(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return <Alarme>[];
    }
  }

  static Future<void> _salvar(List<Alarme> todos) async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    await caixa.setString(
      _chave,
      jsonEncode(todos.map((Alarme a) => a.paraMapa()).toList()),
    );
  }

  static Future<List<Alarme>> daArea(String area) async {
    final List<Alarme> todos = await ler();
    return todos.where((Alarme a) => a.area == area).toList()
      ..sort((Alarme a, Alarme b) =>
          (a.hora * 60 + a.minuto).compareTo(b.hora * 60 + b.minuto));
  }

  // Cada alarme ganha um número que nunca se repete. É com
  // ele que falamos com o Android, e por isso ele não pode
  // vir do texto do id: precisa ser estável entre aberturas.
  static Future<int> _proximoNumero() async {
    final SharedPreferences caixa = await SharedPreferences.getInstance();
    final int atual = caixa.getInt(_chaveContador) ?? 1;
    await caixa.setInt(_chaveContador, atual + 1);
    return atual;
  }

  // ---- mexer ----
  static Future<List<Alarme>> criar({
    required String area,
    required int hora,
    required int minuto,
  }) async {
    final List<Alarme> todos = await ler();
    final Alarme novo = Alarme(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      area: area,
      numero: await _proximoNumero(),
      hora: hora,
      minuto: minuto,
      dias: ordemDosDias.toSet(),
    );
    final List<Alarme> novos = <Alarme>[...todos, novo];
    await _salvar(novos);
    await _marcar(novo);
    return novos;
  }

  static Future<List<Alarme>> trocar(Alarme novo) async {
    final List<Alarme> todos = await ler();
    final List<Alarme> novos = <Alarme>[
      for (final Alarme a in todos)
        if (a.id == novo.id) novo else a,
    ];
    await _salvar(novos);
    await _desmarcar(novo);
    await _marcar(novo);
    return novos;
  }

  static Future<List<Alarme>> apagar(Alarme alvo) async {
    final List<Alarme> todos = await ler();
    final List<Alarme> novos = <Alarme>[
      for (final Alarme a in todos)
        if (a.id != alvo.id) a,
    ];
    await _salvar(novos);
    await _desmarcar(alvo);
    return novos;
  }

  // ---- falar com o Android ----

  // Um aviso por dia da semana. O número de cada um é
  // o do alarme vezes dez mais o dia, então nunca bate
  // com o de outro.
  static int _numeroDoDia(Alarme a, int dia) => a.numero * 10 + dia;

  static Future<void> _desmarcar(Alarme a) async {
    for (final int dia in ordemDosDias) {
      await _plugin.cancel(id: _numeroDoDia(a, dia));
    }
  }

  static Future<void> _marcar(Alarme a) async {
    if (!a.ligado) return;
    await comecar();

    const AndroidNotificationDetails detalhesAndroid =
        AndroidNotificationDetails(
      'firefarm_alarmes',
      'Alarmes do FireFarm',
      channelDescription: 'Os lembretes que você marcou no app',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails detalhes =
        NotificationDetails(android: detalhesAndroid);

    for (final int dia in a.dias) {
      await _plugin.zonedSchedule(
        id: _numeroDoDia(a, dia),
        title: _tituloDa(a.area),
        body: _recadoDa(a.area),
        scheduledDate: _proximaVez(a.hora, a.minuto, dia),
        notificationDetails: detalhes,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        // Isto é o que faz repetir toda semana no mesmo dia.
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  // A próxima vez que der essa hora nesse dia da semana.
  static tz.TZDateTime _proximaVez(int hora, int minuto, int dia) {
    final tz.TZDateTime agora = tz.TZDateTime.now(tz.local);
    tz.TZDateTime quando = tz.TZDateTime(
      tz.local,
      agora.year,
      agora.month,
      agora.day,
      hora,
      minuto,
    );
    // Anda dia a dia até cair no dia da semana certo e
    // estar no futuro. No máximo sete voltas.
    while (quando.weekday != dia || !quando.isAfter(agora)) {
      quando = quando.add(const Duration(days: 1));
    }
    return quando;
  }

  // Remarca tudo. Serve depois de o usuário dar a permissão
  // que faltava, para o que já existia passar a tocar.
  static Future<void> remarcarTudo() async {
    for (final Alarme a in await ler()) {
      await _desmarcar(a);
      await _marcar(a);
    }
  }

  static String _tituloDa(String area) => switch (area) {
        'agua' => 'Hora de beber água',
        'treino' => 'Hora de treinar',
        'meditacao' => 'Hora de meditar',
        'sono' => 'Hora de dormir',
        'livro' => 'Hora de ler',
        'dieta' => 'Hora de comer',
        'banho' => 'Hora do banho gelado',
        'jogo' => 'Lembrete de video game',
        'gatilho' => 'Atenção aos gatilhos',
        'anotacoes' => 'Hora de anotar',
        _ => 'FireFarm',
      };

  static String _recadoDa(String area) => switch (area) {
        'agua' => 'Bebe um copo e marca no app.',
        'treino' => 'Bora. O treino não se faz sozinho.',
        'meditacao' => 'Alguns minutos parado. Só isso.',
        'sono' => 'Hora de deitar. Marca no app.',
        'livro' => 'Algumas páginas já valem.',
        'dieta' => 'Anota o que você comeu.',
        'banho' => 'Entra no gelado. Depois você agradece.',
        'jogo' => 'Lembrete que você marcou.',
        'gatilho' => 'Se bater vontade, segura no app.',
        'anotacoes' => 'Alguma coisa para anotar hoje?',
        _ => 'Lembrete do FireFarm.',
      };
}
