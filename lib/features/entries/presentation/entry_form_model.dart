import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/cents_input_formatter.dart';
import '../domain/entry_type.dart';
import 'entry_form_logic.dart';

/// O estado do formulário de lançamento: controladores, tipo, contas, data, parcelas e os avisos.
/// A tela só desenha e grava; as regras de "o que muda quando a pessoa escolhe X" ficam aqui, sem
/// widget, para o `EntryFormScreen` não virar um arquivo de 400 linhas.
///
/// Quem muda um campo avisa pelo [update] (ou por um método daqui): a tela escuta e redesenha.
class EntryFormModel extends ChangeNotifier {
  EntryFormModel({required this.isEditing, required DateTime today}) : date = today;

  final bool isEditing;

  final amount = TextEditingController();
  final amountFocus = FocusNode();
  final description = TextEditingController();
  final note = TextEditingController();

  /// Só em "Pagar fatura" novo: juros e encargos que o banco cobrou nesta fatura e o app ainda não
  /// tinha. Vazio = nenhum.
  final interest = TextEditingController();

  EntryType type = EntryType.expense;
  int? accountId; // em transferência, a origem
  int? toAccountId; // só em transferência
  DateTime date;

  /// Compra parcelada (feat 0031), só ao criar despesa no cartão: em quantas vezes e em qual parcela
  /// a pessoa está (1 = compra de hoje). O "Valor" digitado é o total.
  int installments = 1;
  int currentInstallment = 1;

  /// "Salvo: Café · R$ 10,00", depois de um "Salvar e novo"; some quando a pessoa começa o próximo valor.
  String? lastSaved;

  /// Ajuste de saldo aberto da lista: só dá para ver e excluir (ele nasce em "Ajustar saldo", não aqui).
  Entry? adjustment;

  /// O lançamento como estava no banco, quando se está editando. As regras de saldo precisam desfazer
  /// o efeito dele antes de conferir o novo valor.
  Entry? original;

  /// Motivo de o valor não poder ser salvo (saldo, fatura), e a situação em que ele foi dado. Ele só
  /// aparece enquanto a situação é a mesma: mudar valor, conta, tipo ou data já o esconde.
  String? amountError;
  String? amountErrorFor;

  bool loading = false;
  bool saving = false;
  bool submitted = false; // só mostra erro de campo depois de tentar salvar

  /// A descrição da transferência é sugerida ("Pagamento fatura Amazon") até o usuário digitar nela.
  bool descriptionEdited = false;

  /// Muda algo e avisa a tela.
  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  /// Preenche o formulário com um lançamento existente (edição).
  void load(Entry entry) => update(() {
    original = entry;
    amount.text = CentsInputFormatter.format(entry.amountCents);
    description.text = entry.description;
    descriptionEdited = true;
    note.text = entry.note ?? '';
    type = entry.type;
    accountId = entry.accountId;
    toAccountId = entry.toAccountId;
    date = entry.date;
    if (entry.type.isAdjustment) adjustment = entry;
    loading = false;
  });

  /// Sugere a descrição da transferência, se a pessoa ainda não escreveu a dela. Chamado nos eventos
  /// de seleção, nunca no build (mexer no controlador no build dispara "setState durante build").
  void suggestDescription(List<Account> accounts) {
    if (descriptionEdited) return;
    final to = accounts.where((a) => a.id == toAccountId).firstOrNull;
    final suggestion = suggestedDescription(type, to);
    if (suggestion == null) {
      description.clear();
    } else {
      description.text = suggestion;
    }
  }

  /// Seleção de conta ou tipo: muda o estado e refaz a sugestão de descrição.
  void pick(List<Account> accounts, VoidCallback change) => update(() {
    change();
    suggestDescription(accounts);
  });

  void selectType(List<Account> accounts, EntryType value) => pick(accounts, () {
    type = value;
    if (!value.hasDestination) toAccountId = null;
  });

  void selectFrom(List<Account> accounts, int id) => pick(accounts, () {
    accountId = id;
    if (toAccountId == id) toAccountId = null;
  });

  void selectTo(List<Account> accounts, int id) => pick(accounts, () => toAccountId = id);

  void selectCard(List<Account> accounts, int id) => pick(accounts, () {
    toAccountId = id;
    // Sai da conta dona do cartão, se ele tiver uma (dá para trocar).
    final owner = accounts.firstWhere((c) => c.kind.isCard && c.id == id).linkedAccountId;
    if (owner != null) accountId = owner;
  });

  void setInstallments(int n) => update(() {
    installments = n;
    if (currentInstallment > n) currentInstallment = n;
    lastSaved = null;
  });

  /// Tudo o que o aviso do valor depende: se mudar, o aviso deixa de valer.
  String get situation =>
      '${type.name}|$accountId|$toAccountId|${date.millisecondsSinceEpoch}|${amount.text}|${interest.text}';

  /// Juros e encargos informados (só existem em pagamento novo).
  int get interestCents =>
      type == EntryType.billPayment && !isEditing ? CentsInputFormatter.parse(interest.text) : 0;

  String? get shownAmountError => amountErrorFor == situation ? amountError : null;

  /// Limpa o que é de um lançamento só (valor, descrição, observação, juros, parcelas) e mantém o que
  /// costuma repetir (tipo, contas e data), para lançar o próximo.
  void resetForNext(List<Account> accounts) => update(() {
    amount.clear();
    interest.clear();
    installments = 1;
    currentInstallment = 1;
    note.clear();
    description.clear();
    descriptionEdited = false;
    submitted = false;
    saving = false;
    amountError = null;
    amountErrorFor = null;
    suggestDescription(accounts);
  });

  @override
  void dispose() {
    amount.dispose();
    amountFocus.dispose();
    description.dispose();
    note.dispose();
    interest.dispose();
    super.dispose();
  }
}
