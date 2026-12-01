// dart format width=80
// ignore_for_file: type=lint
part of 'app_database.dart';

class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AccountKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AccountKind>($AccountsTable.$converterkind);
  static const VerificationMeta _linkedAccountIdMeta = const VerificationMeta(
    'linkedAccountId',
  );
  @override
  late final GeneratedColumn<int> linkedAccountId = GeneratedColumn<int>(
    'linked_account_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _closingDayMeta = const VerificationMeta(
    'closingDay',
  );
  @override
  late final GeneratedColumn<int> closingDay = GeneratedColumn<int>(
    'closing_day',
    aliasedName,
    true,
    check: () => ComparableExpr(closingDay).isBetweenValues(1, 31),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closingDayInCurrentMeta =
      const VerificationMeta('closingDayInCurrent');
  @override
  late final GeneratedColumn<bool> closingDayInCurrent = GeneratedColumn<bool>(
    'closing_day_in_current',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("closing_day_in_current" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    true,
    check: () => ComparableExpr(dueDay).isBetweenValues(1, 31),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    kind,
    linkedAccountId,
    closingDay,
    closingDayInCurrent,
    dueDay,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('linked_account_id')) {
      context.handle(
        _linkedAccountIdMeta,
        linkedAccountId.isAcceptableOrUnknown(
          data['linked_account_id']!,
          _linkedAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('closing_day')) {
      context.handle(
        _closingDayMeta,
        closingDay.isAcceptableOrUnknown(data['closing_day']!, _closingDayMeta),
      );
    }
    if (data.containsKey('closing_day_in_current')) {
      context.handle(
        _closingDayInCurrentMeta,
        closingDayInCurrent.isAcceptableOrUnknown(
          data['closing_day_in_current']!,
          _closingDayInCurrentMeta,
        ),
      );
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: $AccountsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      linkedAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}linked_account_id'],
      ),
      closingDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}closing_day'],
      ),
      closingDayInCurrent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}closing_day_in_current'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AccountKind, String, String> $converterkind =
      const EnumNameConverter<AccountKind>(AccountKind.values);
}

class Account extends DataClass implements Insertable<Account> {
  final int id;
  final String name;
  final AccountKind kind;

  /// Só cartão: a conta dona dele (sugerida como origem no "Pagar fatura").
  /// Nula nos cartões criados antes do schema v3 — a tela pede para vincular.
  final int? linkedAccountId;

  /// Só cartão: dia de fechamento (o "Até"). Por padrão, compra neste dia ou
  /// depois vai para o mês seguinte; ver [closingDayInCurrent].
  final int? closingDay;

  /// Só cartão: a compra feita **no próprio dia do fechamento** fica na fatura
  /// que fecha (`true`) ou vai para a seguinte (`false`)? Os bancos divergem
  /// (Itaú e Mercado Pago: atual; Nubank: seguinte), então é do cartão.
  ///
  /// O padrão do **banco** é `false`: é o comportamento que existia antes desta
  /// coluna, então os cartões já cadastrados não mudam de mês sozinhos. Cartão
  /// novo nasce `true` (padrão do app, em `AccountsRepository.create`).
  final bool closingDayInCurrent;

