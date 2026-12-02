import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ============================================
// CORES DO APP (mude aqui e muda em tudo!)
// ============================================
const corFundo = Color(0xFF060606);
const corVerde = Color(0xFFB6FF00);
const corCard = Color(0xFF141414);
const corCardClaro = Color(0xFF1D1D1D);
const corCinza = Color(0xFF9E9E9E);
const corBorda = Color(0xFF2A2A2A);
const corVermelho = Color(0xFFE53935);

// ============================================
// ESTILOS DE TEXTO
// ============================================

// Título grande em itálico (FOCO, TREINOS, DIETA...)
TextStyle estiloTitulao({Color cor = Colors.white, double tamanho = 36}) {
  return GoogleFonts.saira(
    color: cor,
    fontSize: tamanho,
    fontWeight: FontWeight.w900,
    fontStyle: FontStyle.italic,
    letterSpacing: 1,
  );
}

// Textinho verde espaçado (BEM-VINDO(A), MEU PLANO...)
TextStyle estiloEtiqueta({Color cor = corVerde, double tamanho = 12}) {
  return GoogleFonts.saira(
    color: cor,
    fontSize: tamanho,
    fontWeight: FontWeight.w600,
    letterSpacing: 3,
  );
}

// Texto normal
TextStyle estiloTexto({Color cor = Colors.white, double tamanho = 14,
    FontWeight peso = FontWeight.normal}) {
  return GoogleFonts.saira(color: cor, fontSize: tamanho, fontWeight: peso);
}

// Nome do app no topo da Home (FIREFARM).
// Troque archivoBlack aqui para mudar a fonte da marca.
TextStyle estiloMarca({Color cor = Colors.white, double tamanho = 18}) {
  return GoogleFonts.archivoBlack(
    color: cor,
    fontSize: tamanho,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.5,
  );
}

// Números grandes (1.250, 18.420 kg...)
TextStyle estiloNumero({Color cor = Colors.white, double tamanho = 28}) {
  return GoogleFonts.saira(
    color: cor,
    fontSize: tamanho,
    fontWeight: FontWeight.bold,
  );
}
