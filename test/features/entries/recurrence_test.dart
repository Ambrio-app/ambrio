import 'package:ambrio/features/entries/domain/recurrence.dart';
import 'package:flutter_test/flutter_test.dart';

/// Quando cada lançamento de um recorrente deve nascer (feat 0032): só as datas.
void main() {
  group('recurrenceDateIn', () {
    test('mantém o dia quando o mês tem', () {
      expect(recurrenceDateIn(2026, 11, 5), DateTime(2026, 11, 5));
      expect(recurrenceDateIn(2026, 12, 31), DateTime(2026, 12, 31));
    });

    test('dia 31 cai no último dia dos meses mais curtos', () {
      expect(recurrenceDateIn(2026, 4, 31), DateTime(2026, 4, 30));
      expect(recurrenceDateIn(2026, 2, 31), DateTime(2026, 2, 28));
    });

    test('fevereiro de ano bissexto tem 29', () {
      expect(recurrenceDateIn(2028, 2, 30), DateTime(2028, 2, 29));
      expect(recurrenceDateIn(2027, 2, 29), DateTime(2027, 2, 28));
    });
  });

  group('firstRecurrenceDate', () {
    test('o dia do início ainda vale no próprio mês', () {
      expect(firstRecurrenceDate(dayOfMonth: 10, startDate: DateTime(2026, 11, 10)), DateTime(2026, 11, 10));
      expect(firstRecurrenceDate(dayOfMonth: 20, startDate: DateTime(2026, 11, 10)), DateTime(2026, 11, 20));
    });

    test('se o dia já passou no mês do início, é o do mês seguinte', () {
      expect(firstRecurrenceDate(dayOfMonth: 5, startDate: DateTime(2026, 11, 28)), DateTime(2026, 12, 5));
    });

    test('vira o ano', () {
      expect(firstRecurrenceDate(dayOfMonth: 5, startDate: DateTime(2026, 12, 20)), DateTime(2027, 1, 5));
    });
  });

  group('recurrenceDueDates', () {
    test('nada antes do primeiro dia', () {
      expect(
        recurrenceDueDates(dayOfMonth: 5, startDate: DateTime(2026, 11, 28), today: DateTime(2026, 12, 4)),
        isEmpty,
      );
    });

    test('no próprio dia já vale', () {
      expect(
        recurrenceDueDates(dayOfMonth: 5, startDate: DateTime(2026, 11, 28), today: DateTime(2026, 12, 5)),
        [DateTime(2026, 12, 5)],
      );
    });

    test('recupera o atraso mês a mês, em ordem', () {
      expect(
        recurrenceDueDates(dayOfMonth: 5, startDate: DateTime(2026, 8, 1), today: DateTime(2026, 11, 17)),
        [DateTime(2026, 8, 5), DateTime(2026, 9, 5), DateTime(2026, 10, 5), DateTime(2026, 11, 5)],
      );
    });

    test('depois do último lançamento só contam os seguintes', () {
      expect(
        recurrenceDueDates(
          dayOfMonth: 5,
          startDate: DateTime(2026, 8, 1),
          generatedThrough: DateTime(2026, 10, 5),
          today: DateTime(2026, 11, 17),
        ),
        [DateTime(2026, 11, 5)],
      );
      expect(
        recurrenceDueDates(
          dayOfMonth: 5,
          startDate: DateTime(2026, 8, 1),
          generatedThrough: DateTime(2026, 11, 5),
          today: DateTime(2026, 11, 17),
        ),
        isEmpty,
        reason: 'rodar de novo não duplica',
      );
    });

    test('dia 31 em mês curto', () {
      expect(
        recurrenceDueDates(dayOfMonth: 31, startDate: DateTime(2027, 1, 1), today: DateTime(2027, 3, 31)),
        [DateTime(2027, 1, 31), DateTime(2027, 2, 28), DateTime(2027, 3, 31)],
      );
    });

    test('a data de fim corta', () {
      expect(
        recurrenceDueDates(
          dayOfMonth: 5,
          startDate: DateTime(2026, 8, 1),
          endDate: DateTime(2026, 9, 30),
          today: DateTime(2026, 11, 17),
        ),
        [DateTime(2026, 8, 5), DateTime(2026, 9, 5)],
      );
    });

    test('o fim no próprio dia ainda lança', () {
      expect(
        recurrenceDueDates(
          dayOfMonth: 5,
          startDate: DateTime(2026, 8, 1),
          endDate: DateTime(2026, 8, 5),
          today: DateTime(2026, 11, 17),
        ),
        [DateTime(2026, 8, 5)],
      );
    });

    test('adiar o início depois do último lançamento vale o novo início', () {
      expect(
        recurrenceDueDates(
          dayOfMonth: 5,
          startDate: DateTime(2026, 11, 1),
          generatedThrough: DateTime(2026, 8, 5),
          today: DateTime(2026, 11, 17),
        ),
        [DateTime(2026, 11, 5)],
      );
    });

    test('data de início absurda recupera só os $kMaxRecurrenceBacklogMonths meses mais recentes', () {
      final dates = recurrenceDueDates(dayOfMonth: 5, startDate: DateTime(1990, 1, 1), today: DateTime(2026, 11, 17));
      expect(dates, hasLength(kMaxRecurrenceBacklogMonths));
      expect(dates.last, DateTime(2026, 11, 5));
      expect(dates.first, DateTime(2023, 12, 5));
    });
  });

  group('recurrenceUpcomingInMonth', () {
    test('o dia que ainda vem neste mês', () {
      expect(
        recurrenceUpcomingInMonth(dayOfMonth: 28, startDate: DateTime(2026, 1, 1), today: DateTime(2026, 11, 17)),
        [DateTime(2026, 11, 28)],
      );
    });

    test('o que já passou ou é hoje não é a vencer', () {
      expect(
        recurrenceUpcomingInMonth(dayOfMonth: 17, startDate: DateTime(2026, 1, 1), today: DateTime(2026, 11, 17)),
        isEmpty,
      );
      expect(
        recurrenceUpcomingInMonth(dayOfMonth: 5, startDate: DateTime(2026, 1, 1), today: DateTime(2026, 11, 17)),
        isEmpty,
      );
    });

    test('respeita o fim e o que já foi lançado', () {
      expect(
        recurrenceUpcomingInMonth(
          dayOfMonth: 28,
          startDate: DateTime(2026, 1, 1),
          endDate: DateTime(2026, 11, 20),
          today: DateTime(2026, 11, 17),
        ),
        isEmpty,
      );
      expect(
        recurrenceUpcomingInMonth(
          dayOfMonth: 28,
          startDate: DateTime(2026, 1, 1),
          generatedThrough: DateTime(2026, 11, 28),
          today: DateTime(2026, 11, 17),
        ),
        isEmpty,
      );
    });

    test('ainda não começou', () {
      expect(
        recurrenceUpcomingInMonth(dayOfMonth: 28, startDate: DateTime(2026, 12, 1), today: DateTime(2026, 11, 17)),
        isEmpty,
      );
    });
  });
}