  /// Só cartão: dia de vencimento da fatura. Nesta versão, só exibido.
  final int? dueDay;
  final DateTime createdAt;
  const Account({
    required this.id,
    required this.name,
    required this.kind,
    this.linkedAccountId,
    this.closingDay,
    required this.closingDayInCurrent,
    this.dueDay,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>($AccountsTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || linkedAccountId != null) {
      map['linked_account_id'] = Variable<int>(linkedAccountId);
    }
    if (!nullToAbsent || closingDay != null) {
      map['closing_day'] = Variable<int>(closingDay);
    }
    map['closing_day_in_current'] = Variable<bool>(closingDayInCurrent);
    if (!nullToAbsent || dueDay != null) {
      map['due_day'] = Variable<int>(dueDay);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      linkedAccountId: linkedAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedAccountId),
      closingDay: closingDay == null && nullToAbsent
          ? const Value.absent()
          : Value(closingDay),
      closingDayInCurrent: Value(closingDayInCurrent),
      dueDay: dueDay == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDay),
      createdAt: Value(createdAt),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: $AccountsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      linkedAccountId: serializer.fromJson<int?>(json['linkedAccountId']),
      closingDay: serializer.fromJson<int?>(json['closingDay']),
      closingDayInCurrent: serializer.fromJson<bool>(
        json['closingDayInCurrent'],
      ),
      dueDay: serializer.fromJson<int?>(json['dueDay']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(
        $AccountsTable.$converterkind.toJson(kind),
      ),
      'linkedAccountId': serializer.toJson<int?>(linkedAccountId),
      'closingDay': serializer.toJson<int?>(closingDay),
      'closingDayInCurrent': serializer.toJson<bool>(closingDayInCurrent),
      'dueDay': serializer.toJson<int?>(dueDay),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Account copyWith({
    int? id,
    String? name,
    AccountKind? kind,
    Value<int?> linkedAccountId = const Value.absent(),
    Value<int?> closingDay = const Value.absent(),
    bool? closingDayInCurrent,
    Value<int?> dueDay = const Value.absent(),
    DateTime? createdAt,
  }) => Account(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    linkedAccountId: linkedAccountId.present
        ? linkedAccountId.value
        : this.linkedAccountId,
    closingDay: closingDay.present ? closingDay.value : this.closingDay,
    closingDayInCurrent: closingDayInCurrent ?? this.closingDayInCurrent,
    dueDay: dueDay.present ? dueDay.value : this.dueDay,
    createdAt: createdAt ?? this.createdAt,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      linkedAccountId: data.linkedAccountId.present
          ? data.linkedAccountId.value
          : this.linkedAccountId,
      closingDay: data.closingDay.present
          ? data.closingDay.value
          : this.closingDay,
      closingDayInCurrent: data.closingDayInCurrent.present
          ? data.closingDayInCurrent.value
          : this.closingDayInCurrent,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('linkedAccountId: $linkedAccountId, ')
          ..write('closingDay: $closingDay, ')
          ..write('closingDayInCurrent: $closingDayInCurrent, ')
          ..write('dueDay: $dueDay, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    kind,
    linkedAccountId,
    closingDay,
    closingDayInCurrent,
    dueDay,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.linkedAccountId == this.linkedAccountId &&
          other.closingDay == this.closingDay &&
          other.closingDayInCurrent == this.closingDayInCurrent &&
          other.dueDay == this.dueDay &&
          other.createdAt == this.createdAt);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<int> id;
  final Value<String> name;
  final Value<AccountKind> kind;
  final Value<int?> linkedAccountId;
  final Value<int?> closingDay;
  final Value<bool> closingDayInCurrent;
  final Value<int?> dueDay;
  final Value<DateTime> createdAt;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.linkedAccountId = const Value.absent(),
    this.closingDay = const Value.absent(),
    this.closingDayInCurrent = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AccountsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required AccountKind kind,
    this.linkedAccountId = const Value.absent(),
    this.closingDay = const Value.absent(),
    this.closingDayInCurrent = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       kind = Value(kind);
  static Insertable<Account> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<int>? linkedAccountId,
    Expression<int>? closingDay,
    Expression<bool>? closingDayInCurrent,
    Expression<int>? dueDay,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (linkedAccountId != null) 'linked_account_id': linkedAccountId,
      if (closingDay != null) 'closing_day': closingDay,
      if (closingDayInCurrent != null)
        'closing_day_in_current': closingDayInCurrent,
      if (dueDay != null) 'due_day': dueDay,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AccountsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<AccountKind>? kind,
    Value<int?>? linkedAccountId,
    Value<int?>? closingDay,
    Value<bool>? closingDayInCurrent,
    Value<int?>? dueDay,
    Value<DateTime>? createdAt,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      linkedAccountId: linkedAccountId ?? this.linkedAccountId,
      closingDay: closingDay ?? this.closingDay,
      closingDayInCurrent: closingDayInCurrent ?? this.closingDayInCurrent,
      dueDay: dueDay ?? this.dueDay,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $AccountsTable.$converterkind.toSql(kind.value),
      );
    }
    if (linkedAccountId.present) {
      map['linked_account_id'] = Variable<int>(linkedAccountId.value);
    }
    if (closingDay.present) {
      map['closing_day'] = Variable<int>(closingDay.value);
    }
    if (closingDayInCurrent.present) {
      map['closing_day_in_current'] = Variable<bool>(closingDayInCurrent.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('linkedAccountId: $linkedAccountId, ')
          ..write('closingDay: $closingDay, ')
          ..write('closingDayInCurrent: $closingDayInCurrent, ')
          ..write('dueDay: $dueDay, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $EntriesTable extends Entries with TableInfo<$EntriesTable, Entry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _toAccountIdMeta = const VerificationMeta(
    'toAccountId',
  );
  @override
  late final GeneratedColumn<int> toAccountId = GeneratedColumn<int>(
    'to_account_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE RESTRICT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntryType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntryType>($EntriesTable.$convertertype);
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountCentsMeta = const VerificationMeta(
    'amountCents',
  );
  @override
  late final GeneratedColumn<int> amountCents = GeneratedColumn<int>(
    'amount_cents',
    aliasedName,
    false,
    check: () => ComparableExpr(amountCents).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _competenceMeta = const VerificationMeta(
    'competence',
  );
  @override
  late final GeneratedColumn<int> competence = GeneratedColumn<int>(
    'competence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _installmentGroupIdMeta =
      const VerificationMeta('installmentGroupId');
  @override
  late final GeneratedColumn<String> installmentGroupId =
      GeneratedColumn<String>(
        'installment_group_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _installmentNumberMeta = const VerificationMeta(
    'installmentNumber',
  );
  @override
  late final GeneratedColumn<int> installmentNumber = GeneratedColumn<int>(
    'installment_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _installmentCountMeta = const VerificationMeta(
    'installmentCount',
  );
  @override
  late final GeneratedColumn<int> installmentCount = GeneratedColumn<int>(
    'installment_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recurrenceIdMeta = const VerificationMeta(
    'recurrenceId',
  );
  @override
  late final GeneratedColumn<int> recurrenceId = GeneratedColumn<int>(
    'recurrence_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    toAccountId,
    type,
    description,
    amountCents,
    date,
    note,
    competence,
    createdAt,
    installmentGroupId,
    installmentNumber,
    installmentCount,
    recurrenceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<Entry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('to_account_id')) {
      context.handle(
        _toAccountIdMeta,
        toAccountId.isAcceptableOrUnknown(
          data['to_account_id']!,
          _toAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('amount_cents')) {
      context.handle(
        _amountCentsMeta,
        amountCents.isAcceptableOrUnknown(
          data['amount_cents']!,
          _amountCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentsMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('competence')) {
      context.handle(
        _competenceMeta,
        competence.isAcceptableOrUnknown(data['competence']!, _competenceMeta),
      );
    } else if (isInserting) {
      context.missing(_competenceMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('installment_group_id')) {
      context.handle(
        _installmentGroupIdMeta,
        installmentGroupId.isAcceptableOrUnknown(
          data['installment_group_id']!,
          _installmentGroupIdMeta,
        ),
      );
    }
    if (data.containsKey('installment_number')) {
      context.handle(
        _installmentNumberMeta,
        installmentNumber.isAcceptableOrUnknown(
          data['installment_number']!,
          _installmentNumberMeta,
        ),
      );
    }
    if (data.containsKey('installment_count')) {
      context.handle(
        _installmentCountMeta,
        installmentCount.isAcceptableOrUnknown(
          data['installment_count']!,
          _installmentCountMeta,
        ),
      );
    }
    if (data.containsKey('recurrence_id')) {
      context.handle(
        _recurrenceIdMeta,
        recurrenceId.isAcceptableOrUnknown(
          data['recurrence_id']!,
          _recurrenceIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Entry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Entry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      )!,
      toAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_account_id'],
      ),
      type: $EntriesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      amountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_cents'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      competence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}competence'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      installmentGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}installment_group_id'],
      ),
      installmentNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}installment_number'],
      ),
      installmentCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}installment_count'],
      ),
      recurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurrence_id'],
      ),
    );
  }

  @override
  $EntriesTable createAlias(String alias) {
    return $EntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntryType, String, String> $convertertype =
      const EnumNameConverter<EntryType>(EntryType.values);
}

class Entry extends DataClass implements Insertable<Entry> {
  final int id;

  /// RESTRICT: conta com lançamento não pode ser excluída. Só vale com
  /// `PRAGMA foreign_keys = ON`, ligado no `beforeOpen` do banco.
  final int accountId;

  /// Só em transferência: a conta que recebe. Com destino cartão, é o pagamento
  /// da fatura. Adicionada no schema v2 (migração só adiciona a coluna).
  final int? toAccountId;
  final EntryType type;

  /// O "Nome" da planilha: texto livre, sem categoria.
  final String description;

  /// Sempre positivo; é o [type] que diz se soma ou subtrai.
  final int amountCents;

  /// Só a data importa; gravada à meia-noite local.
  final DateTime date;

  /// A "Observação" da planilha.
  final String? note;

  /// Mês a que o lançamento pertence, `yyyymm`. **Derivado** de [date] + dia de
  /// corte da conta (ver `competenceOf`). Nunca gravar direto: use o
  /// repositório, que recalcula quando o corte muda.
  final int competence;
  final DateTime createdAt;

  /// Compra parcelada (feat 0031): todas as parcelas de uma mesma compra
  /// dividem este id. Nulo em lançamento comum (e em todo lançamento anterior à v10).
  final String? installmentGroupId;

  /// Número desta parcela (1 a [installmentCount]); nulo em lançamento comum.
  final int? installmentNumber;

  /// Quantas parcelas a compra tem no total; nulo em lançamento comum.
  final int? installmentCount;

  /// Lançamento criado por um recorrente (feat 0032): o id do modelo em `recurrences`.
  /// Sem chave estrangeira de propósito: apagar o modelo não mexe nos lançamentos.
  /// Nulo em lançamento comum (e em todo lançamento anterior à v11).
  final int? recurrenceId;
  const Entry({
    required this.id,
    required this.accountId,
    this.toAccountId,
    required this.type,
    required this.description,
    required this.amountCents,
    required this.date,
    this.note,
    required this.competence,
    required this.createdAt,
    this.installmentGroupId,
    this.installmentNumber,
    this.installmentCount,
    this.recurrenceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['account_id'] = Variable<int>(accountId);
    if (!nullToAbsent || toAccountId != null) {
      map['to_account_id'] = Variable<int>(toAccountId);
    }
    {
      map['type'] = Variable<String>($EntriesTable.$convertertype.toSql(type));
    }
    map['description'] = Variable<String>(description);
    map['amount_cents'] = Variable<int>(amountCents);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['competence'] = Variable<int>(competence);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || installmentGroupId != null) {
      map['installment_group_id'] = Variable<String>(installmentGroupId);
    }
    if (!nullToAbsent || installmentNumber != null) {
      map['installment_number'] = Variable<int>(installmentNumber);
    }
    if (!nullToAbsent || installmentCount != null) {
      map['installment_count'] = Variable<int>(installmentCount);
    }
    if (!nullToAbsent || recurrenceId != null) {
      map['recurrence_id'] = Variable<int>(recurrenceId);
    }
    return map;
  }

  EntriesCompanion toCompanion(bool nullToAbsent) {
    return EntriesCompanion(
      id: Value(id),
      accountId: Value(accountId),
      toAccountId: toAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccountId),
      type: Value(type),
      description: Value(description),
      amountCents: Value(amountCents),
      date: Value(date),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      competence: Value(competence),
      createdAt: Value(createdAt),
      installmentGroupId: installmentGroupId == null && nullToAbsent
          ? const Value.absent()
          : Value(installmentGroupId),
      installmentNumber: installmentNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(installmentNumber),
      installmentCount: installmentCount == null && nullToAbsent
          ? const Value.absent()
          : Value(installmentCount),
      recurrenceId: recurrenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceId),
    );
  }

  factory Entry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Entry(
      id: serializer.fromJson<int>(json['id']),
      accountId: serializer.fromJson<int>(json['accountId']),
      toAccountId: serializer.fromJson<int?>(json['toAccountId']),
      type: $EntriesTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      description: serializer.fromJson<String>(json['description']),
      amountCents: serializer.fromJson<int>(json['amountCents']),
      date: serializer.fromJson<DateTime>(json['date']),
      note: serializer.fromJson<String?>(json['note']),
      competence: serializer.fromJson<int>(json['competence']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      installmentGroupId: serializer.fromJson<String?>(
        json['installmentGroupId'],
      ),
      installmentNumber: serializer.fromJson<int?>(json['installmentNumber']),
      installmentCount: serializer.fromJson<int?>(json['installmentCount']),
      recurrenceId: serializer.fromJson<int?>(json['recurrenceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'accountId': serializer.toJson<int>(accountId),
      'toAccountId': serializer.toJson<int?>(toAccountId),
      'type': serializer.toJson<String>(
        $EntriesTable.$convertertype.toJson(type),
      ),
      'description': serializer.toJson<String>(description),
      'amountCents': serializer.toJson<int>(amountCents),
      'date': serializer.toJson<DateTime>(date),
      'note': serializer.toJson<String?>(note),
      'competence': serializer.toJson<int>(competence),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'installmentGroupId': serializer.toJson<String?>(installmentGroupId),
      'installmentNumber': serializer.toJson<int?>(installmentNumber),
      'installmentCount': serializer.toJson<int?>(installmentCount),
      'recurrenceId': serializer.toJson<int?>(recurrenceId),
    };
  }

  Entry copyWith({
    int? id,
    int? accountId,
    Value<int?> toAccountId = const Value.absent(),
    EntryType? type,
    String? description,
    int? amountCents,
    DateTime? date,
    Value<String?> note = const Value.absent(),
    int? competence,
    DateTime? createdAt,
    Value<String?> installmentGroupId = const Value.absent(),
    Value<int?> installmentNumber = const Value.absent(),
    Value<int?> installmentCount = const Value.absent(),
    Value<int?> recurrenceId = const Value.absent(),
  }) => Entry(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    toAccountId: toAccountId.present ? toAccountId.value : this.toAccountId,
    type: type ?? this.type,
    description: description ?? this.description,
    amountCents: amountCents ?? this.amountCents,
    date: date ?? this.date,
    note: note.present ? note.value : this.note,
    competence: competence ?? this.competence,
    createdAt: createdAt ?? this.createdAt,
    installmentGroupId: installmentGroupId.present
        ? installmentGroupId.value
        : this.installmentGroupId,
    installmentNumber: installmentNumber.present
        ? installmentNumber.value
        : this.installmentNumber,
    installmentCount: installmentCount.present
        ? installmentCount.value
        : this.installmentCount,
    recurrenceId: recurrenceId.present ? recurrenceId.value : this.recurrenceId,
  );
  Entry copyWithCompanion(EntriesCompanion data) {
    return Entry(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      toAccountId: data.toAccountId.present
          ? data.toAccountId.value
          : this.toAccountId,
      type: data.type.present ? data.type.value : this.type,
      description: data.description.present
          ? data.description.value
          : this.description,
      amountCents: data.amountCents.present
          ? data.amountCents.value
          : this.amountCents,
      date: data.date.present ? data.date.value : this.date,
      note: data.note.present ? data.note.value : this.note,
      competence: data.competence.present
          ? data.competence.value
          : this.competence,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      installmentGroupId: data.installmentGroupId.present
          ? data.installmentGroupId.value
          : this.installmentGroupId,
      installmentNumber: data.installmentNumber.present
          ? data.installmentNumber.value
          : this.installmentNumber,
      installmentCount: data.installmentCount.present
          ? data.installmentCount.value
          : this.installmentCount,
      recurrenceId: data.recurrenceId.present
          ? data.recurrenceId.value
          : this.recurrenceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Entry(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('type: $type, ')
          ..write('description: $description, ')
          ..write('amountCents: $amountCents, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('competence: $competence, ')
          ..write('createdAt: $createdAt, ')
          ..write('installmentGroupId: $installmentGroupId, ')
          ..write('installmentNumber: $installmentNumber, ')
          ..write('installmentCount: $installmentCount, ')
          ..write('recurrenceId: $recurrenceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    toAccountId,
    type,
    description,
    amountCents,
    date,
    note,
    competence,
    createdAt,
    installmentGroupId,
    installmentNumber,
    installmentCount,
    recurrenceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Entry &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.toAccountId == this.toAccountId &&
          other.type == this.type &&
          other.description == this.description &&
          other.amountCents == this.amountCents &&
          other.date == this.date &&
          other.note == this.note &&
          other.competence == this.competence &&
          other.createdAt == this.createdAt &&
          other.installmentGroupId == this.installmentGroupId &&
          other.installmentNumber == this.installmentNumber &&
          other.installmentCount == this.installmentCount &&
          other.recurrenceId == this.recurrenceId);
}

class EntriesCompanion extends UpdateCompanion<Entry> {
  final Value<int> id;
  final Value<int> accountId;
  final Value<int?> toAccountId;
  final Value<EntryType> type;
  final Value<String> description;
  final Value<int> amountCents;
  final Value<DateTime> date;
  final Value<String?> note;
  final Value<int> competence;
  final Value<DateTime> createdAt;
  final Value<String?> installmentGroupId;
  final Value<int?> installmentNumber;
  final Value<int?> installmentCount;
  final Value<int?> recurrenceId;
  const EntriesCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.type = const Value.absent(),
    this.description = const Value.absent(),
    this.amountCents = const Value.absent(),
    this.date = const Value.absent(),
    this.note = const Value.absent(),
    this.competence = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.installmentGroupId = const Value.absent(),
    this.installmentNumber = const Value.absent(),
    this.installmentCount = const Value.absent(),
    this.recurrenceId = const Value.absent(),
  });
  EntriesCompanion.insert({
    this.id = const Value.absent(),
    required int accountId,
    this.toAccountId = const Value.absent(),
    required EntryType type,
    required String description,
    required int amountCents,
    required DateTime date,
    this.note = const Value.absent(),
    required int competence,
    this.createdAt = const Value.absent(),
    this.installmentGroupId = const Value.absent(),
    this.installmentNumber = const Value.absent(),
    this.installmentCount = const Value.absent(),
    this.recurrenceId = const Value.absent(),
  }) : accountId = Value(accountId),
       type = Value(type),
       description = Value(description),
       amountCents = Value(amountCents),
       date = Value(date),
       competence = Value(competence);
  static Insertable<Entry> custom({
    Expression<int>? id,
    Expression<int>? accountId,
    Expression<int>? toAccountId,
    Expression<String>? type,
    Expression<String>? description,
    Expression<int>? amountCents,
    Expression<DateTime>? date,
    Expression<String>? note,
    Expression<int>? competence,
    Expression<DateTime>? createdAt,
    Expression<String>? installmentGroupId,
    Expression<int>? installmentNumber,
    Expression<int>? installmentCount,
    Expression<int>? recurrenceId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (toAccountId != null) 'to_account_id': toAccountId,
      if (type != null) 'type': type,
      if (description != null) 'description': description,
      if (amountCents != null) 'amount_cents': amountCents,
      if (date != null) 'date': date,
      if (note != null) 'note': note,
      if (competence != null) 'competence': competence,
      if (createdAt != null) 'created_at': createdAt,
      if (installmentGroupId != null)
        'installment_group_id': installmentGroupId,
      if (installmentNumber != null) 'installment_number': installmentNumber,
      if (installmentCount != null) 'installment_count': installmentCount,
      if (recurrenceId != null) 'recurrence_id': recurrenceId,
    });
  }

  EntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? accountId,
    Value<int?>? toAccountId,
    Value<EntryType>? type,
    Value<String>? description,
    Value<int>? amountCents,
    Value<DateTime>? date,
    Value<String?>? note,
    Value<int>? competence,
    Value<DateTime>? createdAt,
    Value<String?>? installmentGroupId,
    Value<int?>? installmentNumber,
    Value<int?>? installmentCount,
    Value<int?>? recurrenceId,
  }) {
    return EntriesCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      type: type ?? this.type,
      description: description ?? this.description,
      amountCents: amountCents ?? this.amountCents,
      date: date ?? this.date,
      note: note ?? this.note,
      competence: competence ?? this.competence,
      createdAt: createdAt ?? this.createdAt,
      installmentGroupId: installmentGroupId ?? this.installmentGroupId,
      installmentNumber: installmentNumber ?? this.installmentNumber,
      installmentCount: installmentCount ?? this.installmentCount,
      recurrenceId: recurrenceId ?? this.recurrenceId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (toAccountId.present) {
      map['to_account_id'] = Variable<int>(toAccountId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $EntriesTable.$convertertype.toSql(type.value),
      );
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (amountCents.present) {
      map['amount_cents'] = Variable<int>(amountCents.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (competence.present) {
      map['competence'] = Variable<int>(competence.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (installmentGroupId.present) {
      map['installment_group_id'] = Variable<String>(installmentGroupId.value);
    }
    if (installmentNumber.present) {
      map['installment_number'] = Variable<int>(installmentNumber.value);
    }
    if (installmentCount.present) {
      map['installment_count'] = Variable<int>(installmentCount.value);
    }
    if (recurrenceId.present) {
      map['recurrence_id'] = Variable<int>(recurrenceId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntriesCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('type: $type, ')
          ..write('description: $description, ')
          ..write('amountCents: $amountCents, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('competence: $competence, ')
          ..write('createdAt: $createdAt, ')
          ..write('installmentGroupId: $installmentGroupId, ')
          ..write('installmentNumber: $installmentNumber, ')
          ..write('installmentCount: $installmentCount, ')
          ..write('recurrenceId: $recurrenceId')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monthStartDayMeta = const VerificationMeta(
    'monthStartDay',
  );
  @override
  late final GeneratedColumn<int> monthStartDay = GeneratedColumn<int>(
    'month_start_day',
    aliasedName,
    false,
    check: () => ComparableExpr(monthStartDay).isBetweenValues(1, 31),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<int> themeMode = GeneratedColumn<int>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _textScaleMeta = const VerificationMeta(
    'textScale',
  );
  @override
  late final GeneratedColumn<double> textScale = GeneratedColumn<double>(
    'text_scale',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _highContrastMeta = const VerificationMeta(
    'highContrast',
  );
  @override
  late final GeneratedColumn<bool> highContrast = GeneratedColumn<bool>(
    'high_contrast',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("high_contrast" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastBackupAtMeta = const VerificationMeta(
    'lastBackupAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastBackupAt = GeneratedColumn<DateTime>(
    'last_backup_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tourStepMeta = const VerificationMeta(
    'tourStep',
  );
  @override
  late final GeneratedColumn<int> tourStep = GeneratedColumn<int>(
    'tour_step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _aiConsentAtMeta = const VerificationMeta(
    'aiConsentAt',
  );
  @override
  late final GeneratedColumn<DateTime> aiConsentAt = GeneratedColumn<DateTime>(
    'ai_consent_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiConsentVersionMeta = const VerificationMeta(
    'aiConsentVersion',
  );
  @override
  late final GeneratedColumn<int> aiConsentVersion = GeneratedColumn<int>(
    'ai_consent_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _aiConsentServicesMeta = const VerificationMeta(
    'aiConsentServices',
  );
  @override
  late final GeneratedColumn<String> aiConsentServices =
      GeneratedColumn<String>(
        'ai_consent_services',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _privacyNoticeVersionMeta =
      const VerificationMeta('privacyNoticeVersion');
  @override
  late final GeneratedColumn<int> privacyNoticeVersion = GeneratedColumn<int>(
    'privacy_notice_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _eyeHintSeenMeta = const VerificationMeta(
    'eyeHintSeen',
  );
  @override
  late final GeneratedColumn<bool> eyeHintSeen = GeneratedColumn<bool>(
    'eye_hint_seen',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("eye_hint_seen" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _blockCaptureMeta = const VerificationMeta(
    'blockCapture',
  );
  @override
  late final GeneratedColumn<bool> blockCapture = GeneratedColumn<bool>(
    'block_capture',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("block_capture" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    monthStartDay,
    themeMode,
    textScale,
    highContrast,
    lastBackupAt,
    tourStep,
    aiConsentAt,
    aiConsentVersion,
    aiConsentServices,
    privacyNoticeVersion,
    eyeHintSeen,
    blockCapture,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('month_start_day')) {
      context.handle(
        _monthStartDayMeta,
        monthStartDay.isAcceptableOrUnknown(
          data['month_start_day']!,
          _monthStartDayMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('text_scale')) {
      context.handle(
        _textScaleMeta,
        textScale.isAcceptableOrUnknown(data['text_scale']!, _textScaleMeta),
      );
    }
    if (data.containsKey('high_contrast')) {
      context.handle(
        _highContrastMeta,
        highContrast.isAcceptableOrUnknown(
          data['high_contrast']!,
          _highContrastMeta,
        ),
      );
    }
    if (data.containsKey('last_backup_at')) {
      context.handle(
        _lastBackupAtMeta,
        lastBackupAt.isAcceptableOrUnknown(
          data['last_backup_at']!,
          _lastBackupAtMeta,
        ),
      );
    }
    if (data.containsKey('tour_step')) {
      context.handle(
        _tourStepMeta,
        tourStep.isAcceptableOrUnknown(data['tour_step']!, _tourStepMeta),
      );
    }
    if (data.containsKey('ai_consent_at')) {
      context.handle(
        _aiConsentAtMeta,
        aiConsentAt.isAcceptableOrUnknown(
          data['ai_consent_at']!,
          _aiConsentAtMeta,
        ),
      );
    }
    if (data.containsKey('ai_consent_version')) {
      context.handle(
        _aiConsentVersionMeta,
        aiConsentVersion.isAcceptableOrUnknown(
          data['ai_consent_version']!,
          _aiConsentVersionMeta,
        ),
      );
    }
    if (data.containsKey('ai_consent_services')) {
      context.handle(
        _aiConsentServicesMeta,
        aiConsentServices.isAcceptableOrUnknown(
          data['ai_consent_services']!,
          _aiConsentServicesMeta,
        ),
      );
    }
    if (data.containsKey('privacy_notice_version')) {
      context.handle(
        _privacyNoticeVersionMeta,
        privacyNoticeVersion.isAcceptableOrUnknown(
          data['privacy_notice_version']!,
          _privacyNoticeVersionMeta,
        ),
      );
    }
    if (data.containsKey('eye_hint_seen')) {
      context.handle(
        _eyeHintSeenMeta,
        eyeHintSeen.isAcceptableOrUnknown(
          data['eye_hint_seen']!,
          _eyeHintSeenMeta,
        ),
      );
    }
    if (data.containsKey('block_capture')) {
      context.handle(
        _blockCaptureMeta,
        blockCapture.isAcceptableOrUnknown(
          data['block_capture']!,
          _blockCaptureMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monthStartDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month_start_day'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}theme_mode'],
      )!,
      textScale: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}text_scale'],
      )!,
      highContrast: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}high_contrast'],
      )!,
      lastBackupAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_backup_at'],
      ),
      tourStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tour_step'],
      )!,
      aiConsentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ai_consent_at'],
      ),
      aiConsentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ai_consent_version'],
      )!,
      aiConsentServices: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_consent_services'],
      )!,
      privacyNoticeVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}privacy_notice_version'],
      )!,
      eyeHintSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}eye_hint_seen'],
      )!,
      blockCapture: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}block_capture'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final int id;

  /// Dia em que o mês vira para débito e entradas (o dia do salário).
  /// 1 = mês do calendário. Cartões usam o próprio fechamento, não este.
  final int monthStartDay;

  /// Tema: 0 = segue o sistema, 1 = claro, 2 = escuro (ver `AppThemeMode`).
  /// Guardado como número, não como texto, para a migração ser só "adicionar
  /// coluna" — nada de recriar a tabela por causa de um CHECK.
  final int themeMode;

  /// Multiplicador do tamanho do texto, somado ao do sistema (1.0 = padrão).
  final double textScale;

  /// Paleta com mais contraste (acessibilidade).
  final bool highContrast;

  /// Quando o usuário exportou o banco pela última vez (Configurações › Dados).
  /// Nulo = nunca. Adicionada no schema v7.
  final DateTime? lastBackupAt;

  /// Em qual parada do tour guiado (feat 0026) a pessoa está — o índice do
  /// próximo `TourAnchor` a mostrar; `kTourSteps.length` = tour concluído (ou
  /// pulado). Adicionada no schema v8.
  final int tourStep;

  /// Quando a pessoa autorizou o envio do texto da planilha a um serviço de IA
  /// (feat 0038). Nulo = nunca autorizou. Adicionada no schema v9.
  final DateTime? aiConsentAt;

  /// Versão do texto de privacidade que valeu na autorização. Texto novo
  /// (versão maior) pede a autorização de novo. 0 = nenhuma. Schema v9.
  final int aiConsentVersion;

  /// Para quem a pessoa autorizou, separado por `|` (`groq|anthropic|custom:host`).
  /// Trocar de serviço muda o destinatário, então pede de novo. Schema v9.
  final String aiConsentServices;

  /// Versão do aviso de privacidade que a pessoa já viu na tela inicial.
  /// 0 = ainda não viu. Schema v9.
  final int privacyNoticeVersion;

  /// A dica do olhinho já apareceu (feat 0061): na primeira abertura com os valores escondidos ela
  /// explica o ícone, uma vez só. Schema v12.
  final bool eyeHintSeen;

  /// Bloqueio de captura de tela (feat 0061): quando ligado, impede print e gravação e esconde a
  /// miniatura nos apps recentes. Desligado por padrão. Schema v12.
  final bool blockCapture;
  const AppSettingsRow({
    required this.id,
    required this.monthStartDay,
    required this.themeMode,
    required this.textScale,
    required this.highContrast,
    this.lastBackupAt,
    required this.tourStep,
    this.aiConsentAt,
    required this.aiConsentVersion,
    required this.aiConsentServices,
    required this.privacyNoticeVersion,
    required this.eyeHintSeen,
    required this.blockCapture,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['month_start_day'] = Variable<int>(monthStartDay);
    map['theme_mode'] = Variable<int>(themeMode);
    map['text_scale'] = Variable<double>(textScale);
    map['high_contrast'] = Variable<bool>(highContrast);
    if (!nullToAbsent || lastBackupAt != null) {
      map['last_backup_at'] = Variable<DateTime>(lastBackupAt);
    }
    map['tour_step'] = Variable<int>(tourStep);
    if (!nullToAbsent || aiConsentAt != null) {
      map['ai_consent_at'] = Variable<DateTime>(aiConsentAt);
    }
    map['ai_consent_version'] = Variable<int>(aiConsentVersion);
    map['ai_consent_services'] = Variable<String>(aiConsentServices);
    map['privacy_notice_version'] = Variable<int>(privacyNoticeVersion);
    map['eye_hint_seen'] = Variable<bool>(eyeHintSeen);
    map['block_capture'] = Variable<bool>(blockCapture);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      monthStartDay: Value(monthStartDay),
      themeMode: Value(themeMode),
      textScale: Value(textScale),
      highContrast: Value(highContrast),
      lastBackupAt: lastBackupAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastBackupAt),
      tourStep: Value(tourStep),
      aiConsentAt: aiConsentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(aiConsentAt),
      aiConsentVersion: Value(aiConsentVersion),
      aiConsentServices: Value(aiConsentServices),
      privacyNoticeVersion: Value(privacyNoticeVersion),
      eyeHintSeen: Value(eyeHintSeen),
      blockCapture: Value(blockCapture),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      monthStartDay: serializer.fromJson<int>(json['monthStartDay']),
      themeMode: serializer.fromJson<int>(json['themeMode']),
      textScale: serializer.fromJson<double>(json['textScale']),
      highContrast: serializer.fromJson<bool>(json['highContrast']),
      lastBackupAt: serializer.fromJson<DateTime?>(json['lastBackupAt']),
      tourStep: serializer.fromJson<int>(json['tourStep']),
      aiConsentAt: serializer.fromJson<DateTime?>(json['aiConsentAt']),
      aiConsentVersion: serializer.fromJson<int>(json['aiConsentVersion']),
      aiConsentServices: serializer.fromJson<String>(json['aiConsentServices']),
      privacyNoticeVersion: serializer.fromJson<int>(
        json['privacyNoticeVersion'],
      ),
      eyeHintSeen: serializer.fromJson<bool>(json['eyeHintSeen']),
      blockCapture: serializer.fromJson<bool>(json['blockCapture']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monthStartDay': serializer.toJson<int>(monthStartDay),
      'themeMode': serializer.toJson<int>(themeMode),
      'textScale': serializer.toJson<double>(textScale),
      'highContrast': serializer.toJson<bool>(highContrast),
      'lastBackupAt': serializer.toJson<DateTime?>(lastBackupAt),
      'tourStep': serializer.toJson<int>(tourStep),
      'aiConsentAt': serializer.toJson<DateTime?>(aiConsentAt),
      'aiConsentVersion': serializer.toJson<int>(aiConsentVersion),
      'aiConsentServices': serializer.toJson<String>(aiConsentServices),
      'privacyNoticeVersion': serializer.toJson<int>(privacyNoticeVersion),
      'eyeHintSeen': serializer.toJson<bool>(eyeHintSeen),
      'blockCapture': serializer.toJson<bool>(blockCapture),
    };
  }

  AppSettingsRow copyWith({
    int? id,
    int? monthStartDay,
    int? themeMode,
    double? textScale,
    bool? highContrast,
    Value<DateTime?> lastBackupAt = const Value.absent(),
    int? tourStep,
    Value<DateTime?> aiConsentAt = const Value.absent(),
    int? aiConsentVersion,
    String? aiConsentServices,
    int? privacyNoticeVersion,
    bool? eyeHintSeen,
    bool? blockCapture,
  }) => AppSettingsRow(
    id: id ?? this.id,
    monthStartDay: monthStartDay ?? this.monthStartDay,
    themeMode: themeMode ?? this.themeMode,
    textScale: textScale ?? this.textScale,
    highContrast: highContrast ?? this.highContrast,
    lastBackupAt: lastBackupAt.present ? lastBackupAt.value : this.lastBackupAt,
    tourStep: tourStep ?? this.tourStep,
    aiConsentAt: aiConsentAt.present ? aiConsentAt.value : this.aiConsentAt,
    aiConsentVersion: aiConsentVersion ?? this.aiConsentVersion,
    aiConsentServices: aiConsentServices ?? this.aiConsentServices,
    privacyNoticeVersion: privacyNoticeVersion ?? this.privacyNoticeVersion,
    eyeHintSeen: eyeHintSeen ?? this.eyeHintSeen,
    blockCapture: blockCapture ?? this.blockCapture,
  );
  AppSettingsRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      monthStartDay: data.monthStartDay.present
          ? data.monthStartDay.value
          : this.monthStartDay,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      textScale: data.textScale.present ? data.textScale.value : this.textScale,
      highContrast: data.highContrast.present
          ? data.highContrast.value
          : this.highContrast,
      lastBackupAt: data.lastBackupAt.present
          ? data.lastBackupAt.value
          : this.lastBackupAt,
      tourStep: data.tourStep.present ? data.tourStep.value : this.tourStep,
      aiConsentAt: data.aiConsentAt.present
          ? data.aiConsentAt.value
          : this.aiConsentAt,
      aiConsentVersion: data.aiConsentVersion.present
          ? data.aiConsentVersion.value
          : this.aiConsentVersion,
      aiConsentServices: data.aiConsentServices.present
          ? data.aiConsentServices.value
          : this.aiConsentServices,
      privacyNoticeVersion: data.privacyNoticeVersion.present
          ? data.privacyNoticeVersion.value
          : this.privacyNoticeVersion,
      eyeHintSeen: data.eyeHintSeen.present
          ? data.eyeHintSeen.value
          : this.eyeHintSeen,
      blockCapture: data.blockCapture.present
          ? data.blockCapture.value
          : this.blockCapture,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('monthStartDay: $monthStartDay, ')
          ..write('themeMode: $themeMode, ')
          ..write('textScale: $textScale, ')
          ..write('highContrast: $highContrast, ')
          ..write('lastBackupAt: $lastBackupAt, ')
          ..write('tourStep: $tourStep, ')
          ..write('aiConsentAt: $aiConsentAt, ')
          ..write('aiConsentVersion: $aiConsentVersion, ')
          ..write('aiConsentServices: $aiConsentServices, ')
          ..write('privacyNoticeVersion: $privacyNoticeVersion, ')
          ..write('eyeHintSeen: $eyeHintSeen, ')
          ..write('blockCapture: $blockCapture')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    monthStartDay,
    themeMode,
    textScale,
    highContrast,
    lastBackupAt,
    tourStep,
    aiConsentAt,
    aiConsentVersion,
    aiConsentServices,
    privacyNoticeVersion,
    eyeHintSeen,
    blockCapture,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.monthStartDay == this.monthStartDay &&
          other.themeMode == this.themeMode &&
          other.textScale == this.textScale &&
          other.highContrast == this.highContrast &&
          other.lastBackupAt == this.lastBackupAt &&
          other.tourStep == this.tourStep &&
          other.aiConsentAt == this.aiConsentAt &&
          other.aiConsentVersion == this.aiConsentVersion &&
          other.aiConsentServices == this.aiConsentServices &&
          other.privacyNoticeVersion == this.privacyNoticeVersion &&
          other.eyeHintSeen == this.eyeHintSeen &&
          other.blockCapture == this.blockCapture);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<int> monthStartDay;
  final Value<int> themeMode;
  final Value<double> textScale;
  final Value<bool> highContrast;
  final Value<DateTime?> lastBackupAt;
  final Value<int> tourStep;
  final Value<DateTime?> aiConsentAt;
  final Value<int> aiConsentVersion;
  final Value<String> aiConsentServices;
  final Value<int> privacyNoticeVersion;
  final Value<bool> eyeHintSeen;
  final Value<bool> blockCapture;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.monthStartDay = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.textScale = const Value.absent(),
    this.highContrast = const Value.absent(),
    this.lastBackupAt = const Value.absent(),
    this.tourStep = const Value.absent(),
    this.aiConsentAt = const Value.absent(),
    this.aiConsentVersion = const Value.absent(),
    this.aiConsentServices = const Value.absent(),
    this.privacyNoticeVersion = const Value.absent(),
    this.eyeHintSeen = const Value.absent(),
    this.blockCapture = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.monthStartDay = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.textScale = const Value.absent(),
    this.highContrast = const Value.absent(),
    this.lastBackupAt = const Value.absent(),
    this.tourStep = const Value.absent(),
    this.aiConsentAt = const Value.absent(),
    this.aiConsentVersion = const Value.absent(),
    this.aiConsentServices = const Value.absent(),
    this.privacyNoticeVersion = const Value.absent(),
    this.eyeHintSeen = const Value.absent(),
    this.blockCapture = const Value.absent(),
  });
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<int>? monthStartDay,
    Expression<int>? themeMode,
    Expression<double>? textScale,
    Expression<bool>? highContrast,
    Expression<DateTime>? lastBackupAt,
    Expression<int>? tourStep,
    Expression<DateTime>? aiConsentAt,
    Expression<int>? aiConsentVersion,
    Expression<String>? aiConsentServices,
    Expression<int>? privacyNoticeVersion,
    Expression<bool>? eyeHintSeen,
    Expression<bool>? blockCapture,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthStartDay != null) 'month_start_day': monthStartDay,
      if (themeMode != null) 'theme_mode': themeMode,
      if (textScale != null) 'text_scale': textScale,
      if (highContrast != null) 'high_contrast': highContrast,
      if (lastBackupAt != null) 'last_backup_at': lastBackupAt,
      if (tourStep != null) 'tour_step': tourStep,
      if (aiConsentAt != null) 'ai_consent_at': aiConsentAt,
      if (aiConsentVersion != null) 'ai_consent_version': aiConsentVersion,
      if (aiConsentServices != null) 'ai_consent_services': aiConsentServices,
      if (privacyNoticeVersion != null)
        'privacy_notice_version': privacyNoticeVersion,
      if (eyeHintSeen != null) 'eye_hint_seen': eyeHintSeen,
      if (blockCapture != null) 'block_capture': blockCapture,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<int>? monthStartDay,
    Value<int>? themeMode,
    Value<double>? textScale,
    Value<bool>? highContrast,
    Value<DateTime?>? lastBackupAt,
    Value<int>? tourStep,
    Value<DateTime?>? aiConsentAt,
    Value<int>? aiConsentVersion,
    Value<String>? aiConsentServices,
    Value<int>? privacyNoticeVersion,
    Value<bool>? eyeHintSeen,
    Value<bool>? blockCapture,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      monthStartDay: monthStartDay ?? this.monthStartDay,
      themeMode: themeMode ?? this.themeMode,
      textScale: textScale ?? this.textScale,
      highContrast: highContrast ?? this.highContrast,
      lastBackupAt: lastBackupAt ?? this.lastBackupAt,
      tourStep: tourStep ?? this.tourStep,
      aiConsentAt: aiConsentAt ?? this.aiConsentAt,
      aiConsentVersion: aiConsentVersion ?? this.aiConsentVersion,
      aiConsentServices: aiConsentServices ?? this.aiConsentServices,
      privacyNoticeVersion: privacyNoticeVersion ?? this.privacyNoticeVersion,
      eyeHintSeen: eyeHintSeen ?? this.eyeHintSeen,
      blockCapture: blockCapture ?? this.blockCapture,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monthStartDay.present) {
      map['month_start_day'] = Variable<int>(monthStartDay.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<int>(themeMode.value);
    }
    if (textScale.present) {
      map['text_scale'] = Variable<double>(textScale.value);
    }
    if (highContrast.present) {
      map['high_contrast'] = Variable<bool>(highContrast.value);
    }
    if (lastBackupAt.present) {
      map['last_backup_at'] = Variable<DateTime>(lastBackupAt.value);
    }
    if (tourStep.present) {
      map['tour_step'] = Variable<int>(tourStep.value);
    }
    if (aiConsentAt.present) {
      map['ai_consent_at'] = Variable<DateTime>(aiConsentAt.value);
    }
    if (aiConsentVersion.present) {
      map['ai_consent_version'] = Variable<int>(aiConsentVersion.value);
    }
    if (aiConsentServices.present) {
      map['ai_consent_services'] = Variable<String>(aiConsentServices.value);
    }
    if (privacyNoticeVersion.present) {
      map['privacy_notice_version'] = Variable<int>(privacyNoticeVersion.value);
    }
    if (eyeHintSeen.present) {
      map['eye_hint_seen'] = Variable<bool>(eyeHintSeen.value);
    }
    if (blockCapture.present) {
      map['block_capture'] = Variable<bool>(blockCapture.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('monthStartDay: $monthStartDay, ')
          ..write('themeMode: $themeMode, ')
          ..write('textScale: $textScale, ')
          ..write('highContrast: $highContrast, ')
          ..write('lastBackupAt: $lastBackupAt, ')
          ..write('tourStep: $tourStep, ')
          ..write('aiConsentAt: $aiConsentAt, ')
          ..write('aiConsentVersion: $aiConsentVersion, ')
          ..write('aiConsentServices: $aiConsentServices, ')
          ..write('privacyNoticeVersion: $privacyNoticeVersion, ')
          ..write('eyeHintSeen: $eyeHintSeen, ')
          ..write('blockCapture: $blockCapture')
          ..write(')'))
        .toString();
  }
}

class $ImportBankMappingsTable extends ImportBankMappings
    with TableInfo<$ImportBankMappingsTable, ImportBankMapping> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportBankMappingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rawKeyMeta = const VerificationMeta('rawKey');
  @override
  late final GeneratedColumn<String> rawKey = GeneratedColumn<String>(
    'raw_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE RESTRICT',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [rawKey, accountId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'import_bank_mappings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportBankMapping> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('raw_key')) {
      context.handle(
        _rawKeyMeta,
        rawKey.isAcceptableOrUnknown(data['raw_key']!, _rawKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_rawKeyMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rawKey};
  @override
  ImportBankMapping map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportBankMapping(
      rawKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_key'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      )!,
    );
  }

  @override
  $ImportBankMappingsTable createAlias(String alias) {
    return $ImportBankMappingsTable(attachedDatabase, alias);
  }
}

class ImportBankMapping extends DataClass
    implements Insertable<ImportBankMapping> {
  final String rawKey;
  final int accountId;
  const ImportBankMapping({required this.rawKey, required this.accountId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['raw_key'] = Variable<String>(rawKey);
    map['account_id'] = Variable<int>(accountId);
    return map;
  }

  ImportBankMappingsCompanion toCompanion(bool nullToAbsent) {
    return ImportBankMappingsCompanion(
      rawKey: Value(rawKey),
      accountId: Value(accountId),
    );
  }

  factory ImportBankMapping.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportBankMapping(
      rawKey: serializer.fromJson<String>(json['rawKey']),
      accountId: serializer.fromJson<int>(json['accountId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rawKey': serializer.toJson<String>(rawKey),
      'accountId': serializer.toJson<int>(accountId),
    };
  }

  ImportBankMapping copyWith({String? rawKey, int? accountId}) =>
      ImportBankMapping(
        rawKey: rawKey ?? this.rawKey,
        accountId: accountId ?? this.accountId,
      );
  ImportBankMapping copyWithCompanion(ImportBankMappingsCompanion data) {
    return ImportBankMapping(
      rawKey: data.rawKey.present ? data.rawKey.value : this.rawKey,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportBankMapping(')
          ..write('rawKey: $rawKey, ')
          ..write('accountId: $accountId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(rawKey, accountId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportBankMapping &&
          other.rawKey == this.rawKey &&
          other.accountId == this.accountId);
}

class ImportBankMappingsCompanion extends UpdateCompanion<ImportBankMapping> {
  final Value<String> rawKey;
  final Value<int> accountId;
  final Value<int> rowid;
  const ImportBankMappingsCompanion({
    this.rawKey = const Value.absent(),
    this.accountId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImportBankMappingsCompanion.insert({
    required String rawKey,
    required int accountId,
    this.rowid = const Value.absent(),
  }) : rawKey = Value(rawKey),
       accountId = Value(accountId);
  static Insertable<ImportBankMapping> custom({
    Expression<String>? rawKey,
    Expression<int>? accountId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (rawKey != null) 'raw_key': rawKey,
      if (accountId != null) 'account_id': accountId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImportBankMappingsCompanion copyWith({
    Value<String>? rawKey,
    Value<int>? accountId,
    Value<int>? rowid,
  }) {
    return ImportBankMappingsCompanion(
      rawKey: rawKey ?? this.rawKey,
      accountId: accountId ?? this.accountId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rawKey.present) {
      map['raw_key'] = Variable<String>(rawKey.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportBankMappingsCompanion(')
          ..write('rawKey: $rawKey, ')
          ..write('accountId: $accountId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecurrencesTable extends Recurrences
    with TableInfo<$RecurrencesTable, Recurrence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurrencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE RESTRICT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntryType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntryType>($RecurrencesTable.$convertertype);
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountCentsMeta = const VerificationMeta(
    'amountCents',
  );
  @override
  late final GeneratedColumn<int> amountCents = GeneratedColumn<int>(
    'amount_cents',
    aliasedName,
    false,
    check: () => ComparableExpr(amountCents).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayOfMonthMeta = const VerificationMeta(
    'dayOfMonth',
  );
  @override
  late final GeneratedColumn<int> dayOfMonth = GeneratedColumn<int>(
    'day_of_month',
    aliasedName,
    false,
    check: () => ComparableExpr(dayOfMonth).isBetweenValues(1, 31),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _generatedThroughMeta = const VerificationMeta(
    'generatedThrough',
  );
  @override
  late final GeneratedColumn<DateTime> generatedThrough =
      GeneratedColumn<DateTime>(
        'generated_through',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    type,
    description,
    amountCents,
    dayOfMonth,
    startDate,
    endDate,
    active,
    note,
    generatedThrough,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurrences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recurrence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('amount_cents')) {
      context.handle(
        _amountCentsMeta,
        amountCents.isAcceptableOrUnknown(
          data['amount_cents']!,
          _amountCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentsMeta);
    }
    if (data.containsKey('day_of_month')) {
      context.handle(
        _dayOfMonthMeta,
        dayOfMonth.isAcceptableOrUnknown(
          data['day_of_month']!,
          _dayOfMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dayOfMonthMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('generated_through')) {
      context.handle(
        _generatedThroughMeta,
        generatedThrough.isAcceptableOrUnknown(
          data['generated_through']!,
          _generatedThroughMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recurrence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recurrence(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      )!,
      type: $RecurrencesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      amountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_cents'],
      )!,
      dayOfMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_of_month'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      generatedThrough: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}generated_through'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RecurrencesTable createAlias(String alias) {
    return $RecurrencesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntryType, String, String> $convertertype =
      const EnumNameConverter<EntryType>(EntryType.values);
}

class Recurrence extends DataClass implements Insertable<Recurrence> {
  final int id;

  /// RESTRICT: conta com recorrente não pode ser excluída.
  final int accountId;

  /// Só despesa ou entrada (entrada não existe em cartão).
  final EntryType type;
  final String description;

  /// Sempre positivo; é o [type] que diz se soma ou subtrai.
  final int amountCents;

  /// Dia do mês, de 1 a 31. Em mês mais curto vale o último dia.
  final int dayOfMonth;

  /// Primeiro dia em que um lançamento pode nascer.
  final DateTime startDate;

  /// Último dia em que um lançamento pode nascer; nulo = sem fim.
  final DateTime? endDate;

  /// Falso = pausado (não lança até voltar).
  final bool active;

  /// Vai para a "Observação" de cada lançamento criado.
  final String? note;

  /// A data do último lançamento criado: daí em diante só nascem os seguintes.
  final DateTime? generatedThrough;
  final DateTime createdAt;
  const Recurrence({
    required this.id,
    required this.accountId,
    required this.type,
    required this.description,
    required this.amountCents,
    required this.dayOfMonth,
    required this.startDate,
    this.endDate,
    required this.active,
    this.note,
    this.generatedThrough,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['account_id'] = Variable<int>(accountId);
    {
      map['type'] = Variable<String>(
        $RecurrencesTable.$convertertype.toSql(type),
      );
    }
    map['description'] = Variable<String>(description);
    map['amount_cents'] = Variable<int>(amountCents);
    map['day_of_month'] = Variable<int>(dayOfMonth);
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    map['active'] = Variable<bool>(active);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || generatedThrough != null) {
      map['generated_through'] = Variable<DateTime>(generatedThrough);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RecurrencesCompanion toCompanion(bool nullToAbsent) {
    return RecurrencesCompanion(
      id: Value(id),
      accountId: Value(accountId),
      type: Value(type),
      description: Value(description),
      amountCents: Value(amountCents),
      dayOfMonth: Value(dayOfMonth),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      active: Value(active),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      generatedThrough: generatedThrough == null && nullToAbsent
          ? const Value.absent()
          : Value(generatedThrough),
      createdAt: Value(createdAt),
    );
  }

  factory Recurrence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recurrence(
      id: serializer.fromJson<int>(json['id']),
      accountId: serializer.fromJson<int>(json['accountId']),
      type: $RecurrencesTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      description: serializer.fromJson<String>(json['description']),
      amountCents: serializer.fromJson<int>(json['amountCents']),
      dayOfMonth: serializer.fromJson<int>(json['dayOfMonth']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      active: serializer.fromJson<bool>(json['active']),
      note: serializer.fromJson<String?>(json['note']),
      generatedThrough: serializer.fromJson<DateTime?>(
        json['generatedThrough'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'accountId': serializer.toJson<int>(accountId),
      'type': serializer.toJson<String>(
        $RecurrencesTable.$convertertype.toJson(type),
      ),
      'description': serializer.toJson<String>(description),
      'amountCents': serializer.toJson<int>(amountCents),
      'dayOfMonth': serializer.toJson<int>(dayOfMonth),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'active': serializer.toJson<bool>(active),
      'note': serializer.toJson<String?>(note),
      'generatedThrough': serializer.toJson<DateTime?>(generatedThrough),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Recurrence copyWith({
    int? id,
    int? accountId,
    EntryType? type,
    String? description,
    int? amountCents,
    int? dayOfMonth,
    DateTime? startDate,
    Value<DateTime?> endDate = const Value.absent(),
    bool? active,
    Value<String?> note = const Value.absent(),
    Value<DateTime?> generatedThrough = const Value.absent(),
    DateTime? createdAt,
  }) => Recurrence(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    type: type ?? this.type,
    description: description ?? this.description,
    amountCents: amountCents ?? this.amountCents,
    dayOfMonth: dayOfMonth ?? this.dayOfMonth,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    active: active ?? this.active,
    note: note.present ? note.value : this.note,
    generatedThrough: generatedThrough.present
        ? generatedThrough.value
        : this.generatedThrough,
    createdAt: createdAt ?? this.createdAt,
  );
  Recurrence copyWithCompanion(RecurrencesCompanion data) {
    return Recurrence(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      type: data.type.present ? data.type.value : this.type,
      description: data.description.present
          ? data.description.value
          : this.description,
      amountCents: data.amountCents.present
          ? data.amountCents.value
          : this.amountCents,
      dayOfMonth: data.dayOfMonth.present
          ? data.dayOfMonth.value
          : this.dayOfMonth,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      active: data.active.present ? data.active.value : this.active,
      note: data.note.present ? data.note.value : this.note,
      generatedThrough: data.generatedThrough.present
          ? data.generatedThrough.value
          : this.generatedThrough,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recurrence(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('type: $type, ')
          ..write('description: $description, ')
          ..write('amountCents: $amountCents, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('active: $active, ')
          ..write('note: $note, ')
          ..write('generatedThrough: $generatedThrough, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    type,
    description,
    amountCents,
    dayOfMonth,
    startDate,
    endDate,
    active,
    note,
    generatedThrough,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recurrence &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.type == this.type &&
          other.description == this.description &&
          other.amountCents == this.amountCents &&
          other.dayOfMonth == this.dayOfMonth &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.active == this.active &&
          other.note == this.note &&
          other.generatedThrough == this.generatedThrough &&
          other.createdAt == this.createdAt);
}

class RecurrencesCompanion extends UpdateCompanion<Recurrence> {
  final Value<int> id;
  final Value<int> accountId;
  final Value<EntryType> type;
  final Value<String> description;
  final Value<int> amountCents;
  final Value<int> dayOfMonth;
  final Value<DateTime> startDate;
  final Value<DateTime?> endDate;
  final Value<bool> active;
  final Value<String?> note;
  final Value<DateTime?> generatedThrough;
  final Value<DateTime> createdAt;
  const RecurrencesCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.type = const Value.absent(),
    this.description = const Value.absent(),
    this.amountCents = const Value.absent(),
    this.dayOfMonth = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.active = const Value.absent(),
    this.note = const Value.absent(),
    this.generatedThrough = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  RecurrencesCompanion.insert({
    this.id = const Value.absent(),
    required int accountId,
    required EntryType type,
    required String description,
    required int amountCents,
    required int dayOfMonth,
    required DateTime startDate,
    this.endDate = const Value.absent(),
    this.active = const Value.absent(),
    this.note = const Value.absent(),
    this.generatedThrough = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : accountId = Value(accountId),
       type = Value(type),
       description = Value(description),
       amountCents = Value(amountCents),
       dayOfMonth = Value(dayOfMonth),
       startDate = Value(startDate);
  static Insertable<Recurrence> custom({
    Expression<int>? id,
    Expression<int>? accountId,
    Expression<String>? type,
    Expression<String>? description,
    Expression<int>? amountCents,
    Expression<int>? dayOfMonth,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<bool>? active,
    Expression<String>? note,
    Expression<DateTime>? generatedThrough,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (type != null) 'type': type,
      if (description != null) 'description': description,
      if (amountCents != null) 'amount_cents': amountCents,
      if (dayOfMonth != null) 'day_of_month': dayOfMonth,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (active != null) 'active': active,
      if (note != null) 'note': note,
      if (generatedThrough != null) 'generated_through': generatedThrough,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  RecurrencesCompanion copyWith({
    Value<int>? id,
    Value<int>? accountId,
    Value<EntryType>? type,
    Value<String>? description,
    Value<int>? amountCents,
    Value<int>? dayOfMonth,
    Value<DateTime>? startDate,
    Value<DateTime?>? endDate,
    Value<bool>? active,
    Value<String?>? note,
    Value<DateTime?>? generatedThrough,
    Value<DateTime>? createdAt,
  }) {
    return RecurrencesCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      type: type ?? this.type,
      description: description ?? this.description,
      amountCents: amountCents ?? this.amountCents,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      active: active ?? this.active,
      note: note ?? this.note,
      generatedThrough: generatedThrough ?? this.generatedThrough,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $RecurrencesTable.$convertertype.toSql(type.value),
      );
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (amountCents.present) {
      map['amount_cents'] = Variable<int>(amountCents.value);
    }
    if (dayOfMonth.present) {
      map['day_of_month'] = Variable<int>(dayOfMonth.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (generatedThrough.present) {
      map['generated_through'] = Variable<DateTime>(generatedThrough.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurrencesCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('type: $type, ')
          ..write('description: $description, ')
          ..write('amountCents: $amountCents, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('active: $active, ')
          ..write('note: $note, ')
          ..write('generatedThrough: $generatedThrough, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $EntriesTable entries = $EntriesTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $ImportBankMappingsTable importBankMappings =
      $ImportBankMappingsTable(this);
  late final $RecurrencesTable recurrences = $RecurrencesTable(this);
  late final Index entriesCompetence = Index(
    'entries_competence',
    'CREATE INDEX entries_competence ON entries (competence)',
  );
  late final Index entriesAccountDate = Index(
    'entries_account_date',
    'CREATE INDEX entries_account_date ON entries (account_id, date)',
  );
  late final Index entriesToAccount = Index(
    'entries_to_account',
    'CREATE INDEX entries_to_account ON entries (to_account_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accounts,
    entries,
    appSettings,
    importBankMappings,
    recurrences,
    entriesCompetence,
    entriesAccountDate,
    entriesToAccount,
  ];
}

typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  required String name,
  required AccountKind kind,
  Value<int?> linkedAccountId,
  Value<int?> closingDay,
  Value<bool> closingDayInCurrent,
  Value<int?> dueDay,
  Value<DateTime> createdAt,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<AccountKind> kind,
  Value<int?> linkedAccountId,
  Value<int?> closingDay,
  Value<bool> closingDayInCurrent,
  Value<int?> dueDay,
  Value<DateTime> createdAt,
});

final class $$AccountsTableReferences
    extends BaseReferences<_$AppDatabase, $AccountsTable, Account> {
  $$AccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AccountsTable _linkedAccountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('accounts__linked_account_id__accounts__id');

  $$AccountsTableProcessedTableManager? get linkedAccountId {
    final $_column = $_itemColumn<int>('linked_account_id');
    if ($_column == null) return null;
    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_linkedAccountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ImportBankMappingsTable, List<ImportBankMapping>>
  _importBankMappingsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.importBankMappings,
        aliasName: 'accounts__id__import_bank_mappings__account_id',
      );

  $$ImportBankMappingsTableProcessedTableManager get importBankMappingsRefs {
    final manager = $$ImportBankMappingsTableTableManager(
      $_db,
      $_db.importBankMappings,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _importBankMappingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecurrencesTable, List<Recurrence>>
  _recurrencesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recurrences,
    aliasName: 'accounts__id__recurrences__account_id',
  );

  $$RecurrencesTableProcessedTableManager get recurrencesRefs {
    final manager = $$RecurrencesTableTableManager(
      $_db,
      $_db.recurrences,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recurrencesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AccountKind, AccountKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get closingDay => $composableBuilder(
    column: $table.closingDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get closingDayInCurrent => $composableBuilder(
    column: $table.closingDayInCurrent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get linkedAccountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedAccountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> importBankMappingsRefs(
    Expression<bool> Function($$ImportBankMappingsTableFilterComposer f) f,
  ) {
    final $$ImportBankMappingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.importBankMappings,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportBankMappingsTableFilterComposer(
            $db: $db,
            $table: $db.importBankMappings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recurrencesRefs(
    Expression<bool> Function($$RecurrencesTableFilterComposer f) f,
  ) {
    final $$RecurrencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrences,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrencesTableFilterComposer(
            $db: $db,
            $table: $db.recurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get closingDay => $composableBuilder(
    column: $table.closingDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get closingDayInCurrent => $composableBuilder(
    column: $table.closingDayInCurrent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get linkedAccountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedAccountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AccountKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get closingDay => $composableBuilder(
    column: $table.closingDay,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get closingDayInCurrent => $composableBuilder(
    column: $table.closingDayInCurrent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$AccountsTableAnnotationComposer get linkedAccountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedAccountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> importBankMappingsRefs<T extends Object>(
    Expression<T> Function($$ImportBankMappingsTableAnnotationComposer a) f,
  ) {
    final $$ImportBankMappingsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.importBankMappings,
          getReferencedColumn: (t) => t.accountId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ImportBankMappingsTableAnnotationComposer(
                $db: $db,
                $table: $db.importBankMappings,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> recurrencesRefs<T extends Object>(
    Expression<T> Function($$RecurrencesTableAnnotationComposer a) f,
  ) {
    final $$RecurrencesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrences,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurrencesTableAnnotationComposer(
            $db: $db,
            $table: $db.recurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, $$AccountsTableReferences),
          Account,
          PrefetchHooks Function({
            bool linkedAccountId,
            bool importBankMappingsRefs,
            bool recurrencesRefs,
          })
        > {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<AccountKind> kind = const Value.absent(),
                Value<int?> linkedAccountId = const Value.absent(),
                Value<int?> closingDay = const Value.absent(),
                Value<bool> closingDayInCurrent = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                name: name,
                kind: kind,
                linkedAccountId: linkedAccountId,
                closingDay: closingDay,
                closingDayInCurrent: closingDayInCurrent,
                dueDay: dueDay,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required AccountKind kind,
                Value<int?> linkedAccountId = const Value.absent(),
                Value<int?> closingDay = const Value.absent(),
                Value<bool> closingDayInCurrent = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                linkedAccountId: linkedAccountId,
                closingDay: closingDay,
                closingDayInCurrent: closingDayInCurrent,
                dueDay: dueDay,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, Account>(table),
                  $$AccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                linkedAccountId = false,
                importBankMappingsRefs = false,
                recurrencesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (importBankMappingsRefs) db.importBankMappings,
                    if (recurrencesRefs) db.recurrences,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (linkedAccountId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.linkedAccountId,
                            referencedTable: $$AccountsTableReferences
                                ._linkedAccountIdTable(db),
                            referencedColumn: $$AccountsTableReferences
                                ._linkedAccountIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (importBankMappingsRefs)
                        await $_getPrefetchedDataByColumns<
                          Account,
                          $AccountsTable,
                          ImportBankMapping,
                          $ImportBankMappingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._importBankMappingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).importBankMappingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (recurrencesRefs)
                        await $_getPrefetchedDataByColumns<
                          Account,
                          $AccountsTable,
                          Recurrence,
                          $RecurrencesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._recurrencesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).recurrencesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, $$AccountsTableReferences),
      Account,
      PrefetchHooks Function({
        bool linkedAccountId,
        bool importBankMappingsRefs,
        bool recurrencesRefs,
      })
    >;
typedef $$EntriesTableCreateCompanionBuilder = EntriesCompanion Function({
  Value<int> id,
  required int accountId,
  Value<int?> toAccountId,
  required EntryType type,
  required String description,
  required int amountCents,
  required DateTime date,
  Value<String?> note,
  required int competence,
  Value<DateTime> createdAt,
  Value<String?> installmentGroupId,
  Value<int?> installmentNumber,
  Value<int?> installmentCount,
  Value<int?> recurrenceId,
});
typedef $$EntriesTableUpdateCompanionBuilder = EntriesCompanion Function({
  Value<int> id,
  Value<int> accountId,
  Value<int?> toAccountId,
  Value<EntryType> type,
  Value<String> description,
  Value<int> amountCents,
  Value<DateTime> date,
  Value<String?> note,
  Value<int> competence,
  Value<DateTime> createdAt,
  Value<String?> installmentGroupId,
  Value<int?> installmentNumber,
  Value<int?> installmentCount,
  Value<int?> recurrenceId,
});

final class $$EntriesTableReferences
    extends BaseReferences<_$AppDatabase, $EntriesTable, Entry> {
  $$EntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('entries__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<int>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AccountsTable _toAccountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('entries__to_account_id__accounts__id');

  $$AccountsTableProcessedTableManager? get toAccountId {
    final $_column = $_itemColumn<int>('to_account_id');
    if ($_column == null) return null;
    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_toAccountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EntriesTableFilterComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EntryType, EntryType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get competence => $composableBuilder(
    column: $table.competence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get installmentGroupId => $composableBuilder(
    column: $table.installmentGroupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get installmentNumber => $composableBuilder(
    column: $table.installmentNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get installmentCount => $composableBuilder(
    column: $table.installmentCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recurrenceId => $composableBuilder(
    column: $table.recurrenceId,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableFilterComposer get toAccountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toAccountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get competence => $composableBuilder(
    column: $table.competence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get installmentGroupId => $composableBuilder(
    column: $table.installmentGroupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get installmentNumber => $composableBuilder(
    column: $table.installmentNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get installmentCount => $composableBuilder(
    column: $table.installmentCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recurrenceId => $composableBuilder(
    column: $table.recurrenceId,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableOrderingComposer get toAccountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toAccountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EntryType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get competence => $composableBuilder(
    column: $table.competence,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get installmentGroupId => $composableBuilder(
    column: $table.installmentGroupId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get installmentNumber => $composableBuilder(
    column: $table.installmentNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get installmentCount => $composableBuilder(
    column: $table.installmentCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recurrenceId => $composableBuilder(
    column: $table.recurrenceId,
    builder: (column) => column,
  );

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableAnnotationComposer get toAccountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toAccountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntriesTable,
          Entry,
          $$EntriesTableFilterComposer,
          $$EntriesTableOrderingComposer,
          $$EntriesTableAnnotationComposer,
          $$EntriesTableCreateCompanionBuilder,
          $$EntriesTableUpdateCompanionBuilder,
          (Entry, $$EntriesTableReferences),
          Entry,
          PrefetchHooks Function({bool accountId, bool toAccountId})
        > {
  $$EntriesTableTableManager(_$AppDatabase db, $EntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> accountId = const Value.absent(),
                Value<int?> toAccountId = const Value.absent(),
                Value<EntryType> type = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> amountCents = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> competence = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> installmentGroupId = const Value.absent(),
                Value<int?> installmentNumber = const Value.absent(),
                Value<int?> installmentCount = const Value.absent(),
                Value<int?> recurrenceId = const Value.absent(),
              }) => EntriesCompanion(
                id: id,
                accountId: accountId,
                toAccountId: toAccountId,
                type: type,
                description: description,
                amountCents: amountCents,
                date: date,
                note: note,
                competence: competence,
                createdAt: createdAt,
                installmentGroupId: installmentGroupId,
                installmentNumber: installmentNumber,
                installmentCount: installmentCount,
                recurrenceId: recurrenceId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int accountId,
                Value<int?> toAccountId = const Value.absent(),
                required EntryType type,
                required String description,
                required int amountCents,
                required DateTime date,
                Value<String?> note = const Value.absent(),
                required int competence,
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> installmentGroupId = const Value.absent(),
                Value<int?> installmentNumber = const Value.absent(),
                Value<int?> installmentCount = const Value.absent(),
                Value<int?> recurrenceId = const Value.absent(),
              }) => EntriesCompanion.insert(
                id: id,
                accountId: accountId,
                toAccountId: toAccountId,
                type: type,
                description: description,
                amountCents: amountCents,
                date: date,
                note: note,
                competence: competence,
                createdAt: createdAt,
                installmentGroupId: installmentGroupId,
                installmentNumber: installmentNumber,
                installmentCount: installmentCount,
                recurrenceId: recurrenceId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntriesTable, Entry>(table),
                  $$EntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false, toAccountId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$EntriesTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$EntriesTableReferences
                            ._accountIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (toAccountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.toAccountId,
                        referencedTable: $$EntriesTableReferences
                            ._toAccountIdTable(db),
                        referencedColumn: $$EntriesTableReferences
                            ._toAccountIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntriesTable,
      Entry,
      $$EntriesTableFilterComposer,
      $$EntriesTableOrderingComposer,
      $$EntriesTableAnnotationComposer,
      $$EntriesTableCreateCompanionBuilder,
      $$EntriesTableUpdateCompanionBuilder,
      (Entry, $$EntriesTableReferences),
      Entry,
      PrefetchHooks Function({bool accountId, bool toAccountId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<int> monthStartDay,
      Value<int> themeMode,
      Value<double> textScale,
      Value<bool> highContrast,
      Value<DateTime?> lastBackupAt,
      Value<int> tourStep,
      Value<DateTime?> aiConsentAt,
      Value<int> aiConsentVersion,
      Value<String> aiConsentServices,
      Value<int> privacyNoticeVersion,
      Value<bool> eyeHintSeen,
      Value<bool> blockCapture,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<int> monthStartDay,
      Value<int> themeMode,
      Value<double> textScale,
      Value<bool> highContrast,
      Value<DateTime?> lastBackupAt,
      Value<int> tourStep,
      Value<DateTime?> aiConsentAt,
      Value<int> aiConsentVersion,
      Value<String> aiConsentServices,
      Value<int> privacyNoticeVersion,
      Value<bool> eyeHintSeen,
      Value<bool> blockCapture,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthStartDay => $composableBuilder(
    column: $table.monthStartDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get textScale => $composableBuilder(
    column: $table.textScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get highContrast => $composableBuilder(
    column: $table.highContrast,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastBackupAt => $composableBuilder(
    column: $table.lastBackupAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tourStep => $composableBuilder(
    column: $table.tourStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get aiConsentAt => $composableBuilder(
    column: $table.aiConsentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get aiConsentVersion => $composableBuilder(
    column: $table.aiConsentVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiConsentServices => $composableBuilder(
    column: $table.aiConsentServices,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get privacyNoticeVersion => $composableBuilder(
    column: $table.privacyNoticeVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get eyeHintSeen => $composableBuilder(
    column: $table.eyeHintSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get blockCapture => $composableBuilder(
    column: $table.blockCapture,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthStartDay => $composableBuilder(
    column: $table.monthStartDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get textScale => $composableBuilder(
    column: $table.textScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get highContrast => $composableBuilder(
    column: $table.highContrast,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastBackupAt => $composableBuilder(
    column: $table.lastBackupAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tourStep => $composableBuilder(
    column: $table.tourStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get aiConsentAt => $composableBuilder(
    column: $table.aiConsentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get aiConsentVersion => $composableBuilder(
    column: $table.aiConsentVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiConsentServices => $composableBuilder(
    column: $table.aiConsentServices,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get privacyNoticeVersion => $composableBuilder(
    column: $table.privacyNoticeVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get eyeHintSeen => $composableBuilder(
    column: $table.eyeHintSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get blockCapture => $composableBuilder(
    column: $table.blockCapture,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get monthStartDay => $composableBuilder(
    column: $table.monthStartDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<double> get textScale =>
      $composableBuilder(column: $table.textScale, builder: (column) => column);

  GeneratedColumn<bool> get highContrast => $composableBuilder(
    column: $table.highContrast,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastBackupAt => $composableBuilder(
    column: $table.lastBackupAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tourStep =>
      $composableBuilder(column: $table.tourStep, builder: (column) => column);

  GeneratedColumn<DateTime> get aiConsentAt => $composableBuilder(
    column: $table.aiConsentAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get aiConsentVersion => $composableBuilder(
    column: $table.aiConsentVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiConsentServices => $composableBuilder(
    column: $table.aiConsentServices,
    builder: (column) => column,
  );

  GeneratedColumn<int> get privacyNoticeVersion => $composableBuilder(
    column: $table.privacyNoticeVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get eyeHintSeen => $composableBuilder(
    column: $table.eyeHintSeen,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get blockCapture => $composableBuilder(
    column: $table.blockCapture,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingsRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingsRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingsRow>,
          ),
          AppSettingsRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> monthStartDay = const Value.absent(),
                Value<int> themeMode = const Value.absent(),
                Value<double> textScale = const Value.absent(),
                Value<bool> highContrast = const Value.absent(),
                Value<DateTime?> lastBackupAt = const Value.absent(),
                Value<int> tourStep = const Value.absent(),
                Value<DateTime?> aiConsentAt = const Value.absent(),
                Value<int> aiConsentVersion = const Value.absent(),
                Value<String> aiConsentServices = const Value.absent(),
                Value<int> privacyNoticeVersion = const Value.absent(),
                Value<bool> eyeHintSeen = const Value.absent(),
                Value<bool> blockCapture = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                monthStartDay: monthStartDay,
                themeMode: themeMode,
                textScale: textScale,
                highContrast: highContrast,
                lastBackupAt: lastBackupAt,
                tourStep: tourStep,
                aiConsentAt: aiConsentAt,
                aiConsentVersion: aiConsentVersion,
                aiConsentServices: aiConsentServices,
                privacyNoticeVersion: privacyNoticeVersion,
                eyeHintSeen: eyeHintSeen,
                blockCapture: blockCapture,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> monthStartDay = const Value.absent(),
                Value<int> themeMode = const Value.absent(),
                Value<double> textScale = const Value.absent(),
                Value<bool> highContrast = const Value.absent(),
                Value<DateTime?> lastBackupAt = const Value.absent(),
                Value<int> tourStep = const Value.absent(),
                Value<DateTime?> aiConsentAt = const Value.absent(),
                Value<int> aiConsentVersion = const Value.absent(),
                Value<String> aiConsentServices = const Value.absent(),
                Value<int> privacyNoticeVersion = const Value.absent(),
                Value<bool> eyeHintSeen = const Value.absent(),
                Value<bool> blockCapture = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                monthStartDay: monthStartDay,
                themeMode: themeMode,
                textScale: textScale,
                highContrast: highContrast,
                lastBackupAt: lastBackupAt,
                tourStep: tourStep,
                aiConsentAt: aiConsentAt,
                aiConsentVersion: aiConsentVersion,
                aiConsentServices: aiConsentServices,
                privacyNoticeVersion: privacyNoticeVersion,
                eyeHintSeen: eyeHintSeen,
                blockCapture: blockCapture,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTable,
                    AppSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingsRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingsRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingsRow>,
      ),
      AppSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$ImportBankMappingsTableCreateCompanionBuilder =
    ImportBankMappingsCompanion Function({
      required String rawKey,
      required int accountId,
      Value<int> rowid,
    });
typedef $$ImportBankMappingsTableUpdateCompanionBuilder =
    ImportBankMappingsCompanion Function({
      Value<String> rawKey,
      Value<int> accountId,
      Value<int> rowid,
    });

final class $$ImportBankMappingsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ImportBankMappingsTable,
          ImportBankMapping
        > {
  $$ImportBankMappingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('import_bank_mappings__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<int>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ImportBankMappingsTableFilterComposer
    extends Composer<_$AppDatabase, $ImportBankMappingsTable> {
  $$ImportBankMappingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get rawKey => $composableBuilder(
    column: $table.rawKey,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ImportBankMappingsTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportBankMappingsTable> {
  $$ImportBankMappingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get rawKey => $composableBuilder(
    column: $table.rawKey,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ImportBankMappingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportBankMappingsTable> {
  $$ImportBankMappingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get rawKey =>
      $composableBuilder(column: $table.rawKey, builder: (column) => column);

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ImportBankMappingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportBankMappingsTable,
          ImportBankMapping,
          $$ImportBankMappingsTableFilterComposer,
          $$ImportBankMappingsTableOrderingComposer,
          $$ImportBankMappingsTableAnnotationComposer,
          $$ImportBankMappingsTableCreateCompanionBuilder,
          $$ImportBankMappingsTableUpdateCompanionBuilder,
          (ImportBankMapping, $$ImportBankMappingsTableReferences),
          ImportBankMapping,
          PrefetchHooks Function({bool accountId})
        > {
  $$ImportBankMappingsTableTableManager(
    _$AppDatabase db,
    $ImportBankMappingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportBankMappingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportBankMappingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportBankMappingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> rawKey = const Value.absent(),
                Value<int> accountId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportBankMappingsCompanion(
                rawKey: rawKey,
                accountId: accountId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String rawKey,
                required int accountId,
                Value<int> rowid = const Value.absent(),
              }) => ImportBankMappingsCompanion.insert(
                rawKey: rawKey,
                accountId: accountId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImportBankMappingsTable, ImportBankMapping>(
                    table,
                  ),
                  $$ImportBankMappingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$ImportBankMappingsTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$ImportBankMappingsTableReferences
                            ._accountIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ImportBankMappingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportBankMappingsTable,
      ImportBankMapping,
      $$ImportBankMappingsTableFilterComposer,
      $$ImportBankMappingsTableOrderingComposer,
      $$ImportBankMappingsTableAnnotationComposer,
      $$ImportBankMappingsTableCreateCompanionBuilder,
      $$ImportBankMappingsTableUpdateCompanionBuilder,
      (ImportBankMapping, $$ImportBankMappingsTableReferences),
      ImportBankMapping,
      PrefetchHooks Function({bool accountId})
    >;
typedef $$RecurrencesTableCreateCompanionBuilder =
    RecurrencesCompanion Function({
      Value<int> id,
      required int accountId,
      required EntryType type,
      required String description,
      required int amountCents,
      required int dayOfMonth,
      required DateTime startDate,
      Value<DateTime?> endDate,
      Value<bool> active,
      Value<String?> note,
      Value<DateTime?> generatedThrough,
      Value<DateTime> createdAt,
    });
typedef $$RecurrencesTableUpdateCompanionBuilder =
    RecurrencesCompanion Function({
      Value<int> id,
      Value<int> accountId,
      Value<EntryType> type,
      Value<String> description,
      Value<int> amountCents,
      Value<int> dayOfMonth,
      Value<DateTime> startDate,
      Value<DateTime?> endDate,
      Value<bool> active,
      Value<String?> note,
      Value<DateTime?> generatedThrough,
      Value<DateTime> createdAt,
    });

final class $$RecurrencesTableReferences
    extends BaseReferences<_$AppDatabase, $RecurrencesTable, Recurrence> {
  $$RecurrencesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('recurrences__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<int>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecurrencesTableFilterComposer
    extends Composer<_$AppDatabase, $RecurrencesTable> {
  $$RecurrencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EntryType, EntryType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get generatedThrough => $composableBuilder(
    column: $table.generatedThrough,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecurrencesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecurrencesTable> {
  $$RecurrencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get generatedThrough => $composableBuilder(
    column: $table.generatedThrough,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecurrencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecurrencesTable> {
  $$RecurrencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EntryType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get generatedThrough => $composableBuilder(
    column: $table.generatedThrough,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecurrencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecurrencesTable,
          Recurrence,
          $$RecurrencesTableFilterComposer,
          $$RecurrencesTableOrderingComposer,
          $$RecurrencesTableAnnotationComposer,
          $$RecurrencesTableCreateCompanionBuilder,
          $$RecurrencesTableUpdateCompanionBuilder,
          (Recurrence, $$RecurrencesTableReferences),
          Recurrence,
          PrefetchHooks Function({bool accountId})
        > {
  $$RecurrencesTableTableManager(_$AppDatabase db, $RecurrencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurrencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecurrencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecurrencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> accountId = const Value.absent(),
                Value<EntryType> type = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> amountCents = const Value.absent(),
                Value<int> dayOfMonth = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime?> generatedThrough = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RecurrencesCompanion(
                id: id,
                accountId: accountId,
                type: type,
                description: description,
                amountCents: amountCents,
                dayOfMonth: dayOfMonth,
                startDate: startDate,
                endDate: endDate,
                active: active,
                note: note,
                generatedThrough: generatedThrough,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int accountId,
                required EntryType type,
                required String description,
                required int amountCents,
                required int dayOfMonth,
                required DateTime startDate,
                Value<DateTime?> endDate = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime?> generatedThrough = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RecurrencesCompanion.insert(
                id: id,
                accountId: accountId,
                type: type,
                description: description,
                amountCents: amountCents,
                dayOfMonth: dayOfMonth,
                startDate: startDate,
                endDate: endDate,
                active: active,
                note: note,
                generatedThrough: generatedThrough,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecurrencesTable, Recurrence>(table),
                  $$RecurrencesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$RecurrencesTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$RecurrencesTableReferences
                            ._accountIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RecurrencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecurrencesTable,
      Recurrence,
      $$RecurrencesTableFilterComposer,
      $$RecurrencesTableOrderingComposer,
      $$RecurrencesTableAnnotationComposer,
      $$RecurrencesTableCreateCompanionBuilder,
      $$RecurrencesTableUpdateCompanionBuilder,
      (Recurrence, $$RecurrencesTableReferences),
      Recurrence,
      PrefetchHooks Function({bool accountId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$EntriesTableTableManager get entries =>
      $$EntriesTableTableManager(_db, _db.entries);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$ImportBankMappingsTableTableManager get importBankMappings =>
      $$ImportBankMappingsTableTableManager(_db, _db.importBankMappings);
  $$RecurrencesTableTableManager get recurrences =>
      $$RecurrencesTableTableManager(_db, _db.recurrences);
}
