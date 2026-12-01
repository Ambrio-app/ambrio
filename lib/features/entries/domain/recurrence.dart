/// Lançamento recorrente (feat 0032): quando cada lançamento do modelo deve nascer.
///
/// Só a conta de datas; nada de banco nem de Flutter.
library;

/// Quantos meses de atraso, no máximo, o app recupera de uma vez. Uma data de início
/// digitada errada (ex.: 1990) não cria centenas de lançamentos: valem os 36 mais recentes.
const int kMaxRecurrenceBacklogMonths = 36;

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// O dia [day] do mês [month]/[year], ou o último dia do mês quando ele não existe
/// (31 em abril vira 30; 29, 30 e 31 em fevereiro viram 28 ou 29).
DateTime recurrenceDateIn(int year, int month, int day) {
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(year, month, day > lastDay ? lastDay : day);
}

/// A data mais recente do recorrente que já passou (ou é hoje): a deste mês, se o dia já chegou, ou a do mês
/// anterior. Serve para marcar um modelo importado como "já lançado até hoje".
DateTime latestRecurrenceDateUpTo(int dayOfMonth, DateTime today) {
  final now = _dateOnly(today);
  final thisMonth = recurrenceDateIn(now.year, now.month, dayOfMonth);
  return thisMonth.isAfter(now) ? recurrenceDateIn(now.year, now.month - 1, dayOfMonth) : thisMonth;
}

/// A primeira data em que o modelo lança, a partir de [startDate] (inclusive).
DateTime firstRecurrenceDate({required int dayOfMonth, required DateTime startDate}) {
  final start = _dateOnly(startDate);
  final inStartMonth = recurrenceDateIn(start.year, start.month, dayOfMonth);
  return inStartMonth.isBefore(start) ? recurrenceDateIn(start.year, start.month + 1, dayOfMonth) : inStartMonth;
}

/// As datas que já deviam ter virado lançamento até [today] (inclusive), em ordem.
///
/// * [generatedThrough]: a data do último lançamento criado; só contam as seguintes.
///   Nulo = nada foi criado ainda e a conta começa em [startDate].
/// * [endDate]: nenhuma data depois dele; nulo = sem fim.
/// * No máximo [kMaxRecurrenceBacklogMonths] datas (as mais recentes).
List<DateTime> recurrenceDueDates({
  required int dayOfMonth,
  required DateTime startDate,
  DateTime? endDate,
  DateTime? generatedThrough,
  required DateTime today,
}) {
  final now = _dateOnly(today);
  final last = endDate == null ? now : (_dateOnly(endDate).isBefore(now) ? _dateOnly(endDate) : now);
  final fromStart = firstRecurrenceDate(dayOfMonth: dayOfMonth, startDate: startDate);
  DateTime first = fromStart;
  if (generatedThrough != null) {
    final next = recurrenceDateIn(generatedThrough.year, generatedThrough.month + 1, dayOfMonth);
    // Se a pessoa adiou o início depois do último lançamento, vale o início.
    first = next.isBefore(fromStart) ? fromStart : next;
  }

  final dates = <DateTime>[];
  var month = DateTime(first.year, first.month);
  var date = first;
  while (!date.isAfter(last)) {
    dates.add(date);
    month = DateTime(month.year, month.month + 1);
    date = recurrenceDateIn(month.year, month.month, dayOfMonth);
  }
  if (dates.length > kMaxRecurrenceBacklogMonths) {
    return dates.sublist(dates.length - kMaxRecurrenceBacklogMonths);
  }
  return dates;
}

/// As datas que ainda vão acontecer **neste mês** (depois de [today] e até o fim do mês),
/// para a previsão da Situação. Respeita [endDate] e o dia já lançado.
List<DateTime> recurrenceUpcomingInMonth({
  required int dayOfMonth,
  required DateTime startDate,
  DateTime? endDate,
  DateTime? generatedThrough,
  required DateTime today,
}) {
  final now = _dateOnly(today);
  final date = recurrenceDateIn(now.year, now.month, dayOfMonth);
  if (!date.isAfter(now)) return const [];
  if (date.isBefore(_dateOnly(startDate))) return const [];
  if (endDate != null && date.isAfter(_dateOnly(endDate))) return const [];
  if (generatedThrough != null && !date.isAfter(_dateOnly(generatedThrough))) return const [];
  return [date];
}
