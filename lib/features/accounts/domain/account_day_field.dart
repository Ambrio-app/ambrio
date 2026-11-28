/// O campo "dia do mês" do cartão (fechamento e vencimento): `null` = vazio; `-1` = preenchido com algo
/// fora de 1 a 31. Puro, para a tela de conta só montar os erros.
int? parseDayField(String text) {
  if (text.isEmpty) return null;
  final day = int.tryParse(text);
  return (day != null && day >= 1 && day <= 31) ? day : -1;
}

/// O erro do dia de fechamento (obrigatório) ou `null` se está ok.
String? closingDayError(String text) => switch (parseDayField(text)) {
  null => 'Informe o dia de fechamento',
  -1 => 'Um dia de 1 a 31',
  _ => null,
};

/// O erro do dia de vencimento (opcional) ou `null` se está ok.
String? dueDayError(String text) => parseDayField(text) == -1 ? 'Um dia de 1 a 31' : null;
