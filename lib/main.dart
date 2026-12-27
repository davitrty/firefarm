import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'core/alarmes.dart';
import 'core/aviso_sono.dart';
import 'core/cores.dart';
import 'core/noites.dart';
import 'telas/tela_home.dart';

// ============================================
// PONTO DE PARTIDA DO APP
// O Flutter começa a rodar por aqui.
// ============================================
void main() async {
  // Precisa estar pronto antes de falar com o Android.
  WidgetsFlutterBinding.ensureInitialized();

  // O botão JÁ ACORDEI do aviso de sono cai aqui.
  Alarmes.aoTocarNoAviso = (NotificationResponse r) {
    if (r.actionId == AvisoSono.acaoAcordei) _acordei();
  };

  await Alarmes.comecar();

  // O app pode ter sido aberto PELO botão, com o processo
  // morto. Nesse caso o toque não passa pelo ouvinte acima,
  // vem por aqui.
  final NotificationAppLaunchDetails? abertura =
      await Alarmes.plugin.getNotificationAppLaunchDetails();
  if (abertura?.didNotificationLaunchApp == true &&
      abertura?.notificationResponse?.actionId == AvisoSono.acaoAcordei) {
    await _acordei();
  } else {
    // Põe o aviso de volta se ficou noite aberta, ou tira
    // se ela já foi fechada.
    await AvisoSono.acertar();
  }

  runApp(const MeuApp());
}

// Fecha a noite aberta e tira o aviso da barra.
Future<void> _acordei() async {
  await GuardaNoites.fecharAgora();
  await AvisoSono.esconder();
}

class MeuApp extends StatelessWidget {
  const MeuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FireFarm',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: corFundo,
      ),
      // A única tela do app por enquanto
      home: const TelaHome(),
    );
  }
}
