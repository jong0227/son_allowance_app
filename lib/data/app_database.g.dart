// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ChildrenTable extends Children with TableInfo<$ChildrenTable, Child> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChildrenTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stockAccountLabelMeta = const VerificationMeta(
    'stockAccountLabel',
  );
  @override
  late final GeneratedColumn<String> stockAccountLabel =
      GeneratedColumn<String>(
        'stock_account_label',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _avatarPathMeta = const VerificationMeta(
    'avatarPath',
  );
  @override
  late final GeneratedColumn<String> avatarPath = GeneratedColumn<String>(
    'avatar_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weeklyAllowanceDefaultMeta =
      const VerificationMeta('weeklyAllowanceDefault');
  @override
  late final GeneratedColumn<int> weeklyAllowanceDefault = GeneratedColumn<int>(
    'weekly_allowance_default',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _payDayOfWeekMeta = const VerificationMeta(
    'payDayOfWeek',
  );
  @override
  late final GeneratedColumn<int> payDayOfWeek = GeneratedColumn<int>(
    'pay_day_of_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _autoTransferThresholdMeta =
      const VerificationMeta('autoTransferThreshold');
  @override
  late final GeneratedColumn<int> autoTransferThreshold = GeneratedColumn<int>(
    'auto_transfer_threshold',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(100000),
  );
  static const VerificationMeta _bonusEnabledMeta = const VerificationMeta(
    'bonusEnabled',
  );
  @override
  late final GeneratedColumn<bool> bonusEnabled = GeneratedColumn<bool>(
    'bonus_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bonus_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _bonusDayOfWeekMeta = const VerificationMeta(
    'bonusDayOfWeek',
  );
  @override
  late final GeneratedColumn<int> bonusDayOfWeek = GeneratedColumn<int>(
    'bonus_day_of_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(4),
  );
  static const VerificationMeta _bonusThresholdMeta = const VerificationMeta(
    'bonusThreshold',
  );
  @override
  late final GeneratedColumn<int> bonusThreshold = GeneratedColumn<int>(
    'bonus_threshold',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1000),
  );
  static const VerificationMeta _bonusAmountMeta = const VerificationMeta(
    'bonusAmount',
  );
  @override
  late final GeneratedColumn<int> bonusAmount = GeneratedColumn<int>(
    'bonus_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(500),
  );
  static const VerificationMeta _interestEnabledMeta = const VerificationMeta(
    'interestEnabled',
  );
  @override
  late final GeneratedColumn<bool> interestEnabled = GeneratedColumn<bool>(
    'interest_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("interest_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _interestPercentMeta = const VerificationMeta(
    'interestPercent',
  );
  @override
  late final GeneratedColumn<double> interestPercent = GeneratedColumn<double>(
    'interest_percent',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _interestPeriodMeta = const VerificationMeta(
    'interestPeriod',
  );
  @override
  late final GeneratedColumn<int> interestPeriod = GeneratedColumn<int>(
    'interest_period',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _interestUseBankRateMeta =
      const VerificationMeta('interestUseBankRate');
  @override
  late final GeneratedColumn<bool> interestUseBankRate = GeneratedColumn<bool>(
    'interest_use_bank_rate',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("interest_use_bank_rate" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _interestMultiplierMeta =
      const VerificationMeta('interestMultiplier');
  @override
  late final GeneratedColumn<double> interestMultiplier =
      GeneratedColumn<double>(
        'interest_multiplier',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(1.0),
      );
  static const VerificationMeta _quizRewardMeta = const VerificationMeta(
    'quizReward',
  );
  @override
  late final GeneratedColumn<int> quizReward = GeneratedColumn<int>(
    'quiz_reward',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _investLimitPercentMeta =
      const VerificationMeta('investLimitPercent');
  @override
  late final GeneratedColumn<double> investLimitPercent =
      GeneratedColumn<double>(
        'invest_limit_percent',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(10.0),
      );
  static const VerificationMeta _heartEnabledMeta = const VerificationMeta(
    'heartEnabled',
  );
  @override
  late final GeneratedColumn<bool> heartEnabled = GeneratedColumn<bool>(
    'heart_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("heart_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    stockAccountLabel,
    avatarPath,
    weeklyAllowanceDefault,
    payDayOfWeek,
    autoTransferThreshold,
    bonusEnabled,
    bonusDayOfWeek,
    bonusThreshold,
    bonusAmount,
    interestEnabled,
    interestPercent,
    interestPeriod,
    interestUseBankRate,
    interestMultiplier,
    quizReward,
    investLimitPercent,
    heartEnabled,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'children';
  @override
  VerificationContext validateIntegrity(
    Insertable<Child> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('stock_account_label')) {
      context.handle(
        _stockAccountLabelMeta,
        stockAccountLabel.isAcceptableOrUnknown(
          data['stock_account_label']!,
          _stockAccountLabelMeta,
        ),
      );
    }
    if (data.containsKey('avatar_path')) {
      context.handle(
        _avatarPathMeta,
        avatarPath.isAcceptableOrUnknown(data['avatar_path']!, _avatarPathMeta),
      );
    }
    if (data.containsKey('weekly_allowance_default')) {
      context.handle(
        _weeklyAllowanceDefaultMeta,
        weeklyAllowanceDefault.isAcceptableOrUnknown(
          data['weekly_allowance_default']!,
          _weeklyAllowanceDefaultMeta,
        ),
      );
    }
    if (data.containsKey('pay_day_of_week')) {
      context.handle(
        _payDayOfWeekMeta,
        payDayOfWeek.isAcceptableOrUnknown(
          data['pay_day_of_week']!,
          _payDayOfWeekMeta,
        ),
      );
    }
    if (data.containsKey('auto_transfer_threshold')) {
      context.handle(
        _autoTransferThresholdMeta,
        autoTransferThreshold.isAcceptableOrUnknown(
          data['auto_transfer_threshold']!,
          _autoTransferThresholdMeta,
        ),
      );
    }
    if (data.containsKey('bonus_enabled')) {
      context.handle(
        _bonusEnabledMeta,
        bonusEnabled.isAcceptableOrUnknown(
          data['bonus_enabled']!,
          _bonusEnabledMeta,
        ),
      );
    }
    if (data.containsKey('bonus_day_of_week')) {
      context.handle(
        _bonusDayOfWeekMeta,
        bonusDayOfWeek.isAcceptableOrUnknown(
          data['bonus_day_of_week']!,
          _bonusDayOfWeekMeta,
        ),
      );
    }
    if (data.containsKey('bonus_threshold')) {
      context.handle(
        _bonusThresholdMeta,
        bonusThreshold.isAcceptableOrUnknown(
          data['bonus_threshold']!,
          _bonusThresholdMeta,
        ),
      );
    }
    if (data.containsKey('bonus_amount')) {
      context.handle(
        _bonusAmountMeta,
        bonusAmount.isAcceptableOrUnknown(
          data['bonus_amount']!,
          _bonusAmountMeta,
        ),
      );
    }
    if (data.containsKey('interest_enabled')) {
      context.handle(
        _interestEnabledMeta,
        interestEnabled.isAcceptableOrUnknown(
          data['interest_enabled']!,
          _interestEnabledMeta,
        ),
      );
    }
    if (data.containsKey('interest_percent')) {
      context.handle(
        _interestPercentMeta,
        interestPercent.isAcceptableOrUnknown(
          data['interest_percent']!,
          _interestPercentMeta,
        ),
      );
    }
    if (data.containsKey('interest_period')) {
      context.handle(
        _interestPeriodMeta,
        interestPeriod.isAcceptableOrUnknown(
          data['interest_period']!,
          _interestPeriodMeta,
        ),
      );
    }
    if (data.containsKey('interest_use_bank_rate')) {
      context.handle(
        _interestUseBankRateMeta,
        interestUseBankRate.isAcceptableOrUnknown(
          data['interest_use_bank_rate']!,
          _interestUseBankRateMeta,
        ),
      );
    }
    if (data.containsKey('interest_multiplier')) {
      context.handle(
        _interestMultiplierMeta,
        interestMultiplier.isAcceptableOrUnknown(
          data['interest_multiplier']!,
          _interestMultiplierMeta,
        ),
      );
    }
    if (data.containsKey('quiz_reward')) {
      context.handle(
        _quizRewardMeta,
        quizReward.isAcceptableOrUnknown(data['quiz_reward']!, _quizRewardMeta),
      );
    }
    if (data.containsKey('invest_limit_percent')) {
      context.handle(
        _investLimitPercentMeta,
        investLimitPercent.isAcceptableOrUnknown(
          data['invest_limit_percent']!,
          _investLimitPercentMeta,
        ),
      );
    }
    if (data.containsKey('heart_enabled')) {
      context.handle(
        _heartEnabledMeta,
        heartEnabled.isAcceptableOrUnknown(
          data['heart_enabled']!,
          _heartEnabledMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Child map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Child(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      stockAccountLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stock_account_label'],
      ),
      avatarPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_path'],
      ),
      weeklyAllowanceDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_allowance_default'],
      )!,
      payDayOfWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pay_day_of_week'],
      )!,
      autoTransferThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}auto_transfer_threshold'],
      )!,
      bonusEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}bonus_enabled'],
      )!,
      bonusDayOfWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bonus_day_of_week'],
      )!,
      bonusThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bonus_threshold'],
      )!,
      bonusAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bonus_amount'],
      )!,
      interestEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}interest_enabled'],
      )!,
      interestPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}interest_percent'],
      )!,
      interestPeriod: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interest_period'],
      )!,
      interestUseBankRate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}interest_use_bank_rate'],
      )!,
      interestMultiplier: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}interest_multiplier'],
      )!,
      quizReward: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quiz_reward'],
      )!,
      investLimitPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}invest_limit_percent'],
      )!,
      heartEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}heart_enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ChildrenTable createAlias(String alias) {
    return $ChildrenTable(attachedDatabase, alias);
  }
}

class Child extends DataClass implements Insertable<Child> {
  final String id;
  final String name;
  final String? stockAccountLabel;

  /// 프로필 사진 파일 경로 (기기 로컬. 동기화 시에는 전파하지 않음)
  final String? avatarPath;
  final int weeklyAllowanceDefault;
  final int payDayOfWeek;
  final int autoTransferThreshold;
  final bool bonusEnabled;
  final int bonusDayOfWeek;
  final int bonusThreshold;
  final int bonusAmount;
  final bool interestEnabled;
  final double interestPercent;
  final int interestPeriod;

  /// true면 이자율을 "실제 은행 예금금리 × 배수"로 계산한다(교육 목적: 진짜 금리와 연동).
  /// 은행 금리를 못 가져온 경우엔 interestPercent로 폴백.
  final bool interestUseBankRate;

  /// 은행 예금금리의 몇 배를 줄지. 기본 1배(은행 정기예금과 동일한 현실적 이자율).
  final double interestMultiplier;

  /// 경제왕 퀴즈 정답 1문제당 보상(원). 해설 보고 다시 맞히면 이 금액의 절반.
  final int quizReward;

  /// 모의 투자에 넣을 수 있는 저축 포인트 상한(총 저축의 %). 부모가 설정에서 조절.
  final double investLimitPercent;

