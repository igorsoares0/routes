import 'package:intl/intl.dart';

/// Distâncias: metros na API, km no app (milhas entram com as preferências do usuário).
String formatKm(int meters, String locale) =>
    NumberFormat('0.0', locale).format(meters / 1000);
