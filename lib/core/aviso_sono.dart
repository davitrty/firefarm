import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'alarmes.dart';
import 'noites.dart';

// ============================================
// O AVISO DE QUE VOCÊ ESTÁ DORMINDO
// Enquanto a noite está aberta, fica um aviso
// fixo na barra do celular contando o tempo, com
// um botão JÁ ACORDEI.
//
// Quem conta o tempo é o próprio Android, pelo
// cronômetro dele: o app não precisa ficar
// acordado atualizando nada.
// ============================================
class AvisoSono {
  // Número só dele, longe dos alarmes.
  static const int _id = 909090;

  // É por este nome que o app sabe qual botão foi tocado.
  static const String acaoAcordei = 'ja_acordei';

  static Future<void> mostrar(DateTime deitou) async {
    await Alarmes.comecar();

    final String hh = deitou.hour.toString().padLeft(2, '0');
    final String mm = deitou.minute.toString().padLeft(2, '0');

    final AndroidNotificationDetails android = AndroidNotificationDetails(
      'firefarm_sono',
      'Sono em andamento',
      channelDescription: 'Mostra há quanto tempo você está dormindo',
      // Baixa de propósito: não é para acordar ninguém.
      importance: Importance.low,
      priority: Priority.low,
      // Fixo: não sai ao deslizar, e sobrevive à faxina.
      ongoing: true,
      autoCancel: false,
      // Só faz barulho na primeira vez.
      onlyAlertOnce: true,
      playSound: false,
      enableVibration: false,
      showWhen: true,
      // Aqui está o truque: o Android conta sozinho a partir
      // desta hora e mostra o tempo correndo no aviso.
      when: deitou.millisecondsSinceEpoch,
      usesChronometer: true,
      actions: const <AndroidNotificationAction>[
        AndroidNotificationAction(
          acaoAcordei,
          'JÁ ACORDEI',
          // Abre o app: é lá que a noite é fechada de verdade.
          showsUserInterface: true,
        ),
      ],
    );

    await Alarmes.plugin.show(
      id: _id,
      title: 'Dormindo desde $hh:$mm',
      body: 'Toque em JÁ ACORDEI quando levantar.',
      notificationDetails: NotificationDetails(android: android),
    );
  }

  static Future<void> esconder() async {
    await Alarmes.comecar();
    await Alarmes.plugin.cancel(id: _id);
  }

  // Chamado quando o app abre. Se tem noite aberta, o
  // aviso volta; se não tem, some. Serve para o aviso não
  // sumir sozinho depois de o celular reiniciar, nem
  // sobrar quando a noite já foi fechada.
  static Future<void> acertar() async {
    final Noite? aberta = await GuardaNoites.aberta();
    if (aberta == null) {
      await esconder();
    } else {
      await mostrar(aberta.deitou);
    }
  }
}
