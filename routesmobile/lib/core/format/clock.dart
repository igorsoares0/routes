/// Horários vêm da API em ISO 8601 já no fuso da rota ("2026-11-25T08:12:00-03:00").
/// Lemos o relógio direto do texto: o app mostra o horário da rota mesmo se o aparelho
/// estiver em outro fuso (doc §19).
library;

/// "2026-11-25T08:12:00-03:00" → "08:12"
String clockOf(String iso) => iso.substring(11, 16);

/// Relógio de [iso] somado a [seconds]: "08:12" + 3h30 → "11:42" (passa da meia-noite).
String clockPlus(String iso, int seconds) {
  final h = int.parse(iso.substring(11, 13));
  final m = int.parse(iso.substring(14, 16));
  final total = (h * 60 + m + (seconds / 60).round()) % (24 * 60);
  return '${(total ~/ 60).toString().padLeft(2, '0')}:'
      '${(total % 60).toString().padLeft(2, '0')}';
}

/// 13200 s → "3h40"; 2700 s → "45 min"
String formatDuration(int seconds) {
  final m = (seconds / 60).round();
  if (m < 60) return '$m min';
  return '${m ~/ 60}h${(m % 60).toString().padLeft(2, '0')}';
}