  /// 하트(Heartcraft)를 쓰는지. 둘째는 크면 켠다. (v18)
  final bool heartEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Child({
    required this.id,
    required this.name,
    this.stockAccountLabel,
    this.avatarPath,
    required this.weeklyAllowanceDefault,
    required this.payDayOfWeek,
    required this.autoTransferThreshold,
    required this.bonusEnabled,
    required this.bonusDayOfWeek,
    required this.bonusThreshold,
    required this.bonusAmount,
    required this.interestEnabled,
    required this.interestPercent,
    required this.interestPeriod,
    required this.interestUseBankRate,
    required this.interestMultiplier,
    required this.quizReward,
    required this.investLimitPercent,
    required this.heartEnabled,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || stockAccountLabel != null) {
      map['stock_account_label'] = Variable<String>(stockAccountLabel);
    }
    if (!nullToAbsent || avatarPath != null) {
      map['avatar_path'] = Variable<String>(avatarPath);
    }
    map['weekly_allowance_default'] = Variable<int>(weeklyAllowanceDefault);
    map['pay_day_of_week'] = Variable<int>(payDayOfWeek);
    map['auto_transfer_threshold'] = Variable<int>(autoTransferThreshold);
    map['bonus_enabled'] = Variable<bool>(bonusEnabled);
    map['bonus_day_of_week'] = Variable<int>(bonusDayOfWeek);
    map['bonus_threshold'] = Variable<int>(bonusThreshold);
    map['bonus_amount'] = Variable<int>(bonusAmount);
    map['interest_enabled'] = Variable<bool>(interestEnabled);
    map['interest_percent'] = Variable<double>(interestPercent);
    map['interest_period'] = Variable<int>(interestPeriod);
    map['interest_use_bank_rate'] = Variable<bool>(interestUseBankRate);
    map['interest_multiplier'] = Variable<double>(interestMultiplier);
    map['quiz_reward'] = Variable<int>(quizReward);
    map['invest_limit_percent'] = Variable<double>(investLimitPercent);
    map['heart_enabled'] = Variable<bool>(heartEnabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  ChildrenCompanion toCompanion(bool nullToAbsent) {
    return ChildrenCompanion(
      id: Value(id),
      name: Value(name),
      stockAccountLabel: stockAccountLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(stockAccountLabel),
      avatarPath: avatarPath == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarPath),
      weeklyAllowanceDefault: Value(weeklyAllowanceDefault),
      payDayOfWeek: Value(payDayOfWeek),
      autoTransferThreshold: Value(autoTransferThreshold),
      bonusEnabled: Value(bonusEnabled),
      bonusDayOfWeek: Value(bonusDayOfWeek),
      bonusThreshold: Value(bonusThreshold),
      bonusAmount: Value(bonusAmount),
      interestEnabled: Value(interestEnabled),
      interestPercent: Value(interestPercent),
      interestPeriod: Value(interestPeriod),
      interestUseBankRate: Value(interestUseBankRate),
      interestMultiplier: Value(interestMultiplier),
      quizReward: Value(quizReward),
      investLimitPercent: Value(investLimitPercent),
      heartEnabled: Value(heartEnabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Child.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Child(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      stockAccountLabel: serializer.fromJson<String?>(
        json['stockAccountLabel'],
      ),
      avatarPath: serializer.fromJson<String?>(json['avatarPath']),
      weeklyAllowanceDefault: serializer.fromJson<int>(
        json['weeklyAllowanceDefault'],
      ),
      payDayOfWeek: serializer.fromJson<int>(json['payDayOfWeek']),
      autoTransferThreshold: serializer.fromJson<int>(
        json['autoTransferThreshold'],
      ),
      bonusEnabled: serializer.fromJson<bool>(json['bonusEnabled']),
      bonusDayOfWeek: serializer.fromJson<int>(json['bonusDayOfWeek']),
      bonusThreshold: serializer.fromJson<int>(json['bonusThreshold']),
      bonusAmount: serializer.fromJson<int>(json['bonusAmount']),
      interestEnabled: serializer.fromJson<bool>(json['interestEnabled']),
      interestPercent: serializer.fromJson<double>(json['interestPercent']),
      interestPeriod: serializer.fromJson<int>(json['interestPeriod']),
      interestUseBankRate: serializer.fromJson<bool>(
        json['interestUseBankRate'],
      ),
      interestMultiplier: serializer.fromJson<double>(
        json['interestMultiplier'],
      ),
      quizReward: serializer.fromJson<int>(json['quizReward']),
      investLimitPercent: serializer.fromJson<double>(
        json['investLimitPercent'],
      ),
      heartEnabled: serializer.fromJson<bool>(json['heartEnabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'stockAccountLabel': serializer.toJson<String?>(stockAccountLabel),
      'avatarPath': serializer.toJson<String?>(avatarPath),
      'weeklyAllowanceDefault': serializer.toJson<int>(weeklyAllowanceDefault),
      'payDayOfWeek': serializer.toJson<int>(payDayOfWeek),
      'autoTransferThreshold': serializer.toJson<int>(autoTransferThreshold),
      'bonusEnabled': serializer.toJson<bool>(bonusEnabled),
      'bonusDayOfWeek': serializer.toJson<int>(bonusDayOfWeek),
      'bonusThreshold': serializer.toJson<int>(bonusThreshold),
      'bonusAmount': serializer.toJson<int>(bonusAmount),
      'interestEnabled': serializer.toJson<bool>(interestEnabled),
      'interestPercent': serializer.toJson<double>(interestPercent),
      'interestPeriod': serializer.toJson<int>(interestPeriod),
      'interestUseBankRate': serializer.toJson<bool>(interestUseBankRate),
      'interestMultiplier': serializer.toJson<double>(interestMultiplier),
      'quizReward': serializer.toJson<int>(quizReward),
      'investLimitPercent': serializer.toJson<double>(investLimitPercent),
      'heartEnabled': serializer.toJson<bool>(heartEnabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Child copyWith({
    String? id,
    String? name,
    Value<String?> stockAccountLabel = const Value.absent(),
    Value<String?> avatarPath = const Value.absent(),
    int? weeklyAllowanceDefault,
    int? payDayOfWeek,
    int? autoTransferThreshold,
    bool? bonusEnabled,
    int? bonusDayOfWeek,
    int? bonusThreshold,
    int? bonusAmount,
    bool? interestEnabled,
    double? interestPercent,
    int? interestPeriod,
    bool? interestUseBankRate,
    double? interestMultiplier,
    int? quizReward,
    double? investLimitPercent,
    bool? heartEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Child(
    id: id ?? this.id,
    name: name ?? this.name,
    stockAccountLabel: stockAccountLabel.present
        ? stockAccountLabel.value
        : this.stockAccountLabel,
    avatarPath: avatarPath.present ? avatarPath.value : this.avatarPath,
    weeklyAllowanceDefault:
        weeklyAllowanceDefault ?? this.weeklyAllowanceDefault,
    payDayOfWeek: payDayOfWeek ?? this.payDayOfWeek,
    autoTransferThreshold: autoTransferThreshold ?? this.autoTransferThreshold,
    bonusEnabled: bonusEnabled ?? this.bonusEnabled,
    bonusDayOfWeek: bonusDayOfWeek ?? this.bonusDayOfWeek,
    bonusThreshold: bonusThreshold ?? this.bonusThreshold,
    bonusAmount: bonusAmount ?? this.bonusAmount,
    interestEnabled: interestEnabled ?? this.interestEnabled,
    interestPercent: interestPercent ?? this.interestPercent,
    interestPeriod: interestPeriod ?? this.interestPeriod,
    interestUseBankRate: interestUseBankRate ?? this.interestUseBankRate,
    interestMultiplier: interestMultiplier ?? this.interestMultiplier,
    quizReward: quizReward ?? this.quizReward,
    investLimitPercent: investLimitPercent ?? this.investLimitPercent,
    heartEnabled: heartEnabled ?? this.heartEnabled,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Child copyWithCompanion(ChildrenCompanion data) {
    return Child(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      stockAccountLabel: data.stockAccountLabel.present
          ? data.stockAccountLabel.value
          : this.stockAccountLabel,
      avatarPath: data.avatarPath.present
          ? data.avatarPath.value
          : this.avatarPath,
      weeklyAllowanceDefault: data.weeklyAllowanceDefault.present
          ? data.weeklyAllowanceDefault.value
          : this.weeklyAllowanceDefault,
      payDayOfWeek: data.payDayOfWeek.present
          ? data.payDayOfWeek.value
          : this.payDayOfWeek,
      autoTransferThreshold: data.autoTransferThreshold.present
          ? data.autoTransferThreshold.value
          : this.autoTransferThreshold,
      bonusEnabled: data.bonusEnabled.present
          ? data.bonusEnabled.value
          : this.bonusEnabled,
      bonusDayOfWeek: data.bonusDayOfWeek.present
          ? data.bonusDayOfWeek.value
          : this.bonusDayOfWeek,
      bonusThreshold: data.bonusThreshold.present
          ? data.bonusThreshold.value
          : this.bonusThreshold,
      bonusAmount: data.bonusAmount.present
          ? data.bonusAmount.value
          : this.bonusAmount,
      interestEnabled: data.interestEnabled.present
          ? data.interestEnabled.value
          : this.interestEnabled,
      interestPercent: data.interestPercent.present
          ? data.interestPercent.value
          : this.interestPercent,
      interestPeriod: data.interestPeriod.present
          ? data.interestPeriod.value
          : this.interestPeriod,
      interestUseBankRate: data.interestUseBankRate.present
          ? data.interestUseBankRate.value
          : this.interestUseBankRate,
      interestMultiplier: data.interestMultiplier.present
          ? data.interestMultiplier.value
          : this.interestMultiplier,
      quizReward: data.quizReward.present
          ? data.quizReward.value
          : this.quizReward,
      investLimitPercent: data.investLimitPercent.present
          ? data.investLimitPercent.value
          : this.investLimitPercent,
      heartEnabled: data.heartEnabled.present
          ? data.heartEnabled.value
          : this.heartEnabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Child(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('stockAccountLabel: $stockAccountLabel, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('weeklyAllowanceDefault: $weeklyAllowanceDefault, ')
          ..write('payDayOfWeek: $payDayOfWeek, ')
          ..write('autoTransferThreshold: $autoTransferThreshold, ')
          ..write('bonusEnabled: $bonusEnabled, ')
          ..write('bonusDayOfWeek: $bonusDayOfWeek, ')
          ..write('bonusThreshold: $bonusThreshold, ')
          ..write('bonusAmount: $bonusAmount, ')
          ..write('interestEnabled: $interestEnabled, ')
          ..write('interestPercent: $interestPercent, ')
          ..write('interestPeriod: $interestPeriod, ')
          ..write('interestUseBankRate: $interestUseBankRate, ')
          ..write('interestMultiplier: $interestMultiplier, ')
          ..write('quizReward: $quizReward, ')
          ..write('investLimitPercent: $investLimitPercent, ')
          ..write('heartEnabled: $heartEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    stockAccountLabel,
    avatarPath,
    weeklyAllowanceDefault,
    payDayOfWeek,
    autoTransferThreshold,
    bonusEnabled,
    bonusDayOfWeek,
    bonusThreshold,
    bonusAmount,
    interestEnabled,
    interestPercent,
    interestPeriod,
    interestUseBankRate,
    interestMultiplier,
    quizReward,
    investLimitPercent,
    heartEnabled,
    createdAt,
    updatedAt,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Child &&
          other.id == this.id &&
          other.name == this.name &&
          other.stockAccountLabel == this.stockAccountLabel &&
          other.avatarPath == this.avatarPath &&
          other.weeklyAllowanceDefault == this.weeklyAllowanceDefault &&
          other.payDayOfWeek == this.payDayOfWeek &&
          other.autoTransferThreshold == this.autoTransferThreshold &&
          other.bonusEnabled == this.bonusEnabled &&
          other.bonusDayOfWeek == this.bonusDayOfWeek &&
          other.bonusThreshold == this.bonusThreshold &&
          other.bonusAmount == this.bonusAmount &&
          other.interestEnabled == this.interestEnabled &&
          other.interestPercent == this.interestPercent &&
          other.interestPeriod == this.interestPeriod &&
          other.interestUseBankRate == this.interestUseBankRate &&
          other.interestMultiplier == this.interestMultiplier &&
          other.quizReward == this.quizReward &&
          other.investLimitPercent == this.investLimitPercent &&
          other.heartEnabled == this.heartEnabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class ChildrenCompanion extends UpdateCompanion<Child> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> stockAccountLabel;
  final Value<String?> avatarPath;
  final Value<int> weeklyAllowanceDefault;
  final Value<int> payDayOfWeek;
  final Value<int> autoTransferThreshold;
  final Value<bool> bonusEnabled;
  final Value<int> bonusDayOfWeek;
  final Value<int> bonusThreshold;
  final Value<int> bonusAmount;
  final Value<bool> interestEnabled;
  final Value<double> interestPercent;
  final Value<int> interestPeriod;
  final Value<bool> interestUseBankRate;
  final Value<double> interestMultiplier;
  final Value<int> quizReward;
  final Value<double> investLimitPercent;
  final Value<bool> heartEnabled;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const ChildrenCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.stockAccountLabel = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.weeklyAllowanceDefault = const Value.absent(),
    this.payDayOfWeek = const Value.absent(),
    this.autoTransferThreshold = const Value.absent(),
    this.bonusEnabled = const Value.absent(),
    this.bonusDayOfWeek = const Value.absent(),
    this.bonusThreshold = const Value.absent(),
    this.bonusAmount = const Value.absent(),
    this.interestEnabled = const Value.absent(),
    this.interestPercent = const Value.absent(),
    this.interestPeriod = const Value.absent(),
    this.interestUseBankRate = const Value.absent(),
    this.interestMultiplier = const Value.absent(),
    this.quizReward = const Value.absent(),
    this.investLimitPercent = const Value.absent(),
    this.heartEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChildrenCompanion.insert({
    required String id,
    required String name,
    this.stockAccountLabel = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.weeklyAllowanceDefault = const Value.absent(),
    this.payDayOfWeek = const Value.absent(),
    this.autoTransferThreshold = const Value.absent(),
    this.bonusEnabled = const Value.absent(),
    this.bonusDayOfWeek = const Value.absent(),
    this.bonusThreshold = const Value.absent(),
    this.bonusAmount = const Value.absent(),
    this.interestEnabled = const Value.absent(),
    this.interestPercent = const Value.absent(),
    this.interestPeriod = const Value.absent(),
    this.interestUseBankRate = const Value.absent(),
    this.interestMultiplier = const Value.absent(),
    this.quizReward = const Value.absent(),
    this.investLimitPercent = const Value.absent(),
    this.heartEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<Child> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? stockAccountLabel,
    Expression<String>? avatarPath,
    Expression<int>? weeklyAllowanceDefault,
    Expression<int>? payDayOfWeek,
    Expression<int>? autoTransferThreshold,
    Expression<bool>? bonusEnabled,
    Expression<int>? bonusDayOfWeek,
    Expression<int>? bonusThreshold,
    Expression<int>? bonusAmount,
    Expression<bool>? interestEnabled,
    Expression<double>? interestPercent,
    Expression<int>? interestPeriod,
    Expression<bool>? interestUseBankRate,
    Expression<double>? interestMultiplier,
    Expression<int>? quizReward,
    Expression<double>? investLimitPercent,
    Expression<bool>? heartEnabled,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (stockAccountLabel != null) 'stock_account_label': stockAccountLabel,
      if (avatarPath != null) 'avatar_path': avatarPath,
      if (weeklyAllowanceDefault != null)
        'weekly_allowance_default': weeklyAllowanceDefault,
      if (payDayOfWeek != null) 'pay_day_of_week': payDayOfWeek,
      if (autoTransferThreshold != null)
        'auto_transfer_threshold': autoTransferThreshold,
      if (bonusEnabled != null) 'bonus_enabled': bonusEnabled,
      if (bonusDayOfWeek != null) 'bonus_day_of_week': bonusDayOfWeek,
      if (bonusThreshold != null) 'bonus_threshold': bonusThreshold,
      if (bonusAmount != null) 'bonus_amount': bonusAmount,
      if (interestEnabled != null) 'interest_enabled': interestEnabled,
      if (interestPercent != null) 'interest_percent': interestPercent,
      if (interestPeriod != null) 'interest_period': interestPeriod,
      if (interestUseBankRate != null)
        'interest_use_bank_rate': interestUseBankRate,
      if (interestMultiplier != null) 'interest_multiplier': interestMultiplier,
      if (quizReward != null) 'quiz_reward': quizReward,
      if (investLimitPercent != null)
        'invest_limit_percent': investLimitPercent,
      if (heartEnabled != null) 'heart_enabled': heartEnabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChildrenCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? stockAccountLabel,
    Value<String?>? avatarPath,
    Value<int>? weeklyAllowanceDefault,
    Value<int>? payDayOfWeek,
    Value<int>? autoTransferThreshold,
    Value<bool>? bonusEnabled,
    Value<int>? bonusDayOfWeek,
    Value<int>? bonusThreshold,
    Value<int>? bonusAmount,
    Value<bool>? interestEnabled,
    Value<double>? interestPercent,
    Value<int>? interestPeriod,
    Value<bool>? interestUseBankRate,
    Value<double>? interestMultiplier,
    Value<int>? quizReward,
    Value<double>? investLimitPercent,
    Value<bool>? heartEnabled,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ChildrenCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      stockAccountLabel: stockAccountLabel ?? this.stockAccountLabel,
      avatarPath: avatarPath ?? this.avatarPath,
      weeklyAllowanceDefault:
          weeklyAllowanceDefault ?? this.weeklyAllowanceDefault,
      payDayOfWeek: payDayOfWeek ?? this.payDayOfWeek,
      autoTransferThreshold:
          autoTransferThreshold ?? this.autoTransferThreshold,
      bonusEnabled: bonusEnabled ?? this.bonusEnabled,
      bonusDayOfWeek: bonusDayOfWeek ?? this.bonusDayOfWeek,
      bonusThreshold: bonusThreshold ?? this.bonusThreshold,
      bonusAmount: bonusAmount ?? this.bonusAmount,
      interestEnabled: interestEnabled ?? this.interestEnabled,
      interestPercent: interestPercent ?? this.interestPercent,
      interestPeriod: interestPeriod ?? this.interestPeriod,
      interestUseBankRate: interestUseBankRate ?? this.interestUseBankRate,
      interestMultiplier: interestMultiplier ?? this.interestMultiplier,
      quizReward: quizReward ?? this.quizReward,
      investLimitPercent: investLimitPercent ?? this.investLimitPercent,
      heartEnabled: heartEnabled ?? this.heartEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (stockAccountLabel.present) {
      map['stock_account_label'] = Variable<String>(stockAccountLabel.value);
    }
    if (avatarPath.present) {
      map['avatar_path'] = Variable<String>(avatarPath.value);
    }
    if (weeklyAllowanceDefault.present) {
      map['weekly_allowance_default'] = Variable<int>(
        weeklyAllowanceDefault.value,
      );
    }
    if (payDayOfWeek.present) {
      map['pay_day_of_week'] = Variable<int>(payDayOfWeek.value);
    }
    if (autoTransferThreshold.present) {
      map['auto_transfer_threshold'] = Variable<int>(
        autoTransferThreshold.value,
      );
    }
    if (bonusEnabled.present) {
      map['bonus_enabled'] = Variable<bool>(bonusEnabled.value);
    }
    if (bonusDayOfWeek.present) {
      map['bonus_day_of_week'] = Variable<int>(bonusDayOfWeek.value);
    }
    if (bonusThreshold.present) {
      map['bonus_threshold'] = Variable<int>(bonusThreshold.value);
    }
    if (bonusAmount.present) {
      map['bonus_amount'] = Variable<int>(bonusAmount.value);
    }
    if (interestEnabled.present) {
      map['interest_enabled'] = Variable<bool>(interestEnabled.value);
    }
    if (interestPercent.present) {
      map['interest_percent'] = Variable<double>(interestPercent.value);
    }
    if (interestPeriod.present) {
      map['interest_period'] = Variable<int>(interestPeriod.value);
    }
    if (interestUseBankRate.present) {
      map['interest_use_bank_rate'] = Variable<bool>(interestUseBankRate.value);
    }
    if (interestMultiplier.present) {
      map['interest_multiplier'] = Variable<double>(interestMultiplier.value);
    }
    if (quizReward.present) {
      map['quiz_reward'] = Variable<int>(quizReward.value);
    }
    if (investLimitPercent.present) {
      map['invest_limit_percent'] = Variable<double>(investLimitPercent.value);
    }
    if (heartEnabled.present) {
      map['heart_enabled'] = Variable<bool>(heartEnabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChildrenCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('stockAccountLabel: $stockAccountLabel, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('weeklyAllowanceDefault: $weeklyAllowanceDefault, ')
          ..write('payDayOfWeek: $payDayOfWeek, ')
          ..write('autoTransferThreshold: $autoTransferThreshold, ')
          ..write('bonusEnabled: $bonusEnabled, ')
          ..write('bonusDayOfWeek: $bonusDayOfWeek, ')
          ..write('bonusThreshold: $bonusThreshold, ')
          ..write('bonusAmount: $bonusAmount, ')
          ..write('interestEnabled: $interestEnabled, ')
          ..write('interestPercent: $interestPercent, ')
          ..write('interestPeriod: $interestPeriod, ')
          ..write('interestUseBankRate: $interestUseBankRate, ')
          ..write('interestMultiplier: $interestMultiplier, ')
          ..write('quizReward: $quizReward, ')
          ..write('investLimitPercent: $investLimitPercent, ')
          ..write('heartEnabled: $heartEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AllowanceSchedulesTable extends AllowanceSchedules
    with TableInfo<$AllowanceSchedulesTable, AllowanceSchedule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AllowanceSchedulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledDateMeta = const VerificationMeta(
    'scheduledDate',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledDate =
      GeneratedColumn<DateTime>(
        'scheduled_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPaidMeta = const VerificationMeta('isPaid');
  @override
  late final GeneratedColumn<bool> isPaid = GeneratedColumn<bool>(
    'is_paid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_paid" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _paidDateMeta = const VerificationMeta(
    'paidDate',
  );
  @override
  late final GeneratedColumn<DateTime> paidDate = GeneratedColumn<DateTime>(
    'paid_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _editedByMeta = const VerificationMeta(
    'editedBy',
  );
  @override
  late final GeneratedColumn<String> editedBy = GeneratedColumn<String>(
    'edited_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    scheduledDate,
    amount,
    isPaid,
    paidDate,
    editedBy,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'allowance_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<AllowanceSchedule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('scheduled_date')) {
      context.handle(
        _scheduledDateMeta,
        scheduledDate.isAcceptableOrUnknown(
          data['scheduled_date']!,
          _scheduledDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledDateMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('is_paid')) {
      context.handle(
        _isPaidMeta,
        isPaid.isAcceptableOrUnknown(data['is_paid']!, _isPaidMeta),
      );
    }
    if (data.containsKey('paid_date')) {
      context.handle(
        _paidDateMeta,
        paidDate.isAcceptableOrUnknown(data['paid_date']!, _paidDateMeta),
      );
    }
    if (data.containsKey('edited_by')) {
      context.handle(
        _editedByMeta,
        editedBy.isAcceptableOrUnknown(data['edited_by']!, _editedByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AllowanceSchedule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AllowanceSchedule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      scheduledDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_date'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      isPaid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_paid'],
      )!,
      paidDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paid_date'],
      ),
      editedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_by'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $AllowanceSchedulesTable createAlias(String alias) {
    return $AllowanceSchedulesTable(attachedDatabase, alias);
  }
}

class AllowanceSchedule extends DataClass
    implements Insertable<AllowanceSchedule> {
  final String id;
  final String childId;
  final DateTime scheduledDate;
  final int amount;
  final bool isPaid;
  final DateTime? paidDate;
  final String editedBy;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const AllowanceSchedule({
    required this.id,
    required this.childId,
    required this.scheduledDate,
    required this.amount,
    required this.isPaid,
    this.paidDate,
    required this.editedBy,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['scheduled_date'] = Variable<DateTime>(scheduledDate);
    map['amount'] = Variable<int>(amount);
    map['is_paid'] = Variable<bool>(isPaid);
    if (!nullToAbsent || paidDate != null) {
      map['paid_date'] = Variable<DateTime>(paidDate);
    }
    map['edited_by'] = Variable<String>(editedBy);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  AllowanceSchedulesCompanion toCompanion(bool nullToAbsent) {
    return AllowanceSchedulesCompanion(
      id: Value(id),
      childId: Value(childId),
      scheduledDate: Value(scheduledDate),
      amount: Value(amount),
      isPaid: Value(isPaid),
      paidDate: paidDate == null && nullToAbsent
          ? const Value.absent()
          : Value(paidDate),
      editedBy: Value(editedBy),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory AllowanceSchedule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AllowanceSchedule(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      scheduledDate: serializer.fromJson<DateTime>(json['scheduledDate']),
      amount: serializer.fromJson<int>(json['amount']),
      isPaid: serializer.fromJson<bool>(json['isPaid']),
      paidDate: serializer.fromJson<DateTime?>(json['paidDate']),
      editedBy: serializer.fromJson<String>(json['editedBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'scheduledDate': serializer.toJson<DateTime>(scheduledDate),
      'amount': serializer.toJson<int>(amount),
      'isPaid': serializer.toJson<bool>(isPaid),
      'paidDate': serializer.toJson<DateTime?>(paidDate),
      'editedBy': serializer.toJson<String>(editedBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  AllowanceSchedule copyWith({
    String? id,
    String? childId,
    DateTime? scheduledDate,
    int? amount,
    bool? isPaid,
    Value<DateTime?> paidDate = const Value.absent(),
    String? editedBy,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => AllowanceSchedule(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    scheduledDate: scheduledDate ?? this.scheduledDate,
    amount: amount ?? this.amount,
    isPaid: isPaid ?? this.isPaid,
    paidDate: paidDate.present ? paidDate.value : this.paidDate,
    editedBy: editedBy ?? this.editedBy,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  AllowanceSchedule copyWithCompanion(AllowanceSchedulesCompanion data) {
    return AllowanceSchedule(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      scheduledDate: data.scheduledDate.present
          ? data.scheduledDate.value
          : this.scheduledDate,
      amount: data.amount.present ? data.amount.value : this.amount,
      isPaid: data.isPaid.present ? data.isPaid.value : this.isPaid,
      paidDate: data.paidDate.present ? data.paidDate.value : this.paidDate,
      editedBy: data.editedBy.present ? data.editedBy.value : this.editedBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AllowanceSchedule(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('scheduledDate: $scheduledDate, ')
          ..write('amount: $amount, ')
          ..write('isPaid: $isPaid, ')
          ..write('paidDate: $paidDate, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    scheduledDate,
    amount,
    isPaid,
    paidDate,
    editedBy,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AllowanceSchedule &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.scheduledDate == this.scheduledDate &&
          other.amount == this.amount &&
          other.isPaid == this.isPaid &&
          other.paidDate == this.paidDate &&
          other.editedBy == this.editedBy &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class AllowanceSchedulesCompanion extends UpdateCompanion<AllowanceSchedule> {
  final Value<String> id;
  final Value<String> childId;
  final Value<DateTime> scheduledDate;
  final Value<int> amount;
  final Value<bool> isPaid;
  final Value<DateTime?> paidDate;
  final Value<String> editedBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const AllowanceSchedulesCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.scheduledDate = const Value.absent(),
    this.amount = const Value.absent(),
    this.isPaid = const Value.absent(),
    this.paidDate = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AllowanceSchedulesCompanion.insert({
    required String id,
    required String childId,
    required DateTime scheduledDate,
    required int amount,
    this.isPaid = const Value.absent(),
    this.paidDate = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       scheduledDate = Value(scheduledDate),
       amount = Value(amount);
  static Insertable<AllowanceSchedule> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<DateTime>? scheduledDate,
    Expression<int>? amount,
    Expression<bool>? isPaid,
    Expression<DateTime>? paidDate,
    Expression<String>? editedBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (scheduledDate != null) 'scheduled_date': scheduledDate,
      if (amount != null) 'amount': amount,
      if (isPaid != null) 'is_paid': isPaid,
      if (paidDate != null) 'paid_date': paidDate,
      if (editedBy != null) 'edited_by': editedBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AllowanceSchedulesCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<DateTime>? scheduledDate,
    Value<int>? amount,
    Value<bool>? isPaid,
    Value<DateTime?>? paidDate,
    Value<String>? editedBy,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return AllowanceSchedulesCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      amount: amount ?? this.amount,
      isPaid: isPaid ?? this.isPaid,
      paidDate: paidDate ?? this.paidDate,
      editedBy: editedBy ?? this.editedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (scheduledDate.present) {
      map['scheduled_date'] = Variable<DateTime>(scheduledDate.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (isPaid.present) {
      map['is_paid'] = Variable<bool>(isPaid.value);
    }
    if (paidDate.present) {
      map['paid_date'] = Variable<DateTime>(paidDate.value);
    }
    if (editedBy.present) {
      map['edited_by'] = Variable<String>(editedBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AllowanceSchedulesCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('scheduledDate: $scheduledDate, ')
          ..write('amount: $amount, ')
          ..write('isPaid: $isPaid, ')
          ..write('paidDate: $paidDate, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionEntriesTable extends TransactionEntries
    with TableInfo<$TransactionEntriesTable, TransactionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _flowMeta = const VerificationMeta('flow');
  @override
  late final GeneratedColumn<String> flow = GeneratedColumn<String>(
    'flow',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  @override
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkedScheduleIdMeta = const VerificationMeta(
    'linkedScheduleId',
  );
  @override
  late final GeneratedColumn<String> linkedScheduleId = GeneratedColumn<String>(
    'linked_schedule_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _giverMeta = const VerificationMeta('giver');
  @override
  late final GeneratedColumn<String> giver = GeneratedColumn<String>(
    'giver',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _editedByMeta = const VerificationMeta(
    'editedBy',
  );
  @override
  late final GeneratedColumn<String> editedBy = GeneratedColumn<String>(
    'edited_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    date,
    flow,
    category,
    amount,
    memo,
    linkedScheduleId,
    giver,
    editedBy,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('flow')) {
      context.handle(
        _flowMeta,
        flow.isAcceptableOrUnknown(data['flow']!, _flowMeta),
      );
    } else if (isInserting) {
      context.missing(_flowMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    }
    if (data.containsKey('linked_schedule_id')) {
      context.handle(
        _linkedScheduleIdMeta,
        linkedScheduleId.isAcceptableOrUnknown(
          data['linked_schedule_id']!,
          _linkedScheduleIdMeta,
        ),
      );
    }
    if (data.containsKey('giver')) {
      context.handle(
        _giverMeta,
        giver.isAcceptableOrUnknown(data['giver']!, _giverMeta),
      );
    }
    if (data.containsKey('edited_by')) {
      context.handle(
        _editedByMeta,
        editedBy.isAcceptableOrUnknown(data['edited_by']!, _editedByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      flow: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flow'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      ),
      linkedScheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_schedule_id'],
      ),
      giver: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}giver'],
      ),
      editedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_by'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TransactionEntriesTable createAlias(String alias) {
    return $TransactionEntriesTable(attachedDatabase, alias);
  }
}

class TransactionEntry extends DataClass
    implements Insertable<TransactionEntry> {
  final String id;
  final String childId;
  final DateTime date;
  final String flow;
  final String category;
  final int amount;
  final String? memo;
  final String? linkedScheduleId;

  /// 특별 수입일 때 "누가 줬는지" (엄마/아빠/할머니 등). 정기용돈·지출에는 사용 안 함.
  final String? giver;
  final String editedBy;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const TransactionEntry({
    required this.id,
    required this.childId,
    required this.date,
    required this.flow,
    required this.category,
    required this.amount,
    this.memo,
    this.linkedScheduleId,
    this.giver,
    required this.editedBy,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['date'] = Variable<DateTime>(date);
    map['flow'] = Variable<String>(flow);
    map['category'] = Variable<String>(category);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    if (!nullToAbsent || linkedScheduleId != null) {
      map['linked_schedule_id'] = Variable<String>(linkedScheduleId);
    }
    if (!nullToAbsent || giver != null) {
      map['giver'] = Variable<String>(giver);
    }
    map['edited_by'] = Variable<String>(editedBy);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  TransactionEntriesCompanion toCompanion(bool nullToAbsent) {
    return TransactionEntriesCompanion(
      id: Value(id),
      childId: Value(childId),
      date: Value(date),
      flow: Value(flow),
      category: Value(category),
      amount: Value(amount),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
      linkedScheduleId: linkedScheduleId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedScheduleId),
      giver: giver == null && nullToAbsent
          ? const Value.absent()
          : Value(giver),
      editedBy: Value(editedBy),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory TransactionEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionEntry(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      date: serializer.fromJson<DateTime>(json['date']),
      flow: serializer.fromJson<String>(json['flow']),
      category: serializer.fromJson<String>(json['category']),
      amount: serializer.fromJson<int>(json['amount']),
      memo: serializer.fromJson<String?>(json['memo']),
      linkedScheduleId: serializer.fromJson<String?>(json['linkedScheduleId']),
      giver: serializer.fromJson<String?>(json['giver']),
      editedBy: serializer.fromJson<String>(json['editedBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'date': serializer.toJson<DateTime>(date),
      'flow': serializer.toJson<String>(flow),
      'category': serializer.toJson<String>(category),
      'amount': serializer.toJson<int>(amount),
      'memo': serializer.toJson<String?>(memo),
      'linkedScheduleId': serializer.toJson<String?>(linkedScheduleId),
      'giver': serializer.toJson<String?>(giver),
      'editedBy': serializer.toJson<String>(editedBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  TransactionEntry copyWith({
    String? id,
    String? childId,
    DateTime? date,
    String? flow,
    String? category,
    int? amount,
    Value<String?> memo = const Value.absent(),
    Value<String?> linkedScheduleId = const Value.absent(),
    Value<String?> giver = const Value.absent(),
    String? editedBy,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => TransactionEntry(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    date: date ?? this.date,
    flow: flow ?? this.flow,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    memo: memo.present ? memo.value : this.memo,
    linkedScheduleId: linkedScheduleId.present
        ? linkedScheduleId.value
        : this.linkedScheduleId,
    giver: giver.present ? giver.value : this.giver,
    editedBy: editedBy ?? this.editedBy,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  TransactionEntry copyWithCompanion(TransactionEntriesCompanion data) {
    return TransactionEntry(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      date: data.date.present ? data.date.value : this.date,
      flow: data.flow.present ? data.flow.value : this.flow,
      category: data.category.present ? data.category.value : this.category,
      amount: data.amount.present ? data.amount.value : this.amount,
      memo: data.memo.present ? data.memo.value : this.memo,
      linkedScheduleId: data.linkedScheduleId.present
          ? data.linkedScheduleId.value
          : this.linkedScheduleId,
      giver: data.giver.present ? data.giver.value : this.giver,
      editedBy: data.editedBy.present ? data.editedBy.value : this.editedBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionEntry(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('flow: $flow, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('memo: $memo, ')
          ..write('linkedScheduleId: $linkedScheduleId, ')
          ..write('giver: $giver, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    date,
    flow,
    category,
    amount,
    memo,
    linkedScheduleId,
    giver,
    editedBy,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionEntry &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.date == this.date &&
          other.flow == this.flow &&
          other.category == this.category &&
          other.amount == this.amount &&
          other.memo == this.memo &&
          other.linkedScheduleId == this.linkedScheduleId &&
          other.giver == this.giver &&
          other.editedBy == this.editedBy &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class TransactionEntriesCompanion extends UpdateCompanion<TransactionEntry> {
  final Value<String> id;
  final Value<String> childId;
  final Value<DateTime> date;
  final Value<String> flow;
  final Value<String> category;
  final Value<int> amount;
  final Value<String?> memo;
  final Value<String?> linkedScheduleId;
  final Value<String?> giver;
  final Value<String> editedBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const TransactionEntriesCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.date = const Value.absent(),
    this.flow = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.memo = const Value.absent(),
    this.linkedScheduleId = const Value.absent(),
    this.giver = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionEntriesCompanion.insert({
    required String id,
    required String childId,
    required DateTime date,
    required String flow,
    required String category,
    required int amount,
    this.memo = const Value.absent(),
    this.linkedScheduleId = const Value.absent(),
    this.giver = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       date = Value(date),
       flow = Value(flow),
       category = Value(category),
       amount = Value(amount);
  static Insertable<TransactionEntry> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<DateTime>? date,
    Expression<String>? flow,
    Expression<String>? category,
    Expression<int>? amount,
    Expression<String>? memo,
    Expression<String>? linkedScheduleId,
    Expression<String>? giver,
    Expression<String>? editedBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (date != null) 'date': date,
      if (flow != null) 'flow': flow,
      if (category != null) 'category': category,
      if (amount != null) 'amount': amount,
      if (memo != null) 'memo': memo,
      if (linkedScheduleId != null) 'linked_schedule_id': linkedScheduleId,
      if (giver != null) 'giver': giver,
      if (editedBy != null) 'edited_by': editedBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<DateTime>? date,
    Value<String>? flow,
    Value<String>? category,
    Value<int>? amount,
    Value<String?>? memo,
    Value<String?>? linkedScheduleId,
    Value<String?>? giver,
    Value<String>? editedBy,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return TransactionEntriesCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      date: date ?? this.date,
      flow: flow ?? this.flow,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      memo: memo ?? this.memo,
      linkedScheduleId: linkedScheduleId ?? this.linkedScheduleId,
      giver: giver ?? this.giver,
      editedBy: editedBy ?? this.editedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (flow.present) {
      map['flow'] = Variable<String>(flow.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (linkedScheduleId.present) {
      map['linked_schedule_id'] = Variable<String>(linkedScheduleId.value);
    }
    if (giver.present) {
      map['giver'] = Variable<String>(giver.value);
    }
    if (editedBy.present) {
      map['edited_by'] = Variable<String>(editedBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionEntriesCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('flow: $flow, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('memo: $memo, ')
          ..write('linkedScheduleId: $linkedScheduleId, ')
          ..write('giver: $giver, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockTransfersTable extends StockTransfers
    with TableInfo<$StockTransfersTable, StockTransfer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockTransfersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  @override
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tickerMeta = const VerificationMeta('ticker');
  @override
  late final GeneratedColumn<String> ticker = GeneratedColumn<String>(
    'ticker',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _companyNameMeta = const VerificationMeta(
    'companyName',
  );
  @override
  late final GeneratedColumn<String> companyName = GeneratedColumn<String>(
    'company_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sharesMeta = const VerificationMeta('shares');
  @override
  late final GeneratedColumn<double> shares = GeneratedColumn<double>(
    'shares',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _editedByMeta = const VerificationMeta(
    'editedBy',
  );
  @override
  late final GeneratedColumn<String> editedBy = GeneratedColumn<String>(
    'edited_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    date,
    amount,
    memo,
    ticker,
    companyName,
    shares,
    editedBy,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_transfers';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockTransfer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    }
    if (data.containsKey('ticker')) {
      context.handle(
        _tickerMeta,
        ticker.isAcceptableOrUnknown(data['ticker']!, _tickerMeta),
      );
    }
    if (data.containsKey('company_name')) {
      context.handle(
        _companyNameMeta,
        companyName.isAcceptableOrUnknown(
          data['company_name']!,
          _companyNameMeta,
        ),
      );
    }
    if (data.containsKey('shares')) {
      context.handle(
        _sharesMeta,
        shares.isAcceptableOrUnknown(data['shares']!, _sharesMeta),
      );
    }
    if (data.containsKey('edited_by')) {
      context.handle(
        _editedByMeta,
        editedBy.isAcceptableOrUnknown(data['edited_by']!, _editedByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockTransfer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockTransfer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      ),
      ticker: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ticker'],
      ),
      companyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company_name'],
      ),
      shares: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}shares'],
      ),
      editedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_by'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $StockTransfersTable createAlias(String alias) {
    return $StockTransfersTable(attachedDatabase, alias);
  }
}

class StockTransfer extends DataClass implements Insertable<StockTransfer> {
  final String id;
  final String childId;
  final DateTime date;
  final int amount;
  final String? memo;
  final String? ticker;
  final String? companyName;
  final double? shares;
  final String editedBy;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const StockTransfer({
    required this.id,
    required this.childId,
    required this.date,
    required this.amount,
    this.memo,
    this.ticker,
    this.companyName,
    this.shares,
    required this.editedBy,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['date'] = Variable<DateTime>(date);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    if (!nullToAbsent || ticker != null) {
      map['ticker'] = Variable<String>(ticker);
    }
    if (!nullToAbsent || companyName != null) {
      map['company_name'] = Variable<String>(companyName);
    }
    if (!nullToAbsent || shares != null) {
      map['shares'] = Variable<double>(shares);
    }
    map['edited_by'] = Variable<String>(editedBy);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  StockTransfersCompanion toCompanion(bool nullToAbsent) {
    return StockTransfersCompanion(
      id: Value(id),
      childId: Value(childId),
      date: Value(date),
      amount: Value(amount),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
      ticker: ticker == null && nullToAbsent
          ? const Value.absent()
          : Value(ticker),
      companyName: companyName == null && nullToAbsent
          ? const Value.absent()
          : Value(companyName),
      shares: shares == null && nullToAbsent
          ? const Value.absent()
          : Value(shares),
      editedBy: Value(editedBy),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory StockTransfer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockTransfer(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      date: serializer.fromJson<DateTime>(json['date']),
      amount: serializer.fromJson<int>(json['amount']),
      memo: serializer.fromJson<String?>(json['memo']),
      ticker: serializer.fromJson<String?>(json['ticker']),
      companyName: serializer.fromJson<String?>(json['companyName']),
      shares: serializer.fromJson<double?>(json['shares']),
      editedBy: serializer.fromJson<String>(json['editedBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'date': serializer.toJson<DateTime>(date),
      'amount': serializer.toJson<int>(amount),
      'memo': serializer.toJson<String?>(memo),
      'ticker': serializer.toJson<String?>(ticker),
      'companyName': serializer.toJson<String?>(companyName),
      'shares': serializer.toJson<double?>(shares),
      'editedBy': serializer.toJson<String>(editedBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  StockTransfer copyWith({
    String? id,
    String? childId,
    DateTime? date,
    int? amount,
    Value<String?> memo = const Value.absent(),
    Value<String?> ticker = const Value.absent(),
    Value<String?> companyName = const Value.absent(),
    Value<double?> shares = const Value.absent(),
    String? editedBy,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => StockTransfer(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    date: date ?? this.date,
    amount: amount ?? this.amount,
    memo: memo.present ? memo.value : this.memo,
    ticker: ticker.present ? ticker.value : this.ticker,
    companyName: companyName.present ? companyName.value : this.companyName,
    shares: shares.present ? shares.value : this.shares,
    editedBy: editedBy ?? this.editedBy,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  StockTransfer copyWithCompanion(StockTransfersCompanion data) {
    return StockTransfer(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      date: data.date.present ? data.date.value : this.date,
      amount: data.amount.present ? data.amount.value : this.amount,
      memo: data.memo.present ? data.memo.value : this.memo,
      ticker: data.ticker.present ? data.ticker.value : this.ticker,
      companyName: data.companyName.present
          ? data.companyName.value
          : this.companyName,
      shares: data.shares.present ? data.shares.value : this.shares,
      editedBy: data.editedBy.present ? data.editedBy.value : this.editedBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockTransfer(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('memo: $memo, ')
          ..write('ticker: $ticker, ')
          ..write('companyName: $companyName, ')
          ..write('shares: $shares, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    date,
    amount,
    memo,
    ticker,
    companyName,
    shares,
    editedBy,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockTransfer &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.date == this.date &&
          other.amount == this.amount &&
          other.memo == this.memo &&
          other.ticker == this.ticker &&
          other.companyName == this.companyName &&
          other.shares == this.shares &&
          other.editedBy == this.editedBy &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class StockTransfersCompanion extends UpdateCompanion<StockTransfer> {
  final Value<String> id;
  final Value<String> childId;
  final Value<DateTime> date;
  final Value<int> amount;
  final Value<String?> memo;
  final Value<String?> ticker;
  final Value<String?> companyName;
  final Value<double?> shares;
  final Value<String> editedBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const StockTransfersCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.date = const Value.absent(),
    this.amount = const Value.absent(),
    this.memo = const Value.absent(),
    this.ticker = const Value.absent(),
    this.companyName = const Value.absent(),
    this.shares = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockTransfersCompanion.insert({
    required String id,
    required String childId,
    required DateTime date,
    required int amount,
    this.memo = const Value.absent(),
    this.ticker = const Value.absent(),
    this.companyName = const Value.absent(),
    this.shares = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       date = Value(date),
       amount = Value(amount);
  static Insertable<StockTransfer> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<DateTime>? date,
    Expression<int>? amount,
    Expression<String>? memo,
    Expression<String>? ticker,
    Expression<String>? companyName,
    Expression<double>? shares,
    Expression<String>? editedBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (date != null) 'date': date,
      if (amount != null) 'amount': amount,
      if (memo != null) 'memo': memo,
      if (ticker != null) 'ticker': ticker,
      if (companyName != null) 'company_name': companyName,
      if (shares != null) 'shares': shares,
      if (editedBy != null) 'edited_by': editedBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockTransfersCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<DateTime>? date,
    Value<int>? amount,
    Value<String?>? memo,
    Value<String?>? ticker,
    Value<String?>? companyName,
    Value<double?>? shares,
    Value<String>? editedBy,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return StockTransfersCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      memo: memo ?? this.memo,
      ticker: ticker ?? this.ticker,
      companyName: companyName ?? this.companyName,
      shares: shares ?? this.shares,
      editedBy: editedBy ?? this.editedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (ticker.present) {
      map['ticker'] = Variable<String>(ticker.value);
    }
    if (companyName.present) {
      map['company_name'] = Variable<String>(companyName.value);
    }
    if (shares.present) {
      map['shares'] = Variable<double>(shares.value);
    }
    if (editedBy.present) {
      map['edited_by'] = Variable<String>(editedBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockTransfersCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('memo: $memo, ')
          ..write('ticker: $ticker, ')
          ..write('companyName: $companyName, ')
          ..write('shares: $shares, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChangeLogsTable extends ChangeLogs
    with TableInfo<$ChangeLogsTable, ChangeLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChangeLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editedByMeta = const VerificationMeta(
    'editedBy',
  );
  @override
  late final GeneratedColumn<String> editedBy = GeneratedColumn<String>(
    'edited_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changedAtMeta = const VerificationMeta(
    'changedAt',
  );
  @override
  late final GeneratedColumn<DateTime> changedAt = GeneratedColumn<DateTime>(
    'changed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityId,
    editedBy,
    changedAt,
    summary,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'change_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChangeLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('edited_by')) {
      context.handle(
        _editedByMeta,
        editedBy.isAcceptableOrUnknown(data['edited_by']!, _editedByMeta),
      );
    } else if (isInserting) {
      context.missing(_editedByMeta);
    }
    if (data.containsKey('changed_at')) {
      context.handle(
        _changedAtMeta,
        changedAt.isAcceptableOrUnknown(data['changed_at']!, _changedAtMeta),
      );
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChangeLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChangeLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      editedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_by'],
      )!,
      changedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}changed_at'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
    );
  }

  @override
  $ChangeLogsTable createAlias(String alias) {
    return $ChangeLogsTable(attachedDatabase, alias);
  }
}

class ChangeLog extends DataClass implements Insertable<ChangeLog> {
  final String id;
  final String entityType;
  final String entityId;
  final String editedBy;
  final DateTime changedAt;
  final String summary;
  const ChangeLog({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.editedBy,
    required this.changedAt,
    required this.summary,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['edited_by'] = Variable<String>(editedBy);
    map['changed_at'] = Variable<DateTime>(changedAt);
    map['summary'] = Variable<String>(summary);
    return map;
  }

  ChangeLogsCompanion toCompanion(bool nullToAbsent) {
    return ChangeLogsCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      editedBy: Value(editedBy),
      changedAt: Value(changedAt),
      summary: Value(summary),
    );
  }

  factory ChangeLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChangeLog(
      id: serializer.fromJson<String>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      editedBy: serializer.fromJson<String>(json['editedBy']),
      changedAt: serializer.fromJson<DateTime>(json['changedAt']),
      summary: serializer.fromJson<String>(json['summary']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'editedBy': serializer.toJson<String>(editedBy),
      'changedAt': serializer.toJson<DateTime>(changedAt),
      'summary': serializer.toJson<String>(summary),
    };
  }

  ChangeLog copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? editedBy,
    DateTime? changedAt,
    String? summary,
  }) => ChangeLog(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    editedBy: editedBy ?? this.editedBy,
    changedAt: changedAt ?? this.changedAt,
    summary: summary ?? this.summary,
  );
  ChangeLog copyWithCompanion(ChangeLogsCompanion data) {
    return ChangeLog(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      editedBy: data.editedBy.present ? data.editedBy.value : this.editedBy,
      changedAt: data.changedAt.present ? data.changedAt.value : this.changedAt,
      summary: data.summary.present ? data.summary.value : this.summary,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChangeLog(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('editedBy: $editedBy, ')
          ..write('changedAt: $changedAt, ')
          ..write('summary: $summary')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, entityType, entityId, editedBy, changedAt, summary);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChangeLog &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.editedBy == this.editedBy &&
          other.changedAt == this.changedAt &&
          other.summary == this.summary);
}

class ChangeLogsCompanion extends UpdateCompanion<ChangeLog> {
  final Value<String> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> editedBy;
  final Value<DateTime> changedAt;
  final Value<String> summary;
  final Value<int> rowid;
  const ChangeLogsCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.changedAt = const Value.absent(),
    this.summary = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChangeLogsCompanion.insert({
    required String id,
    required String entityType,
    required String entityId,
    required String editedBy,
    this.changedAt = const Value.absent(),
    required String summary,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entityType = Value(entityType),
       entityId = Value(entityId),
       editedBy = Value(editedBy),
       summary = Value(summary);
  static Insertable<ChangeLog> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? editedBy,
    Expression<DateTime>? changedAt,
    Expression<String>? summary,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (editedBy != null) 'edited_by': editedBy,
      if (changedAt != null) 'changed_at': changedAt,
      if (summary != null) 'summary': summary,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChangeLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? editedBy,
    Value<DateTime>? changedAt,
    Value<String>? summary,
    Value<int>? rowid,
  }) {
    return ChangeLogsCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      editedBy: editedBy ?? this.editedBy,
      changedAt: changedAt ?? this.changedAt,
      summary: summary ?? this.summary,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (editedBy.present) {
      map['edited_by'] = Variable<String>(editedBy.value);
    }
    if (changedAt.present) {
      map['changed_at'] = Variable<DateTime>(changedAt.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChangeLogsCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('editedBy: $editedBy, ')
          ..write('changedAt: $changedAt, ')
          ..write('summary: $summary, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalsTable extends Goals with TableInfo<$GoalsTable, Goal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetAmountMeta = const VerificationMeta(
    'targetAmount',
  );
  @override
  late final GeneratedColumn<int> targetAmount = GeneratedColumn<int>(
    'target_amount',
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
  static const VerificationMeta _achievedAtMeta = const VerificationMeta(
    'achievedAt',
  );
  @override
  late final GeneratedColumn<DateTime> achievedAt = GeneratedColumn<DateTime>(
    'achieved_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _editedByMeta = const VerificationMeta(
    'editedBy',
  );
  @override
  late final GeneratedColumn<String> editedBy = GeneratedColumn<String>(
    'edited_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    title,
    targetAmount,
    createdAt,
    achievedAt,
    editedBy,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Goal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('target_amount')) {
      context.handle(
        _targetAmountMeta,
        targetAmount.isAcceptableOrUnknown(
          data['target_amount']!,
          _targetAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetAmountMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('achieved_at')) {
      context.handle(
        _achievedAtMeta,
        achievedAt.isAcceptableOrUnknown(data['achieved_at']!, _achievedAtMeta),
      );
    }
    if (data.containsKey('edited_by')) {
      context.handle(
        _editedByMeta,
        editedBy.isAcceptableOrUnknown(data['edited_by']!, _editedByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Goal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Goal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      targetAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_amount'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      achievedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}achieved_at'],
      ),
      editedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_by'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }
}

class Goal extends DataClass implements Insertable<Goal> {
  final String id;
  final String childId;
  final String title;
  final int targetAmount;
  final DateTime createdAt;
  final DateTime? achievedAt;
  final String editedBy;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Goal({
    required this.id,
    required this.childId,
    required this.title,
    required this.targetAmount,
    required this.createdAt,
    this.achievedAt,
    required this.editedBy,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['title'] = Variable<String>(title);
    map['target_amount'] = Variable<int>(targetAmount);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || achievedAt != null) {
      map['achieved_at'] = Variable<DateTime>(achievedAt);
    }
    map['edited_by'] = Variable<String>(editedBy);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      childId: Value(childId),
      title: Value(title),
      targetAmount: Value(targetAmount),
      createdAt: Value(createdAt),
      achievedAt: achievedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(achievedAt),
      editedBy: Value(editedBy),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Goal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Goal(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      title: serializer.fromJson<String>(json['title']),
      targetAmount: serializer.fromJson<int>(json['targetAmount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      achievedAt: serializer.fromJson<DateTime?>(json['achievedAt']),
      editedBy: serializer.fromJson<String>(json['editedBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'title': serializer.toJson<String>(title),
      'targetAmount': serializer.toJson<int>(targetAmount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'achievedAt': serializer.toJson<DateTime?>(achievedAt),
      'editedBy': serializer.toJson<String>(editedBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Goal copyWith({
    String? id,
    String? childId,
    String? title,
    int? targetAmount,
    DateTime? createdAt,
    Value<DateTime?> achievedAt = const Value.absent(),
    String? editedBy,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Goal(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    title: title ?? this.title,
    targetAmount: targetAmount ?? this.targetAmount,
    createdAt: createdAt ?? this.createdAt,
    achievedAt: achievedAt.present ? achievedAt.value : this.achievedAt,
    editedBy: editedBy ?? this.editedBy,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Goal copyWithCompanion(GoalsCompanion data) {
    return Goal(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      title: data.title.present ? data.title.value : this.title,
      targetAmount: data.targetAmount.present
          ? data.targetAmount.value
          : this.targetAmount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      achievedAt: data.achievedAt.present
          ? data.achievedAt.value
          : this.achievedAt,
      editedBy: data.editedBy.present ? data.editedBy.value : this.editedBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Goal(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('title: $title, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('createdAt: $createdAt, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    title,
    targetAmount,
    createdAt,
    achievedAt,
    editedBy,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Goal &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.title == this.title &&
          other.targetAmount == this.targetAmount &&
          other.createdAt == this.createdAt &&
          other.achievedAt == this.achievedAt &&
          other.editedBy == this.editedBy &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class GoalsCompanion extends UpdateCompanion<Goal> {
  final Value<String> id;
  final Value<String> childId;
  final Value<String> title;
  final Value<int> targetAmount;
  final Value<DateTime> createdAt;
  final Value<DateTime?> achievedAt;
  final Value<String> editedBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.title = const Value.absent(),
    this.targetAmount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.achievedAt = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalsCompanion.insert({
    required String id,
    required String childId,
    required String title,
    required int targetAmount,
    this.createdAt = const Value.absent(),
    this.achievedAt = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       title = Value(title),
       targetAmount = Value(targetAmount);
  static Insertable<Goal> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<String>? title,
    Expression<int>? targetAmount,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? achievedAt,
    Expression<String>? editedBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (title != null) 'title': title,
      if (targetAmount != null) 'target_amount': targetAmount,
      if (createdAt != null) 'created_at': createdAt,
      if (achievedAt != null) 'achieved_at': achievedAt,
      if (editedBy != null) 'edited_by': editedBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalsCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<String>? title,
    Value<int>? targetAmount,
    Value<DateTime>? createdAt,
    Value<DateTime?>? achievedAt,
    Value<String>? editedBy,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return GoalsCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      createdAt: createdAt ?? this.createdAt,
      achievedAt: achievedAt ?? this.achievedAt,
      editedBy: editedBy ?? this.editedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (targetAmount.present) {
      map['target_amount'] = Variable<int>(targetAmount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (achievedAt.present) {
      map['achieved_at'] = Variable<DateTime>(achievedAt.value);
    }
    if (editedBy.present) {
      map['edited_by'] = Variable<String>(editedBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('title: $title, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('createdAt: $createdAt, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AllowanceRatesTable extends AllowanceRates
    with TableInfo<$AllowanceRatesTable, AllowanceRate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AllowanceRatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _changedAtMeta = const VerificationMeta(
    'changedAt',
  );
  @override
  late final GeneratedColumn<DateTime> changedAt = GeneratedColumn<DateTime>(
    'changed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _editedByMeta = const VerificationMeta(
    'editedBy',
  );
  @override
  late final GeneratedColumn<String> editedBy = GeneratedColumn<String>(
    'edited_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    amount,
    note,
    changedAt,
    editedBy,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'allowance_rates';
  @override
  VerificationContext validateIntegrity(
    Insertable<AllowanceRate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('changed_at')) {
      context.handle(
        _changedAtMeta,
        changedAt.isAcceptableOrUnknown(data['changed_at']!, _changedAtMeta),
      );
    }
    if (data.containsKey('edited_by')) {
      context.handle(
        _editedByMeta,
        editedBy.isAcceptableOrUnknown(data['edited_by']!, _editedByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AllowanceRate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AllowanceRate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      changedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}changed_at'],
      )!,
      editedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_by'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $AllowanceRatesTable createAlias(String alias) {
    return $AllowanceRatesTable(attachedDatabase, alias);
  }
}

class AllowanceRate extends DataClass implements Insertable<AllowanceRate> {
  final String id;
  final String childId;
  final int amount;
  final String? note;
  final DateTime changedAt;
  final String editedBy;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const AllowanceRate({
    required this.id,
    required this.childId,
    required this.amount,
    this.note,
    required this.changedAt,
    required this.editedBy,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['changed_at'] = Variable<DateTime>(changedAt);
    map['edited_by'] = Variable<String>(editedBy);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  AllowanceRatesCompanion toCompanion(bool nullToAbsent) {
    return AllowanceRatesCompanion(
      id: Value(id),
      childId: Value(childId),
      amount: Value(amount),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      changedAt: Value(changedAt),
      editedBy: Value(editedBy),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory AllowanceRate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AllowanceRate(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      amount: serializer.fromJson<int>(json['amount']),
      note: serializer.fromJson<String?>(json['note']),
      changedAt: serializer.fromJson<DateTime>(json['changedAt']),
      editedBy: serializer.fromJson<String>(json['editedBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'amount': serializer.toJson<int>(amount),
      'note': serializer.toJson<String?>(note),
      'changedAt': serializer.toJson<DateTime>(changedAt),
      'editedBy': serializer.toJson<String>(editedBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  AllowanceRate copyWith({
    String? id,
    String? childId,
    int? amount,
    Value<String?> note = const Value.absent(),
    DateTime? changedAt,
    String? editedBy,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => AllowanceRate(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    amount: amount ?? this.amount,
    note: note.present ? note.value : this.note,
    changedAt: changedAt ?? this.changedAt,
    editedBy: editedBy ?? this.editedBy,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  AllowanceRate copyWithCompanion(AllowanceRatesCompanion data) {
    return AllowanceRate(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      amount: data.amount.present ? data.amount.value : this.amount,
      note: data.note.present ? data.note.value : this.note,
      changedAt: data.changedAt.present ? data.changedAt.value : this.changedAt,
      editedBy: data.editedBy.present ? data.editedBy.value : this.editedBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AllowanceRate(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('changedAt: $changedAt, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    amount,
    note,
    changedAt,
    editedBy,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AllowanceRate &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.amount == this.amount &&
          other.note == this.note &&
          other.changedAt == this.changedAt &&
          other.editedBy == this.editedBy &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class AllowanceRatesCompanion extends UpdateCompanion<AllowanceRate> {
  final Value<String> id;
  final Value<String> childId;
  final Value<int> amount;
  final Value<String?> note;
  final Value<DateTime> changedAt;
  final Value<String> editedBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const AllowanceRatesCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.amount = const Value.absent(),
    this.note = const Value.absent(),
    this.changedAt = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AllowanceRatesCompanion.insert({
    required String id,
    required String childId,
    required int amount,
    this.note = const Value.absent(),
    this.changedAt = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       amount = Value(amount);
  static Insertable<AllowanceRate> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<int>? amount,
    Expression<String>? note,
    Expression<DateTime>? changedAt,
    Expression<String>? editedBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (amount != null) 'amount': amount,
      if (note != null) 'note': note,
      if (changedAt != null) 'changed_at': changedAt,
      if (editedBy != null) 'edited_by': editedBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AllowanceRatesCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<int>? amount,
    Value<String?>? note,
    Value<DateTime>? changedAt,
    Value<String>? editedBy,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return AllowanceRatesCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      changedAt: changedAt ?? this.changedAt,
      editedBy: editedBy ?? this.editedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (changedAt.present) {
      map['changed_at'] = Variable<DateTime>(changedAt.value);
    }
    if (editedBy.present) {
      map['edited_by'] = Variable<String>(editedBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AllowanceRatesCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('changedAt: $changedAt, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RequestsTable extends Requests with TableInfo<$RequestsTable, Request> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RequestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  @override
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _resolvedByMeta = const VerificationMeta(
    'resolvedBy',
  );
  @override
  late final GeneratedColumn<String> resolvedBy = GeneratedColumn<String>(
    'resolved_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resolvedAtMeta = const VerificationMeta(
    'resolvedAt',
  );
  @override
  late final GeneratedColumn<DateTime> resolvedAt = GeneratedColumn<DateTime>(
    'resolved_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _editedByMeta = const VerificationMeta(
    'editedBy',
  );
  @override
  late final GeneratedColumn<String> editedBy = GeneratedColumn<String>(
    'edited_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    type,
    title,
    amount,
    memo,
    status,
    createdBy,
    createdAt,
    resolvedBy,
    resolvedAt,
    editedBy,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'requests';
  @override
  VerificationContext validateIntegrity(
    Insertable<Request> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('resolved_by')) {
      context.handle(
        _resolvedByMeta,
        resolvedBy.isAcceptableOrUnknown(data['resolved_by']!, _resolvedByMeta),
      );
    }
    if (data.containsKey('resolved_at')) {
      context.handle(
        _resolvedAtMeta,
        resolvedAt.isAcceptableOrUnknown(data['resolved_at']!, _resolvedAtMeta),
      );
    }
    if (data.containsKey('edited_by')) {
      context.handle(
        _editedByMeta,
        editedBy.isAcceptableOrUnknown(data['edited_by']!, _editedByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Request map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Request(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      resolvedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolved_by'],
      ),
      resolvedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}resolved_at'],
      ),
      editedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_by'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $RequestsTable createAlias(String alias) {
    return $RequestsTable(attachedDatabase, alias);
  }
}

class Request extends DataClass implements Insertable<Request> {
  final String id;
  final String childId;
  final String type;
  final String? title;
  final int amount;
  final String? memo;
  final String status;
  final String createdBy;
  final DateTime createdAt;
  final String? resolvedBy;
  final DateTime? resolvedAt;
  final String editedBy;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Request({
    required this.id,
    required this.childId,
    required this.type,
    this.title,
    required this.amount,
    this.memo,
    required this.status,
    required this.createdBy,
    required this.createdAt,
    this.resolvedBy,
    this.resolvedAt,
    required this.editedBy,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    map['status'] = Variable<String>(status);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || resolvedBy != null) {
      map['resolved_by'] = Variable<String>(resolvedBy);
    }
    if (!nullToAbsent || resolvedAt != null) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt);
    }
    map['edited_by'] = Variable<String>(editedBy);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  RequestsCompanion toCompanion(bool nullToAbsent) {
    return RequestsCompanion(
      id: Value(id),
      childId: Value(childId),
      type: Value(type),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      amount: Value(amount),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
      status: Value(status),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      resolvedBy: resolvedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedBy),
      resolvedAt: resolvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedAt),
      editedBy: Value(editedBy),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Request.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Request(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String?>(json['title']),
      amount: serializer.fromJson<int>(json['amount']),
      memo: serializer.fromJson<String?>(json['memo']),
      status: serializer.fromJson<String>(json['status']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      resolvedBy: serializer.fromJson<String?>(json['resolvedBy']),
      resolvedAt: serializer.fromJson<DateTime?>(json['resolvedAt']),
      editedBy: serializer.fromJson<String>(json['editedBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String?>(title),
      'amount': serializer.toJson<int>(amount),
      'memo': serializer.toJson<String?>(memo),
      'status': serializer.toJson<String>(status),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'resolvedBy': serializer.toJson<String?>(resolvedBy),
      'resolvedAt': serializer.toJson<DateTime?>(resolvedAt),
      'editedBy': serializer.toJson<String>(editedBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Request copyWith({
    String? id,
    String? childId,
    String? type,
    Value<String?> title = const Value.absent(),
    int? amount,
    Value<String?> memo = const Value.absent(),
    String? status,
    String? createdBy,
    DateTime? createdAt,
    Value<String?> resolvedBy = const Value.absent(),
    Value<DateTime?> resolvedAt = const Value.absent(),
    String? editedBy,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Request(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    type: type ?? this.type,
    title: title.present ? title.value : this.title,
    amount: amount ?? this.amount,
    memo: memo.present ? memo.value : this.memo,
    status: status ?? this.status,
    createdBy: createdBy ?? this.createdBy,
    createdAt: createdAt ?? this.createdAt,
    resolvedBy: resolvedBy.present ? resolvedBy.value : this.resolvedBy,
    resolvedAt: resolvedAt.present ? resolvedAt.value : this.resolvedAt,
    editedBy: editedBy ?? this.editedBy,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Request copyWithCompanion(RequestsCompanion data) {
    return Request(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      amount: data.amount.present ? data.amount.value : this.amount,
      memo: data.memo.present ? data.memo.value : this.memo,
      status: data.status.present ? data.status.value : this.status,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      resolvedBy: data.resolvedBy.present
          ? data.resolvedBy.value
          : this.resolvedBy,
      resolvedAt: data.resolvedAt.present
          ? data.resolvedAt.value
          : this.resolvedAt,
      editedBy: data.editedBy.present ? data.editedBy.value : this.editedBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Request(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('memo: $memo, ')
          ..write('status: $status, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('resolvedBy: $resolvedBy, ')
          ..write('resolvedAt: $resolvedAt, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    type,
    title,
    amount,
    memo,
    status,
    createdBy,
    createdAt,
    resolvedBy,
    resolvedAt,
    editedBy,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Request &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.type == this.type &&
          other.title == this.title &&
          other.amount == this.amount &&
          other.memo == this.memo &&
          other.status == this.status &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.resolvedBy == this.resolvedBy &&
          other.resolvedAt == this.resolvedAt &&
          other.editedBy == this.editedBy &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class RequestsCompanion extends UpdateCompanion<Request> {
  final Value<String> id;
  final Value<String> childId;
  final Value<String> type;
  final Value<String?> title;
  final Value<int> amount;
  final Value<String?> memo;
  final Value<String> status;
  final Value<String> createdBy;
  final Value<DateTime> createdAt;
  final Value<String?> resolvedBy;
  final Value<DateTime?> resolvedAt;
  final Value<String> editedBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const RequestsCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.amount = const Value.absent(),
    this.memo = const Value.absent(),
    this.status = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.resolvedBy = const Value.absent(),
    this.resolvedAt = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RequestsCompanion.insert({
    required String id,
    required String childId,
    required String type,
    this.title = const Value.absent(),
    this.amount = const Value.absent(),
    this.memo = const Value.absent(),
    this.status = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.resolvedBy = const Value.absent(),
    this.resolvedAt = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       type = Value(type);
  static Insertable<Request> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<String>? type,
    Expression<String>? title,
    Expression<int>? amount,
    Expression<String>? memo,
    Expression<String>? status,
    Expression<String>? createdBy,
    Expression<DateTime>? createdAt,
    Expression<String>? resolvedBy,
    Expression<DateTime>? resolvedAt,
    Expression<String>? editedBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (amount != null) 'amount': amount,
      if (memo != null) 'memo': memo,
      if (status != null) 'status': status,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (resolvedBy != null) 'resolved_by': resolvedBy,
      if (resolvedAt != null) 'resolved_at': resolvedAt,
      if (editedBy != null) 'edited_by': editedBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RequestsCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<String>? type,
    Value<String?>? title,
    Value<int>? amount,
    Value<String?>? memo,
    Value<String>? status,
    Value<String>? createdBy,
    Value<DateTime>? createdAt,
    Value<String?>? resolvedBy,
    Value<DateTime?>? resolvedAt,
    Value<String>? editedBy,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return RequestsCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      type: type ?? this.type,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      memo: memo ?? this.memo,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      resolvedBy: resolvedBy ?? this.resolvedBy,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      editedBy: editedBy ?? this.editedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (resolvedBy.present) {
      map['resolved_by'] = Variable<String>(resolvedBy.value);
    }
    if (resolvedAt.present) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt.value);
    }
    if (editedBy.present) {
      map['edited_by'] = Variable<String>(editedBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RequestsCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('memo: $memo, ')
          ..write('status: $status, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('resolvedBy: $resolvedBy, ')
          ..write('resolvedAt: $resolvedAt, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TiersTable extends Tiers with TableInfo<$TiersTable, Tier> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TiersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thresholdMeta = const VerificationMeta(
    'threshold',
  );
  @override
  late final GeneratedColumn<int> threshold = GeneratedColumn<int>(
    'threshold',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rewardMeta = const VerificationMeta('reward');
  @override
  late final GeneratedColumn<String> reward = GeneratedColumn<String>(
    'reward',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    sortOrder,
    threshold,
    title,
    icon,
    reward,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tiers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tier> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('threshold')) {
      context.handle(
        _thresholdMeta,
        threshold.isAcceptableOrUnknown(data['threshold']!, _thresholdMeta),
      );
    } else if (isInserting) {
      context.missing(_thresholdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('reward')) {
      context.handle(
        _rewardMeta,
        reward.isAcceptableOrUnknown(data['reward']!, _rewardMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tier map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tier(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      threshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}threshold'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      reward: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reward'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TiersTable createAlias(String alias) {
    return $TiersTable(attachedDatabase, alias);
  }
}

class Tier extends DataClass implements Insertable<Tier> {
  final String id;
  final String kind;
  final int sortOrder;
  final int threshold;
  final String title;
  final String icon;
  final String? reward;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Tier({
    required this.id,
    required this.kind,
    required this.sortOrder,
    required this.threshold,
    required this.title,
    required this.icon,
    this.reward,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['sort_order'] = Variable<int>(sortOrder);
    map['threshold'] = Variable<int>(threshold);
    map['title'] = Variable<String>(title);
    map['icon'] = Variable<String>(icon);
    if (!nullToAbsent || reward != null) {
      map['reward'] = Variable<String>(reward);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  TiersCompanion toCompanion(bool nullToAbsent) {
    return TiersCompanion(
      id: Value(id),
      kind: Value(kind),
      sortOrder: Value(sortOrder),
      threshold: Value(threshold),
      title: Value(title),
      icon: Value(icon),
      reward: reward == null && nullToAbsent
          ? const Value.absent()
          : Value(reward),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Tier.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tier(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      threshold: serializer.fromJson<int>(json['threshold']),
      title: serializer.fromJson<String>(json['title']),
      icon: serializer.fromJson<String>(json['icon']),
      reward: serializer.fromJson<String?>(json['reward']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'threshold': serializer.toJson<int>(threshold),
      'title': serializer.toJson<String>(title),
      'icon': serializer.toJson<String>(icon),
      'reward': serializer.toJson<String?>(reward),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Tier copyWith({
    String? id,
    String? kind,
    int? sortOrder,
    int? threshold,
    String? title,
    String? icon,
    Value<String?> reward = const Value.absent(),
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Tier(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    sortOrder: sortOrder ?? this.sortOrder,
    threshold: threshold ?? this.threshold,
    title: title ?? this.title,
    icon: icon ?? this.icon,
    reward: reward.present ? reward.value : this.reward,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Tier copyWithCompanion(TiersCompanion data) {
    return Tier(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      threshold: data.threshold.present ? data.threshold.value : this.threshold,
      title: data.title.present ? data.title.value : this.title,
      icon: data.icon.present ? data.icon.value : this.icon,
      reward: data.reward.present ? data.reward.value : this.reward,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tier(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('threshold: $threshold, ')
          ..write('title: $title, ')
          ..write('icon: $icon, ')
          ..write('reward: $reward, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    sortOrder,
    threshold,
    title,
    icon,
    reward,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tier &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.sortOrder == this.sortOrder &&
          other.threshold == this.threshold &&
          other.title == this.title &&
          other.icon == this.icon &&
          other.reward == this.reward &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class TiersCompanion extends UpdateCompanion<Tier> {
  final Value<String> id;
  final Value<String> kind;
  final Value<int> sortOrder;
  final Value<int> threshold;
  final Value<String> title;
  final Value<String> icon;
  final Value<String?> reward;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const TiersCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.threshold = const Value.absent(),
    this.title = const Value.absent(),
    this.icon = const Value.absent(),
    this.reward = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TiersCompanion.insert({
    required String id,
    required String kind,
    required int sortOrder,
    required int threshold,
    required String title,
    required String icon,
    this.reward = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       sortOrder = Value(sortOrder),
       threshold = Value(threshold),
       title = Value(title),
       icon = Value(icon);
  static Insertable<Tier> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<int>? sortOrder,
    Expression<int>? threshold,
    Expression<String>? title,
    Expression<String>? icon,
    Expression<String>? reward,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (threshold != null) 'threshold': threshold,
      if (title != null) 'title': title,
      if (icon != null) 'icon': icon,
      if (reward != null) 'reward': reward,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TiersCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<int>? sortOrder,
    Value<int>? threshold,
    Value<String>? title,
    Value<String>? icon,
    Value<String?>? reward,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return TiersCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      sortOrder: sortOrder ?? this.sortOrder,
      threshold: threshold ?? this.threshold,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      reward: reward ?? this.reward,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (threshold.present) {
      map['threshold'] = Variable<int>(threshold.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (reward.present) {
      map['reward'] = Variable<String>(reward.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TiersCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('threshold: $threshold, ')
          ..write('title: $title, ')
          ..write('icon: $icon, ')
          ..write('reward: $reward, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PromisesTable extends Promises with TableInfo<$PromisesTable, Promise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PromisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bonusPercentMeta = const VerificationMeta(
    'bonusPercent',
  );
  @override
  late final GeneratedColumn<double> bonusPercent = GeneratedColumn<double>(
    'bonus_percent',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.3),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    title,
    bonusPercent,
    enabled,
    sortOrder,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'promises';
  @override
  VerificationContext validateIntegrity(
    Insertable<Promise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('bonus_percent')) {
      context.handle(
        _bonusPercentMeta,
        bonusPercent.isAcceptableOrUnknown(
          data['bonus_percent']!,
          _bonusPercentMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Promise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Promise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      bonusPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bonus_percent'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PromisesTable createAlias(String alias) {
    return $PromisesTable(attachedDatabase, alias);
  }
}

class Promise extends DataClass implements Insertable<Promise> {
  final String id;
  final String childId;
  final String title;
  final double bonusPercent;
  final bool enabled;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Promise({
    required this.id,
    required this.childId,
    required this.title,
    required this.bonusPercent,
    required this.enabled,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['title'] = Variable<String>(title);
    map['bonus_percent'] = Variable<double>(bonusPercent);
    map['enabled'] = Variable<bool>(enabled);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PromisesCompanion toCompanion(bool nullToAbsent) {
    return PromisesCompanion(
      id: Value(id),
      childId: Value(childId),
      title: Value(title),
      bonusPercent: Value(bonusPercent),
      enabled: Value(enabled),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Promise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Promise(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      title: serializer.fromJson<String>(json['title']),
      bonusPercent: serializer.fromJson<double>(json['bonusPercent']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'title': serializer.toJson<String>(title),
      'bonusPercent': serializer.toJson<double>(bonusPercent),
      'enabled': serializer.toJson<bool>(enabled),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Promise copyWith({
    String? id,
    String? childId,
    String? title,
    double? bonusPercent,
    bool? enabled,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Promise(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    title: title ?? this.title,
    bonusPercent: bonusPercent ?? this.bonusPercent,
    enabled: enabled ?? this.enabled,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Promise copyWithCompanion(PromisesCompanion data) {
    return Promise(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      title: data.title.present ? data.title.value : this.title,
      bonusPercent: data.bonusPercent.present
          ? data.bonusPercent.value
          : this.bonusPercent,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Promise(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('title: $title, ')
          ..write('bonusPercent: $bonusPercent, ')
          ..write('enabled: $enabled, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    title,
    bonusPercent,
    enabled,
    sortOrder,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Promise &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.title == this.title &&
          other.bonusPercent == this.bonusPercent &&
          other.enabled == this.enabled &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PromisesCompanion extends UpdateCompanion<Promise> {
  final Value<String> id;
  final Value<String> childId;
  final Value<String> title;
  final Value<double> bonusPercent;
  final Value<bool> enabled;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PromisesCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.title = const Value.absent(),
    this.bonusPercent = const Value.absent(),
    this.enabled = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PromisesCompanion.insert({
    required String id,
    required String childId,
    required String title,
    this.bonusPercent = const Value.absent(),
    this.enabled = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       title = Value(title);
  static Insertable<Promise> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<String>? title,
    Expression<double>? bonusPercent,
    Expression<bool>? enabled,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (title != null) 'title': title,
      if (bonusPercent != null) 'bonus_percent': bonusPercent,
      if (enabled != null) 'enabled': enabled,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PromisesCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<String>? title,
    Value<double>? bonusPercent,
    Value<bool>? enabled,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PromisesCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      title: title ?? this.title,
      bonusPercent: bonusPercent ?? this.bonusPercent,
      enabled: enabled ?? this.enabled,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (bonusPercent.present) {
      map['bonus_percent'] = Variable<double>(bonusPercent.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PromisesCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('title: $title, ')
          ..write('bonusPercent: $bonusPercent, ')
          ..write('enabled: $enabled, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PromiseCommentsTable extends PromiseComments
    with TableInfo<$PromiseCommentsTable, PromiseComment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PromiseCommentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _promiseIdMeta = const VerificationMeta(
    'promiseId',
  );
  @override
  late final GeneratedColumn<String> promiseId = GeneratedColumn<String>(
    'promise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('comment'),
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusEnabledMeta = const VerificationMeta(
    'statusEnabled',
  );
  @override
  late final GeneratedColumn<bool> statusEnabled = GeneratedColumn<bool>(
    'status_enabled',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("status_enabled" IN (0, 1))',
    ),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    promiseId,
    childId,
    author,
    kind,
    message,
    statusEnabled,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'promise_comments';
  @override
  VerificationContext validateIntegrity(
    Insertable<PromiseComment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('promise_id')) {
      context.handle(
        _promiseIdMeta,
        promiseId.isAcceptableOrUnknown(data['promise_id']!, _promiseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_promiseIdMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    }
    if (data.containsKey('status_enabled')) {
      context.handle(
        _statusEnabledMeta,
        statusEnabled.isAcceptableOrUnknown(
          data['status_enabled']!,
          _statusEnabledMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PromiseComment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PromiseComment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      promiseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}promise_id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      ),
      statusEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}status_enabled'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PromiseCommentsTable createAlias(String alias) {
    return $PromiseCommentsTable(attachedDatabase, alias);
  }
}

class PromiseComment extends DataClass implements Insertable<PromiseComment> {
  final String id;
  final String promiseId;
  final String childId;
  final String author;
  final String kind;
  final String? message;
  final bool? statusEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const PromiseComment({
    required this.id,
    required this.promiseId,
    required this.childId,
    required this.author,
    required this.kind,
    this.message,
    this.statusEnabled,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['promise_id'] = Variable<String>(promiseId);
    map['child_id'] = Variable<String>(childId);
    map['author'] = Variable<String>(author);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || message != null) {
      map['message'] = Variable<String>(message);
    }
    if (!nullToAbsent || statusEnabled != null) {
      map['status_enabled'] = Variable<bool>(statusEnabled);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PromiseCommentsCompanion toCompanion(bool nullToAbsent) {
    return PromiseCommentsCompanion(
      id: Value(id),
      promiseId: Value(promiseId),
      childId: Value(childId),
      author: Value(author),
      kind: Value(kind),
      message: message == null && nullToAbsent
          ? const Value.absent()
          : Value(message),
      statusEnabled: statusEnabled == null && nullToAbsent
          ? const Value.absent()
          : Value(statusEnabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PromiseComment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PromiseComment(
      id: serializer.fromJson<String>(json['id']),
      promiseId: serializer.fromJson<String>(json['promiseId']),
      childId: serializer.fromJson<String>(json['childId']),
      author: serializer.fromJson<String>(json['author']),
      kind: serializer.fromJson<String>(json['kind']),
      message: serializer.fromJson<String?>(json['message']),
      statusEnabled: serializer.fromJson<bool?>(json['statusEnabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'promiseId': serializer.toJson<String>(promiseId),
      'childId': serializer.toJson<String>(childId),
      'author': serializer.toJson<String>(author),
      'kind': serializer.toJson<String>(kind),
      'message': serializer.toJson<String?>(message),
      'statusEnabled': serializer.toJson<bool?>(statusEnabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  PromiseComment copyWith({
    String? id,
    String? promiseId,
    String? childId,
    String? author,
    String? kind,
    Value<String?> message = const Value.absent(),
    Value<bool?> statusEnabled = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => PromiseComment(
    id: id ?? this.id,
    promiseId: promiseId ?? this.promiseId,
    childId: childId ?? this.childId,
    author: author ?? this.author,
    kind: kind ?? this.kind,
    message: message.present ? message.value : this.message,
    statusEnabled: statusEnabled.present
        ? statusEnabled.value
        : this.statusEnabled,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  PromiseComment copyWithCompanion(PromiseCommentsCompanion data) {
    return PromiseComment(
      id: data.id.present ? data.id.value : this.id,
      promiseId: data.promiseId.present ? data.promiseId.value : this.promiseId,
      childId: data.childId.present ? data.childId.value : this.childId,
      author: data.author.present ? data.author.value : this.author,
      kind: data.kind.present ? data.kind.value : this.kind,
      message: data.message.present ? data.message.value : this.message,
      statusEnabled: data.statusEnabled.present
          ? data.statusEnabled.value
          : this.statusEnabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PromiseComment(')
          ..write('id: $id, ')
          ..write('promiseId: $promiseId, ')
          ..write('childId: $childId, ')
          ..write('author: $author, ')
          ..write('kind: $kind, ')
          ..write('message: $message, ')
          ..write('statusEnabled: $statusEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    promiseId,
    childId,
    author,
    kind,
    message,
    statusEnabled,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PromiseComment &&
          other.id == this.id &&
          other.promiseId == this.promiseId &&
          other.childId == this.childId &&
          other.author == this.author &&
          other.kind == this.kind &&
          other.message == this.message &&
          other.statusEnabled == this.statusEnabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PromiseCommentsCompanion extends UpdateCompanion<PromiseComment> {
  final Value<String> id;
  final Value<String> promiseId;
  final Value<String> childId;
  final Value<String> author;
  final Value<String> kind;
  final Value<String?> message;
  final Value<bool?> statusEnabled;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PromiseCommentsCompanion({
    this.id = const Value.absent(),
    this.promiseId = const Value.absent(),
    this.childId = const Value.absent(),
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.message = const Value.absent(),
    this.statusEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PromiseCommentsCompanion.insert({
    required String id,
    required String promiseId,
    required String childId,
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.message = const Value.absent(),
    this.statusEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       promiseId = Value(promiseId),
       childId = Value(childId);
  static Insertable<PromiseComment> custom({
    Expression<String>? id,
    Expression<String>? promiseId,
    Expression<String>? childId,
    Expression<String>? author,
    Expression<String>? kind,
    Expression<String>? message,
    Expression<bool>? statusEnabled,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (promiseId != null) 'promise_id': promiseId,
      if (childId != null) 'child_id': childId,
      if (author != null) 'author': author,
      if (kind != null) 'kind': kind,
      if (message != null) 'message': message,
      if (statusEnabled != null) 'status_enabled': statusEnabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PromiseCommentsCompanion copyWith({
    Value<String>? id,
    Value<String>? promiseId,
    Value<String>? childId,
    Value<String>? author,
    Value<String>? kind,
    Value<String?>? message,
    Value<bool?>? statusEnabled,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PromiseCommentsCompanion(
      id: id ?? this.id,
      promiseId: promiseId ?? this.promiseId,
      childId: childId ?? this.childId,
      author: author ?? this.author,
      kind: kind ?? this.kind,
      message: message ?? this.message,
      statusEnabled: statusEnabled ?? this.statusEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (promiseId.present) {
      map['promise_id'] = Variable<String>(promiseId.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (statusEnabled.present) {
      map['status_enabled'] = Variable<bool>(statusEnabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PromiseCommentsCompanion(')
          ..write('id: $id, ')
          ..write('promiseId: $promiseId, ')
          ..write('childId: $childId, ')
          ..write('author: $author, ')
          ..write('kind: $kind, ')
          ..write('message: $message, ')
          ..write('statusEnabled: $statusEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuizAttemptsTable extends QuizAttempts
    with TableInfo<$QuizAttemptsTable, QuizAttempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizAttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekStartMeta = const VerificationMeta(
    'weekStart',
  );
  @override
  late final GeneratedColumn<DateTime> weekStart = GeneratedColumn<DateTime>(
    'week_start',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstTryMeta = const VerificationMeta(
    'firstTry',
  );
  @override
  late final GeneratedColumn<bool> firstTry = GeneratedColumn<bool>(
    'first_try',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("first_try" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  @override
  late final GeneratedColumn<bool> correct = GeneratedColumn<bool>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("correct" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pickedIndexMeta = const VerificationMeta(
    'pickedIndex',
  );
  @override
  late final GeneratedColumn<int> pickedIndex = GeneratedColumn<int>(
    'picked_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rewardMeta = const VerificationMeta('reward');
  @override
  late final GeneratedColumn<int> reward = GeneratedColumn<int>(
    'reward',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _answeredAtMeta = const VerificationMeta(
    'answeredAt',
  );
  @override
  late final GeneratedColumn<DateTime> answeredAt = GeneratedColumn<DateTime>(
    'answered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    questionId,
    weekStart,
    firstTry,
    correct,
    pickedIndex,
    reward,
    answeredAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuizAttempt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('week_start')) {
      context.handle(
        _weekStartMeta,
        weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta),
      );
    } else if (isInserting) {
      context.missing(_weekStartMeta);
    }
    if (data.containsKey('first_try')) {
      context.handle(
        _firstTryMeta,
        firstTry.isAcceptableOrUnknown(data['first_try']!, _firstTryMeta),
      );
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    }
    if (data.containsKey('picked_index')) {
      context.handle(
        _pickedIndexMeta,
        pickedIndex.isAcceptableOrUnknown(
          data['picked_index']!,
          _pickedIndexMeta,
        ),
      );
    }
    if (data.containsKey('reward')) {
      context.handle(
        _rewardMeta,
        reward.isAcceptableOrUnknown(data['reward']!, _rewardMeta),
      );
    }
    if (data.containsKey('answered_at')) {
      context.handle(
        _answeredAtMeta,
        answeredAt.isAcceptableOrUnknown(data['answered_at']!, _answeredAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuizAttempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuizAttempt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      weekStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}week_start'],
      )!,
      firstTry: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}first_try'],
      )!,
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}correct'],
      )!,
      pickedIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}picked_index'],
      ),
      reward: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reward'],
      )!,
      answeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}answered_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $QuizAttemptsTable createAlias(String alias) {
    return $QuizAttemptsTable(attachedDatabase, alias);
  }
}

class QuizAttempt extends DataClass implements Insertable<QuizAttempt> {
  final String id;
  final String childId;
  final String questionId;

  /// 그 주의 월요일(주차 식별용).
  final DateTime weekStart;

  /// 첫 시도에 맞췄는지 (true면 전액, 해설 보고 재시도로 맞추면 false)
  final bool firstTry;
  final bool correct;

  /// 마지막으로 고른 보기 번호(기록 화면에서 "내가 뭘 골랐는지" 보여주려고 저장).
  final int? pickedIndex;
  final int reward;
  final DateTime answeredAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const QuizAttempt({
    required this.id,
    required this.childId,
    required this.questionId,
    required this.weekStart,
    required this.firstTry,
    required this.correct,
    this.pickedIndex,
    required this.reward,
    required this.answeredAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['question_id'] = Variable<String>(questionId);
    map['week_start'] = Variable<DateTime>(weekStart);
    map['first_try'] = Variable<bool>(firstTry);
    map['correct'] = Variable<bool>(correct);
    if (!nullToAbsent || pickedIndex != null) {
      map['picked_index'] = Variable<int>(pickedIndex);
    }
    map['reward'] = Variable<int>(reward);
    map['answered_at'] = Variable<DateTime>(answeredAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  QuizAttemptsCompanion toCompanion(bool nullToAbsent) {
    return QuizAttemptsCompanion(
      id: Value(id),
      childId: Value(childId),
      questionId: Value(questionId),
      weekStart: Value(weekStart),
      firstTry: Value(firstTry),
      correct: Value(correct),
      pickedIndex: pickedIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(pickedIndex),
      reward: Value(reward),
      answeredAt: Value(answeredAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory QuizAttempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuizAttempt(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      questionId: serializer.fromJson<String>(json['questionId']),
      weekStart: serializer.fromJson<DateTime>(json['weekStart']),
      firstTry: serializer.fromJson<bool>(json['firstTry']),
      correct: serializer.fromJson<bool>(json['correct']),
      pickedIndex: serializer.fromJson<int?>(json['pickedIndex']),
      reward: serializer.fromJson<int>(json['reward']),
      answeredAt: serializer.fromJson<DateTime>(json['answeredAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'questionId': serializer.toJson<String>(questionId),
      'weekStart': serializer.toJson<DateTime>(weekStart),
      'firstTry': serializer.toJson<bool>(firstTry),
      'correct': serializer.toJson<bool>(correct),
      'pickedIndex': serializer.toJson<int?>(pickedIndex),
      'reward': serializer.toJson<int>(reward),
      'answeredAt': serializer.toJson<DateTime>(answeredAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  QuizAttempt copyWith({
    String? id,
    String? childId,
    String? questionId,
    DateTime? weekStart,
    bool? firstTry,
    bool? correct,
    Value<int?> pickedIndex = const Value.absent(),
    int? reward,
    DateTime? answeredAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => QuizAttempt(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    questionId: questionId ?? this.questionId,
    weekStart: weekStart ?? this.weekStart,
    firstTry: firstTry ?? this.firstTry,
    correct: correct ?? this.correct,
    pickedIndex: pickedIndex.present ? pickedIndex.value : this.pickedIndex,
    reward: reward ?? this.reward,
    answeredAt: answeredAt ?? this.answeredAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  QuizAttempt copyWithCompanion(QuizAttemptsCompanion data) {
    return QuizAttempt(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      firstTry: data.firstTry.present ? data.firstTry.value : this.firstTry,
      correct: data.correct.present ? data.correct.value : this.correct,
      pickedIndex: data.pickedIndex.present
          ? data.pickedIndex.value
          : this.pickedIndex,
      reward: data.reward.present ? data.reward.value : this.reward,
      answeredAt: data.answeredAt.present
          ? data.answeredAt.value
          : this.answeredAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuizAttempt(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('questionId: $questionId, ')
          ..write('weekStart: $weekStart, ')
          ..write('firstTry: $firstTry, ')
          ..write('correct: $correct, ')
          ..write('pickedIndex: $pickedIndex, ')
          ..write('reward: $reward, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    questionId,
    weekStart,
    firstTry,
    correct,
    pickedIndex,
    reward,
    answeredAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuizAttempt &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.questionId == this.questionId &&
          other.weekStart == this.weekStart &&
          other.firstTry == this.firstTry &&
          other.correct == this.correct &&
          other.pickedIndex == this.pickedIndex &&
          other.reward == this.reward &&
          other.answeredAt == this.answeredAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class QuizAttemptsCompanion extends UpdateCompanion<QuizAttempt> {
  final Value<String> id;
  final Value<String> childId;
  final Value<String> questionId;
  final Value<DateTime> weekStart;
  final Value<bool> firstTry;
  final Value<bool> correct;
  final Value<int?> pickedIndex;
  final Value<int> reward;
  final Value<DateTime> answeredAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const QuizAttemptsCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.questionId = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.firstTry = const Value.absent(),
    this.correct = const Value.absent(),
    this.pickedIndex = const Value.absent(),
    this.reward = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuizAttemptsCompanion.insert({
    required String id,
    required String childId,
    required String questionId,
    required DateTime weekStart,
    this.firstTry = const Value.absent(),
    this.correct = const Value.absent(),
    this.pickedIndex = const Value.absent(),
    this.reward = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       questionId = Value(questionId),
       weekStart = Value(weekStart);
  static Insertable<QuizAttempt> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<String>? questionId,
    Expression<DateTime>? weekStart,
    Expression<bool>? firstTry,
    Expression<bool>? correct,
    Expression<int>? pickedIndex,
    Expression<int>? reward,
    Expression<DateTime>? answeredAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (questionId != null) 'question_id': questionId,
      if (weekStart != null) 'week_start': weekStart,
      if (firstTry != null) 'first_try': firstTry,
      if (correct != null) 'correct': correct,
      if (pickedIndex != null) 'picked_index': pickedIndex,
      if (reward != null) 'reward': reward,
      if (answeredAt != null) 'answered_at': answeredAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuizAttemptsCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<String>? questionId,
    Value<DateTime>? weekStart,
    Value<bool>? firstTry,
    Value<bool>? correct,
    Value<int?>? pickedIndex,
    Value<int>? reward,
    Value<DateTime>? answeredAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return QuizAttemptsCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      questionId: questionId ?? this.questionId,
      weekStart: weekStart ?? this.weekStart,
      firstTry: firstTry ?? this.firstTry,
      correct: correct ?? this.correct,
      pickedIndex: pickedIndex ?? this.pickedIndex,
      reward: reward ?? this.reward,
      answeredAt: answeredAt ?? this.answeredAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (weekStart.present) {
      map['week_start'] = Variable<DateTime>(weekStart.value);
    }
    if (firstTry.present) {
      map['first_try'] = Variable<bool>(firstTry.value);
    }
    if (correct.present) {
      map['correct'] = Variable<bool>(correct.value);
    }
    if (pickedIndex.present) {
      map['picked_index'] = Variable<int>(pickedIndex.value);
    }
    if (reward.present) {
      map['reward'] = Variable<int>(reward.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<DateTime>(answeredAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('questionId: $questionId, ')
          ..write('weekStart: $weekStart, ')
          ..write('firstTry: $firstTry, ')
          ..write('correct: $correct, ')
          ..write('pickedIndex: $pickedIndex, ')
          ..write('reward: $reward, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvestmentsTable extends Investments
    with TableInfo<$InvestmentsTable, Investment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _indexKeyMeta = const VerificationMeta(
    'indexKey',
  );
  @override
  late final GeneratedColumn<String> indexKey = GeneratedColumn<String>(
    'index_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
    'symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buyValueMeta = const VerificationMeta(
    'buyValue',
  );
  @override
  late final GeneratedColumn<double> buyValue = GeneratedColumn<double>(
    'buy_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buyAtMeta = const VerificationMeta('buyAt');
  @override
  late final GeneratedColumn<DateTime> buyAt = GeneratedColumn<DateTime>(
    'buy_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _soldAtMeta = const VerificationMeta('soldAt');
  @override
  late final GeneratedColumn<DateTime> soldAt = GeneratedColumn<DateTime>(
    'sold_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sellValueMeta = const VerificationMeta(
    'sellValue',
  );
  @override
  late final GeneratedColumn<double> sellValue = GeneratedColumn<double>(
    'sell_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _returnedMeta = const VerificationMeta(
    'returned',
  );
  @override
  late final GeneratedColumn<int> returned = GeneratedColumn<int>(
    'returned',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    indexKey,
    label,
    symbol,
    amount,
    buyValue,
    buyAt,
    soldAt,
    sellValue,
    returned,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Investment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('index_key')) {
      context.handle(
        _indexKeyMeta,
        indexKey.isAcceptableOrUnknown(data['index_key']!, _indexKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_indexKeyMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('symbol')) {
      context.handle(
        _symbolMeta,
        symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta),
      );
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('buy_value')) {
      context.handle(
        _buyValueMeta,
        buyValue.isAcceptableOrUnknown(data['buy_value']!, _buyValueMeta),
      );
    } else if (isInserting) {
      context.missing(_buyValueMeta);
    }
    if (data.containsKey('buy_at')) {
      context.handle(
        _buyAtMeta,
        buyAt.isAcceptableOrUnknown(data['buy_at']!, _buyAtMeta),
      );
    }
    if (data.containsKey('sold_at')) {
      context.handle(
        _soldAtMeta,
        soldAt.isAcceptableOrUnknown(data['sold_at']!, _soldAtMeta),
      );
    }
    if (data.containsKey('sell_value')) {
      context.handle(
        _sellValueMeta,
        sellValue.isAcceptableOrUnknown(data['sell_value']!, _sellValueMeta),
      );
    }
    if (data.containsKey('returned')) {
      context.handle(
        _returnedMeta,
        returned.isAcceptableOrUnknown(data['returned']!, _returnedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Investment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Investment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      indexKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}index_key'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      symbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symbol'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      buyValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}buy_value'],
      )!,
      buyAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}buy_at'],
      )!,
      soldAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sold_at'],
      ),
      sellValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sell_value'],
      ),
      returned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}returned'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $InvestmentsTable createAlias(String alias) {
    return $InvestmentsTable(attachedDatabase, alias);
  }
}

class Investment extends DataClass implements Insertable<Investment> {
  final String id;
  final String childId;
  final String indexKey;
  final String label;
  final String symbol;
  final int amount;
  final double buyValue;
  final DateTime buyAt;

  /// 판 시각. null이면 아직 보유 중.
  final DateTime? soldAt;
  final double? sellValue;
  final int? returned;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Investment({
    required this.id,
    required this.childId,
    required this.indexKey,
    required this.label,
    required this.symbol,
    required this.amount,
    required this.buyValue,
    required this.buyAt,
    this.soldAt,
    this.sellValue,
    this.returned,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['index_key'] = Variable<String>(indexKey);
    map['label'] = Variable<String>(label);
    map['symbol'] = Variable<String>(symbol);
    map['amount'] = Variable<int>(amount);
    map['buy_value'] = Variable<double>(buyValue);
    map['buy_at'] = Variable<DateTime>(buyAt);
    if (!nullToAbsent || soldAt != null) {
      map['sold_at'] = Variable<DateTime>(soldAt);
    }
    if (!nullToAbsent || sellValue != null) {
      map['sell_value'] = Variable<double>(sellValue);
    }
    if (!nullToAbsent || returned != null) {
      map['returned'] = Variable<int>(returned);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  InvestmentsCompanion toCompanion(bool nullToAbsent) {
    return InvestmentsCompanion(
      id: Value(id),
      childId: Value(childId),
      indexKey: Value(indexKey),
      label: Value(label),
      symbol: Value(symbol),
      amount: Value(amount),
      buyValue: Value(buyValue),
      buyAt: Value(buyAt),
      soldAt: soldAt == null && nullToAbsent
          ? const Value.absent()
          : Value(soldAt),
      sellValue: sellValue == null && nullToAbsent
          ? const Value.absent()
          : Value(sellValue),
      returned: returned == null && nullToAbsent
          ? const Value.absent()
          : Value(returned),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Investment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Investment(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      indexKey: serializer.fromJson<String>(json['indexKey']),
      label: serializer.fromJson<String>(json['label']),
      symbol: serializer.fromJson<String>(json['symbol']),
      amount: serializer.fromJson<int>(json['amount']),
      buyValue: serializer.fromJson<double>(json['buyValue']),
      buyAt: serializer.fromJson<DateTime>(json['buyAt']),
      soldAt: serializer.fromJson<DateTime?>(json['soldAt']),
      sellValue: serializer.fromJson<double?>(json['sellValue']),
      returned: serializer.fromJson<int?>(json['returned']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'indexKey': serializer.toJson<String>(indexKey),
      'label': serializer.toJson<String>(label),
      'symbol': serializer.toJson<String>(symbol),
      'amount': serializer.toJson<int>(amount),
      'buyValue': serializer.toJson<double>(buyValue),
      'buyAt': serializer.toJson<DateTime>(buyAt),
      'soldAt': serializer.toJson<DateTime?>(soldAt),
      'sellValue': serializer.toJson<double?>(sellValue),
      'returned': serializer.toJson<int?>(returned),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Investment copyWith({
    String? id,
    String? childId,
    String? indexKey,
    String? label,
    String? symbol,
    int? amount,
    double? buyValue,
    DateTime? buyAt,
    Value<DateTime?> soldAt = const Value.absent(),
    Value<double?> sellValue = const Value.absent(),
    Value<int?> returned = const Value.absent(),
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Investment(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    indexKey: indexKey ?? this.indexKey,
    label: label ?? this.label,
    symbol: symbol ?? this.symbol,
    amount: amount ?? this.amount,
    buyValue: buyValue ?? this.buyValue,
    buyAt: buyAt ?? this.buyAt,
    soldAt: soldAt.present ? soldAt.value : this.soldAt,
    sellValue: sellValue.present ? sellValue.value : this.sellValue,
    returned: returned.present ? returned.value : this.returned,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Investment copyWithCompanion(InvestmentsCompanion data) {
    return Investment(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      indexKey: data.indexKey.present ? data.indexKey.value : this.indexKey,
      label: data.label.present ? data.label.value : this.label,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      amount: data.amount.present ? data.amount.value : this.amount,
      buyValue: data.buyValue.present ? data.buyValue.value : this.buyValue,
      buyAt: data.buyAt.present ? data.buyAt.value : this.buyAt,
      soldAt: data.soldAt.present ? data.soldAt.value : this.soldAt,
      sellValue: data.sellValue.present ? data.sellValue.value : this.sellValue,
      returned: data.returned.present ? data.returned.value : this.returned,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Investment(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('indexKey: $indexKey, ')
          ..write('label: $label, ')
          ..write('symbol: $symbol, ')
          ..write('amount: $amount, ')
          ..write('buyValue: $buyValue, ')
          ..write('buyAt: $buyAt, ')
          ..write('soldAt: $soldAt, ')
          ..write('sellValue: $sellValue, ')
          ..write('returned: $returned, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    indexKey,
    label,
    symbol,
    amount,
    buyValue,
    buyAt,
    soldAt,
    sellValue,
    returned,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Investment &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.indexKey == this.indexKey &&
          other.label == this.label &&
          other.symbol == this.symbol &&
          other.amount == this.amount &&
          other.buyValue == this.buyValue &&
          other.buyAt == this.buyAt &&
          other.soldAt == this.soldAt &&
          other.sellValue == this.sellValue &&
          other.returned == this.returned &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class InvestmentsCompanion extends UpdateCompanion<Investment> {
  final Value<String> id;
  final Value<String> childId;
  final Value<String> indexKey;
  final Value<String> label;
  final Value<String> symbol;
  final Value<int> amount;
  final Value<double> buyValue;
  final Value<DateTime> buyAt;
  final Value<DateTime?> soldAt;
  final Value<double?> sellValue;
  final Value<int?> returned;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const InvestmentsCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.indexKey = const Value.absent(),
    this.label = const Value.absent(),
    this.symbol = const Value.absent(),
    this.amount = const Value.absent(),
    this.buyValue = const Value.absent(),
    this.buyAt = const Value.absent(),
    this.soldAt = const Value.absent(),
    this.sellValue = const Value.absent(),
    this.returned = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvestmentsCompanion.insert({
    required String id,
    required String childId,
    required String indexKey,
    required String label,
    required String symbol,
    required int amount,
    required double buyValue,
    this.buyAt = const Value.absent(),
    this.soldAt = const Value.absent(),
    this.sellValue = const Value.absent(),
    this.returned = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       indexKey = Value(indexKey),
       label = Value(label),
       symbol = Value(symbol),
       amount = Value(amount),
       buyValue = Value(buyValue);
  static Insertable<Investment> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<String>? indexKey,
    Expression<String>? label,
    Expression<String>? symbol,
    Expression<int>? amount,
    Expression<double>? buyValue,
    Expression<DateTime>? buyAt,
    Expression<DateTime>? soldAt,
    Expression<double>? sellValue,
    Expression<int>? returned,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (indexKey != null) 'index_key': indexKey,
      if (label != null) 'label': label,
      if (symbol != null) 'symbol': symbol,
      if (amount != null) 'amount': amount,
      if (buyValue != null) 'buy_value': buyValue,
      if (buyAt != null) 'buy_at': buyAt,
      if (soldAt != null) 'sold_at': soldAt,
      if (sellValue != null) 'sell_value': sellValue,
      if (returned != null) 'returned': returned,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvestmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<String>? indexKey,
    Value<String>? label,
    Value<String>? symbol,
    Value<int>? amount,
    Value<double>? buyValue,
    Value<DateTime>? buyAt,
    Value<DateTime?>? soldAt,
    Value<double?>? sellValue,
    Value<int?>? returned,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return InvestmentsCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      indexKey: indexKey ?? this.indexKey,
      label: label ?? this.label,
      symbol: symbol ?? this.symbol,
      amount: amount ?? this.amount,
      buyValue: buyValue ?? this.buyValue,
      buyAt: buyAt ?? this.buyAt,
      soldAt: soldAt ?? this.soldAt,
      sellValue: sellValue ?? this.sellValue,
      returned: returned ?? this.returned,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (indexKey.present) {
      map['index_key'] = Variable<String>(indexKey.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (buyValue.present) {
      map['buy_value'] = Variable<double>(buyValue.value);
    }
    if (buyAt.present) {
      map['buy_at'] = Variable<DateTime>(buyAt.value);
    }
    if (soldAt.present) {
      map['sold_at'] = Variable<DateTime>(soldAt.value);
    }
    if (sellValue.present) {
      map['sell_value'] = Variable<double>(sellValue.value);
    }
    if (returned.present) {
      map['returned'] = Variable<int>(returned.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentsCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('indexKey: $indexKey, ')
          ..write('label: $label, ')
          ..write('symbol: $symbol, ')
          ..write('amount: $amount, ')
          ..write('buyValue: $buyValue, ')
          ..write('buyAt: $buyAt, ')
          ..write('soldAt: $soldAt, ')
          ..write('sellValue: $sellValue, ')
          ..write('returned: $returned, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvestTradesTable extends InvestTrades
    with TableInfo<$InvestTradesTable, InvestTrade> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestTradesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _indexKeyMeta = const VerificationMeta(
    'indexKey',
  );
  @override
  late final GeneratedColumn<String> indexKey = GeneratedColumn<String>(
    'index_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
    'symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sharesMeta = const VerificationMeta('shares');
  @override
  late final GeneratedColumn<int> shares = GeneratedColumn<int>(
    'shares',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pricePerShareMeta = const VerificationMeta(
    'pricePerShare',
  );
  @override
  late final GeneratedColumn<int> pricePerShare = GeneratedColumn<int>(
    'price_per_share',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feeMeta = const VerificationMeta('fee');
  @override
  late final GeneratedColumn<int> fee = GeneratedColumn<int>(
    'fee',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _indexValueMeta = const VerificationMeta(
    'indexValue',
  );
  @override
  late final GeneratedColumn<double> indexValue = GeneratedColumn<double>(
    'index_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _tradedAtMeta = const VerificationMeta(
    'tradedAt',
  );
  @override
  late final GeneratedColumn<DateTime> tradedAt = GeneratedColumn<DateTime>(
    'traded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    indexKey,
    label,
    symbol,
    kind,
    shares,
    pricePerShare,
    fee,
    indexValue,
    tradedAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invest_trades';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvestTrade> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('index_key')) {
      context.handle(
        _indexKeyMeta,
        indexKey.isAcceptableOrUnknown(data['index_key']!, _indexKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_indexKeyMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('symbol')) {
      context.handle(
        _symbolMeta,
        symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta),
      );
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('shares')) {
      context.handle(
        _sharesMeta,
        shares.isAcceptableOrUnknown(data['shares']!, _sharesMeta),
      );
    } else if (isInserting) {
      context.missing(_sharesMeta);
    }
    if (data.containsKey('price_per_share')) {
      context.handle(
        _pricePerShareMeta,
        pricePerShare.isAcceptableOrUnknown(
          data['price_per_share']!,
          _pricePerShareMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pricePerShareMeta);
    }
    if (data.containsKey('fee')) {
      context.handle(
        _feeMeta,
        fee.isAcceptableOrUnknown(data['fee']!, _feeMeta),
      );
    }
    if (data.containsKey('index_value')) {
      context.handle(
        _indexValueMeta,
        indexValue.isAcceptableOrUnknown(data['index_value']!, _indexValueMeta),
      );
    }
    if (data.containsKey('traded_at')) {
      context.handle(
        _tradedAtMeta,
        tradedAt.isAcceptableOrUnknown(data['traded_at']!, _tradedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InvestTrade map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvestTrade(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      indexKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}index_key'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      symbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symbol'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      shares: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shares'],
      )!,
      pricePerShare: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_per_share'],
      )!,
      fee: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fee'],
      )!,
      indexValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}index_value'],
      )!,
      tradedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}traded_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $InvestTradesTable createAlias(String alias) {
    return $InvestTradesTable(attachedDatabase, alias);
  }
}

class InvestTrade extends DataClass implements Insertable<InvestTrade> {
  final String id;
  final String childId;
  final String indexKey;
  final String label;
  final String symbol;
  final String kind;
  final int shares;
  final int pricePerShare;
  final int fee;

  /// 체결 당시 지수값. 계산엔 안 쓰고 기록·표시용.
  final double indexValue;
  final DateTime tradedAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const InvestTrade({
    required this.id,
    required this.childId,
    required this.indexKey,
    required this.label,
    required this.symbol,
    required this.kind,
    required this.shares,
    required this.pricePerShare,
    required this.fee,
    required this.indexValue,
    required this.tradedAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['index_key'] = Variable<String>(indexKey);
    map['label'] = Variable<String>(label);
    map['symbol'] = Variable<String>(symbol);
    map['kind'] = Variable<String>(kind);
    map['shares'] = Variable<int>(shares);
    map['price_per_share'] = Variable<int>(pricePerShare);
    map['fee'] = Variable<int>(fee);
    map['index_value'] = Variable<double>(indexValue);
    map['traded_at'] = Variable<DateTime>(tradedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  InvestTradesCompanion toCompanion(bool nullToAbsent) {
    return InvestTradesCompanion(
      id: Value(id),
      childId: Value(childId),
      indexKey: Value(indexKey),
      label: Value(label),
      symbol: Value(symbol),
      kind: Value(kind),
      shares: Value(shares),
      pricePerShare: Value(pricePerShare),
      fee: Value(fee),
      indexValue: Value(indexValue),
      tradedAt: Value(tradedAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory InvestTrade.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvestTrade(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      indexKey: serializer.fromJson<String>(json['indexKey']),
      label: serializer.fromJson<String>(json['label']),
      symbol: serializer.fromJson<String>(json['symbol']),
      kind: serializer.fromJson<String>(json['kind']),
      shares: serializer.fromJson<int>(json['shares']),
      pricePerShare: serializer.fromJson<int>(json['pricePerShare']),
      fee: serializer.fromJson<int>(json['fee']),
      indexValue: serializer.fromJson<double>(json['indexValue']),
      tradedAt: serializer.fromJson<DateTime>(json['tradedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'indexKey': serializer.toJson<String>(indexKey),
      'label': serializer.toJson<String>(label),
      'symbol': serializer.toJson<String>(symbol),
      'kind': serializer.toJson<String>(kind),
      'shares': serializer.toJson<int>(shares),
      'pricePerShare': serializer.toJson<int>(pricePerShare),
      'fee': serializer.toJson<int>(fee),
      'indexValue': serializer.toJson<double>(indexValue),
      'tradedAt': serializer.toJson<DateTime>(tradedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  InvestTrade copyWith({
    String? id,
    String? childId,
    String? indexKey,
    String? label,
    String? symbol,
    String? kind,
    int? shares,
    int? pricePerShare,
    int? fee,
    double? indexValue,
    DateTime? tradedAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => InvestTrade(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    indexKey: indexKey ?? this.indexKey,
    label: label ?? this.label,
    symbol: symbol ?? this.symbol,
    kind: kind ?? this.kind,
    shares: shares ?? this.shares,
    pricePerShare: pricePerShare ?? this.pricePerShare,
    fee: fee ?? this.fee,
    indexValue: indexValue ?? this.indexValue,
    tradedAt: tradedAt ?? this.tradedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  InvestTrade copyWithCompanion(InvestTradesCompanion data) {
    return InvestTrade(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      indexKey: data.indexKey.present ? data.indexKey.value : this.indexKey,
      label: data.label.present ? data.label.value : this.label,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      kind: data.kind.present ? data.kind.value : this.kind,
      shares: data.shares.present ? data.shares.value : this.shares,
      pricePerShare: data.pricePerShare.present
          ? data.pricePerShare.value
          : this.pricePerShare,
      fee: data.fee.present ? data.fee.value : this.fee,
      indexValue: data.indexValue.present
          ? data.indexValue.value
          : this.indexValue,
      tradedAt: data.tradedAt.present ? data.tradedAt.value : this.tradedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvestTrade(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('indexKey: $indexKey, ')
          ..write('label: $label, ')
          ..write('symbol: $symbol, ')
          ..write('kind: $kind, ')
          ..write('shares: $shares, ')
          ..write('pricePerShare: $pricePerShare, ')
          ..write('fee: $fee, ')
          ..write('indexValue: $indexValue, ')
          ..write('tradedAt: $tradedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    indexKey,
    label,
    symbol,
    kind,
    shares,
    pricePerShare,
    fee,
    indexValue,
    tradedAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvestTrade &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.indexKey == this.indexKey &&
          other.label == this.label &&
          other.symbol == this.symbol &&
          other.kind == this.kind &&
          other.shares == this.shares &&
          other.pricePerShare == this.pricePerShare &&
          other.fee == this.fee &&
          other.indexValue == this.indexValue &&
          other.tradedAt == this.tradedAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class InvestTradesCompanion extends UpdateCompanion<InvestTrade> {
  final Value<String> id;
  final Value<String> childId;
  final Value<String> indexKey;
  final Value<String> label;
  final Value<String> symbol;
  final Value<String> kind;
  final Value<int> shares;
  final Value<int> pricePerShare;
  final Value<int> fee;
  final Value<double> indexValue;
  final Value<DateTime> tradedAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const InvestTradesCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.indexKey = const Value.absent(),
    this.label = const Value.absent(),
    this.symbol = const Value.absent(),
    this.kind = const Value.absent(),
    this.shares = const Value.absent(),
    this.pricePerShare = const Value.absent(),
    this.fee = const Value.absent(),
    this.indexValue = const Value.absent(),
    this.tradedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvestTradesCompanion.insert({
    required String id,
    required String childId,
    required String indexKey,
    required String label,
    required String symbol,
    required String kind,
    required int shares,
    required int pricePerShare,
    this.fee = const Value.absent(),
    this.indexValue = const Value.absent(),
    this.tradedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       indexKey = Value(indexKey),
       label = Value(label),
       symbol = Value(symbol),
       kind = Value(kind),
       shares = Value(shares),
       pricePerShare = Value(pricePerShare);
  static Insertable<InvestTrade> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<String>? indexKey,
    Expression<String>? label,
    Expression<String>? symbol,
    Expression<String>? kind,
    Expression<int>? shares,
    Expression<int>? pricePerShare,
    Expression<int>? fee,
    Expression<double>? indexValue,
    Expression<DateTime>? tradedAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (indexKey != null) 'index_key': indexKey,
      if (label != null) 'label': label,
      if (symbol != null) 'symbol': symbol,
      if (kind != null) 'kind': kind,
      if (shares != null) 'shares': shares,
      if (pricePerShare != null) 'price_per_share': pricePerShare,
      if (fee != null) 'fee': fee,
      if (indexValue != null) 'index_value': indexValue,
      if (tradedAt != null) 'traded_at': tradedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvestTradesCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<String>? indexKey,
    Value<String>? label,
    Value<String>? symbol,
    Value<String>? kind,
    Value<int>? shares,
    Value<int>? pricePerShare,
    Value<int>? fee,
    Value<double>? indexValue,
    Value<DateTime>? tradedAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return InvestTradesCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      indexKey: indexKey ?? this.indexKey,
      label: label ?? this.label,
      symbol: symbol ?? this.symbol,
      kind: kind ?? this.kind,
      shares: shares ?? this.shares,
      pricePerShare: pricePerShare ?? this.pricePerShare,
      fee: fee ?? this.fee,
      indexValue: indexValue ?? this.indexValue,
      tradedAt: tradedAt ?? this.tradedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (indexKey.present) {
      map['index_key'] = Variable<String>(indexKey.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (shares.present) {
      map['shares'] = Variable<int>(shares.value);
    }
    if (pricePerShare.present) {
      map['price_per_share'] = Variable<int>(pricePerShare.value);
    }
    if (fee.present) {
      map['fee'] = Variable<int>(fee.value);
    }
    if (indexValue.present) {
      map['index_value'] = Variable<double>(indexValue.value);
    }
    if (tradedAt.present) {
      map['traded_at'] = Variable<DateTime>(tradedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestTradesCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('indexKey: $indexKey, ')
          ..write('label: $label, ')
          ..write('symbol: $symbol, ')
          ..write('kind: $kind, ')
          ..write('shares: $shares, ')
          ..write('pricePerShare: $pricePerShare, ')
          ..write('fee: $fee, ')
          ..write('indexValue: $indexValue, ')
          ..write('tradedAt: $tradedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HeartTasksTable extends HeartTasks
    with TableInfo<$HeartTasksTable, HeartTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HeartTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskGroupMeta = const VerificationMeta(
    'taskGroup',
  );
  @override
  late final GeneratedColumn<String> taskGroup = GeneratedColumn<String>(
    'task_group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _powerMeta = const VerificationMeta('power');
  @override
  late final GeneratedColumn<int> power = GeneratedColumn<int>(
    'power',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeLabelMeta = const VerificationMeta(
    'timeLabel',
  );
  @override
  late final GeneratedColumn<String> timeLabel = GeneratedColumn<String>(
    'time_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weekdaysMeta = const VerificationMeta(
    'weekdays',
  );
  @override
  late final GeneratedColumn<int> weekdays = GeneratedColumn<int>(
    'weekdays',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(127),
  );
  static const VerificationMeta _heartsMeta = const VerificationMeta('hearts');
  @override
  late final GeneratedColumn<int> hearts = GeneratedColumn<int>(
    'hearts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _verifyMeta = const VerificationMeta('verify');
  @override
  late final GeneratedColumn<String> verify = GeneratedColumn<String>(
    'verify',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('self'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _graduatedAtMeta = const VerificationMeta(
    'graduatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> graduatedAt = GeneratedColumn<DateTime>(
    'graduated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fadeStepMeta = const VerificationMeta(
    'fadeStep',
  );
  @override
  late final GeneratedColumn<int> fadeStep = GeneratedColumn<int>(
    'fade_step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _editedByMeta = const VerificationMeta(
    'editedBy',
  );
  @override
  late final GeneratedColumn<String> editedBy = GeneratedColumn<String>(
    'edited_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    taskGroup,
    power,
    title,
    timeLabel,
    weekdays,
    hearts,
    verify,
    sortOrder,
    startedAt,
    graduatedAt,
    fadeStep,
    editedBy,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'heart_tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<HeartTask> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('task_group')) {
      context.handle(
        _taskGroupMeta,
        taskGroup.isAcceptableOrUnknown(data['task_group']!, _taskGroupMeta),
      );
    } else if (isInserting) {
      context.missing(_taskGroupMeta);
    }
    if (data.containsKey('power')) {
      context.handle(
        _powerMeta,
        power.isAcceptableOrUnknown(data['power']!, _powerMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('time_label')) {
      context.handle(
        _timeLabelMeta,
        timeLabel.isAcceptableOrUnknown(data['time_label']!, _timeLabelMeta),
      );
    }
    if (data.containsKey('weekdays')) {
      context.handle(
        _weekdaysMeta,
        weekdays.isAcceptableOrUnknown(data['weekdays']!, _weekdaysMeta),
      );
    }
    if (data.containsKey('hearts')) {
      context.handle(
        _heartsMeta,
        hearts.isAcceptableOrUnknown(data['hearts']!, _heartsMeta),
      );
    }
    if (data.containsKey('verify')) {
      context.handle(
        _verifyMeta,
        verify.isAcceptableOrUnknown(data['verify']!, _verifyMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('graduated_at')) {
      context.handle(
        _graduatedAtMeta,
        graduatedAt.isAcceptableOrUnknown(
          data['graduated_at']!,
          _graduatedAtMeta,
        ),
      );
    }
    if (data.containsKey('fade_step')) {
      context.handle(
        _fadeStepMeta,
        fadeStep.isAcceptableOrUnknown(data['fade_step']!, _fadeStepMeta),
      );
    }
    if (data.containsKey('edited_by')) {
      context.handle(
        _editedByMeta,
        editedBy.isAcceptableOrUnknown(data['edited_by']!, _editedByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HeartTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HeartTask(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      taskGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_group'],
      )!,
      power: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}power'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      timeLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_label'],
      ),
      weekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays'],
      )!,
      hearts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hearts'],
      )!,
      verify: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verify'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      graduatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}graduated_at'],
      ),
      fadeStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fade_step'],
      )!,
      editedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_by'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $HeartTasksTable createAlias(String alias) {
    return $HeartTasksTable(attachedDatabase, alias);
  }
}

class HeartTask extends DataClass implements Insertable<HeartTask> {
  final String id;
  final String childId;

  /// 'basic'(기본) | 'effort'(노력) | 'challenge'(도전) | 'power'(여섯 가지 힘, 기록만)
  final String taskGroup;

  /// 여섯 가지 힘 중 어디에 속하는지(1~6). 없으면 null.
  final int? power;
  final String title;

  /// "20:30" 같은 표시용 시각
  final String? timeLabel;

  /// 하는 요일. 비트 0=월 … 6=일. 기본 127 = 매일.
  final int weekdays;
  final int hearts;

  /// 'self'(스스로 체크로 끝) | 'parent'(부모 승인, 하루 지나면 자동 승인)
  final String verify;
  final int sortOrder;

  /// 시작일. 8~10주 지나면 "졸업할까요?"를 묻는 기준.
  final DateTime startedAt;
  final DateTime? graduatedAt;

  /// 졸업 단계: 0=그대로, 1=하트 반, 2=기록만(하트 0)
  final int fadeStep;
  final String editedBy;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const HeartTask({
    required this.id,
    required this.childId,
    required this.taskGroup,
    this.power,
    required this.title,
    this.timeLabel,
    required this.weekdays,
    required this.hearts,
    required this.verify,
    required this.sortOrder,
    required this.startedAt,
    this.graduatedAt,
    required this.fadeStep,
    required this.editedBy,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['task_group'] = Variable<String>(taskGroup);
    if (!nullToAbsent || power != null) {
      map['power'] = Variable<int>(power);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || timeLabel != null) {
      map['time_label'] = Variable<String>(timeLabel);
    }
    map['weekdays'] = Variable<int>(weekdays);
    map['hearts'] = Variable<int>(hearts);
    map['verify'] = Variable<String>(verify);
    map['sort_order'] = Variable<int>(sortOrder);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || graduatedAt != null) {
      map['graduated_at'] = Variable<DateTime>(graduatedAt);
    }
    map['fade_step'] = Variable<int>(fadeStep);
    map['edited_by'] = Variable<String>(editedBy);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  HeartTasksCompanion toCompanion(bool nullToAbsent) {
    return HeartTasksCompanion(
      id: Value(id),
      childId: Value(childId),
      taskGroup: Value(taskGroup),
      power: power == null && nullToAbsent
          ? const Value.absent()
          : Value(power),
      title: Value(title),
      timeLabel: timeLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(timeLabel),
      weekdays: Value(weekdays),
      hearts: Value(hearts),
      verify: Value(verify),
      sortOrder: Value(sortOrder),
      startedAt: Value(startedAt),
      graduatedAt: graduatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(graduatedAt),
      fadeStep: Value(fadeStep),
      editedBy: Value(editedBy),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory HeartTask.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HeartTask(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      taskGroup: serializer.fromJson<String>(json['taskGroup']),
      power: serializer.fromJson<int?>(json['power']),
      title: serializer.fromJson<String>(json['title']),
      timeLabel: serializer.fromJson<String?>(json['timeLabel']),
      weekdays: serializer.fromJson<int>(json['weekdays']),
      hearts: serializer.fromJson<int>(json['hearts']),
      verify: serializer.fromJson<String>(json['verify']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      graduatedAt: serializer.fromJson<DateTime?>(json['graduatedAt']),
      fadeStep: serializer.fromJson<int>(json['fadeStep']),
      editedBy: serializer.fromJson<String>(json['editedBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'taskGroup': serializer.toJson<String>(taskGroup),
      'power': serializer.toJson<int?>(power),
      'title': serializer.toJson<String>(title),
      'timeLabel': serializer.toJson<String?>(timeLabel),
      'weekdays': serializer.toJson<int>(weekdays),
      'hearts': serializer.toJson<int>(hearts),
      'verify': serializer.toJson<String>(verify),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'graduatedAt': serializer.toJson<DateTime?>(graduatedAt),
      'fadeStep': serializer.toJson<int>(fadeStep),
      'editedBy': serializer.toJson<String>(editedBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  HeartTask copyWith({
    String? id,
    String? childId,
    String? taskGroup,
    Value<int?> power = const Value.absent(),
    String? title,
    Value<String?> timeLabel = const Value.absent(),
    int? weekdays,
    int? hearts,
    String? verify,
    int? sortOrder,
    DateTime? startedAt,
    Value<DateTime?> graduatedAt = const Value.absent(),
    int? fadeStep,
    String? editedBy,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => HeartTask(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    taskGroup: taskGroup ?? this.taskGroup,
    power: power.present ? power.value : this.power,
    title: title ?? this.title,
    timeLabel: timeLabel.present ? timeLabel.value : this.timeLabel,
    weekdays: weekdays ?? this.weekdays,
    hearts: hearts ?? this.hearts,
    verify: verify ?? this.verify,
    sortOrder: sortOrder ?? this.sortOrder,
    startedAt: startedAt ?? this.startedAt,
    graduatedAt: graduatedAt.present ? graduatedAt.value : this.graduatedAt,
    fadeStep: fadeStep ?? this.fadeStep,
    editedBy: editedBy ?? this.editedBy,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  HeartTask copyWithCompanion(HeartTasksCompanion data) {
    return HeartTask(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      taskGroup: data.taskGroup.present ? data.taskGroup.value : this.taskGroup,
      power: data.power.present ? data.power.value : this.power,
      title: data.title.present ? data.title.value : this.title,
      timeLabel: data.timeLabel.present ? data.timeLabel.value : this.timeLabel,
      weekdays: data.weekdays.present ? data.weekdays.value : this.weekdays,
      hearts: data.hearts.present ? data.hearts.value : this.hearts,
      verify: data.verify.present ? data.verify.value : this.verify,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      graduatedAt: data.graduatedAt.present
          ? data.graduatedAt.value
          : this.graduatedAt,
      fadeStep: data.fadeStep.present ? data.fadeStep.value : this.fadeStep,
      editedBy: data.editedBy.present ? data.editedBy.value : this.editedBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HeartTask(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('taskGroup: $taskGroup, ')
          ..write('power: $power, ')
          ..write('title: $title, ')
          ..write('timeLabel: $timeLabel, ')
          ..write('weekdays: $weekdays, ')
          ..write('hearts: $hearts, ')
          ..write('verify: $verify, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('startedAt: $startedAt, ')
          ..write('graduatedAt: $graduatedAt, ')
          ..write('fadeStep: $fadeStep, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    taskGroup,
    power,
    title,
    timeLabel,
    weekdays,
    hearts,
    verify,
    sortOrder,
    startedAt,
    graduatedAt,
    fadeStep,
    editedBy,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HeartTask &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.taskGroup == this.taskGroup &&
          other.power == this.power &&
          other.title == this.title &&
          other.timeLabel == this.timeLabel &&
          other.weekdays == this.weekdays &&
          other.hearts == this.hearts &&
          other.verify == this.verify &&
          other.sortOrder == this.sortOrder &&
          other.startedAt == this.startedAt &&
          other.graduatedAt == this.graduatedAt &&
          other.fadeStep == this.fadeStep &&
          other.editedBy == this.editedBy &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class HeartTasksCompanion extends UpdateCompanion<HeartTask> {
  final Value<String> id;
  final Value<String> childId;
  final Value<String> taskGroup;
  final Value<int?> power;
  final Value<String> title;
  final Value<String?> timeLabel;
  final Value<int> weekdays;
  final Value<int> hearts;
  final Value<String> verify;
  final Value<int> sortOrder;
  final Value<DateTime> startedAt;
  final Value<DateTime?> graduatedAt;
  final Value<int> fadeStep;
  final Value<String> editedBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const HeartTasksCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.taskGroup = const Value.absent(),
    this.power = const Value.absent(),
    this.title = const Value.absent(),
    this.timeLabel = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.hearts = const Value.absent(),
    this.verify = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.graduatedAt = const Value.absent(),
    this.fadeStep = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HeartTasksCompanion.insert({
    required String id,
    required String childId,
    required String taskGroup,
    this.power = const Value.absent(),
    required String title,
    this.timeLabel = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.hearts = const Value.absent(),
    this.verify = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.graduatedAt = const Value.absent(),
    this.fadeStep = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       taskGroup = Value(taskGroup),
       title = Value(title);
  static Insertable<HeartTask> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<String>? taskGroup,
    Expression<int>? power,
    Expression<String>? title,
    Expression<String>? timeLabel,
    Expression<int>? weekdays,
    Expression<int>? hearts,
    Expression<String>? verify,
    Expression<int>? sortOrder,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? graduatedAt,
    Expression<int>? fadeStep,
    Expression<String>? editedBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (taskGroup != null) 'task_group': taskGroup,
      if (power != null) 'power': power,
      if (title != null) 'title': title,
      if (timeLabel != null) 'time_label': timeLabel,
      if (weekdays != null) 'weekdays': weekdays,
      if (hearts != null) 'hearts': hearts,
      if (verify != null) 'verify': verify,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (startedAt != null) 'started_at': startedAt,
      if (graduatedAt != null) 'graduated_at': graduatedAt,
      if (fadeStep != null) 'fade_step': fadeStep,
      if (editedBy != null) 'edited_by': editedBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HeartTasksCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<String>? taskGroup,
    Value<int?>? power,
    Value<String>? title,
    Value<String?>? timeLabel,
    Value<int>? weekdays,
    Value<int>? hearts,
    Value<String>? verify,
    Value<int>? sortOrder,
    Value<DateTime>? startedAt,
    Value<DateTime?>? graduatedAt,
    Value<int>? fadeStep,
    Value<String>? editedBy,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return HeartTasksCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      taskGroup: taskGroup ?? this.taskGroup,
      power: power ?? this.power,
      title: title ?? this.title,
      timeLabel: timeLabel ?? this.timeLabel,
      weekdays: weekdays ?? this.weekdays,
      hearts: hearts ?? this.hearts,
      verify: verify ?? this.verify,
      sortOrder: sortOrder ?? this.sortOrder,
      startedAt: startedAt ?? this.startedAt,
      graduatedAt: graduatedAt ?? this.graduatedAt,
      fadeStep: fadeStep ?? this.fadeStep,
      editedBy: editedBy ?? this.editedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (taskGroup.present) {
      map['task_group'] = Variable<String>(taskGroup.value);
    }
    if (power.present) {
      map['power'] = Variable<int>(power.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (timeLabel.present) {
      map['time_label'] = Variable<String>(timeLabel.value);
    }
    if (weekdays.present) {
      map['weekdays'] = Variable<int>(weekdays.value);
    }
    if (hearts.present) {
      map['hearts'] = Variable<int>(hearts.value);
    }
    if (verify.present) {
      map['verify'] = Variable<String>(verify.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (graduatedAt.present) {
      map['graduated_at'] = Variable<DateTime>(graduatedAt.value);
    }
    if (fadeStep.present) {
      map['fade_step'] = Variable<int>(fadeStep.value);
    }
    if (editedBy.present) {
      map['edited_by'] = Variable<String>(editedBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HeartTasksCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('taskGroup: $taskGroup, ')
          ..write('power: $power, ')
          ..write('title: $title, ')
          ..write('timeLabel: $timeLabel, ')
          ..write('weekdays: $weekdays, ')
          ..write('hearts: $hearts, ')
          ..write('verify: $verify, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('startedAt: $startedAt, ')
          ..write('graduatedAt: $graduatedAt, ')
          ..write('fadeStep: $fadeStep, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HeartDaysTable extends HeartDays
    with TableInfo<$HeartDaysTable, HeartDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HeartDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _restMeta = const VerificationMeta('rest');
  @override
  late final GeneratedColumn<bool> rest = GeneratedColumn<bool>(
    'rest',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("rest" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tasksSnapshotMeta = const VerificationMeta(
    'tasksSnapshot',
  );
  @override
  late final GeneratedColumn<String> tasksSnapshot = GeneratedColumn<String>(
    'tasks_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _settledAtMeta = const VerificationMeta(
    'settledAt',
  );
  @override
  late final GeneratedColumn<DateTime> settledAt = GeneratedColumn<DateTime>(
    'settled_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _editedByMeta = const VerificationMeta(
    'editedBy',
  );
  @override
  late final GeneratedColumn<String> editedBy = GeneratedColumn<String>(
    'edited_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    date,
    rest,
    tasksSnapshot,
    settledAt,
    editedBy,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'heart_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<HeartDay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('rest')) {
      context.handle(
        _restMeta,
        rest.isAcceptableOrUnknown(data['rest']!, _restMeta),
      );
    }
    if (data.containsKey('tasks_snapshot')) {
      context.handle(
        _tasksSnapshotMeta,
        tasksSnapshot.isAcceptableOrUnknown(
          data['tasks_snapshot']!,
          _tasksSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('settled_at')) {
      context.handle(
        _settledAtMeta,
        settledAt.isAcceptableOrUnknown(data['settled_at']!, _settledAtMeta),
      );
    }
    if (data.containsKey('edited_by')) {
      context.handle(
        _editedByMeta,
        editedBy.isAcceptableOrUnknown(data['edited_by']!, _editedByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HeartDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HeartDay(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      rest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}rest'],
      )!,
      tasksSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tasks_snapshot'],
      )!,
      settledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}settled_at'],
      ),
      editedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_by'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $HeartDaysTable createAlias(String alias) {
    return $HeartDaysTable(attachedDatabase, alias);
  }
}

class HeartDay extends DataClass implements Insertable<HeartDay> {
  final String id;
  final String childId;
  final DateTime date;

  /// 아프거나 여행 가는 날. 하트도 없고 '해낸 날'에도 세지 않는다.
  final bool rest;

  /// JSON 배열: [{id, title, group, hearts, verify}]. hearts는 졸업 단계를 반영한 값.
  final String tasksSnapshot;

  /// 아침 지급을 끝낸 시각. 이후 그날 체크는 잠긴다(정정은 fix 줄로만).
  final DateTime? settledAt;
  final String editedBy;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const HeartDay({
    required this.id,
    required this.childId,
    required this.date,
    required this.rest,
    required this.tasksSnapshot,
    this.settledAt,
    required this.editedBy,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['date'] = Variable<DateTime>(date);
    map['rest'] = Variable<bool>(rest);
    map['tasks_snapshot'] = Variable<String>(tasksSnapshot);
    if (!nullToAbsent || settledAt != null) {
      map['settled_at'] = Variable<DateTime>(settledAt);
    }
    map['edited_by'] = Variable<String>(editedBy);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  HeartDaysCompanion toCompanion(bool nullToAbsent) {
    return HeartDaysCompanion(
      id: Value(id),
      childId: Value(childId),
      date: Value(date),
      rest: Value(rest),
      tasksSnapshot: Value(tasksSnapshot),
      settledAt: settledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(settledAt),
      editedBy: Value(editedBy),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory HeartDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HeartDay(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      date: serializer.fromJson<DateTime>(json['date']),
      rest: serializer.fromJson<bool>(json['rest']),
      tasksSnapshot: serializer.fromJson<String>(json['tasksSnapshot']),
      settledAt: serializer.fromJson<DateTime?>(json['settledAt']),
      editedBy: serializer.fromJson<String>(json['editedBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'date': serializer.toJson<DateTime>(date),
      'rest': serializer.toJson<bool>(rest),
      'tasksSnapshot': serializer.toJson<String>(tasksSnapshot),
      'settledAt': serializer.toJson<DateTime?>(settledAt),
      'editedBy': serializer.toJson<String>(editedBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  HeartDay copyWith({
    String? id,
    String? childId,
    DateTime? date,
    bool? rest,
    String? tasksSnapshot,
    Value<DateTime?> settledAt = const Value.absent(),
    String? editedBy,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => HeartDay(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    date: date ?? this.date,
    rest: rest ?? this.rest,
    tasksSnapshot: tasksSnapshot ?? this.tasksSnapshot,
    settledAt: settledAt.present ? settledAt.value : this.settledAt,
    editedBy: editedBy ?? this.editedBy,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  HeartDay copyWithCompanion(HeartDaysCompanion data) {
    return HeartDay(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      date: data.date.present ? data.date.value : this.date,
      rest: data.rest.present ? data.rest.value : this.rest,
      tasksSnapshot: data.tasksSnapshot.present
          ? data.tasksSnapshot.value
          : this.tasksSnapshot,
      settledAt: data.settledAt.present ? data.settledAt.value : this.settledAt,
      editedBy: data.editedBy.present ? data.editedBy.value : this.editedBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HeartDay(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('rest: $rest, ')
          ..write('tasksSnapshot: $tasksSnapshot, ')
          ..write('settledAt: $settledAt, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    date,
    rest,
    tasksSnapshot,
    settledAt,
    editedBy,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HeartDay &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.date == this.date &&
          other.rest == this.rest &&
          other.tasksSnapshot == this.tasksSnapshot &&
          other.settledAt == this.settledAt &&
          other.editedBy == this.editedBy &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class HeartDaysCompanion extends UpdateCompanion<HeartDay> {
  final Value<String> id;
  final Value<String> childId;
  final Value<DateTime> date;
  final Value<bool> rest;
  final Value<String> tasksSnapshot;
  final Value<DateTime?> settledAt;
  final Value<String> editedBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const HeartDaysCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.date = const Value.absent(),
    this.rest = const Value.absent(),
    this.tasksSnapshot = const Value.absent(),
    this.settledAt = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HeartDaysCompanion.insert({
    required String id,
    required String childId,
    required DateTime date,
    this.rest = const Value.absent(),
    this.tasksSnapshot = const Value.absent(),
    this.settledAt = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       date = Value(date);
  static Insertable<HeartDay> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<DateTime>? date,
    Expression<bool>? rest,
    Expression<String>? tasksSnapshot,
    Expression<DateTime>? settledAt,
    Expression<String>? editedBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (date != null) 'date': date,
      if (rest != null) 'rest': rest,
      if (tasksSnapshot != null) 'tasks_snapshot': tasksSnapshot,
      if (settledAt != null) 'settled_at': settledAt,
      if (editedBy != null) 'edited_by': editedBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HeartDaysCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<DateTime>? date,
    Value<bool>? rest,
    Value<String>? tasksSnapshot,
    Value<DateTime?>? settledAt,
    Value<String>? editedBy,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return HeartDaysCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      date: date ?? this.date,
      rest: rest ?? this.rest,
      tasksSnapshot: tasksSnapshot ?? this.tasksSnapshot,
      settledAt: settledAt ?? this.settledAt,
      editedBy: editedBy ?? this.editedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (rest.present) {
      map['rest'] = Variable<bool>(rest.value);
    }
    if (tasksSnapshot.present) {
      map['tasks_snapshot'] = Variable<String>(tasksSnapshot.value);
    }
    if (settledAt.present) {
      map['settled_at'] = Variable<DateTime>(settledAt.value);
    }
    if (editedBy.present) {
      map['edited_by'] = Variable<String>(editedBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HeartDaysCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('rest: $rest, ')
          ..write('tasksSnapshot: $tasksSnapshot, ')
          ..write('settledAt: $settledAt, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HeartChecksTable extends HeartChecks
    with TableInfo<$HeartChecksTable, HeartCheck> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HeartChecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta(
    'checkedAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkedAt = GeneratedColumn<DateTime>(
    'checked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('done'),
  );
  static const VerificationMeta _decidedByMeta = const VerificationMeta(
    'decidedBy',
  );
  @override
  late final GeneratedColumn<String> decidedBy = GeneratedColumn<String>(
    'decided_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _decidedAtMeta = const VerificationMeta(
    'decidedAt',
  );
  @override
  late final GeneratedColumn<DateTime> decidedAt = GeneratedColumn<DateTime>(
    'decided_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _autoApprovedMeta = const VerificationMeta(
    'autoApproved',
  );
  @override
  late final GeneratedColumn<bool> autoApproved = GeneratedColumn<bool>(
    'auto_approved',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_approved" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  @override
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
    'memo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _editedByMeta = const VerificationMeta(
    'editedBy',
  );
  @override
  late final GeneratedColumn<String> editedBy = GeneratedColumn<String>(
    'edited_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    date,
    taskId,
    checkedAt,
    status,
    decidedBy,
    decidedAt,
    autoApproved,
    memo,
    editedBy,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'heart_checks';
  @override
  VerificationContext validateIntegrity(
    Insertable<HeartCheck> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('checked_at')) {
      context.handle(
        _checkedAtMeta,
        checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('decided_by')) {
      context.handle(
        _decidedByMeta,
        decidedBy.isAcceptableOrUnknown(data['decided_by']!, _decidedByMeta),
      );
    }
    if (data.containsKey('decided_at')) {
      context.handle(
        _decidedAtMeta,
        decidedAt.isAcceptableOrUnknown(data['decided_at']!, _decidedAtMeta),
      );
    }
    if (data.containsKey('auto_approved')) {
      context.handle(
        _autoApprovedMeta,
        autoApproved.isAcceptableOrUnknown(
          data['auto_approved']!,
          _autoApprovedMeta,
        ),
      );
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    }
    if (data.containsKey('edited_by')) {
      context.handle(
        _editedByMeta,
        editedBy.isAcceptableOrUnknown(data['edited_by']!, _editedByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HeartCheck map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HeartCheck(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      checkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}checked_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      decidedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decided_by'],
      ),
      decidedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}decided_at'],
      ),
      autoApproved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_approved'],
      )!,
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo'],
      ),
      editedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_by'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $HeartChecksTable createAlias(String alias) {
    return $HeartChecksTable(attachedDatabase, alias);
  }
}

class HeartCheck extends DataClass implements Insertable<HeartCheck> {
  final String id;
  final String childId;
  final DateTime date;
  final String taskId;
  final DateTime checkedAt;

  /// 'done'(스스로 확인) | 'waiting'(부모 승인 대기) | 'approved' | 'rejected'
  final String status;
  final String? decidedBy;
  final DateTime? decidedAt;
  final bool autoApproved;
  final String? memo;
  final String editedBy;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const HeartCheck({
    required this.id,
    required this.childId,
    required this.date,
    required this.taskId,
    required this.checkedAt,
    required this.status,
    this.decidedBy,
    this.decidedAt,
    required this.autoApproved,
    this.memo,
    required this.editedBy,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['date'] = Variable<DateTime>(date);
    map['task_id'] = Variable<String>(taskId);
    map['checked_at'] = Variable<DateTime>(checkedAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || decidedBy != null) {
      map['decided_by'] = Variable<String>(decidedBy);
    }
    if (!nullToAbsent || decidedAt != null) {
      map['decided_at'] = Variable<DateTime>(decidedAt);
    }
    map['auto_approved'] = Variable<bool>(autoApproved);
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    map['edited_by'] = Variable<String>(editedBy);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  HeartChecksCompanion toCompanion(bool nullToAbsent) {
    return HeartChecksCompanion(
      id: Value(id),
      childId: Value(childId),
      date: Value(date),
      taskId: Value(taskId),
      checkedAt: Value(checkedAt),
      status: Value(status),
      decidedBy: decidedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(decidedBy),
      decidedAt: decidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(decidedAt),
      autoApproved: Value(autoApproved),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
      editedBy: Value(editedBy),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory HeartCheck.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HeartCheck(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      date: serializer.fromJson<DateTime>(json['date']),
      taskId: serializer.fromJson<String>(json['taskId']),
      checkedAt: serializer.fromJson<DateTime>(json['checkedAt']),
      status: serializer.fromJson<String>(json['status']),
      decidedBy: serializer.fromJson<String?>(json['decidedBy']),
      decidedAt: serializer.fromJson<DateTime?>(json['decidedAt']),
      autoApproved: serializer.fromJson<bool>(json['autoApproved']),
      memo: serializer.fromJson<String?>(json['memo']),
      editedBy: serializer.fromJson<String>(json['editedBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'date': serializer.toJson<DateTime>(date),
      'taskId': serializer.toJson<String>(taskId),
      'checkedAt': serializer.toJson<DateTime>(checkedAt),
      'status': serializer.toJson<String>(status),
      'decidedBy': serializer.toJson<String?>(decidedBy),
      'decidedAt': serializer.toJson<DateTime?>(decidedAt),
      'autoApproved': serializer.toJson<bool>(autoApproved),
      'memo': serializer.toJson<String?>(memo),
      'editedBy': serializer.toJson<String>(editedBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  HeartCheck copyWith({
    String? id,
    String? childId,
    DateTime? date,
    String? taskId,
    DateTime? checkedAt,
    String? status,
    Value<String?> decidedBy = const Value.absent(),
    Value<DateTime?> decidedAt = const Value.absent(),
    bool? autoApproved,
    Value<String?> memo = const Value.absent(),
    String? editedBy,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => HeartCheck(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    date: date ?? this.date,
    taskId: taskId ?? this.taskId,
    checkedAt: checkedAt ?? this.checkedAt,
    status: status ?? this.status,
    decidedBy: decidedBy.present ? decidedBy.value : this.decidedBy,
    decidedAt: decidedAt.present ? decidedAt.value : this.decidedAt,
    autoApproved: autoApproved ?? this.autoApproved,
    memo: memo.present ? memo.value : this.memo,
    editedBy: editedBy ?? this.editedBy,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  HeartCheck copyWithCompanion(HeartChecksCompanion data) {
    return HeartCheck(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      date: data.date.present ? data.date.value : this.date,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
      status: data.status.present ? data.status.value : this.status,
      decidedBy: data.decidedBy.present ? data.decidedBy.value : this.decidedBy,
      decidedAt: data.decidedAt.present ? data.decidedAt.value : this.decidedAt,
      autoApproved: data.autoApproved.present
          ? data.autoApproved.value
          : this.autoApproved,
      memo: data.memo.present ? data.memo.value : this.memo,
      editedBy: data.editedBy.present ? data.editedBy.value : this.editedBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HeartCheck(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('taskId: $taskId, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('status: $status, ')
          ..write('decidedBy: $decidedBy, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('autoApproved: $autoApproved, ')
          ..write('memo: $memo, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    date,
    taskId,
    checkedAt,
    status,
    decidedBy,
    decidedAt,
    autoApproved,
    memo,
    editedBy,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HeartCheck &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.date == this.date &&
          other.taskId == this.taskId &&
          other.checkedAt == this.checkedAt &&
          other.status == this.status &&
          other.decidedBy == this.decidedBy &&
          other.decidedAt == this.decidedAt &&
          other.autoApproved == this.autoApproved &&
          other.memo == this.memo &&
          other.editedBy == this.editedBy &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class HeartChecksCompanion extends UpdateCompanion<HeartCheck> {
  final Value<String> id;
  final Value<String> childId;
  final Value<DateTime> date;
  final Value<String> taskId;
  final Value<DateTime> checkedAt;
  final Value<String> status;
  final Value<String?> decidedBy;
  final Value<DateTime?> decidedAt;
  final Value<bool> autoApproved;
  final Value<String?> memo;
  final Value<String> editedBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const HeartChecksCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.date = const Value.absent(),
    this.taskId = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.decidedBy = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.autoApproved = const Value.absent(),
    this.memo = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HeartChecksCompanion.insert({
    required String id,
    required String childId,
    required DateTime date,
    required String taskId,
    this.checkedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.decidedBy = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.autoApproved = const Value.absent(),
    this.memo = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       date = Value(date),
       taskId = Value(taskId);
  static Insertable<HeartCheck> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<DateTime>? date,
    Expression<String>? taskId,
    Expression<DateTime>? checkedAt,
    Expression<String>? status,
    Expression<String>? decidedBy,
    Expression<DateTime>? decidedAt,
    Expression<bool>? autoApproved,
    Expression<String>? memo,
    Expression<String>? editedBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (date != null) 'date': date,
      if (taskId != null) 'task_id': taskId,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (status != null) 'status': status,
      if (decidedBy != null) 'decided_by': decidedBy,
      if (decidedAt != null) 'decided_at': decidedAt,
      if (autoApproved != null) 'auto_approved': autoApproved,
      if (memo != null) 'memo': memo,
      if (editedBy != null) 'edited_by': editedBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HeartChecksCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<DateTime>? date,
    Value<String>? taskId,
    Value<DateTime>? checkedAt,
    Value<String>? status,
    Value<String?>? decidedBy,
    Value<DateTime?>? decidedAt,
    Value<bool>? autoApproved,
    Value<String?>? memo,
    Value<String>? editedBy,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return HeartChecksCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      date: date ?? this.date,
      taskId: taskId ?? this.taskId,
      checkedAt: checkedAt ?? this.checkedAt,
      status: status ?? this.status,
      decidedBy: decidedBy ?? this.decidedBy,
      decidedAt: decidedAt ?? this.decidedAt,
      autoApproved: autoApproved ?? this.autoApproved,
      memo: memo ?? this.memo,
      editedBy: editedBy ?? this.editedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<DateTime>(checkedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (decidedBy.present) {
      map['decided_by'] = Variable<String>(decidedBy.value);
    }
    if (decidedAt.present) {
      map['decided_at'] = Variable<DateTime>(decidedAt.value);
    }
    if (autoApproved.present) {
      map['auto_approved'] = Variable<bool>(autoApproved.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (editedBy.present) {
      map['edited_by'] = Variable<String>(editedBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HeartChecksCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('taskId: $taskId, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('status: $status, ')
          ..write('decidedBy: $decidedBy, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('autoApproved: $autoApproved, ')
          ..write('memo: $memo, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HeartLedgerTable extends HeartLedger
    with TableInfo<$HeartLedgerTable, HeartLedgerEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HeartLedgerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refIdMeta = const VerificationMeta('refId');
  @override
  late final GeneratedColumn<String> refId = GeneratedColumn<String>(
    'ref_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _editedByMeta = const VerificationMeta(
    'editedBy',
  );
  @override
  late final GeneratedColumn<String> editedBy = GeneratedColumn<String>(
    'edited_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    date,
    kind,
    source,
    amount,
    refId,
    reason,
    editedBy,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'heart_ledger';
  @override
  VerificationContext validateIntegrity(
    Insertable<HeartLedgerEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('ref_id')) {
      context.handle(
        _refIdMeta,
        refId.isAcceptableOrUnknown(data['ref_id']!, _refIdMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('edited_by')) {
      context.handle(
        _editedByMeta,
        editedBy.isAcceptableOrUnknown(data['edited_by']!, _editedByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HeartLedgerEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HeartLedgerEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      refId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_id'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      editedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_by'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $HeartLedgerTable createAlias(String alias) {
    return $HeartLedgerTable(attachedDatabase, alias);
  }
}

class HeartLedgerEntry extends DataClass
    implements Insertable<HeartLedgerEntry> {
  final String id;
  final String childId;
  final DateTime date;

  /// 'earn' | 'spend' | 'fix'
  final String kind;

  /// basic | basicAll | effort | challenge | allDone | week | surprise | wish | fix
  final String source;
  final int amount;

  /// 관련 행 id(할 일·소원 신청·칭찬 카드 등)
  final String? refId;
  final String? reason;
  final String editedBy;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const HeartLedgerEntry({
    required this.id,
    required this.childId,
    required this.date,
    required this.kind,
    required this.source,
    required this.amount,
    this.refId,
    this.reason,
    required this.editedBy,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['date'] = Variable<DateTime>(date);
    map['kind'] = Variable<String>(kind);
    map['source'] = Variable<String>(source);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || refId != null) {
      map['ref_id'] = Variable<String>(refId);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['edited_by'] = Variable<String>(editedBy);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  HeartLedgerCompanion toCompanion(bool nullToAbsent) {
    return HeartLedgerCompanion(
      id: Value(id),
      childId: Value(childId),
      date: Value(date),
      kind: Value(kind),
      source: Value(source),
      amount: Value(amount),
      refId: refId == null && nullToAbsent
          ? const Value.absent()
          : Value(refId),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      editedBy: Value(editedBy),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory HeartLedgerEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HeartLedgerEntry(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      date: serializer.fromJson<DateTime>(json['date']),
      kind: serializer.fromJson<String>(json['kind']),
      source: serializer.fromJson<String>(json['source']),
      amount: serializer.fromJson<int>(json['amount']),
      refId: serializer.fromJson<String?>(json['refId']),
      reason: serializer.fromJson<String?>(json['reason']),
      editedBy: serializer.fromJson<String>(json['editedBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'date': serializer.toJson<DateTime>(date),
      'kind': serializer.toJson<String>(kind),
      'source': serializer.toJson<String>(source),
      'amount': serializer.toJson<int>(amount),
      'refId': serializer.toJson<String?>(refId),
      'reason': serializer.toJson<String?>(reason),
      'editedBy': serializer.toJson<String>(editedBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  HeartLedgerEntry copyWith({
    String? id,
    String? childId,
    DateTime? date,
    String? kind,
    String? source,
    int? amount,
    Value<String?> refId = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    String? editedBy,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => HeartLedgerEntry(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    date: date ?? this.date,
    kind: kind ?? this.kind,
    source: source ?? this.source,
    amount: amount ?? this.amount,
    refId: refId.present ? refId.value : this.refId,
    reason: reason.present ? reason.value : this.reason,
    editedBy: editedBy ?? this.editedBy,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  HeartLedgerEntry copyWithCompanion(HeartLedgerCompanion data) {
    return HeartLedgerEntry(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      date: data.date.present ? data.date.value : this.date,
      kind: data.kind.present ? data.kind.value : this.kind,
      source: data.source.present ? data.source.value : this.source,
      amount: data.amount.present ? data.amount.value : this.amount,
      refId: data.refId.present ? data.refId.value : this.refId,
      reason: data.reason.present ? data.reason.value : this.reason,
      editedBy: data.editedBy.present ? data.editedBy.value : this.editedBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HeartLedgerEntry(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('source: $source, ')
          ..write('amount: $amount, ')
          ..write('refId: $refId, ')
          ..write('reason: $reason, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    date,
    kind,
    source,
    amount,
    refId,
    reason,
    editedBy,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HeartLedgerEntry &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.date == this.date &&
          other.kind == this.kind &&
          other.source == this.source &&
          other.amount == this.amount &&
          other.refId == this.refId &&
          other.reason == this.reason &&
          other.editedBy == this.editedBy &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class HeartLedgerCompanion extends UpdateCompanion<HeartLedgerEntry> {
  final Value<String> id;
  final Value<String> childId;
  final Value<DateTime> date;
  final Value<String> kind;
  final Value<String> source;
  final Value<int> amount;
  final Value<String?> refId;
  final Value<String?> reason;
  final Value<String> editedBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const HeartLedgerCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.date = const Value.absent(),
    this.kind = const Value.absent(),
    this.source = const Value.absent(),
    this.amount = const Value.absent(),
    this.refId = const Value.absent(),
    this.reason = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HeartLedgerCompanion.insert({
    required String id,
    required String childId,
    required DateTime date,
    required String kind,
    required String source,
    required int amount,
    this.refId = const Value.absent(),
    this.reason = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       date = Value(date),
       kind = Value(kind),
       source = Value(source),
       amount = Value(amount);
  static Insertable<HeartLedgerEntry> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<DateTime>? date,
    Expression<String>? kind,
    Expression<String>? source,
    Expression<int>? amount,
    Expression<String>? refId,
    Expression<String>? reason,
    Expression<String>? editedBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (date != null) 'date': date,
      if (kind != null) 'kind': kind,
      if (source != null) 'source': source,
      if (amount != null) 'amount': amount,
      if (refId != null) 'ref_id': refId,
      if (reason != null) 'reason': reason,
      if (editedBy != null) 'edited_by': editedBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HeartLedgerCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<DateTime>? date,
    Value<String>? kind,
    Value<String>? source,
    Value<int>? amount,
    Value<String?>? refId,
    Value<String?>? reason,
    Value<String>? editedBy,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return HeartLedgerCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      date: date ?? this.date,
      kind: kind ?? this.kind,
      source: source ?? this.source,
      amount: amount ?? this.amount,
      refId: refId ?? this.refId,
      reason: reason ?? this.reason,
      editedBy: editedBy ?? this.editedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (refId.present) {
      map['ref_id'] = Variable<String>(refId.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (editedBy.present) {
      map['edited_by'] = Variable<String>(editedBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HeartLedgerCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('source: $source, ')
          ..write('amount: $amount, ')
          ..write('refId: $refId, ')
          ..write('reason: $reason, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WishesTable extends Wishes with TableInfo<$WishesTable, Wish> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WishesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _editedByMeta = const VerificationMeta(
    'editedBy',
  );
  @override
  late final GeneratedColumn<String> editedBy = GeneratedColumn<String>(
    'edited_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    title,
    price,
    icon,
    sortOrder,
    enabled,
    editedBy,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wishes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Wish> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('edited_by')) {
      context.handle(
        _editedByMeta,
        editedBy.isAcceptableOrUnknown(data['edited_by']!, _editedByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Wish map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Wish(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      editedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_by'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $WishesTable createAlias(String alias) {
    return $WishesTable(attachedDatabase, alias);
  }
}

class Wish extends DataClass implements Insertable<Wish> {
  final String id;
  final String? childId;
  final String title;
  final int price;
  final String icon;
  final int sortOrder;
  final bool enabled;
  final String editedBy;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Wish({
    required this.id,
    this.childId,
    required this.title,
    required this.price,
    required this.icon,
    required this.sortOrder,
    required this.enabled,
    required this.editedBy,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || childId != null) {
      map['child_id'] = Variable<String>(childId);
    }
    map['title'] = Variable<String>(title);
    map['price'] = Variable<int>(price);
    map['icon'] = Variable<String>(icon);
    map['sort_order'] = Variable<int>(sortOrder);
    map['enabled'] = Variable<bool>(enabled);
    map['edited_by'] = Variable<String>(editedBy);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  WishesCompanion toCompanion(bool nullToAbsent) {
    return WishesCompanion(
      id: Value(id),
      childId: childId == null && nullToAbsent
          ? const Value.absent()
          : Value(childId),
      title: Value(title),
      price: Value(price),
      icon: Value(icon),
      sortOrder: Value(sortOrder),
      enabled: Value(enabled),
      editedBy: Value(editedBy),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Wish.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Wish(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String?>(json['childId']),
      title: serializer.fromJson<String>(json['title']),
      price: serializer.fromJson<int>(json['price']),
      icon: serializer.fromJson<String>(json['icon']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      editedBy: serializer.fromJson<String>(json['editedBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String?>(childId),
      'title': serializer.toJson<String>(title),
      'price': serializer.toJson<int>(price),
      'icon': serializer.toJson<String>(icon),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'enabled': serializer.toJson<bool>(enabled),
      'editedBy': serializer.toJson<String>(editedBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Wish copyWith({
    String? id,
    Value<String?> childId = const Value.absent(),
    String? title,
    int? price,
    String? icon,
    int? sortOrder,
    bool? enabled,
    String? editedBy,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Wish(
    id: id ?? this.id,
    childId: childId.present ? childId.value : this.childId,
    title: title ?? this.title,
    price: price ?? this.price,
    icon: icon ?? this.icon,
    sortOrder: sortOrder ?? this.sortOrder,
    enabled: enabled ?? this.enabled,
    editedBy: editedBy ?? this.editedBy,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Wish copyWithCompanion(WishesCompanion data) {
    return Wish(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      title: data.title.present ? data.title.value : this.title,
      price: data.price.present ? data.price.value : this.price,
      icon: data.icon.present ? data.icon.value : this.icon,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      editedBy: data.editedBy.present ? data.editedBy.value : this.editedBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Wish(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('title: $title, ')
          ..write('price: $price, ')
          ..write('icon: $icon, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('enabled: $enabled, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    title,
    price,
    icon,
    sortOrder,
    enabled,
    editedBy,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Wish &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.title == this.title &&
          other.price == this.price &&
          other.icon == this.icon &&
          other.sortOrder == this.sortOrder &&
          other.enabled == this.enabled &&
          other.editedBy == this.editedBy &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class WishesCompanion extends UpdateCompanion<Wish> {
  final Value<String> id;
  final Value<String?> childId;
  final Value<String> title;
  final Value<int> price;
  final Value<String> icon;
  final Value<int> sortOrder;
  final Value<bool> enabled;
  final Value<String> editedBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const WishesCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.title = const Value.absent(),
    this.price = const Value.absent(),
    this.icon = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.enabled = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WishesCompanion.insert({
    required String id,
    this.childId = const Value.absent(),
    required String title,
    required int price,
    this.icon = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.enabled = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       price = Value(price);
  static Insertable<Wish> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<String>? title,
    Expression<int>? price,
    Expression<String>? icon,
    Expression<int>? sortOrder,
    Expression<bool>? enabled,
    Expression<String>? editedBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (title != null) 'title': title,
      if (price != null) 'price': price,
      if (icon != null) 'icon': icon,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (enabled != null) 'enabled': enabled,
      if (editedBy != null) 'edited_by': editedBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WishesCompanion copyWith({
    Value<String>? id,
    Value<String?>? childId,
    Value<String>? title,
    Value<int>? price,
    Value<String>? icon,
    Value<int>? sortOrder,
    Value<bool>? enabled,
    Value<String>? editedBy,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return WishesCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      title: title ?? this.title,
      price: price ?? this.price,
      icon: icon ?? this.icon,
      sortOrder: sortOrder ?? this.sortOrder,
      enabled: enabled ?? this.enabled,
      editedBy: editedBy ?? this.editedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (editedBy.present) {
      map['edited_by'] = Variable<String>(editedBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WishesCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('title: $title, ')
          ..write('price: $price, ')
          ..write('icon: $icon, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('enabled: $enabled, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WishOrdersTable extends WishOrders
    with TableInfo<$WishOrdersTable, WishOrder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WishOrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wishIdMeta = const VerificationMeta('wishId');
  @override
  late final GeneratedColumn<String> wishId = GeneratedColumn<String>(
    'wish_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleAtOrderMeta = const VerificationMeta(
    'titleAtOrder',
  );
  @override
  late final GeneratedColumn<String> titleAtOrder = GeneratedColumn<String>(
    'title_at_order',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceAtOrderMeta = const VerificationMeta(
    'priceAtOrder',
  );
  @override
  late final GeneratedColumn<int> priceAtOrder = GeneratedColumn<int>(
    'price_at_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('requested'),
  );
  static const VerificationMeta _requestedAtMeta = const VerificationMeta(
    'requestedAt',
  );
  @override
  late final GeneratedColumn<DateTime> requestedAt = GeneratedColumn<DateTime>(
    'requested_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _decidedByMeta = const VerificationMeta(
    'decidedBy',
  );
  @override
  late final GeneratedColumn<String> decidedBy = GeneratedColumn<String>(
    'decided_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _decidedAtMeta = const VerificationMeta(
    'decidedAt',
  );
  @override
  late final GeneratedColumn<DateTime> decidedAt = GeneratedColumn<DateTime>(
    'decided_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _editedByMeta = const VerificationMeta(
    'editedBy',
  );
  @override
  late final GeneratedColumn<String> editedBy = GeneratedColumn<String>(
    'edited_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    wishId,
    titleAtOrder,
    priceAtOrder,
    status,
    requestedAt,
    decidedBy,
    decidedAt,
    editedBy,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wish_orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<WishOrder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('wish_id')) {
      context.handle(
        _wishIdMeta,
        wishId.isAcceptableOrUnknown(data['wish_id']!, _wishIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wishIdMeta);
    }
    if (data.containsKey('title_at_order')) {
      context.handle(
        _titleAtOrderMeta,
        titleAtOrder.isAcceptableOrUnknown(
          data['title_at_order']!,
          _titleAtOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_titleAtOrderMeta);
    }
    if (data.containsKey('price_at_order')) {
      context.handle(
        _priceAtOrderMeta,
        priceAtOrder.isAcceptableOrUnknown(
          data['price_at_order']!,
          _priceAtOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_priceAtOrderMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('requested_at')) {
      context.handle(
        _requestedAtMeta,
        requestedAt.isAcceptableOrUnknown(
          data['requested_at']!,
          _requestedAtMeta,
        ),
      );
    }
    if (data.containsKey('decided_by')) {
      context.handle(
        _decidedByMeta,
        decidedBy.isAcceptableOrUnknown(data['decided_by']!, _decidedByMeta),
      );
    }
    if (data.containsKey('decided_at')) {
      context.handle(
        _decidedAtMeta,
        decidedAt.isAcceptableOrUnknown(data['decided_at']!, _decidedAtMeta),
      );
    }
    if (data.containsKey('edited_by')) {
      context.handle(
        _editedByMeta,
        editedBy.isAcceptableOrUnknown(data['edited_by']!, _editedByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WishOrder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WishOrder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      wishId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wish_id'],
      )!,
      titleAtOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_at_order'],
      )!,
      priceAtOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_at_order'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      requestedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}requested_at'],
      )!,
      decidedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decided_by'],
      ),
      decidedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}decided_at'],
      ),
      editedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edited_by'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $WishOrdersTable createAlias(String alias) {
    return $WishOrdersTable(attachedDatabase, alias);
  }
}

class WishOrder extends DataClass implements Insertable<WishOrder> {
  final String id;
  final String childId;
  final String wishId;
  final String titleAtOrder;
  final int priceAtOrder;

  /// 'requested' | 'done'(들어줌) | 'cancelled'(아이가 취소) | 'rejected'(부모가 거절)
  final String status;
  final DateTime requestedAt;
  final String? decidedBy;
  final DateTime? decidedAt;
  final String editedBy;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const WishOrder({
    required this.id,
    required this.childId,
    required this.wishId,
    required this.titleAtOrder,
    required this.priceAtOrder,
    required this.status,
    required this.requestedAt,
    this.decidedBy,
    this.decidedAt,
    required this.editedBy,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['wish_id'] = Variable<String>(wishId);
    map['title_at_order'] = Variable<String>(titleAtOrder);
    map['price_at_order'] = Variable<int>(priceAtOrder);
    map['status'] = Variable<String>(status);
    map['requested_at'] = Variable<DateTime>(requestedAt);
    if (!nullToAbsent || decidedBy != null) {
      map['decided_by'] = Variable<String>(decidedBy);
    }
    if (!nullToAbsent || decidedAt != null) {
      map['decided_at'] = Variable<DateTime>(decidedAt);
    }
    map['edited_by'] = Variable<String>(editedBy);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  WishOrdersCompanion toCompanion(bool nullToAbsent) {
    return WishOrdersCompanion(
      id: Value(id),
      childId: Value(childId),
      wishId: Value(wishId),
      titleAtOrder: Value(titleAtOrder),
      priceAtOrder: Value(priceAtOrder),
      status: Value(status),
      requestedAt: Value(requestedAt),
      decidedBy: decidedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(decidedBy),
      decidedAt: decidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(decidedAt),
      editedBy: Value(editedBy),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory WishOrder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WishOrder(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      wishId: serializer.fromJson<String>(json['wishId']),
      titleAtOrder: serializer.fromJson<String>(json['titleAtOrder']),
      priceAtOrder: serializer.fromJson<int>(json['priceAtOrder']),
      status: serializer.fromJson<String>(json['status']),
      requestedAt: serializer.fromJson<DateTime>(json['requestedAt']),
      decidedBy: serializer.fromJson<String?>(json['decidedBy']),
      decidedAt: serializer.fromJson<DateTime?>(json['decidedAt']),
      editedBy: serializer.fromJson<String>(json['editedBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'wishId': serializer.toJson<String>(wishId),
      'titleAtOrder': serializer.toJson<String>(titleAtOrder),
      'priceAtOrder': serializer.toJson<int>(priceAtOrder),
      'status': serializer.toJson<String>(status),
      'requestedAt': serializer.toJson<DateTime>(requestedAt),
      'decidedBy': serializer.toJson<String?>(decidedBy),
      'decidedAt': serializer.toJson<DateTime?>(decidedAt),
      'editedBy': serializer.toJson<String>(editedBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  WishOrder copyWith({
    String? id,
    String? childId,
    String? wishId,
    String? titleAtOrder,
    int? priceAtOrder,
    String? status,
    DateTime? requestedAt,
    Value<String?> decidedBy = const Value.absent(),
    Value<DateTime?> decidedAt = const Value.absent(),
    String? editedBy,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => WishOrder(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    wishId: wishId ?? this.wishId,
    titleAtOrder: titleAtOrder ?? this.titleAtOrder,
    priceAtOrder: priceAtOrder ?? this.priceAtOrder,
    status: status ?? this.status,
    requestedAt: requestedAt ?? this.requestedAt,
    decidedBy: decidedBy.present ? decidedBy.value : this.decidedBy,
    decidedAt: decidedAt.present ? decidedAt.value : this.decidedAt,
    editedBy: editedBy ?? this.editedBy,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  WishOrder copyWithCompanion(WishOrdersCompanion data) {
    return WishOrder(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      wishId: data.wishId.present ? data.wishId.value : this.wishId,
      titleAtOrder: data.titleAtOrder.present
          ? data.titleAtOrder.value
          : this.titleAtOrder,
      priceAtOrder: data.priceAtOrder.present
          ? data.priceAtOrder.value
          : this.priceAtOrder,
      status: data.status.present ? data.status.value : this.status,
      requestedAt: data.requestedAt.present
          ? data.requestedAt.value
          : this.requestedAt,
      decidedBy: data.decidedBy.present ? data.decidedBy.value : this.decidedBy,
      decidedAt: data.decidedAt.present ? data.decidedAt.value : this.decidedAt,
      editedBy: data.editedBy.present ? data.editedBy.value : this.editedBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WishOrder(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('wishId: $wishId, ')
          ..write('titleAtOrder: $titleAtOrder, ')
          ..write('priceAtOrder: $priceAtOrder, ')
          ..write('status: $status, ')
          ..write('requestedAt: $requestedAt, ')
          ..write('decidedBy: $decidedBy, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    wishId,
    titleAtOrder,
    priceAtOrder,
    status,
    requestedAt,
    decidedBy,
    decidedAt,
    editedBy,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WishOrder &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.wishId == this.wishId &&
          other.titleAtOrder == this.titleAtOrder &&
          other.priceAtOrder == this.priceAtOrder &&
          other.status == this.status &&
          other.requestedAt == this.requestedAt &&
          other.decidedBy == this.decidedBy &&
          other.decidedAt == this.decidedAt &&
          other.editedBy == this.editedBy &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class WishOrdersCompanion extends UpdateCompanion<WishOrder> {
  final Value<String> id;
  final Value<String> childId;
  final Value<String> wishId;
  final Value<String> titleAtOrder;
  final Value<int> priceAtOrder;
  final Value<String> status;
  final Value<DateTime> requestedAt;
  final Value<String?> decidedBy;
  final Value<DateTime?> decidedAt;
  final Value<String> editedBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const WishOrdersCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.wishId = const Value.absent(),
    this.titleAtOrder = const Value.absent(),
    this.priceAtOrder = const Value.absent(),
    this.status = const Value.absent(),
    this.requestedAt = const Value.absent(),
    this.decidedBy = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WishOrdersCompanion.insert({
    required String id,
    required String childId,
    required String wishId,
    required String titleAtOrder,
    required int priceAtOrder,
    this.status = const Value.absent(),
    this.requestedAt = const Value.absent(),
    this.decidedBy = const Value.absent(),
    this.decidedAt = const Value.absent(),
    this.editedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       wishId = Value(wishId),
       titleAtOrder = Value(titleAtOrder),
       priceAtOrder = Value(priceAtOrder);
  static Insertable<WishOrder> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<String>? wishId,
    Expression<String>? titleAtOrder,
    Expression<int>? priceAtOrder,
    Expression<String>? status,
    Expression<DateTime>? requestedAt,
    Expression<String>? decidedBy,
    Expression<DateTime>? decidedAt,
    Expression<String>? editedBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (wishId != null) 'wish_id': wishId,
      if (titleAtOrder != null) 'title_at_order': titleAtOrder,
      if (priceAtOrder != null) 'price_at_order': priceAtOrder,
      if (status != null) 'status': status,
      if (requestedAt != null) 'requested_at': requestedAt,
      if (decidedBy != null) 'decided_by': decidedBy,
      if (decidedAt != null) 'decided_at': decidedAt,
      if (editedBy != null) 'edited_by': editedBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WishOrdersCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<String>? wishId,
    Value<String>? titleAtOrder,
    Value<int>? priceAtOrder,
    Value<String>? status,
    Value<DateTime>? requestedAt,
    Value<String?>? decidedBy,
    Value<DateTime?>? decidedAt,
    Value<String>? editedBy,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return WishOrdersCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      wishId: wishId ?? this.wishId,
      titleAtOrder: titleAtOrder ?? this.titleAtOrder,
      priceAtOrder: priceAtOrder ?? this.priceAtOrder,
      status: status ?? this.status,
      requestedAt: requestedAt ?? this.requestedAt,
      decidedBy: decidedBy ?? this.decidedBy,
      decidedAt: decidedAt ?? this.decidedAt,
      editedBy: editedBy ?? this.editedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (wishId.present) {
      map['wish_id'] = Variable<String>(wishId.value);
    }
    if (titleAtOrder.present) {
      map['title_at_order'] = Variable<String>(titleAtOrder.value);
    }
    if (priceAtOrder.present) {
      map['price_at_order'] = Variable<int>(priceAtOrder.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (requestedAt.present) {
      map['requested_at'] = Variable<DateTime>(requestedAt.value);
    }
    if (decidedBy.present) {
      map['decided_by'] = Variable<String>(decidedBy.value);
    }
    if (decidedAt.present) {
      map['decided_at'] = Variable<DateTime>(decidedAt.value);
    }
    if (editedBy.present) {
      map['edited_by'] = Variable<String>(editedBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WishOrdersCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('wishId: $wishId, ')
          ..write('titleAtOrder: $titleAtOrder, ')
          ..write('priceAtOrder: $priceAtOrder, ')
          ..write('status: $status, ')
          ..write('requestedAt: $requestedAt, ')
          ..write('decidedBy: $decidedBy, ')
          ..write('decidedAt: $decidedAt, ')
          ..write('editedBy: $editedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HeartNotesTable extends HeartNotes
    with TableInfo<$HeartNotesTable, HeartNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HeartNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _powerMeta = const VerificationMeta('power');
  @override
  late final GeneratedColumn<int> power = GeneratedColumn<int>(
    'power',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _photoKeyMeta = const VerificationMeta(
    'photoKey',
  );
  @override
  late final GeneratedColumn<String> photoKey = GeneratedColumn<String>(
    'photo_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ledgerIdMeta = const VerificationMeta(
    'ledgerId',
  );
  @override
  late final GeneratedColumn<String> ledgerId = GeneratedColumn<String>(
    'ledger_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    author,
    kind,
    power,
    message,
    date,
    photoKey,
    ledgerId,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'heart_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<HeartNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    } else if (isInserting) {
      context.missing(_authorMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('power')) {
      context.handle(
        _powerMeta,
        power.isAcceptableOrUnknown(data['power']!, _powerMeta),
      );
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('photo_key')) {
      context.handle(
        _photoKeyMeta,
        photoKey.isAcceptableOrUnknown(data['photo_key']!, _photoKeyMeta),
      );
    }
    if (data.containsKey('ledger_id')) {
      context.handle(
        _ledgerIdMeta,
        ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HeartNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HeartNote(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      power: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}power'],
      ),
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      photoKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_key'],
      ),
      ledgerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ledger_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $HeartNotesTable createAlias(String alias) {
    return $HeartNotesTable(attachedDatabase, alias);
  }
}

class HeartNote extends DataClass implements Insertable<HeartNote> {
  final String id;

  /// 누구에 대한 글인지
  final String childId;

  /// 쓴 사람(아빠/엄마/아이 역할)
  final String author;

  /// 'praise'(칭찬 카드) | 'brag'(자랑) | 'thanks'(고마워)
  final String kind;
  final int? power;
  final String message;
  final DateTime date;

  /// 사진은 Storage에 두고 키만 남긴다.
  final String? photoKey;

  /// 깜짝 하트를 같이 줬으면 그 원장 id
  final String? ledgerId;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const HeartNote({
    required this.id,
    required this.childId,
    required this.author,
    required this.kind,
    this.power,
    required this.message,
    required this.date,
    this.photoKey,
    this.ledgerId,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['author'] = Variable<String>(author);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || power != null) {
      map['power'] = Variable<int>(power);
    }
    map['message'] = Variable<String>(message);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || photoKey != null) {
      map['photo_key'] = Variable<String>(photoKey);
    }
    if (!nullToAbsent || ledgerId != null) {
      map['ledger_id'] = Variable<String>(ledgerId);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  HeartNotesCompanion toCompanion(bool nullToAbsent) {
    return HeartNotesCompanion(
      id: Value(id),
      childId: Value(childId),
      author: Value(author),
      kind: Value(kind),
      power: power == null && nullToAbsent
          ? const Value.absent()
          : Value(power),
      message: Value(message),
      date: Value(date),
      photoKey: photoKey == null && nullToAbsent
          ? const Value.absent()
          : Value(photoKey),
      ledgerId: ledgerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ledgerId),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory HeartNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HeartNote(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      author: serializer.fromJson<String>(json['author']),
      kind: serializer.fromJson<String>(json['kind']),
      power: serializer.fromJson<int?>(json['power']),
      message: serializer.fromJson<String>(json['message']),
      date: serializer.fromJson<DateTime>(json['date']),
      photoKey: serializer.fromJson<String?>(json['photoKey']),
      ledgerId: serializer.fromJson<String?>(json['ledgerId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'author': serializer.toJson<String>(author),
      'kind': serializer.toJson<String>(kind),
      'power': serializer.toJson<int?>(power),
      'message': serializer.toJson<String>(message),
      'date': serializer.toJson<DateTime>(date),
      'photoKey': serializer.toJson<String?>(photoKey),
      'ledgerId': serializer.toJson<String?>(ledgerId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  HeartNote copyWith({
    String? id,
    String? childId,
    String? author,
    String? kind,
    Value<int?> power = const Value.absent(),
    String? message,
    DateTime? date,
    Value<String?> photoKey = const Value.absent(),
    Value<String?> ledgerId = const Value.absent(),
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => HeartNote(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    author: author ?? this.author,
    kind: kind ?? this.kind,
    power: power.present ? power.value : this.power,
    message: message ?? this.message,
    date: date ?? this.date,
    photoKey: photoKey.present ? photoKey.value : this.photoKey,
    ledgerId: ledgerId.present ? ledgerId.value : this.ledgerId,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  HeartNote copyWithCompanion(HeartNotesCompanion data) {
    return HeartNote(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      author: data.author.present ? data.author.value : this.author,
      kind: data.kind.present ? data.kind.value : this.kind,
      power: data.power.present ? data.power.value : this.power,
      message: data.message.present ? data.message.value : this.message,
      date: data.date.present ? data.date.value : this.date,
      photoKey: data.photoKey.present ? data.photoKey.value : this.photoKey,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HeartNote(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('author: $author, ')
          ..write('kind: $kind, ')
          ..write('power: $power, ')
          ..write('message: $message, ')
          ..write('date: $date, ')
          ..write('photoKey: $photoKey, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    author,
    kind,
    power,
    message,
    date,
    photoKey,
    ledgerId,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HeartNote &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.author == this.author &&
          other.kind == this.kind &&
          other.power == this.power &&
          other.message == this.message &&
          other.date == this.date &&
          other.photoKey == this.photoKey &&
          other.ledgerId == this.ledgerId &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class HeartNotesCompanion extends UpdateCompanion<HeartNote> {
  final Value<String> id;
  final Value<String> childId;
  final Value<String> author;
  final Value<String> kind;
  final Value<int?> power;
  final Value<String> message;
  final Value<DateTime> date;
  final Value<String?> photoKey;
  final Value<String?> ledgerId;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const HeartNotesCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.author = const Value.absent(),
    this.kind = const Value.absent(),
    this.power = const Value.absent(),
    this.message = const Value.absent(),
    this.date = const Value.absent(),
    this.photoKey = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HeartNotesCompanion.insert({
    required String id,
    required String childId,
    required String author,
    required String kind,
    this.power = const Value.absent(),
    required String message,
    required DateTime date,
    this.photoKey = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       author = Value(author),
       kind = Value(kind),
       message = Value(message),
       date = Value(date);
  static Insertable<HeartNote> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<String>? author,
    Expression<String>? kind,
    Expression<int>? power,
    Expression<String>? message,
    Expression<DateTime>? date,
    Expression<String>? photoKey,
    Expression<String>? ledgerId,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (author != null) 'author': author,
      if (kind != null) 'kind': kind,
      if (power != null) 'power': power,
      if (message != null) 'message': message,
      if (date != null) 'date': date,
      if (photoKey != null) 'photo_key': photoKey,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HeartNotesCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<String>? author,
    Value<String>? kind,
    Value<int?>? power,
    Value<String>? message,
    Value<DateTime>? date,
    Value<String?>? photoKey,
    Value<String?>? ledgerId,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return HeartNotesCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      author: author ?? this.author,
      kind: kind ?? this.kind,
      power: power ?? this.power,
      message: message ?? this.message,
      date: date ?? this.date,
      photoKey: photoKey ?? this.photoKey,
      ledgerId: ledgerId ?? this.ledgerId,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (power.present) {
      map['power'] = Variable<int>(power.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (photoKey.present) {
      map['photo_key'] = Variable<String>(photoKey.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<String>(ledgerId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HeartNotesCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('author: $author, ')
          ..write('kind: $kind, ')
          ..write('power: $power, ')
          ..write('message: $message, ')
          ..write('date: $date, ')
          ..write('photoKey: $photoKey, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HeartActivitiesTable extends HeartActivities
    with TableInfo<$HeartActivitiesTable, HeartActivity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HeartActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoKeyMeta = const VerificationMeta(
    'photoKey',
  );
  @override
  late final GeneratedColumn<String> photoKey = GeneratedColumn<String>(
    'photo_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiHintMeta = const VerificationMeta('aiHint');
  @override
  late final GeneratedColumn<String> aiHint = GeneratedColumn<String>(
    'ai_hint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parentReplyMeta = const VerificationMeta(
    'parentReply',
  );
  @override
  late final GeneratedColumn<String> parentReply = GeneratedColumn<String>(
    'parent_reply',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repliedByMeta = const VerificationMeta(
    'repliedBy',
  );
  @override
  late final GeneratedColumn<String> repliedBy = GeneratedColumn<String>(
    'replied_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repliedAtMeta = const VerificationMeta(
    'repliedAt',
  );
  @override
  late final GeneratedColumn<DateTime> repliedAt = GeneratedColumn<DateTime>(
    'replied_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    type,
    date,
    title,
    body,
    photoKey,
    aiHint,
    parentReply,
    repliedBy,
    repliedAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'heart_activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<HeartActivity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('photo_key')) {
      context.handle(
        _photoKeyMeta,
        photoKey.isAcceptableOrUnknown(data['photo_key']!, _photoKeyMeta),
      );
    }
    if (data.containsKey('ai_hint')) {
      context.handle(
        _aiHintMeta,
        aiHint.isAcceptableOrUnknown(data['ai_hint']!, _aiHintMeta),
      );
    }
    if (data.containsKey('parent_reply')) {
      context.handle(
        _parentReplyMeta,
        parentReply.isAcceptableOrUnknown(
          data['parent_reply']!,
          _parentReplyMeta,
        ),
      );
    }
    if (data.containsKey('replied_by')) {
      context.handle(
        _repliedByMeta,
        repliedBy.isAcceptableOrUnknown(data['replied_by']!, _repliedByMeta),
      );
    }
    if (data.containsKey('replied_at')) {
      context.handle(
        _repliedAtMeta,
        repliedAt.isAcceptableOrUnknown(data['replied_at']!, _repliedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HeartActivity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HeartActivity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      ),
      photoKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_key'],
      ),
      aiHint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_hint'],
      ),
      parentReply: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_reply'],
      ),
      repliedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}replied_by'],
      ),
      repliedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}replied_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $HeartActivitiesTable createAlias(String alias) {
    return $HeartActivitiesTable(attachedDatabase, alias);
  }
}

class HeartActivity extends DataClass implements Insertable<HeartActivity> {
  final String id;
  final String childId;

  /// 'english'(영어 일기) | 'reading'(독서 기록) | 'mind'(마음 일기·감사) | 'made'(만든 것)
  final String type;
  final DateTime date;
  final String? title;
  final String? body;
  final String? photoKey;
  final String? aiHint;
  final String? parentReply;
  final String? repliedBy;
  final DateTime? repliedAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const HeartActivity({
    required this.id,
    required this.childId,
    required this.type,
    required this.date,
    this.title,
    this.body,
    this.photoKey,
    this.aiHint,
    this.parentReply,
    this.repliedBy,
    this.repliedAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['type'] = Variable<String>(type);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || body != null) {
      map['body'] = Variable<String>(body);
    }
    if (!nullToAbsent || photoKey != null) {
      map['photo_key'] = Variable<String>(photoKey);
    }
    if (!nullToAbsent || aiHint != null) {
      map['ai_hint'] = Variable<String>(aiHint);
    }
    if (!nullToAbsent || parentReply != null) {
      map['parent_reply'] = Variable<String>(parentReply);
    }
    if (!nullToAbsent || repliedBy != null) {
      map['replied_by'] = Variable<String>(repliedBy);
    }
    if (!nullToAbsent || repliedAt != null) {
      map['replied_at'] = Variable<DateTime>(repliedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  HeartActivitiesCompanion toCompanion(bool nullToAbsent) {
    return HeartActivitiesCompanion(
      id: Value(id),
      childId: Value(childId),
      type: Value(type),
      date: Value(date),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
      photoKey: photoKey == null && nullToAbsent
          ? const Value.absent()
          : Value(photoKey),
      aiHint: aiHint == null && nullToAbsent
          ? const Value.absent()
          : Value(aiHint),
      parentReply: parentReply == null && nullToAbsent
          ? const Value.absent()
          : Value(parentReply),
      repliedBy: repliedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(repliedBy),
      repliedAt: repliedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(repliedAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory HeartActivity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HeartActivity(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      type: serializer.fromJson<String>(json['type']),
      date: serializer.fromJson<DateTime>(json['date']),
      title: serializer.fromJson<String?>(json['title']),
      body: serializer.fromJson<String?>(json['body']),
      photoKey: serializer.fromJson<String?>(json['photoKey']),
      aiHint: serializer.fromJson<String?>(json['aiHint']),
      parentReply: serializer.fromJson<String?>(json['parentReply']),
      repliedBy: serializer.fromJson<String?>(json['repliedBy']),
      repliedAt: serializer.fromJson<DateTime?>(json['repliedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'type': serializer.toJson<String>(type),
      'date': serializer.toJson<DateTime>(date),
      'title': serializer.toJson<String?>(title),
      'body': serializer.toJson<String?>(body),
      'photoKey': serializer.toJson<String?>(photoKey),
      'aiHint': serializer.toJson<String?>(aiHint),
      'parentReply': serializer.toJson<String?>(parentReply),
      'repliedBy': serializer.toJson<String?>(repliedBy),
      'repliedAt': serializer.toJson<DateTime?>(repliedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  HeartActivity copyWith({
    String? id,
    String? childId,
    String? type,
    DateTime? date,
    Value<String?> title = const Value.absent(),
    Value<String?> body = const Value.absent(),
    Value<String?> photoKey = const Value.absent(),
    Value<String?> aiHint = const Value.absent(),
    Value<String?> parentReply = const Value.absent(),
    Value<String?> repliedBy = const Value.absent(),
    Value<DateTime?> repliedAt = const Value.absent(),
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => HeartActivity(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    type: type ?? this.type,
    date: date ?? this.date,
    title: title.present ? title.value : this.title,
    body: body.present ? body.value : this.body,
    photoKey: photoKey.present ? photoKey.value : this.photoKey,
    aiHint: aiHint.present ? aiHint.value : this.aiHint,
    parentReply: parentReply.present ? parentReply.value : this.parentReply,
    repliedBy: repliedBy.present ? repliedBy.value : this.repliedBy,
    repliedAt: repliedAt.present ? repliedAt.value : this.repliedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  HeartActivity copyWithCompanion(HeartActivitiesCompanion data) {
    return HeartActivity(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      type: data.type.present ? data.type.value : this.type,
      date: data.date.present ? data.date.value : this.date,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      photoKey: data.photoKey.present ? data.photoKey.value : this.photoKey,
      aiHint: data.aiHint.present ? data.aiHint.value : this.aiHint,
      parentReply: data.parentReply.present
          ? data.parentReply.value
          : this.parentReply,
      repliedBy: data.repliedBy.present ? data.repliedBy.value : this.repliedBy,
      repliedAt: data.repliedAt.present ? data.repliedAt.value : this.repliedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HeartActivity(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('type: $type, ')
          ..write('date: $date, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('photoKey: $photoKey, ')
          ..write('aiHint: $aiHint, ')
          ..write('parentReply: $parentReply, ')
          ..write('repliedBy: $repliedBy, ')
          ..write('repliedAt: $repliedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    type,
    date,
    title,
    body,
    photoKey,
    aiHint,
    parentReply,
    repliedBy,
    repliedAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HeartActivity &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.type == this.type &&
          other.date == this.date &&
          other.title == this.title &&
          other.body == this.body &&
          other.photoKey == this.photoKey &&
          other.aiHint == this.aiHint &&
          other.parentReply == this.parentReply &&
          other.repliedBy == this.repliedBy &&
          other.repliedAt == this.repliedAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class HeartActivitiesCompanion extends UpdateCompanion<HeartActivity> {
  final Value<String> id;
  final Value<String> childId;
  final Value<String> type;
  final Value<DateTime> date;
  final Value<String?> title;
  final Value<String?> body;
  final Value<String?> photoKey;
  final Value<String?> aiHint;
  final Value<String?> parentReply;
  final Value<String?> repliedBy;
  final Value<DateTime?> repliedAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const HeartActivitiesCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.type = const Value.absent(),
    this.date = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.photoKey = const Value.absent(),
    this.aiHint = const Value.absent(),
    this.parentReply = const Value.absent(),
    this.repliedBy = const Value.absent(),
    this.repliedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HeartActivitiesCompanion.insert({
    required String id,
    required String childId,
    required String type,
    required DateTime date,
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.photoKey = const Value.absent(),
    this.aiHint = const Value.absent(),
    this.parentReply = const Value.absent(),
    this.repliedBy = const Value.absent(),
    this.repliedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       type = Value(type),
       date = Value(date);
  static Insertable<HeartActivity> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<String>? type,
    Expression<DateTime>? date,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? photoKey,
    Expression<String>? aiHint,
    Expression<String>? parentReply,
    Expression<String>? repliedBy,
    Expression<DateTime>? repliedAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (type != null) 'type': type,
      if (date != null) 'date': date,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (photoKey != null) 'photo_key': photoKey,
      if (aiHint != null) 'ai_hint': aiHint,
      if (parentReply != null) 'parent_reply': parentReply,
      if (repliedBy != null) 'replied_by': repliedBy,
      if (repliedAt != null) 'replied_at': repliedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HeartActivitiesCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<String>? type,
    Value<DateTime>? date,
    Value<String?>? title,
    Value<String?>? body,
    Value<String?>? photoKey,
    Value<String?>? aiHint,
    Value<String?>? parentReply,
    Value<String?>? repliedBy,
    Value<DateTime?>? repliedAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return HeartActivitiesCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      type: type ?? this.type,
      date: date ?? this.date,
      title: title ?? this.title,
      body: body ?? this.body,
      photoKey: photoKey ?? this.photoKey,
      aiHint: aiHint ?? this.aiHint,
      parentReply: parentReply ?? this.parentReply,
      repliedBy: repliedBy ?? this.repliedBy,
      repliedAt: repliedAt ?? this.repliedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (photoKey.present) {
      map['photo_key'] = Variable<String>(photoKey.value);
    }
    if (aiHint.present) {
      map['ai_hint'] = Variable<String>(aiHint.value);
    }
    if (parentReply.present) {
      map['parent_reply'] = Variable<String>(parentReply.value);
    }
    if (repliedBy.present) {
      map['replied_by'] = Variable<String>(repliedBy.value);
    }
    if (repliedAt.present) {
      map['replied_at'] = Variable<DateTime>(repliedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HeartActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('type: $type, ')
          ..write('date: $date, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('photoKey: $photoKey, ')
          ..write('aiHint: $aiHint, ')
          ..write('parentReply: $parentReply, ')
          ..write('repliedBy: $repliedBy, ')
          ..write('repliedAt: $repliedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HeartSeasonsTable extends HeartSeasons
    with TableInfo<$HeartSeasonsTable, HeartSeason> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HeartSeasonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _powerMeta = const VerificationMeta('power');
  @override
  late final GeneratedColumn<int> power = GeneratedColumn<int>(
    'power',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _askedAtMeta = const VerificationMeta(
    'askedAt',
  );
  @override
  late final GeneratedColumn<DateTime> askedAt = GeneratedColumn<DateTime>(
    'asked_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    childId,
    power,
    title,
    startedAt,
    endedAt,
    askedAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'heart_seasons';
  @override
  VerificationContext validateIntegrity(
    Insertable<HeartSeason> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('power')) {
      context.handle(
        _powerMeta,
        power.isAcceptableOrUnknown(data['power']!, _powerMeta),
      );
    } else if (isInserting) {
      context.missing(_powerMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('asked_at')) {
      context.handle(
        _askedAtMeta,
        askedAt.isAcceptableOrUnknown(data['asked_at']!, _askedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HeartSeason map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HeartSeason(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      power: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}power'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      askedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}asked_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $HeartSeasonsTable createAlias(String alias) {
    return $HeartSeasonsTable(attachedDatabase, alias);
  }
}

class HeartSeason extends DataClass implements Insertable<HeartSeason> {
  final String id;
  final String childId;
  final int power;
  final String title;
  final DateTime startedAt;
  final DateTime? endedAt;

  /// 부모에게 "바꿀까요?"를 마지막으로 물어본 날
  final DateTime? askedAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const HeartSeason({
    required this.id,
    required this.childId,
    required this.power,
    required this.title,
    required this.startedAt,
    this.endedAt,
    this.askedAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['child_id'] = Variable<String>(childId);
    map['power'] = Variable<int>(power);
    map['title'] = Variable<String>(title);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    if (!nullToAbsent || askedAt != null) {
      map['asked_at'] = Variable<DateTime>(askedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  HeartSeasonsCompanion toCompanion(bool nullToAbsent) {
    return HeartSeasonsCompanion(
      id: Value(id),
      childId: Value(childId),
      power: Value(power),
      title: Value(title),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      askedAt: askedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(askedAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory HeartSeason.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HeartSeason(
      id: serializer.fromJson<String>(json['id']),
      childId: serializer.fromJson<String>(json['childId']),
      power: serializer.fromJson<int>(json['power']),
      title: serializer.fromJson<String>(json['title']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      askedAt: serializer.fromJson<DateTime?>(json['askedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'childId': serializer.toJson<String>(childId),
      'power': serializer.toJson<int>(power),
      'title': serializer.toJson<String>(title),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'askedAt': serializer.toJson<DateTime?>(askedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  HeartSeason copyWith({
    String? id,
    String? childId,
    int? power,
    String? title,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    Value<DateTime?> askedAt = const Value.absent(),
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => HeartSeason(
    id: id ?? this.id,
    childId: childId ?? this.childId,
    power: power ?? this.power,
    title: title ?? this.title,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    askedAt: askedAt.present ? askedAt.value : this.askedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  HeartSeason copyWithCompanion(HeartSeasonsCompanion data) {
    return HeartSeason(
      id: data.id.present ? data.id.value : this.id,
      childId: data.childId.present ? data.childId.value : this.childId,
      power: data.power.present ? data.power.value : this.power,
      title: data.title.present ? data.title.value : this.title,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      askedAt: data.askedAt.present ? data.askedAt.value : this.askedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HeartSeason(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('power: $power, ')
          ..write('title: $title, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('askedAt: $askedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    childId,
    power,
    title,
    startedAt,
    endedAt,
    askedAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HeartSeason &&
          other.id == this.id &&
          other.childId == this.childId &&
          other.power == this.power &&
          other.title == this.title &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.askedAt == this.askedAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class HeartSeasonsCompanion extends UpdateCompanion<HeartSeason> {
  final Value<String> id;
  final Value<String> childId;
  final Value<int> power;
  final Value<String> title;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<DateTime?> askedAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const HeartSeasonsCompanion({
    this.id = const Value.absent(),
    this.childId = const Value.absent(),
    this.power = const Value.absent(),
    this.title = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.askedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HeartSeasonsCompanion.insert({
    required String id,
    required String childId,
    required int power,
    required String title,
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.askedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       childId = Value(childId),
       power = Value(power),
       title = Value(title);
  static Insertable<HeartSeason> custom({
    Expression<String>? id,
    Expression<String>? childId,
    Expression<int>? power,
    Expression<String>? title,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<DateTime>? askedAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (childId != null) 'child_id': childId,
      if (power != null) 'power': power,
      if (title != null) 'title': title,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (askedAt != null) 'asked_at': askedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HeartSeasonsCompanion copyWith({
    Value<String>? id,
    Value<String>? childId,
    Value<int>? power,
    Value<String>? title,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<DateTime?>? askedAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return HeartSeasonsCompanion(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      power: power ?? this.power,
      title: title ?? this.title,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      askedAt: askedAt ?? this.askedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (power.present) {
      map['power'] = Variable<int>(power.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (askedAt.present) {
      map['asked_at'] = Variable<DateTime>(askedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HeartSeasonsCompanion(')
          ..write('id: $id, ')
          ..write('childId: $childId, ')
          ..write('power: $power, ')
          ..write('title: $title, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('askedAt: $askedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ChildrenTable children = $ChildrenTable(this);
  late final $AllowanceSchedulesTable allowanceSchedules =
      $AllowanceSchedulesTable(this);
  late final $TransactionEntriesTable transactionEntries =
      $TransactionEntriesTable(this);
  late final $StockTransfersTable stockTransfers = $StockTransfersTable(this);
  late final $ChangeLogsTable changeLogs = $ChangeLogsTable(this);
  late final $GoalsTable goals = $GoalsTable(this);
  late final $AllowanceRatesTable allowanceRates = $AllowanceRatesTable(this);
  late final $RequestsTable requests = $RequestsTable(this);
  late final $TiersTable tiers = $TiersTable(this);
  late final $PromisesTable promises = $PromisesTable(this);
  late final $PromiseCommentsTable promiseComments = $PromiseCommentsTable(
    this,
  );
  late final $QuizAttemptsTable quizAttempts = $QuizAttemptsTable(this);
  late final $InvestmentsTable investments = $InvestmentsTable(this);
  late final $InvestTradesTable investTrades = $InvestTradesTable(this);
  late final $HeartTasksTable heartTasks = $HeartTasksTable(this);
  late final $HeartDaysTable heartDays = $HeartDaysTable(this);
  late final $HeartChecksTable heartChecks = $HeartChecksTable(this);
  late final $HeartLedgerTable heartLedger = $HeartLedgerTable(this);
  late final $WishesTable wishes = $WishesTable(this);
  late final $WishOrdersTable wishOrders = $WishOrdersTable(this);
  late final $HeartNotesTable heartNotes = $HeartNotesTable(this);
  late final $HeartActivitiesTable heartActivities = $HeartActivitiesTable(
    this,
  );
  late final $HeartSeasonsTable heartSeasons = $HeartSeasonsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    children,
    allowanceSchedules,
    transactionEntries,
    stockTransfers,
    changeLogs,
    goals,
    allowanceRates,
    requests,
    tiers,
    promises,
    promiseComments,
    quizAttempts,
    investments,
    investTrades,
    heartTasks,
    heartDays,
    heartChecks,
    heartLedger,
    wishes,
    wishOrders,
    heartNotes,
    heartActivities,
    heartSeasons,
  ];
}

typedef $$ChildrenTableCreateCompanionBuilder =
    ChildrenCompanion Function({
      required String id,
      required String name,
      Value<String?> stockAccountLabel,
      Value<String?> avatarPath,
      Value<int> weeklyAllowanceDefault,
      Value<int> payDayOfWeek,
      Value<int> autoTransferThreshold,
      Value<bool> bonusEnabled,
      Value<int> bonusDayOfWeek,
      Value<int> bonusThreshold,
      Value<int> bonusAmount,
      Value<bool> interestEnabled,
      Value<double> interestPercent,
      Value<int> interestPeriod,
      Value<bool> interestUseBankRate,
      Value<double> interestMultiplier,
      Value<int> quizReward,
      Value<double> investLimitPercent,
      Value<bool> heartEnabled,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$ChildrenTableUpdateCompanionBuilder =
    ChildrenCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> stockAccountLabel,
      Value<String?> avatarPath,
      Value<int> weeklyAllowanceDefault,
      Value<int> payDayOfWeek,
      Value<int> autoTransferThreshold,
      Value<bool> bonusEnabled,
      Value<int> bonusDayOfWeek,
      Value<int> bonusThreshold,
      Value<int> bonusAmount,
      Value<bool> interestEnabled,
      Value<double> interestPercent,
      Value<int> interestPeriod,
      Value<bool> interestUseBankRate,
      Value<double> interestMultiplier,
      Value<int> quizReward,
      Value<double> investLimitPercent,
      Value<bool> heartEnabled,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$ChildrenTableFilterComposer
    extends Composer<_$AppDatabase, $ChildrenTable> {
  $$ChildrenTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stockAccountLabel => $composableBuilder(
    column: $table.stockAccountLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeklyAllowanceDefault => $composableBuilder(
    column: $table.weeklyAllowanceDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get payDayOfWeek => $composableBuilder(
    column: $table.payDayOfWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get autoTransferThreshold => $composableBuilder(
    column: $table.autoTransferThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get bonusEnabled => $composableBuilder(
    column: $table.bonusEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bonusDayOfWeek => $composableBuilder(
    column: $table.bonusDayOfWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bonusThreshold => $composableBuilder(
    column: $table.bonusThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bonusAmount => $composableBuilder(
    column: $table.bonusAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get interestEnabled => $composableBuilder(
    column: $table.interestEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get interestPercent => $composableBuilder(
    column: $table.interestPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get interestPeriod => $composableBuilder(
    column: $table.interestPeriod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get interestUseBankRate => $composableBuilder(
    column: $table.interestUseBankRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get interestMultiplier => $composableBuilder(
    column: $table.interestMultiplier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quizReward => $composableBuilder(
    column: $table.quizReward,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get investLimitPercent => $composableBuilder(
    column: $table.investLimitPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get heartEnabled => $composableBuilder(
    column: $table.heartEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChildrenTableOrderingComposer
    extends Composer<_$AppDatabase, $ChildrenTable> {
  $$ChildrenTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stockAccountLabel => $composableBuilder(
    column: $table.stockAccountLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeklyAllowanceDefault => $composableBuilder(
    column: $table.weeklyAllowanceDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get payDayOfWeek => $composableBuilder(
    column: $table.payDayOfWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get autoTransferThreshold => $composableBuilder(
    column: $table.autoTransferThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get bonusEnabled => $composableBuilder(
    column: $table.bonusEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bonusDayOfWeek => $composableBuilder(
    column: $table.bonusDayOfWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bonusThreshold => $composableBuilder(
    column: $table.bonusThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bonusAmount => $composableBuilder(
    column: $table.bonusAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get interestEnabled => $composableBuilder(
    column: $table.interestEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get interestPercent => $composableBuilder(
    column: $table.interestPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get interestPeriod => $composableBuilder(
    column: $table.interestPeriod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get interestUseBankRate => $composableBuilder(
    column: $table.interestUseBankRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get interestMultiplier => $composableBuilder(
    column: $table.interestMultiplier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quizReward => $composableBuilder(
    column: $table.quizReward,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get investLimitPercent => $composableBuilder(
    column: $table.investLimitPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get heartEnabled => $composableBuilder(
    column: $table.heartEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChildrenTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChildrenTable> {
  $$ChildrenTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get stockAccountLabel => $composableBuilder(
    column: $table.stockAccountLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weeklyAllowanceDefault => $composableBuilder(
    column: $table.weeklyAllowanceDefault,
    builder: (column) => column,
  );

  GeneratedColumn<int> get payDayOfWeek => $composableBuilder(
    column: $table.payDayOfWeek,
    builder: (column) => column,
  );

  GeneratedColumn<int> get autoTransferThreshold => $composableBuilder(
    column: $table.autoTransferThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get bonusEnabled => $composableBuilder(
    column: $table.bonusEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bonusDayOfWeek => $composableBuilder(
    column: $table.bonusDayOfWeek,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bonusThreshold => $composableBuilder(
    column: $table.bonusThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bonusAmount => $composableBuilder(
    column: $table.bonusAmount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get interestEnabled => $composableBuilder(
    column: $table.interestEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<double> get interestPercent => $composableBuilder(
    column: $table.interestPercent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get interestPeriod => $composableBuilder(
    column: $table.interestPeriod,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get interestUseBankRate => $composableBuilder(
    column: $table.interestUseBankRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get interestMultiplier => $composableBuilder(
    column: $table.interestMultiplier,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quizReward => $composableBuilder(
    column: $table.quizReward,
    builder: (column) => column,
  );

  GeneratedColumn<double> get investLimitPercent => $composableBuilder(
    column: $table.investLimitPercent,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get heartEnabled => $composableBuilder(
    column: $table.heartEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ChildrenTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChildrenTable,
          Child,
          $$ChildrenTableFilterComposer,
          $$ChildrenTableOrderingComposer,
          $$ChildrenTableAnnotationComposer,
          $$ChildrenTableCreateCompanionBuilder,
          $$ChildrenTableUpdateCompanionBuilder,
          (Child, BaseReferences<_$AppDatabase, $ChildrenTable, Child>),
          Child,
          PrefetchHooks Function()
        > {
  $$ChildrenTableTableManager(_$AppDatabase db, $ChildrenTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChildrenTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChildrenTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChildrenTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> stockAccountLabel = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<int> weeklyAllowanceDefault = const Value.absent(),
                Value<int> payDayOfWeek = const Value.absent(),
                Value<int> autoTransferThreshold = const Value.absent(),
                Value<bool> bonusEnabled = const Value.absent(),
                Value<int> bonusDayOfWeek = const Value.absent(),
                Value<int> bonusThreshold = const Value.absent(),
                Value<int> bonusAmount = const Value.absent(),
                Value<bool> interestEnabled = const Value.absent(),
                Value<double> interestPercent = const Value.absent(),
                Value<int> interestPeriod = const Value.absent(),
                Value<bool> interestUseBankRate = const Value.absent(),
                Value<double> interestMultiplier = const Value.absent(),
                Value<int> quizReward = const Value.absent(),
                Value<double> investLimitPercent = const Value.absent(),
                Value<bool> heartEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChildrenCompanion(
                id: id,
                name: name,
                stockAccountLabel: stockAccountLabel,
                avatarPath: avatarPath,
                weeklyAllowanceDefault: weeklyAllowanceDefault,
                payDayOfWeek: payDayOfWeek,
                autoTransferThreshold: autoTransferThreshold,
                bonusEnabled: bonusEnabled,
                bonusDayOfWeek: bonusDayOfWeek,
                bonusThreshold: bonusThreshold,
                bonusAmount: bonusAmount,
                interestEnabled: interestEnabled,
                interestPercent: interestPercent,
                interestPeriod: interestPeriod,
                interestUseBankRate: interestUseBankRate,
                interestMultiplier: interestMultiplier,
                quizReward: quizReward,
                investLimitPercent: investLimitPercent,
                heartEnabled: heartEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> stockAccountLabel = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<int> weeklyAllowanceDefault = const Value.absent(),
                Value<int> payDayOfWeek = const Value.absent(),
                Value<int> autoTransferThreshold = const Value.absent(),
                Value<bool> bonusEnabled = const Value.absent(),
                Value<int> bonusDayOfWeek = const Value.absent(),
                Value<int> bonusThreshold = const Value.absent(),
                Value<int> bonusAmount = const Value.absent(),
                Value<bool> interestEnabled = const Value.absent(),
                Value<double> interestPercent = const Value.absent(),
                Value<int> interestPeriod = const Value.absent(),
                Value<bool> interestUseBankRate = const Value.absent(),
                Value<double> interestMultiplier = const Value.absent(),
                Value<int> quizReward = const Value.absent(),
                Value<double> investLimitPercent = const Value.absent(),
                Value<bool> heartEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChildrenCompanion.insert(
                id: id,
                name: name,
                stockAccountLabel: stockAccountLabel,
                avatarPath: avatarPath,
                weeklyAllowanceDefault: weeklyAllowanceDefault,
                payDayOfWeek: payDayOfWeek,
                autoTransferThreshold: autoTransferThreshold,
                bonusEnabled: bonusEnabled,
                bonusDayOfWeek: bonusDayOfWeek,
                bonusThreshold: bonusThreshold,
                bonusAmount: bonusAmount,
                interestEnabled: interestEnabled,
                interestPercent: interestPercent,
                interestPeriod: interestPeriod,
                interestUseBankRate: interestUseBankRate,
                interestMultiplier: interestMultiplier,
                quizReward: quizReward,
                investLimitPercent: investLimitPercent,
                heartEnabled: heartEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChildrenTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChildrenTable,
      Child,
      $$ChildrenTableFilterComposer,
      $$ChildrenTableOrderingComposer,
      $$ChildrenTableAnnotationComposer,
      $$ChildrenTableCreateCompanionBuilder,
      $$ChildrenTableUpdateCompanionBuilder,
      (Child, BaseReferences<_$AppDatabase, $ChildrenTable, Child>),
      Child,
      PrefetchHooks Function()
    >;
typedef $$AllowanceSchedulesTableCreateCompanionBuilder =
    AllowanceSchedulesCompanion Function({
      required String id,
      required String childId,
      required DateTime scheduledDate,
      required int amount,
      Value<bool> isPaid,
      Value<DateTime?> paidDate,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$AllowanceSchedulesTableUpdateCompanionBuilder =
    AllowanceSchedulesCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<DateTime> scheduledDate,
      Value<int> amount,
      Value<bool> isPaid,
      Value<DateTime?> paidDate,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$AllowanceSchedulesTableFilterComposer
    extends Composer<_$AppDatabase, $AllowanceSchedulesTable> {
  $$AllowanceSchedulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPaid => $composableBuilder(
    column: $table.isPaid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get paidDate => $composableBuilder(
    column: $table.paidDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AllowanceSchedulesTableOrderingComposer
    extends Composer<_$AppDatabase, $AllowanceSchedulesTable> {
  $$AllowanceSchedulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPaid => $composableBuilder(
    column: $table.isPaid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get paidDate => $composableBuilder(
    column: $table.paidDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AllowanceSchedulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AllowanceSchedulesTable> {
  $$AllowanceSchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<DateTime> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<bool> get isPaid =>
      $composableBuilder(column: $table.isPaid, builder: (column) => column);

  GeneratedColumn<DateTime> get paidDate =>
      $composableBuilder(column: $table.paidDate, builder: (column) => column);

  GeneratedColumn<String> get editedBy =>
      $composableBuilder(column: $table.editedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$AllowanceSchedulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AllowanceSchedulesTable,
          AllowanceSchedule,
          $$AllowanceSchedulesTableFilterComposer,
          $$AllowanceSchedulesTableOrderingComposer,
          $$AllowanceSchedulesTableAnnotationComposer,
          $$AllowanceSchedulesTableCreateCompanionBuilder,
          $$AllowanceSchedulesTableUpdateCompanionBuilder,
          (
            AllowanceSchedule,
            BaseReferences<
              _$AppDatabase,
              $AllowanceSchedulesTable,
              AllowanceSchedule
            >,
          ),
          AllowanceSchedule,
          PrefetchHooks Function()
        > {
  $$AllowanceSchedulesTableTableManager(
    _$AppDatabase db,
    $AllowanceSchedulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AllowanceSchedulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AllowanceSchedulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AllowanceSchedulesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<DateTime> scheduledDate = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<bool> isPaid = const Value.absent(),
                Value<DateTime?> paidDate = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AllowanceSchedulesCompanion(
                id: id,
                childId: childId,
                scheduledDate: scheduledDate,
                amount: amount,
                isPaid: isPaid,
                paidDate: paidDate,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required DateTime scheduledDate,
                required int amount,
                Value<bool> isPaid = const Value.absent(),
                Value<DateTime?> paidDate = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AllowanceSchedulesCompanion.insert(
                id: id,
                childId: childId,
                scheduledDate: scheduledDate,
                amount: amount,
                isPaid: isPaid,
                paidDate: paidDate,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AllowanceSchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AllowanceSchedulesTable,
      AllowanceSchedule,
      $$AllowanceSchedulesTableFilterComposer,
      $$AllowanceSchedulesTableOrderingComposer,
      $$AllowanceSchedulesTableAnnotationComposer,
      $$AllowanceSchedulesTableCreateCompanionBuilder,
      $$AllowanceSchedulesTableUpdateCompanionBuilder,
      (
        AllowanceSchedule,
        BaseReferences<
          _$AppDatabase,
          $AllowanceSchedulesTable,
          AllowanceSchedule
        >,
      ),
      AllowanceSchedule,
      PrefetchHooks Function()
    >;
typedef $$TransactionEntriesTableCreateCompanionBuilder =
    TransactionEntriesCompanion Function({
      required String id,
      required String childId,
      required DateTime date,
      required String flow,
      required String category,
      required int amount,
      Value<String?> memo,
      Value<String?> linkedScheduleId,
      Value<String?> giver,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$TransactionEntriesTableUpdateCompanionBuilder =
    TransactionEntriesCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<DateTime> date,
      Value<String> flow,
      Value<String> category,
      Value<int> amount,
      Value<String?> memo,
      Value<String?> linkedScheduleId,
      Value<String?> giver,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$TransactionEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionEntriesTable> {
  $$TransactionEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedScheduleId => $composableBuilder(
    column: $table.linkedScheduleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get giver => $composableBuilder(
    column: $table.giver,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionEntriesTable> {
  $$TransactionEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedScheduleId => $composableBuilder(
    column: $table.linkedScheduleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get giver => $composableBuilder(
    column: $table.giver,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionEntriesTable> {
  $$TransactionEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get flow =>
      $composableBuilder(column: $table.flow, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get memo =>
      $composableBuilder(column: $table.memo, builder: (column) => column);

  GeneratedColumn<String> get linkedScheduleId => $composableBuilder(
    column: $table.linkedScheduleId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get giver =>
      $composableBuilder(column: $table.giver, builder: (column) => column);

  GeneratedColumn<String> get editedBy =>
      $composableBuilder(column: $table.editedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$TransactionEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionEntriesTable,
          TransactionEntry,
          $$TransactionEntriesTableFilterComposer,
          $$TransactionEntriesTableOrderingComposer,
          $$TransactionEntriesTableAnnotationComposer,
          $$TransactionEntriesTableCreateCompanionBuilder,
          $$TransactionEntriesTableUpdateCompanionBuilder,
          (
            TransactionEntry,
            BaseReferences<
              _$AppDatabase,
              $TransactionEntriesTable,
              TransactionEntry
            >,
          ),
          TransactionEntry,
          PrefetchHooks Function()
        > {
  $$TransactionEntriesTableTableManager(
    _$AppDatabase db,
    $TransactionEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> flow = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> memo = const Value.absent(),
                Value<String?> linkedScheduleId = const Value.absent(),
                Value<String?> giver = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionEntriesCompanion(
                id: id,
                childId: childId,
                date: date,
                flow: flow,
                category: category,
                amount: amount,
                memo: memo,
                linkedScheduleId: linkedScheduleId,
                giver: giver,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required DateTime date,
                required String flow,
                required String category,
                required int amount,
                Value<String?> memo = const Value.absent(),
                Value<String?> linkedScheduleId = const Value.absent(),
                Value<String?> giver = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionEntriesCompanion.insert(
                id: id,
                childId: childId,
                date: date,
                flow: flow,
                category: category,
                amount: amount,
                memo: memo,
                linkedScheduleId: linkedScheduleId,
                giver: giver,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionEntriesTable,
      TransactionEntry,
      $$TransactionEntriesTableFilterComposer,
      $$TransactionEntriesTableOrderingComposer,
      $$TransactionEntriesTableAnnotationComposer,
      $$TransactionEntriesTableCreateCompanionBuilder,
      $$TransactionEntriesTableUpdateCompanionBuilder,
      (
        TransactionEntry,
        BaseReferences<
          _$AppDatabase,
          $TransactionEntriesTable,
          TransactionEntry
        >,
      ),
      TransactionEntry,
      PrefetchHooks Function()
    >;
typedef $$StockTransfersTableCreateCompanionBuilder =
    StockTransfersCompanion Function({
      required String id,
      required String childId,
      required DateTime date,
      required int amount,
      Value<String?> memo,
      Value<String?> ticker,
      Value<String?> companyName,
      Value<double?> shares,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$StockTransfersTableUpdateCompanionBuilder =
    StockTransfersCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<DateTime> date,
      Value<int> amount,
      Value<String?> memo,
      Value<String?> ticker,
      Value<String?> companyName,
      Value<double?> shares,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$StockTransfersTableFilterComposer
    extends Composer<_$AppDatabase, $StockTransfersTable> {
  $$StockTransfersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ticker => $composableBuilder(
    column: $table.ticker,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get shares => $composableBuilder(
    column: $table.shares,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StockTransfersTableOrderingComposer
    extends Composer<_$AppDatabase, $StockTransfersTable> {
  $$StockTransfersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ticker => $composableBuilder(
    column: $table.ticker,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get shares => $composableBuilder(
    column: $table.shares,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StockTransfersTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockTransfersTable> {
  $$StockTransfersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get memo =>
      $composableBuilder(column: $table.memo, builder: (column) => column);

  GeneratedColumn<String> get ticker =>
      $composableBuilder(column: $table.ticker, builder: (column) => column);

  GeneratedColumn<String> get companyName => $composableBuilder(
    column: $table.companyName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get shares =>
      $composableBuilder(column: $table.shares, builder: (column) => column);

  GeneratedColumn<String> get editedBy =>
      $composableBuilder(column: $table.editedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$StockTransfersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockTransfersTable,
          StockTransfer,
          $$StockTransfersTableFilterComposer,
          $$StockTransfersTableOrderingComposer,
          $$StockTransfersTableAnnotationComposer,
          $$StockTransfersTableCreateCompanionBuilder,
          $$StockTransfersTableUpdateCompanionBuilder,
          (
            StockTransfer,
            BaseReferences<_$AppDatabase, $StockTransfersTable, StockTransfer>,
          ),
          StockTransfer,
          PrefetchHooks Function()
        > {
  $$StockTransfersTableTableManager(
    _$AppDatabase db,
    $StockTransfersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockTransfersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockTransfersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockTransfersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> memo = const Value.absent(),
                Value<String?> ticker = const Value.absent(),
                Value<String?> companyName = const Value.absent(),
                Value<double?> shares = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockTransfersCompanion(
                id: id,
                childId: childId,
                date: date,
                amount: amount,
                memo: memo,
                ticker: ticker,
                companyName: companyName,
                shares: shares,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required DateTime date,
                required int amount,
                Value<String?> memo = const Value.absent(),
                Value<String?> ticker = const Value.absent(),
                Value<String?> companyName = const Value.absent(),
                Value<double?> shares = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockTransfersCompanion.insert(
                id: id,
                childId: childId,
                date: date,
                amount: amount,
                memo: memo,
                ticker: ticker,
                companyName: companyName,
                shares: shares,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StockTransfersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockTransfersTable,
      StockTransfer,
      $$StockTransfersTableFilterComposer,
      $$StockTransfersTableOrderingComposer,
      $$StockTransfersTableAnnotationComposer,
      $$StockTransfersTableCreateCompanionBuilder,
      $$StockTransfersTableUpdateCompanionBuilder,
      (
        StockTransfer,
        BaseReferences<_$AppDatabase, $StockTransfersTable, StockTransfer>,
      ),
      StockTransfer,
      PrefetchHooks Function()
    >;
typedef $$ChangeLogsTableCreateCompanionBuilder =
    ChangeLogsCompanion Function({
      required String id,
      required String entityType,
      required String entityId,
      required String editedBy,
      Value<DateTime> changedAt,
      required String summary,
      Value<int> rowid,
    });
typedef $$ChangeLogsTableUpdateCompanionBuilder =
    ChangeLogsCompanion Function({
      Value<String> id,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> editedBy,
      Value<DateTime> changedAt,
      Value<String> summary,
      Value<int> rowid,
    });

class $$ChangeLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ChangeLogsTable> {
  $$ChangeLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChangeLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChangeLogsTable> {
  $$ChangeLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChangeLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChangeLogsTable> {
  $$ChangeLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get editedBy =>
      $composableBuilder(column: $table.editedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get changedAt =>
      $composableBuilder(column: $table.changedAt, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);
}

class $$ChangeLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChangeLogsTable,
          ChangeLog,
          $$ChangeLogsTableFilterComposer,
          $$ChangeLogsTableOrderingComposer,
          $$ChangeLogsTableAnnotationComposer,
          $$ChangeLogsTableCreateCompanionBuilder,
          $$ChangeLogsTableUpdateCompanionBuilder,
          (
            ChangeLog,
            BaseReferences<_$AppDatabase, $ChangeLogsTable, ChangeLog>,
          ),
          ChangeLog,
          PrefetchHooks Function()
        > {
  $$ChangeLogsTableTableManager(_$AppDatabase db, $ChangeLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChangeLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChangeLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChangeLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> changedAt = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChangeLogsCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                editedBy: editedBy,
                changedAt: changedAt,
                summary: summary,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entityType,
                required String entityId,
                required String editedBy,
                Value<DateTime> changedAt = const Value.absent(),
                required String summary,
                Value<int> rowid = const Value.absent(),
              }) => ChangeLogsCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                editedBy: editedBy,
                changedAt: changedAt,
                summary: summary,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChangeLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChangeLogsTable,
      ChangeLog,
      $$ChangeLogsTableFilterComposer,
      $$ChangeLogsTableOrderingComposer,
      $$ChangeLogsTableAnnotationComposer,
      $$ChangeLogsTableCreateCompanionBuilder,
      $$ChangeLogsTableUpdateCompanionBuilder,
      (ChangeLog, BaseReferences<_$AppDatabase, $ChangeLogsTable, ChangeLog>),
      ChangeLog,
      PrefetchHooks Function()
    >;
typedef $$GoalsTableCreateCompanionBuilder =
    GoalsCompanion Function({
      required String id,
      required String childId,
      required String title,
      required int targetAmount,
      Value<DateTime> createdAt,
      Value<DateTime?> achievedAt,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$GoalsTableUpdateCompanionBuilder =
    GoalsCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<String> title,
      Value<int> targetAmount,
      Value<DateTime> createdAt,
      Value<DateTime?> achievedAt,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$GoalsTableFilterComposer extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get editedBy =>
      $composableBuilder(column: $table.editedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$GoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalsTable,
          Goal,
          $$GoalsTableFilterComposer,
          $$GoalsTableOrderingComposer,
          $$GoalsTableAnnotationComposer,
          $$GoalsTableCreateCompanionBuilder,
          $$GoalsTableUpdateCompanionBuilder,
          (Goal, BaseReferences<_$AppDatabase, $GoalsTable, Goal>),
          Goal,
          PrefetchHooks Function()
        > {
  $$GoalsTableTableManager(_$AppDatabase db, $GoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> targetAmount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> achievedAt = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion(
                id: id,
                childId: childId,
                title: title,
                targetAmount: targetAmount,
                createdAt: createdAt,
                achievedAt: achievedAt,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required String title,
                required int targetAmount,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> achievedAt = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion.insert(
                id: id,
                childId: childId,
                title: title,
                targetAmount: targetAmount,
                createdAt: createdAt,
                achievedAt: achievedAt,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalsTable,
      Goal,
      $$GoalsTableFilterComposer,
      $$GoalsTableOrderingComposer,
      $$GoalsTableAnnotationComposer,
      $$GoalsTableCreateCompanionBuilder,
      $$GoalsTableUpdateCompanionBuilder,
      (Goal, BaseReferences<_$AppDatabase, $GoalsTable, Goal>),
      Goal,
      PrefetchHooks Function()
    >;
typedef $$AllowanceRatesTableCreateCompanionBuilder =
    AllowanceRatesCompanion Function({
      required String id,
      required String childId,
      required int amount,
      Value<String?> note,
      Value<DateTime> changedAt,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$AllowanceRatesTableUpdateCompanionBuilder =
    AllowanceRatesCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<int> amount,
      Value<String?> note,
      Value<DateTime> changedAt,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$AllowanceRatesTableFilterComposer
    extends Composer<_$AppDatabase, $AllowanceRatesTable> {
  $$AllowanceRatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AllowanceRatesTableOrderingComposer
    extends Composer<_$AppDatabase, $AllowanceRatesTable> {
  $$AllowanceRatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AllowanceRatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AllowanceRatesTable> {
  $$AllowanceRatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get changedAt =>
      $composableBuilder(column: $table.changedAt, builder: (column) => column);

  GeneratedColumn<String> get editedBy =>
      $composableBuilder(column: $table.editedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$AllowanceRatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AllowanceRatesTable,
          AllowanceRate,
          $$AllowanceRatesTableFilterComposer,
          $$AllowanceRatesTableOrderingComposer,
          $$AllowanceRatesTableAnnotationComposer,
          $$AllowanceRatesTableCreateCompanionBuilder,
          $$AllowanceRatesTableUpdateCompanionBuilder,
          (
            AllowanceRate,
            BaseReferences<_$AppDatabase, $AllowanceRatesTable, AllowanceRate>,
          ),
          AllowanceRate,
          PrefetchHooks Function()
        > {
  $$AllowanceRatesTableTableManager(
    _$AppDatabase db,
    $AllowanceRatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AllowanceRatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AllowanceRatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AllowanceRatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> changedAt = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AllowanceRatesCompanion(
                id: id,
                childId: childId,
                amount: amount,
                note: note,
                changedAt: changedAt,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required int amount,
                Value<String?> note = const Value.absent(),
                Value<DateTime> changedAt = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AllowanceRatesCompanion.insert(
                id: id,
                childId: childId,
                amount: amount,
                note: note,
                changedAt: changedAt,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AllowanceRatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AllowanceRatesTable,
      AllowanceRate,
      $$AllowanceRatesTableFilterComposer,
      $$AllowanceRatesTableOrderingComposer,
      $$AllowanceRatesTableAnnotationComposer,
      $$AllowanceRatesTableCreateCompanionBuilder,
      $$AllowanceRatesTableUpdateCompanionBuilder,
      (
        AllowanceRate,
        BaseReferences<_$AppDatabase, $AllowanceRatesTable, AllowanceRate>,
      ),
      AllowanceRate,
      PrefetchHooks Function()
    >;
typedef $$RequestsTableCreateCompanionBuilder =
    RequestsCompanion Function({
      required String id,
      required String childId,
      required String type,
      Value<String?> title,
      Value<int> amount,
      Value<String?> memo,
      Value<String> status,
      Value<String> createdBy,
      Value<DateTime> createdAt,
      Value<String?> resolvedBy,
      Value<DateTime?> resolvedAt,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$RequestsTableUpdateCompanionBuilder =
    RequestsCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<String> type,
      Value<String?> title,
      Value<int> amount,
      Value<String?> memo,
      Value<String> status,
      Value<String> createdBy,
      Value<DateTime> createdAt,
      Value<String?> resolvedBy,
      Value<DateTime?> resolvedAt,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$RequestsTableFilterComposer
    extends Composer<_$AppDatabase, $RequestsTable> {
  $$RequestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resolvedBy => $composableBuilder(
    column: $table.resolvedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RequestsTableOrderingComposer
    extends Composer<_$AppDatabase, $RequestsTable> {
  $$RequestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resolvedBy => $composableBuilder(
    column: $table.resolvedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RequestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RequestsTable> {
  $$RequestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get memo =>
      $composableBuilder(column: $table.memo, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get resolvedBy => $composableBuilder(
    column: $table.resolvedBy,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get editedBy =>
      $composableBuilder(column: $table.editedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$RequestsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RequestsTable,
          Request,
          $$RequestsTableFilterComposer,
          $$RequestsTableOrderingComposer,
          $$RequestsTableAnnotationComposer,
          $$RequestsTableCreateCompanionBuilder,
          $$RequestsTableUpdateCompanionBuilder,
          (Request, BaseReferences<_$AppDatabase, $RequestsTable, Request>),
          Request,
          PrefetchHooks Function()
        > {
  $$RequestsTableTableManager(_$AppDatabase db, $RequestsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RequestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RequestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RequestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> memo = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> resolvedBy = const Value.absent(),
                Value<DateTime?> resolvedAt = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RequestsCompanion(
                id: id,
                childId: childId,
                type: type,
                title: title,
                amount: amount,
                memo: memo,
                status: status,
                createdBy: createdBy,
                createdAt: createdAt,
                resolvedBy: resolvedBy,
                resolvedAt: resolvedAt,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required String type,
                Value<String?> title = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> memo = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> resolvedBy = const Value.absent(),
                Value<DateTime?> resolvedAt = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RequestsCompanion.insert(
                id: id,
                childId: childId,
                type: type,
                title: title,
                amount: amount,
                memo: memo,
                status: status,
                createdBy: createdBy,
                createdAt: createdAt,
                resolvedBy: resolvedBy,
                resolvedAt: resolvedAt,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RequestsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RequestsTable,
      Request,
      $$RequestsTableFilterComposer,
      $$RequestsTableOrderingComposer,
      $$RequestsTableAnnotationComposer,
      $$RequestsTableCreateCompanionBuilder,
      $$RequestsTableUpdateCompanionBuilder,
      (Request, BaseReferences<_$AppDatabase, $RequestsTable, Request>),
      Request,
      PrefetchHooks Function()
    >;
typedef $$TiersTableCreateCompanionBuilder =
    TiersCompanion Function({
      required String id,
      required String kind,
      required int sortOrder,
      required int threshold,
      required String title,
      required String icon,
      Value<String?> reward,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$TiersTableUpdateCompanionBuilder =
    TiersCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<int> sortOrder,
      Value<int> threshold,
      Value<String> title,
      Value<String> icon,
      Value<String?> reward,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$TiersTableFilterComposer extends Composer<_$AppDatabase, $TiersTable> {
  $$TiersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get threshold => $composableBuilder(
    column: $table.threshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reward => $composableBuilder(
    column: $table.reward,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TiersTableOrderingComposer
    extends Composer<_$AppDatabase, $TiersTable> {
  $$TiersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get threshold => $composableBuilder(
    column: $table.threshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reward => $composableBuilder(
    column: $table.reward,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TiersTableAnnotationComposer
    extends Composer<_$AppDatabase, $TiersTable> {
  $$TiersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get threshold =>
      $composableBuilder(column: $table.threshold, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get reward =>
      $composableBuilder(column: $table.reward, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$TiersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TiersTable,
          Tier,
          $$TiersTableFilterComposer,
          $$TiersTableOrderingComposer,
          $$TiersTableAnnotationComposer,
          $$TiersTableCreateCompanionBuilder,
          $$TiersTableUpdateCompanionBuilder,
          (Tier, BaseReferences<_$AppDatabase, $TiersTable, Tier>),
          Tier,
          PrefetchHooks Function()
        > {
  $$TiersTableTableManager(_$AppDatabase db, $TiersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TiersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TiersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TiersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> threshold = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String?> reward = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TiersCompanion(
                id: id,
                kind: kind,
                sortOrder: sortOrder,
                threshold: threshold,
                title: title,
                icon: icon,
                reward: reward,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required int sortOrder,
                required int threshold,
                required String title,
                required String icon,
                Value<String?> reward = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TiersCompanion.insert(
                id: id,
                kind: kind,
                sortOrder: sortOrder,
                threshold: threshold,
                title: title,
                icon: icon,
                reward: reward,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TiersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TiersTable,
      Tier,
      $$TiersTableFilterComposer,
      $$TiersTableOrderingComposer,
      $$TiersTableAnnotationComposer,
      $$TiersTableCreateCompanionBuilder,
      $$TiersTableUpdateCompanionBuilder,
      (Tier, BaseReferences<_$AppDatabase, $TiersTable, Tier>),
      Tier,
      PrefetchHooks Function()
    >;
typedef $$PromisesTableCreateCompanionBuilder =
    PromisesCompanion Function({
      required String id,
      required String childId,
      required String title,
      Value<double> bonusPercent,
      Value<bool> enabled,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$PromisesTableUpdateCompanionBuilder =
    PromisesCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<String> title,
      Value<double> bonusPercent,
      Value<bool> enabled,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$PromisesTableFilterComposer
    extends Composer<_$AppDatabase, $PromisesTable> {
  $$PromisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bonusPercent => $composableBuilder(
    column: $table.bonusPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PromisesTableOrderingComposer
    extends Composer<_$AppDatabase, $PromisesTable> {
  $$PromisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bonusPercent => $composableBuilder(
    column: $table.bonusPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PromisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PromisesTable> {
  $$PromisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<double> get bonusPercent => $composableBuilder(
    column: $table.bonusPercent,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$PromisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PromisesTable,
          Promise,
          $$PromisesTableFilterComposer,
          $$PromisesTableOrderingComposer,
          $$PromisesTableAnnotationComposer,
          $$PromisesTableCreateCompanionBuilder,
          $$PromisesTableUpdateCompanionBuilder,
          (Promise, BaseReferences<_$AppDatabase, $PromisesTable, Promise>),
          Promise,
          PrefetchHooks Function()
        > {
  $$PromisesTableTableManager(_$AppDatabase db, $PromisesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PromisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PromisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PromisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<double> bonusPercent = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PromisesCompanion(
                id: id,
                childId: childId,
                title: title,
                bonusPercent: bonusPercent,
                enabled: enabled,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required String title,
                Value<double> bonusPercent = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PromisesCompanion.insert(
                id: id,
                childId: childId,
                title: title,
                bonusPercent: bonusPercent,
                enabled: enabled,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PromisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PromisesTable,
      Promise,
      $$PromisesTableFilterComposer,
      $$PromisesTableOrderingComposer,
      $$PromisesTableAnnotationComposer,
      $$PromisesTableCreateCompanionBuilder,
      $$PromisesTableUpdateCompanionBuilder,
      (Promise, BaseReferences<_$AppDatabase, $PromisesTable, Promise>),
      Promise,
      PrefetchHooks Function()
    >;
typedef $$PromiseCommentsTableCreateCompanionBuilder =
    PromiseCommentsCompanion Function({
      required String id,
      required String promiseId,
      required String childId,
      Value<String> author,
      Value<String> kind,
      Value<String?> message,
      Value<bool?> statusEnabled,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$PromiseCommentsTableUpdateCompanionBuilder =
    PromiseCommentsCompanion Function({
      Value<String> id,
      Value<String> promiseId,
      Value<String> childId,
      Value<String> author,
      Value<String> kind,
      Value<String?> message,
      Value<bool?> statusEnabled,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$PromiseCommentsTableFilterComposer
    extends Composer<_$AppDatabase, $PromiseCommentsTable> {
  $$PromiseCommentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get promiseId => $composableBuilder(
    column: $table.promiseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get statusEnabled => $composableBuilder(
    column: $table.statusEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PromiseCommentsTableOrderingComposer
    extends Composer<_$AppDatabase, $PromiseCommentsTable> {
  $$PromiseCommentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get promiseId => $composableBuilder(
    column: $table.promiseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get statusEnabled => $composableBuilder(
    column: $table.statusEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PromiseCommentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PromiseCommentsTable> {
  $$PromiseCommentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get promiseId =>
      $composableBuilder(column: $table.promiseId, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<bool> get statusEnabled => $composableBuilder(
    column: $table.statusEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$PromiseCommentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PromiseCommentsTable,
          PromiseComment,
          $$PromiseCommentsTableFilterComposer,
          $$PromiseCommentsTableOrderingComposer,
          $$PromiseCommentsTableAnnotationComposer,
          $$PromiseCommentsTableCreateCompanionBuilder,
          $$PromiseCommentsTableUpdateCompanionBuilder,
          (
            PromiseComment,
            BaseReferences<
              _$AppDatabase,
              $PromiseCommentsTable,
              PromiseComment
            >,
          ),
          PromiseComment,
          PrefetchHooks Function()
        > {
  $$PromiseCommentsTableTableManager(
    _$AppDatabase db,
    $PromiseCommentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PromiseCommentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PromiseCommentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PromiseCommentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> promiseId = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> message = const Value.absent(),
                Value<bool?> statusEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PromiseCommentsCompanion(
                id: id,
                promiseId: promiseId,
                childId: childId,
                author: author,
                kind: kind,
                message: message,
                statusEnabled: statusEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String promiseId,
                required String childId,
                Value<String> author = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> message = const Value.absent(),
                Value<bool?> statusEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PromiseCommentsCompanion.insert(
                id: id,
                promiseId: promiseId,
                childId: childId,
                author: author,
                kind: kind,
                message: message,
                statusEnabled: statusEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PromiseCommentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PromiseCommentsTable,
      PromiseComment,
      $$PromiseCommentsTableFilterComposer,
      $$PromiseCommentsTableOrderingComposer,
      $$PromiseCommentsTableAnnotationComposer,
      $$PromiseCommentsTableCreateCompanionBuilder,
      $$PromiseCommentsTableUpdateCompanionBuilder,
      (
        PromiseComment,
        BaseReferences<_$AppDatabase, $PromiseCommentsTable, PromiseComment>,
      ),
      PromiseComment,
      PrefetchHooks Function()
    >;
typedef $$QuizAttemptsTableCreateCompanionBuilder =
    QuizAttemptsCompanion Function({
      required String id,
      required String childId,
      required String questionId,
      required DateTime weekStart,
      Value<bool> firstTry,
      Value<bool> correct,
      Value<int?> pickedIndex,
      Value<int> reward,
      Value<DateTime> answeredAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$QuizAttemptsTableUpdateCompanionBuilder =
    QuizAttemptsCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<String> questionId,
      Value<DateTime> weekStart,
      Value<bool> firstTry,
      Value<bool> correct,
      Value<int?> pickedIndex,
      Value<int> reward,
      Value<DateTime> answeredAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$QuizAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $QuizAttemptsTable> {
  $$QuizAttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get firstTry => $composableBuilder(
    column: $table.firstTry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pickedIndex => $composableBuilder(
    column: $table.pickedIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reward => $composableBuilder(
    column: $table.reward,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuizAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuizAttemptsTable> {
  $$QuizAttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get firstTry => $composableBuilder(
    column: $table.firstTry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pickedIndex => $composableBuilder(
    column: $table.pickedIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reward => $composableBuilder(
    column: $table.reward,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuizAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuizAttemptsTable> {
  $$QuizAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumn<bool> get firstTry =>
      $composableBuilder(column: $table.firstTry, builder: (column) => column);

  GeneratedColumn<bool> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<int> get pickedIndex => $composableBuilder(
    column: $table.pickedIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reward =>
      $composableBuilder(column: $table.reward, builder: (column) => column);

  GeneratedColumn<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$QuizAttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuizAttemptsTable,
          QuizAttempt,
          $$QuizAttemptsTableFilterComposer,
          $$QuizAttemptsTableOrderingComposer,
          $$QuizAttemptsTableAnnotationComposer,
          $$QuizAttemptsTableCreateCompanionBuilder,
          $$QuizAttemptsTableUpdateCompanionBuilder,
          (
            QuizAttempt,
            BaseReferences<_$AppDatabase, $QuizAttemptsTable, QuizAttempt>,
          ),
          QuizAttempt,
          PrefetchHooks Function()
        > {
  $$QuizAttemptsTableTableManager(_$AppDatabase db, $QuizAttemptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<DateTime> weekStart = const Value.absent(),
                Value<bool> firstTry = const Value.absent(),
                Value<bool> correct = const Value.absent(),
                Value<int?> pickedIndex = const Value.absent(),
                Value<int> reward = const Value.absent(),
                Value<DateTime> answeredAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuizAttemptsCompanion(
                id: id,
                childId: childId,
                questionId: questionId,
                weekStart: weekStart,
                firstTry: firstTry,
                correct: correct,
                pickedIndex: pickedIndex,
                reward: reward,
                answeredAt: answeredAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required String questionId,
                required DateTime weekStart,
                Value<bool> firstTry = const Value.absent(),
                Value<bool> correct = const Value.absent(),
                Value<int?> pickedIndex = const Value.absent(),
                Value<int> reward = const Value.absent(),
                Value<DateTime> answeredAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuizAttemptsCompanion.insert(
                id: id,
                childId: childId,
                questionId: questionId,
                weekStart: weekStart,
                firstTry: firstTry,
                correct: correct,
                pickedIndex: pickedIndex,
                reward: reward,
                answeredAt: answeredAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuizAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuizAttemptsTable,
      QuizAttempt,
      $$QuizAttemptsTableFilterComposer,
      $$QuizAttemptsTableOrderingComposer,
      $$QuizAttemptsTableAnnotationComposer,
      $$QuizAttemptsTableCreateCompanionBuilder,
      $$QuizAttemptsTableUpdateCompanionBuilder,
      (
        QuizAttempt,
        BaseReferences<_$AppDatabase, $QuizAttemptsTable, QuizAttempt>,
      ),
      QuizAttempt,
      PrefetchHooks Function()
    >;
typedef $$InvestmentsTableCreateCompanionBuilder =
    InvestmentsCompanion Function({
      required String id,
      required String childId,
      required String indexKey,
      required String label,
      required String symbol,
      required int amount,
      required double buyValue,
      Value<DateTime> buyAt,
      Value<DateTime?> soldAt,
      Value<double?> sellValue,
      Value<int?> returned,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$InvestmentsTableUpdateCompanionBuilder =
    InvestmentsCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<String> indexKey,
      Value<String> label,
      Value<String> symbol,
      Value<int> amount,
      Value<double> buyValue,
      Value<DateTime> buyAt,
      Value<DateTime?> soldAt,
      Value<double?> sellValue,
      Value<int?> returned,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$InvestmentsTableFilterComposer
    extends Composer<_$AppDatabase, $InvestmentsTable> {
  $$InvestmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get indexKey => $composableBuilder(
    column: $table.indexKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get buyValue => $composableBuilder(
    column: $table.buyValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get buyAt => $composableBuilder(
    column: $table.buyAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get soldAt => $composableBuilder(
    column: $table.soldAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sellValue => $composableBuilder(
    column: $table.sellValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get returned => $composableBuilder(
    column: $table.returned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InvestmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $InvestmentsTable> {
  $$InvestmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get indexKey => $composableBuilder(
    column: $table.indexKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get buyValue => $composableBuilder(
    column: $table.buyValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get buyAt => $composableBuilder(
    column: $table.buyAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get soldAt => $composableBuilder(
    column: $table.soldAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sellValue => $composableBuilder(
    column: $table.sellValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get returned => $composableBuilder(
    column: $table.returned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InvestmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvestmentsTable> {
  $$InvestmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get indexKey =>
      $composableBuilder(column: $table.indexKey, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<double> get buyValue =>
      $composableBuilder(column: $table.buyValue, builder: (column) => column);

  GeneratedColumn<DateTime> get buyAt =>
      $composableBuilder(column: $table.buyAt, builder: (column) => column);

  GeneratedColumn<DateTime> get soldAt =>
      $composableBuilder(column: $table.soldAt, builder: (column) => column);

  GeneratedColumn<double> get sellValue =>
      $composableBuilder(column: $table.sellValue, builder: (column) => column);

  GeneratedColumn<int> get returned =>
      $composableBuilder(column: $table.returned, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$InvestmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvestmentsTable,
          Investment,
          $$InvestmentsTableFilterComposer,
          $$InvestmentsTableOrderingComposer,
          $$InvestmentsTableAnnotationComposer,
          $$InvestmentsTableCreateCompanionBuilder,
          $$InvestmentsTableUpdateCompanionBuilder,
          (
            Investment,
            BaseReferences<_$AppDatabase, $InvestmentsTable, Investment>,
          ),
          Investment,
          PrefetchHooks Function()
        > {
  $$InvestmentsTableTableManager(_$AppDatabase db, $InvestmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvestmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvestmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvestmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> indexKey = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> symbol = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<double> buyValue = const Value.absent(),
                Value<DateTime> buyAt = const Value.absent(),
                Value<DateTime?> soldAt = const Value.absent(),
                Value<double?> sellValue = const Value.absent(),
                Value<int?> returned = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvestmentsCompanion(
                id: id,
                childId: childId,
                indexKey: indexKey,
                label: label,
                symbol: symbol,
                amount: amount,
                buyValue: buyValue,
                buyAt: buyAt,
                soldAt: soldAt,
                sellValue: sellValue,
                returned: returned,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required String indexKey,
                required String label,
                required String symbol,
                required int amount,
                required double buyValue,
                Value<DateTime> buyAt = const Value.absent(),
                Value<DateTime?> soldAt = const Value.absent(),
                Value<double?> sellValue = const Value.absent(),
                Value<int?> returned = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvestmentsCompanion.insert(
                id: id,
                childId: childId,
                indexKey: indexKey,
                label: label,
                symbol: symbol,
                amount: amount,
                buyValue: buyValue,
                buyAt: buyAt,
                soldAt: soldAt,
                sellValue: sellValue,
                returned: returned,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InvestmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvestmentsTable,
      Investment,
      $$InvestmentsTableFilterComposer,
      $$InvestmentsTableOrderingComposer,
      $$InvestmentsTableAnnotationComposer,
      $$InvestmentsTableCreateCompanionBuilder,
      $$InvestmentsTableUpdateCompanionBuilder,
      (
        Investment,
        BaseReferences<_$AppDatabase, $InvestmentsTable, Investment>,
      ),
      Investment,
      PrefetchHooks Function()
    >;
typedef $$InvestTradesTableCreateCompanionBuilder =
    InvestTradesCompanion Function({
      required String id,
      required String childId,
      required String indexKey,
      required String label,
      required String symbol,
      required String kind,
      required int shares,
      required int pricePerShare,
      Value<int> fee,
      Value<double> indexValue,
      Value<DateTime> tradedAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$InvestTradesTableUpdateCompanionBuilder =
    InvestTradesCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<String> indexKey,
      Value<String> label,
      Value<String> symbol,
      Value<String> kind,
      Value<int> shares,
      Value<int> pricePerShare,
      Value<int> fee,
      Value<double> indexValue,
      Value<DateTime> tradedAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$InvestTradesTableFilterComposer
    extends Composer<_$AppDatabase, $InvestTradesTable> {
  $$InvestTradesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get indexKey => $composableBuilder(
    column: $table.indexKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shares => $composableBuilder(
    column: $table.shares,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pricePerShare => $composableBuilder(
    column: $table.pricePerShare,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get indexValue => $composableBuilder(
    column: $table.indexValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tradedAt => $composableBuilder(
    column: $table.tradedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InvestTradesTableOrderingComposer
    extends Composer<_$AppDatabase, $InvestTradesTable> {
  $$InvestTradesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get indexKey => $composableBuilder(
    column: $table.indexKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shares => $composableBuilder(
    column: $table.shares,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pricePerShare => $composableBuilder(
    column: $table.pricePerShare,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fee => $composableBuilder(
    column: $table.fee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get indexValue => $composableBuilder(
    column: $table.indexValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tradedAt => $composableBuilder(
    column: $table.tradedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InvestTradesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvestTradesTable> {
  $$InvestTradesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get indexKey =>
      $composableBuilder(column: $table.indexKey, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get shares =>
      $composableBuilder(column: $table.shares, builder: (column) => column);

  GeneratedColumn<int> get pricePerShare => $composableBuilder(
    column: $table.pricePerShare,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fee =>
      $composableBuilder(column: $table.fee, builder: (column) => column);

  GeneratedColumn<double> get indexValue => $composableBuilder(
    column: $table.indexValue,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get tradedAt =>
      $composableBuilder(column: $table.tradedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$InvestTradesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvestTradesTable,
          InvestTrade,
          $$InvestTradesTableFilterComposer,
          $$InvestTradesTableOrderingComposer,
          $$InvestTradesTableAnnotationComposer,
          $$InvestTradesTableCreateCompanionBuilder,
          $$InvestTradesTableUpdateCompanionBuilder,
          (
            InvestTrade,
            BaseReferences<_$AppDatabase, $InvestTradesTable, InvestTrade>,
          ),
          InvestTrade,
          PrefetchHooks Function()
        > {
  $$InvestTradesTableTableManager(_$AppDatabase db, $InvestTradesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvestTradesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvestTradesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvestTradesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> indexKey = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> symbol = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> shares = const Value.absent(),
                Value<int> pricePerShare = const Value.absent(),
                Value<int> fee = const Value.absent(),
                Value<double> indexValue = const Value.absent(),
                Value<DateTime> tradedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvestTradesCompanion(
                id: id,
                childId: childId,
                indexKey: indexKey,
                label: label,
                symbol: symbol,
                kind: kind,
                shares: shares,
                pricePerShare: pricePerShare,
                fee: fee,
                indexValue: indexValue,
                tradedAt: tradedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required String indexKey,
                required String label,
                required String symbol,
                required String kind,
                required int shares,
                required int pricePerShare,
                Value<int> fee = const Value.absent(),
                Value<double> indexValue = const Value.absent(),
                Value<DateTime> tradedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvestTradesCompanion.insert(
                id: id,
                childId: childId,
                indexKey: indexKey,
                label: label,
                symbol: symbol,
                kind: kind,
                shares: shares,
                pricePerShare: pricePerShare,
                fee: fee,
                indexValue: indexValue,
                tradedAt: tradedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InvestTradesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvestTradesTable,
      InvestTrade,
      $$InvestTradesTableFilterComposer,
      $$InvestTradesTableOrderingComposer,
      $$InvestTradesTableAnnotationComposer,
      $$InvestTradesTableCreateCompanionBuilder,
      $$InvestTradesTableUpdateCompanionBuilder,
      (
        InvestTrade,
        BaseReferences<_$AppDatabase, $InvestTradesTable, InvestTrade>,
      ),
      InvestTrade,
      PrefetchHooks Function()
    >;
typedef $$HeartTasksTableCreateCompanionBuilder =
    HeartTasksCompanion Function({
      required String id,
      required String childId,
      required String taskGroup,
      Value<int?> power,
      required String title,
      Value<String?> timeLabel,
      Value<int> weekdays,
      Value<int> hearts,
      Value<String> verify,
      Value<int> sortOrder,
      Value<DateTime> startedAt,
      Value<DateTime?> graduatedAt,
      Value<int> fadeStep,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$HeartTasksTableUpdateCompanionBuilder =
    HeartTasksCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<String> taskGroup,
      Value<int?> power,
      Value<String> title,
      Value<String?> timeLabel,
      Value<int> weekdays,
      Value<int> hearts,
      Value<String> verify,
      Value<int> sortOrder,
      Value<DateTime> startedAt,
      Value<DateTime?> graduatedAt,
      Value<int> fadeStep,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$HeartTasksTableFilterComposer
    extends Composer<_$AppDatabase, $HeartTasksTable> {
  $$HeartTasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskGroup => $composableBuilder(
    column: $table.taskGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get power => $composableBuilder(
    column: $table.power,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeLabel => $composableBuilder(
    column: $table.timeLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hearts => $composableBuilder(
    column: $table.hearts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verify => $composableBuilder(
    column: $table.verify,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get graduatedAt => $composableBuilder(
    column: $table.graduatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fadeStep => $composableBuilder(
    column: $table.fadeStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HeartTasksTableOrderingComposer
    extends Composer<_$AppDatabase, $HeartTasksTable> {
  $$HeartTasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskGroup => $composableBuilder(
    column: $table.taskGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get power => $composableBuilder(
    column: $table.power,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeLabel => $composableBuilder(
    column: $table.timeLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hearts => $composableBuilder(
    column: $table.hearts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verify => $composableBuilder(
    column: $table.verify,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get graduatedAt => $composableBuilder(
    column: $table.graduatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fadeStep => $composableBuilder(
    column: $table.fadeStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HeartTasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $HeartTasksTable> {
  $$HeartTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get taskGroup =>
      $composableBuilder(column: $table.taskGroup, builder: (column) => column);

  GeneratedColumn<int> get power =>
      $composableBuilder(column: $table.power, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get timeLabel =>
      $composableBuilder(column: $table.timeLabel, builder: (column) => column);

  GeneratedColumn<int> get weekdays =>
      $composableBuilder(column: $table.weekdays, builder: (column) => column);

  GeneratedColumn<int> get hearts =>
      $composableBuilder(column: $table.hearts, builder: (column) => column);

  GeneratedColumn<String> get verify =>
      $composableBuilder(column: $table.verify, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get graduatedAt => $composableBuilder(
    column: $table.graduatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fadeStep =>
      $composableBuilder(column: $table.fadeStep, builder: (column) => column);

  GeneratedColumn<String> get editedBy =>
      $composableBuilder(column: $table.editedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$HeartTasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HeartTasksTable,
          HeartTask,
          $$HeartTasksTableFilterComposer,
          $$HeartTasksTableOrderingComposer,
          $$HeartTasksTableAnnotationComposer,
          $$HeartTasksTableCreateCompanionBuilder,
          $$HeartTasksTableUpdateCompanionBuilder,
          (
            HeartTask,
            BaseReferences<_$AppDatabase, $HeartTasksTable, HeartTask>,
          ),
          HeartTask,
          PrefetchHooks Function()
        > {
  $$HeartTasksTableTableManager(_$AppDatabase db, $HeartTasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HeartTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HeartTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HeartTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> taskGroup = const Value.absent(),
                Value<int?> power = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> timeLabel = const Value.absent(),
                Value<int> weekdays = const Value.absent(),
                Value<int> hearts = const Value.absent(),
                Value<String> verify = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> graduatedAt = const Value.absent(),
                Value<int> fadeStep = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeartTasksCompanion(
                id: id,
                childId: childId,
                taskGroup: taskGroup,
                power: power,
                title: title,
                timeLabel: timeLabel,
                weekdays: weekdays,
                hearts: hearts,
                verify: verify,
                sortOrder: sortOrder,
                startedAt: startedAt,
                graduatedAt: graduatedAt,
                fadeStep: fadeStep,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required String taskGroup,
                Value<int?> power = const Value.absent(),
                required String title,
                Value<String?> timeLabel = const Value.absent(),
                Value<int> weekdays = const Value.absent(),
                Value<int> hearts = const Value.absent(),
                Value<String> verify = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> graduatedAt = const Value.absent(),
                Value<int> fadeStep = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeartTasksCompanion.insert(
                id: id,
                childId: childId,
                taskGroup: taskGroup,
                power: power,
                title: title,
                timeLabel: timeLabel,
                weekdays: weekdays,
                hearts: hearts,
                verify: verify,
                sortOrder: sortOrder,
                startedAt: startedAt,
                graduatedAt: graduatedAt,
                fadeStep: fadeStep,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HeartTasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HeartTasksTable,
      HeartTask,
      $$HeartTasksTableFilterComposer,
      $$HeartTasksTableOrderingComposer,
      $$HeartTasksTableAnnotationComposer,
      $$HeartTasksTableCreateCompanionBuilder,
      $$HeartTasksTableUpdateCompanionBuilder,
      (HeartTask, BaseReferences<_$AppDatabase, $HeartTasksTable, HeartTask>),
      HeartTask,
      PrefetchHooks Function()
    >;
typedef $$HeartDaysTableCreateCompanionBuilder =
    HeartDaysCompanion Function({
      required String id,
      required String childId,
      required DateTime date,
      Value<bool> rest,
      Value<String> tasksSnapshot,
      Value<DateTime?> settledAt,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$HeartDaysTableUpdateCompanionBuilder =
    HeartDaysCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<DateTime> date,
      Value<bool> rest,
      Value<String> tasksSnapshot,
      Value<DateTime?> settledAt,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$HeartDaysTableFilterComposer
    extends Composer<_$AppDatabase, $HeartDaysTable> {
  $$HeartDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get rest => $composableBuilder(
    column: $table.rest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tasksSnapshot => $composableBuilder(
    column: $table.tasksSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get settledAt => $composableBuilder(
    column: $table.settledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HeartDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $HeartDaysTable> {
  $$HeartDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get rest => $composableBuilder(
    column: $table.rest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tasksSnapshot => $composableBuilder(
    column: $table.tasksSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get settledAt => $composableBuilder(
    column: $table.settledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HeartDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $HeartDaysTable> {
  $$HeartDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<bool> get rest =>
      $composableBuilder(column: $table.rest, builder: (column) => column);

  GeneratedColumn<String> get tasksSnapshot => $composableBuilder(
    column: $table.tasksSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get settledAt =>
      $composableBuilder(column: $table.settledAt, builder: (column) => column);

  GeneratedColumn<String> get editedBy =>
      $composableBuilder(column: $table.editedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$HeartDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HeartDaysTable,
          HeartDay,
          $$HeartDaysTableFilterComposer,
          $$HeartDaysTableOrderingComposer,
          $$HeartDaysTableAnnotationComposer,
          $$HeartDaysTableCreateCompanionBuilder,
          $$HeartDaysTableUpdateCompanionBuilder,
          (HeartDay, BaseReferences<_$AppDatabase, $HeartDaysTable, HeartDay>),
          HeartDay,
          PrefetchHooks Function()
        > {
  $$HeartDaysTableTableManager(_$AppDatabase db, $HeartDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HeartDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HeartDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HeartDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<bool> rest = const Value.absent(),
                Value<String> tasksSnapshot = const Value.absent(),
                Value<DateTime?> settledAt = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeartDaysCompanion(
                id: id,
                childId: childId,
                date: date,
                rest: rest,
                tasksSnapshot: tasksSnapshot,
                settledAt: settledAt,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required DateTime date,
                Value<bool> rest = const Value.absent(),
                Value<String> tasksSnapshot = const Value.absent(),
                Value<DateTime?> settledAt = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeartDaysCompanion.insert(
                id: id,
                childId: childId,
                date: date,
                rest: rest,
                tasksSnapshot: tasksSnapshot,
                settledAt: settledAt,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HeartDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HeartDaysTable,
      HeartDay,
      $$HeartDaysTableFilterComposer,
      $$HeartDaysTableOrderingComposer,
      $$HeartDaysTableAnnotationComposer,
      $$HeartDaysTableCreateCompanionBuilder,
      $$HeartDaysTableUpdateCompanionBuilder,
      (HeartDay, BaseReferences<_$AppDatabase, $HeartDaysTable, HeartDay>),
      HeartDay,
      PrefetchHooks Function()
    >;
typedef $$HeartChecksTableCreateCompanionBuilder =
    HeartChecksCompanion Function({
      required String id,
      required String childId,
      required DateTime date,
      required String taskId,
      Value<DateTime> checkedAt,
      Value<String> status,
      Value<String?> decidedBy,
      Value<DateTime?> decidedAt,
      Value<bool> autoApproved,
      Value<String?> memo,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$HeartChecksTableUpdateCompanionBuilder =
    HeartChecksCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<DateTime> date,
      Value<String> taskId,
      Value<DateTime> checkedAt,
      Value<String> status,
      Value<String?> decidedBy,
      Value<DateTime?> decidedAt,
      Value<bool> autoApproved,
      Value<String?> memo,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$HeartChecksTableFilterComposer
    extends Composer<_$AppDatabase, $HeartChecksTable> {
  $$HeartChecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decidedBy => $composableBuilder(
    column: $table.decidedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get decidedAt => $composableBuilder(
    column: $table.decidedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoApproved => $composableBuilder(
    column: $table.autoApproved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HeartChecksTableOrderingComposer
    extends Composer<_$AppDatabase, $HeartChecksTable> {
  $$HeartChecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decidedBy => $composableBuilder(
    column: $table.decidedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get decidedAt => $composableBuilder(
    column: $table.decidedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoApproved => $composableBuilder(
    column: $table.autoApproved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HeartChecksTableAnnotationComposer
    extends Composer<_$AppDatabase, $HeartChecksTable> {
  $$HeartChecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<DateTime> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get decidedBy =>
      $composableBuilder(column: $table.decidedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get decidedAt =>
      $composableBuilder(column: $table.decidedAt, builder: (column) => column);

  GeneratedColumn<bool> get autoApproved => $composableBuilder(
    column: $table.autoApproved,
    builder: (column) => column,
  );

  GeneratedColumn<String> get memo =>
      $composableBuilder(column: $table.memo, builder: (column) => column);

  GeneratedColumn<String> get editedBy =>
      $composableBuilder(column: $table.editedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$HeartChecksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HeartChecksTable,
          HeartCheck,
          $$HeartChecksTableFilterComposer,
          $$HeartChecksTableOrderingComposer,
          $$HeartChecksTableAnnotationComposer,
          $$HeartChecksTableCreateCompanionBuilder,
          $$HeartChecksTableUpdateCompanionBuilder,
          (
            HeartCheck,
            BaseReferences<_$AppDatabase, $HeartChecksTable, HeartCheck>,
          ),
          HeartCheck,
          PrefetchHooks Function()
        > {
  $$HeartChecksTableTableManager(_$AppDatabase db, $HeartChecksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HeartChecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HeartChecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HeartChecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<DateTime> checkedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> decidedBy = const Value.absent(),
                Value<DateTime?> decidedAt = const Value.absent(),
                Value<bool> autoApproved = const Value.absent(),
                Value<String?> memo = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeartChecksCompanion(
                id: id,
                childId: childId,
                date: date,
                taskId: taskId,
                checkedAt: checkedAt,
                status: status,
                decidedBy: decidedBy,
                decidedAt: decidedAt,
                autoApproved: autoApproved,
                memo: memo,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required DateTime date,
                required String taskId,
                Value<DateTime> checkedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> decidedBy = const Value.absent(),
                Value<DateTime?> decidedAt = const Value.absent(),
                Value<bool> autoApproved = const Value.absent(),
                Value<String?> memo = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeartChecksCompanion.insert(
                id: id,
                childId: childId,
                date: date,
                taskId: taskId,
                checkedAt: checkedAt,
                status: status,
                decidedBy: decidedBy,
                decidedAt: decidedAt,
                autoApproved: autoApproved,
                memo: memo,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HeartChecksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HeartChecksTable,
      HeartCheck,
      $$HeartChecksTableFilterComposer,
      $$HeartChecksTableOrderingComposer,
      $$HeartChecksTableAnnotationComposer,
      $$HeartChecksTableCreateCompanionBuilder,
      $$HeartChecksTableUpdateCompanionBuilder,
      (
        HeartCheck,
        BaseReferences<_$AppDatabase, $HeartChecksTable, HeartCheck>,
      ),
      HeartCheck,
      PrefetchHooks Function()
    >;
typedef $$HeartLedgerTableCreateCompanionBuilder =
    HeartLedgerCompanion Function({
      required String id,
      required String childId,
      required DateTime date,
      required String kind,
      required String source,
      required int amount,
      Value<String?> refId,
      Value<String?> reason,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$HeartLedgerTableUpdateCompanionBuilder =
    HeartLedgerCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<DateTime> date,
      Value<String> kind,
      Value<String> source,
      Value<int> amount,
      Value<String?> refId,
      Value<String?> reason,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$HeartLedgerTableFilterComposer
    extends Composer<_$AppDatabase, $HeartLedgerTable> {
  $$HeartLedgerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refId => $composableBuilder(
    column: $table.refId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HeartLedgerTableOrderingComposer
    extends Composer<_$AppDatabase, $HeartLedgerTable> {
  $$HeartLedgerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refId => $composableBuilder(
    column: $table.refId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HeartLedgerTableAnnotationComposer
    extends Composer<_$AppDatabase, $HeartLedgerTable> {
  $$HeartLedgerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get refId =>
      $composableBuilder(column: $table.refId, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get editedBy =>
      $composableBuilder(column: $table.editedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$HeartLedgerTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HeartLedgerTable,
          HeartLedgerEntry,
          $$HeartLedgerTableFilterComposer,
          $$HeartLedgerTableOrderingComposer,
          $$HeartLedgerTableAnnotationComposer,
          $$HeartLedgerTableCreateCompanionBuilder,
          $$HeartLedgerTableUpdateCompanionBuilder,
          (
            HeartLedgerEntry,
            BaseReferences<_$AppDatabase, $HeartLedgerTable, HeartLedgerEntry>,
          ),
          HeartLedgerEntry,
          PrefetchHooks Function()
        > {
  $$HeartLedgerTableTableManager(_$AppDatabase db, $HeartLedgerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HeartLedgerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HeartLedgerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HeartLedgerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> refId = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeartLedgerCompanion(
                id: id,
                childId: childId,
                date: date,
                kind: kind,
                source: source,
                amount: amount,
                refId: refId,
                reason: reason,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required DateTime date,
                required String kind,
                required String source,
                required int amount,
                Value<String?> refId = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeartLedgerCompanion.insert(
                id: id,
                childId: childId,
                date: date,
                kind: kind,
                source: source,
                amount: amount,
                refId: refId,
                reason: reason,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HeartLedgerTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HeartLedgerTable,
      HeartLedgerEntry,
      $$HeartLedgerTableFilterComposer,
      $$HeartLedgerTableOrderingComposer,
      $$HeartLedgerTableAnnotationComposer,
      $$HeartLedgerTableCreateCompanionBuilder,
      $$HeartLedgerTableUpdateCompanionBuilder,
      (
        HeartLedgerEntry,
        BaseReferences<_$AppDatabase, $HeartLedgerTable, HeartLedgerEntry>,
      ),
      HeartLedgerEntry,
      PrefetchHooks Function()
    >;
typedef $$WishesTableCreateCompanionBuilder =
    WishesCompanion Function({
      required String id,
      Value<String?> childId,
      required String title,
      required int price,
      Value<String> icon,
      Value<int> sortOrder,
      Value<bool> enabled,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$WishesTableUpdateCompanionBuilder =
    WishesCompanion Function({
      Value<String> id,
      Value<String?> childId,
      Value<String> title,
      Value<int> price,
      Value<String> icon,
      Value<int> sortOrder,
      Value<bool> enabled,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$WishesTableFilterComposer
    extends Composer<_$AppDatabase, $WishesTable> {
  $$WishesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WishesTableOrderingComposer
    extends Composer<_$AppDatabase, $WishesTable> {
  $$WishesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WishesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WishesTable> {
  $$WishesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get editedBy =>
      $composableBuilder(column: $table.editedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$WishesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WishesTable,
          Wish,
          $$WishesTableFilterComposer,
          $$WishesTableOrderingComposer,
          $$WishesTableAnnotationComposer,
          $$WishesTableCreateCompanionBuilder,
          $$WishesTableUpdateCompanionBuilder,
          (Wish, BaseReferences<_$AppDatabase, $WishesTable, Wish>),
          Wish,
          PrefetchHooks Function()
        > {
  $$WishesTableTableManager(_$AppDatabase db, $WishesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WishesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WishesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WishesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> childId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WishesCompanion(
                id: id,
                childId: childId,
                title: title,
                price: price,
                icon: icon,
                sortOrder: sortOrder,
                enabled: enabled,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> childId = const Value.absent(),
                required String title,
                required int price,
                Value<String> icon = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WishesCompanion.insert(
                id: id,
                childId: childId,
                title: title,
                price: price,
                icon: icon,
                sortOrder: sortOrder,
                enabled: enabled,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WishesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WishesTable,
      Wish,
      $$WishesTableFilterComposer,
      $$WishesTableOrderingComposer,
      $$WishesTableAnnotationComposer,
      $$WishesTableCreateCompanionBuilder,
      $$WishesTableUpdateCompanionBuilder,
      (Wish, BaseReferences<_$AppDatabase, $WishesTable, Wish>),
      Wish,
      PrefetchHooks Function()
    >;
typedef $$WishOrdersTableCreateCompanionBuilder =
    WishOrdersCompanion Function({
      required String id,
      required String childId,
      required String wishId,
      required String titleAtOrder,
      required int priceAtOrder,
      Value<String> status,
      Value<DateTime> requestedAt,
      Value<String?> decidedBy,
      Value<DateTime?> decidedAt,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$WishOrdersTableUpdateCompanionBuilder =
    WishOrdersCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<String> wishId,
      Value<String> titleAtOrder,
      Value<int> priceAtOrder,
      Value<String> status,
      Value<DateTime> requestedAt,
      Value<String?> decidedBy,
      Value<DateTime?> decidedAt,
      Value<String> editedBy,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$WishOrdersTableFilterComposer
    extends Composer<_$AppDatabase, $WishOrdersTable> {
  $$WishOrdersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wishId => $composableBuilder(
    column: $table.wishId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleAtOrder => $composableBuilder(
    column: $table.titleAtOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceAtOrder => $composableBuilder(
    column: $table.priceAtOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get requestedAt => $composableBuilder(
    column: $table.requestedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decidedBy => $composableBuilder(
    column: $table.decidedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get decidedAt => $composableBuilder(
    column: $table.decidedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WishOrdersTableOrderingComposer
    extends Composer<_$AppDatabase, $WishOrdersTable> {
  $$WishOrdersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wishId => $composableBuilder(
    column: $table.wishId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleAtOrder => $composableBuilder(
    column: $table.titleAtOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceAtOrder => $composableBuilder(
    column: $table.priceAtOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get requestedAt => $composableBuilder(
    column: $table.requestedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decidedBy => $composableBuilder(
    column: $table.decidedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get decidedAt => $composableBuilder(
    column: $table.decidedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get editedBy => $composableBuilder(
    column: $table.editedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WishOrdersTableAnnotationComposer
    extends Composer<_$AppDatabase, $WishOrdersTable> {
  $$WishOrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get wishId =>
      $composableBuilder(column: $table.wishId, builder: (column) => column);

  GeneratedColumn<String> get titleAtOrder => $composableBuilder(
    column: $table.titleAtOrder,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priceAtOrder => $composableBuilder(
    column: $table.priceAtOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get requestedAt => $composableBuilder(
    column: $table.requestedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get decidedBy =>
      $composableBuilder(column: $table.decidedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get decidedAt =>
      $composableBuilder(column: $table.decidedAt, builder: (column) => column);

  GeneratedColumn<String> get editedBy =>
      $composableBuilder(column: $table.editedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$WishOrdersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WishOrdersTable,
          WishOrder,
          $$WishOrdersTableFilterComposer,
          $$WishOrdersTableOrderingComposer,
          $$WishOrdersTableAnnotationComposer,
          $$WishOrdersTableCreateCompanionBuilder,
          $$WishOrdersTableUpdateCompanionBuilder,
          (
            WishOrder,
            BaseReferences<_$AppDatabase, $WishOrdersTable, WishOrder>,
          ),
          WishOrder,
          PrefetchHooks Function()
        > {
  $$WishOrdersTableTableManager(_$AppDatabase db, $WishOrdersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WishOrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WishOrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WishOrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> wishId = const Value.absent(),
                Value<String> titleAtOrder = const Value.absent(),
                Value<int> priceAtOrder = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> requestedAt = const Value.absent(),
                Value<String?> decidedBy = const Value.absent(),
                Value<DateTime?> decidedAt = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WishOrdersCompanion(
                id: id,
                childId: childId,
                wishId: wishId,
                titleAtOrder: titleAtOrder,
                priceAtOrder: priceAtOrder,
                status: status,
                requestedAt: requestedAt,
                decidedBy: decidedBy,
                decidedAt: decidedAt,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required String wishId,
                required String titleAtOrder,
                required int priceAtOrder,
                Value<String> status = const Value.absent(),
                Value<DateTime> requestedAt = const Value.absent(),
                Value<String?> decidedBy = const Value.absent(),
                Value<DateTime?> decidedAt = const Value.absent(),
                Value<String> editedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WishOrdersCompanion.insert(
                id: id,
                childId: childId,
                wishId: wishId,
                titleAtOrder: titleAtOrder,
                priceAtOrder: priceAtOrder,
                status: status,
                requestedAt: requestedAt,
                decidedBy: decidedBy,
                decidedAt: decidedAt,
                editedBy: editedBy,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WishOrdersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WishOrdersTable,
      WishOrder,
      $$WishOrdersTableFilterComposer,
      $$WishOrdersTableOrderingComposer,
      $$WishOrdersTableAnnotationComposer,
      $$WishOrdersTableCreateCompanionBuilder,
      $$WishOrdersTableUpdateCompanionBuilder,
      (WishOrder, BaseReferences<_$AppDatabase, $WishOrdersTable, WishOrder>),
      WishOrder,
      PrefetchHooks Function()
    >;
typedef $$HeartNotesTableCreateCompanionBuilder =
    HeartNotesCompanion Function({
      required String id,
      required String childId,
      required String author,
      required String kind,
      Value<int?> power,
      required String message,
      required DateTime date,
      Value<String?> photoKey,
      Value<String?> ledgerId,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$HeartNotesTableUpdateCompanionBuilder =
    HeartNotesCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<String> author,
      Value<String> kind,
      Value<int?> power,
      Value<String> message,
      Value<DateTime> date,
      Value<String?> photoKey,
      Value<String?> ledgerId,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$HeartNotesTableFilterComposer
    extends Composer<_$AppDatabase, $HeartNotesTable> {
  $$HeartNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get power => $composableBuilder(
    column: $table.power,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoKey => $composableBuilder(
    column: $table.photoKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ledgerId => $composableBuilder(
    column: $table.ledgerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HeartNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $HeartNotesTable> {
  $$HeartNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get power => $composableBuilder(
    column: $table.power,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoKey => $composableBuilder(
    column: $table.photoKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ledgerId => $composableBuilder(
    column: $table.ledgerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HeartNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HeartNotesTable> {
  $$HeartNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get power =>
      $composableBuilder(column: $table.power, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get photoKey =>
      $composableBuilder(column: $table.photoKey, builder: (column) => column);

  GeneratedColumn<String> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$HeartNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HeartNotesTable,
          HeartNote,
          $$HeartNotesTableFilterComposer,
          $$HeartNotesTableOrderingComposer,
          $$HeartNotesTableAnnotationComposer,
          $$HeartNotesTableCreateCompanionBuilder,
          $$HeartNotesTableUpdateCompanionBuilder,
          (
            HeartNote,
            BaseReferences<_$AppDatabase, $HeartNotesTable, HeartNote>,
          ),
          HeartNote,
          PrefetchHooks Function()
        > {
  $$HeartNotesTableTableManager(_$AppDatabase db, $HeartNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HeartNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HeartNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HeartNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> power = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> photoKey = const Value.absent(),
                Value<String?> ledgerId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeartNotesCompanion(
                id: id,
                childId: childId,
                author: author,
                kind: kind,
                power: power,
                message: message,
                date: date,
                photoKey: photoKey,
                ledgerId: ledgerId,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required String author,
                required String kind,
                Value<int?> power = const Value.absent(),
                required String message,
                required DateTime date,
                Value<String?> photoKey = const Value.absent(),
                Value<String?> ledgerId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeartNotesCompanion.insert(
                id: id,
                childId: childId,
                author: author,
                kind: kind,
                power: power,
                message: message,
                date: date,
                photoKey: photoKey,
                ledgerId: ledgerId,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HeartNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HeartNotesTable,
      HeartNote,
      $$HeartNotesTableFilterComposer,
      $$HeartNotesTableOrderingComposer,
      $$HeartNotesTableAnnotationComposer,
      $$HeartNotesTableCreateCompanionBuilder,
      $$HeartNotesTableUpdateCompanionBuilder,
      (HeartNote, BaseReferences<_$AppDatabase, $HeartNotesTable, HeartNote>),
      HeartNote,
      PrefetchHooks Function()
    >;
typedef $$HeartActivitiesTableCreateCompanionBuilder =
    HeartActivitiesCompanion Function({
      required String id,
      required String childId,
      required String type,
      required DateTime date,
      Value<String?> title,
      Value<String?> body,
      Value<String?> photoKey,
      Value<String?> aiHint,
      Value<String?> parentReply,
      Value<String?> repliedBy,
      Value<DateTime?> repliedAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$HeartActivitiesTableUpdateCompanionBuilder =
    HeartActivitiesCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<String> type,
      Value<DateTime> date,
      Value<String?> title,
      Value<String?> body,
      Value<String?> photoKey,
      Value<String?> aiHint,
      Value<String?> parentReply,
      Value<String?> repliedBy,
      Value<DateTime?> repliedAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$HeartActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $HeartActivitiesTable> {
  $$HeartActivitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoKey => $composableBuilder(
    column: $table.photoKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiHint => $composableBuilder(
    column: $table.aiHint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentReply => $composableBuilder(
    column: $table.parentReply,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repliedBy => $composableBuilder(
    column: $table.repliedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get repliedAt => $composableBuilder(
    column: $table.repliedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HeartActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $HeartActivitiesTable> {
  $$HeartActivitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoKey => $composableBuilder(
    column: $table.photoKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiHint => $composableBuilder(
    column: $table.aiHint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentReply => $composableBuilder(
    column: $table.parentReply,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repliedBy => $composableBuilder(
    column: $table.repliedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get repliedAt => $composableBuilder(
    column: $table.repliedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HeartActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HeartActivitiesTable> {
  $$HeartActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get photoKey =>
      $composableBuilder(column: $table.photoKey, builder: (column) => column);

  GeneratedColumn<String> get aiHint =>
      $composableBuilder(column: $table.aiHint, builder: (column) => column);

  GeneratedColumn<String> get parentReply => $composableBuilder(
    column: $table.parentReply,
    builder: (column) => column,
  );

  GeneratedColumn<String> get repliedBy =>
      $composableBuilder(column: $table.repliedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get repliedAt =>
      $composableBuilder(column: $table.repliedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$HeartActivitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HeartActivitiesTable,
          HeartActivity,
          $$HeartActivitiesTableFilterComposer,
          $$HeartActivitiesTableOrderingComposer,
          $$HeartActivitiesTableAnnotationComposer,
          $$HeartActivitiesTableCreateCompanionBuilder,
          $$HeartActivitiesTableUpdateCompanionBuilder,
          (
            HeartActivity,
            BaseReferences<_$AppDatabase, $HeartActivitiesTable, HeartActivity>,
          ),
          HeartActivity,
          PrefetchHooks Function()
        > {
  $$HeartActivitiesTableTableManager(
    _$AppDatabase db,
    $HeartActivitiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HeartActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HeartActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HeartActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<String?> photoKey = const Value.absent(),
                Value<String?> aiHint = const Value.absent(),
                Value<String?> parentReply = const Value.absent(),
                Value<String?> repliedBy = const Value.absent(),
                Value<DateTime?> repliedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeartActivitiesCompanion(
                id: id,
                childId: childId,
                type: type,
                date: date,
                title: title,
                body: body,
                photoKey: photoKey,
                aiHint: aiHint,
                parentReply: parentReply,
                repliedBy: repliedBy,
                repliedAt: repliedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required String type,
                required DateTime date,
                Value<String?> title = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<String?> photoKey = const Value.absent(),
                Value<String?> aiHint = const Value.absent(),
                Value<String?> parentReply = const Value.absent(),
                Value<String?> repliedBy = const Value.absent(),
                Value<DateTime?> repliedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeartActivitiesCompanion.insert(
                id: id,
                childId: childId,
                type: type,
                date: date,
                title: title,
                body: body,
                photoKey: photoKey,
                aiHint: aiHint,
                parentReply: parentReply,
                repliedBy: repliedBy,
                repliedAt: repliedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HeartActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HeartActivitiesTable,
      HeartActivity,
      $$HeartActivitiesTableFilterComposer,
      $$HeartActivitiesTableOrderingComposer,
      $$HeartActivitiesTableAnnotationComposer,
      $$HeartActivitiesTableCreateCompanionBuilder,
      $$HeartActivitiesTableUpdateCompanionBuilder,
      (
        HeartActivity,
        BaseReferences<_$AppDatabase, $HeartActivitiesTable, HeartActivity>,
      ),
      HeartActivity,
      PrefetchHooks Function()
    >;
typedef $$HeartSeasonsTableCreateCompanionBuilder =
    HeartSeasonsCompanion Function({
      required String id,
      required String childId,
      required int power,
      required String title,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
      Value<DateTime?> askedAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$HeartSeasonsTableUpdateCompanionBuilder =
    HeartSeasonsCompanion Function({
      Value<String> id,
      Value<String> childId,
      Value<int> power,
      Value<String> title,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
      Value<DateTime?> askedAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$HeartSeasonsTableFilterComposer
    extends Composer<_$AppDatabase, $HeartSeasonsTable> {
  $$HeartSeasonsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get power => $composableBuilder(
    column: $table.power,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get askedAt => $composableBuilder(
    column: $table.askedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HeartSeasonsTableOrderingComposer
    extends Composer<_$AppDatabase, $HeartSeasonsTable> {
  $$HeartSeasonsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get power => $composableBuilder(
    column: $table.power,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get askedAt => $composableBuilder(
    column: $table.askedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HeartSeasonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HeartSeasonsTable> {
  $$HeartSeasonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<int> get power =>
      $composableBuilder(column: $table.power, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get askedAt =>
      $composableBuilder(column: $table.askedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$HeartSeasonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HeartSeasonsTable,
          HeartSeason,
          $$HeartSeasonsTableFilterComposer,
          $$HeartSeasonsTableOrderingComposer,
          $$HeartSeasonsTableAnnotationComposer,
          $$HeartSeasonsTableCreateCompanionBuilder,
          $$HeartSeasonsTableUpdateCompanionBuilder,
          (
            HeartSeason,
            BaseReferences<_$AppDatabase, $HeartSeasonsTable, HeartSeason>,
          ),
          HeartSeason,
          PrefetchHooks Function()
        > {
  $$HeartSeasonsTableTableManager(_$AppDatabase db, $HeartSeasonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HeartSeasonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HeartSeasonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HeartSeasonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<int> power = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<DateTime?> askedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeartSeasonsCompanion(
                id: id,
                childId: childId,
                power: power,
                title: title,
                startedAt: startedAt,
                endedAt: endedAt,
                askedAt: askedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String childId,
                required int power,
                required String title,
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<DateTime?> askedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HeartSeasonsCompanion.insert(
                id: id,
                childId: childId,
                power: power,
                title: title,
                startedAt: startedAt,
                endedAt: endedAt,
                askedAt: askedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HeartSeasonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HeartSeasonsTable,
      HeartSeason,
      $$HeartSeasonsTableFilterComposer,
      $$HeartSeasonsTableOrderingComposer,
      $$HeartSeasonsTableAnnotationComposer,
      $$HeartSeasonsTableCreateCompanionBuilder,
      $$HeartSeasonsTableUpdateCompanionBuilder,
      (
        HeartSeason,
        BaseReferences<_$AppDatabase, $HeartSeasonsTable, HeartSeason>,
      ),
      HeartSeason,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ChildrenTableTableManager get children =>
      $$ChildrenTableTableManager(_db, _db.children);
  $$AllowanceSchedulesTableTableManager get allowanceSchedules =>
      $$AllowanceSchedulesTableTableManager(_db, _db.allowanceSchedules);
  $$TransactionEntriesTableTableManager get transactionEntries =>
      $$TransactionEntriesTableTableManager(_db, _db.transactionEntries);
  $$StockTransfersTableTableManager get stockTransfers =>
      $$StockTransfersTableTableManager(_db, _db.stockTransfers);
  $$ChangeLogsTableTableManager get changeLogs =>
      $$ChangeLogsTableTableManager(_db, _db.changeLogs);
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db, _db.goals);
  $$AllowanceRatesTableTableManager get allowanceRates =>
      $$AllowanceRatesTableTableManager(_db, _db.allowanceRates);
  $$RequestsTableTableManager get requests =>
      $$RequestsTableTableManager(_db, _db.requests);
  $$TiersTableTableManager get tiers =>
      $$TiersTableTableManager(_db, _db.tiers);
  $$PromisesTableTableManager get promises =>
      $$PromisesTableTableManager(_db, _db.promises);
  $$PromiseCommentsTableTableManager get promiseComments =>
      $$PromiseCommentsTableTableManager(_db, _db.promiseComments);
  $$QuizAttemptsTableTableManager get quizAttempts =>
      $$QuizAttemptsTableTableManager(_db, _db.quizAttempts);
  $$InvestmentsTableTableManager get investments =>
      $$InvestmentsTableTableManager(_db, _db.investments);
  $$InvestTradesTableTableManager get investTrades =>
      $$InvestTradesTableTableManager(_db, _db.investTrades);
  $$HeartTasksTableTableManager get heartTasks =>
      $$HeartTasksTableTableManager(_db, _db.heartTasks);
  $$HeartDaysTableTableManager get heartDays =>
      $$HeartDaysTableTableManager(_db, _db.heartDays);
  $$HeartChecksTableTableManager get heartChecks =>
      $$HeartChecksTableTableManager(_db, _db.heartChecks);
  $$HeartLedgerTableTableManager get heartLedger =>
      $$HeartLedgerTableTableManager(_db, _db.heartLedger);
  $$WishesTableTableManager get wishes =>
      $$WishesTableTableManager(_db, _db.wishes);
  $$WishOrdersTableTableManager get wishOrders =>
      $$WishOrdersTableTableManager(_db, _db.wishOrders);
  $$HeartNotesTableTableManager get heartNotes =>
      $$HeartNotesTableTableManager(_db, _db.heartNotes);
  $$HeartActivitiesTableTableManager get heartActivities =>
      $$HeartActivitiesTableTableManager(_db, _db.heartActivities);
  $$HeartSeasonsTableTableManager get heartSeasons =>
      $$HeartSeasonsTableTableManager(_db, _db.heartSeasons);
}
