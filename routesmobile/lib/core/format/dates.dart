import 'package:intl/intl.dart';

/// "ter., 25 de nov." / "Tue, Nov 25" / "mar., 25 nov" — cabeçalho da lista.
String formatHeaderDate(DateTime d, String locale) =>
    DateFormat.MMMEd(locale).format(d);

/// Dia e mês curtos do bloco de data da lista: ("25", "NOV").
(String, String) dayAndMonth(DateTime d, String locale) => (
  DateFormat.d(locale).format(d),
  DateFormat.MMM(locale).format(d).replaceAll('.', '').toUpperCase(),
);

/// "25/11" — nome padrão de rota nova.
String formatShortDate(DateTime d, String locale) =>
    DateFormat.Md(locale).format(d);
