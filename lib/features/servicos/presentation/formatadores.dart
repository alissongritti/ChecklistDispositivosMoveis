// lib/features/servicos/presentation/formatadores.dart
import 'package:intl/intl.dart';

final NumberFormat formatoMoeda = NumberFormat.simpleCurrency(locale: 'pt_BR');
final DateFormat formatoData = DateFormat('dd/MM/yyyy');
final DateFormat formatoDiaMes = DateFormat('dd/MM');
final NumberFormat _formatoHoras = NumberFormat('0.##', 'pt_BR');

/// 2 -> "2 h", 1.5 -> "1,5 h"
String formatarHoras(double horas) => '${_formatoHoras.format(horas)} h';
