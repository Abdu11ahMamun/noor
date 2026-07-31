// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $WordsTable extends Words with TableInfo<$WordsTable, Word> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _arabicMeta = const VerificationMeta('arabic');
  @override
  late final GeneratedColumn<String> arabic = GeneratedColumn<String>(
      'arabic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _transliterationMeta =
      const VerificationMeta('transliteration');
  @override
  late final GeneratedColumn<String> transliteration = GeneratedColumn<String>(
      'transliteration', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _banglaMeaningMeta =
      const VerificationMeta('banglaMeaning');
  @override
  late final GeneratedColumn<String> banglaMeaning = GeneratedColumn<String>(
      'bangla_meaning', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _englishMeaningMeta =
      const VerificationMeta('englishMeaning');
  @override
  late final GeneratedColumn<String> englishMeaning = GeneratedColumn<String>(
      'english_meaning', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rootMeta = const VerificationMeta('root');
  @override
  late final GeneratedColumn<String> root = GeneratedColumn<String>(
      'root', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _wordTypeMeta =
      const VerificationMeta('wordType');
  @override
  late final GeneratedColumn<String> wordType = GeneratedColumn<String>(
      'word_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _occurrenceCountMeta =
      const VerificationMeta('occurrenceCount');
  @override
  late final GeneratedColumn<int> occurrenceCount = GeneratedColumn<int>(
      'occurrence_count', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _occurrenceNoteMeta =
      const VerificationMeta('occurrenceNote');
  @override
  late final GeneratedColumn<String> occurrenceNote = GeneratedColumn<String>(
      'occurrence_note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dayNumberMeta =
      const VerificationMeta('dayNumber');
  @override
  late final GeneratedColumn<int> dayNumber = GeneratedColumn<int>(
      'day_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _orderInDayMeta =
      const VerificationMeta('orderInDay');
  @override
  late final GeneratedColumn<int> orderInDay = GeneratedColumn<int>(
      'order_in_day', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _hookFactBnMeta =
      const VerificationMeta('hookFactBn');
  @override
  late final GeneratedColumn<String> hookFactBn = GeneratedColumn<String>(
      'hook_fact_bn', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _audioAssetMeta =
      const VerificationMeta('audioAsset');
  @override
  late final GeneratedColumn<String> audioAsset = GeneratedColumn<String>(
      'audio_asset', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _verificationStatusMeta =
      const VerificationMeta('verificationStatus');
  @override
  late final GeneratedColumn<String> verificationStatus =
      GeneratedColumn<String>('verification_status', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('unverified'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        arabic,
        transliteration,
        banglaMeaning,
        englishMeaning,
        root,
        wordType,
        occurrenceCount,
        occurrenceNote,
        dayNumber,
        orderInDay,
        hookFactBn,
        audioAsset,
        verificationStatus
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'words';
  @override
  VerificationContext validateIntegrity(Insertable<Word> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('arabic')) {
      context.handle(_arabicMeta,
          arabic.isAcceptableOrUnknown(data['arabic']!, _arabicMeta));
    } else if (isInserting) {
      context.missing(_arabicMeta);
    }
    if (data.containsKey('transliteration')) {
      context.handle(
          _transliterationMeta,
          transliteration.isAcceptableOrUnknown(
              data['transliteration']!, _transliterationMeta));
    } else if (isInserting) {
      context.missing(_transliterationMeta);
    }
    if (data.containsKey('bangla_meaning')) {
      context.handle(
          _banglaMeaningMeta,
          banglaMeaning.isAcceptableOrUnknown(
              data['bangla_meaning']!, _banglaMeaningMeta));
    } else if (isInserting) {
      context.missing(_banglaMeaningMeta);
    }
    if (data.containsKey('english_meaning')) {
      context.handle(
          _englishMeaningMeta,
          englishMeaning.isAcceptableOrUnknown(
              data['english_meaning']!, _englishMeaningMeta));
    } else if (isInserting) {
      context.missing(_englishMeaningMeta);
    }
    if (data.containsKey('root')) {
      context.handle(
          _rootMeta, root.isAcceptableOrUnknown(data['root']!, _rootMeta));
    }
    if (data.containsKey('word_type')) {
      context.handle(_wordTypeMeta,
          wordType.isAcceptableOrUnknown(data['word_type']!, _wordTypeMeta));
    } else if (isInserting) {
      context.missing(_wordTypeMeta);
    }
    if (data.containsKey('occurrence_count')) {
      context.handle(
          _occurrenceCountMeta,
          occurrenceCount.isAcceptableOrUnknown(
              data['occurrence_count']!, _occurrenceCountMeta));
    } else if (isInserting) {
      context.missing(_occurrenceCountMeta);
    }
    if (data.containsKey('occurrence_note')) {
      context.handle(
          _occurrenceNoteMeta,
          occurrenceNote.isAcceptableOrUnknown(
              data['occurrence_note']!, _occurrenceNoteMeta));
    }
    if (data.containsKey('day_number')) {
      context.handle(_dayNumberMeta,
          dayNumber.isAcceptableOrUnknown(data['day_number']!, _dayNumberMeta));
    } else if (isInserting) {
      context.missing(_dayNumberMeta);
    }
    if (data.containsKey('order_in_day')) {
      context.handle(
          _orderInDayMeta,
          orderInDay.isAcceptableOrUnknown(
              data['order_in_day']!, _orderInDayMeta));
    } else if (isInserting) {
      context.missing(_orderInDayMeta);
    }
    if (data.containsKey('hook_fact_bn')) {
      context.handle(
          _hookFactBnMeta,
          hookFactBn.isAcceptableOrUnknown(
              data['hook_fact_bn']!, _hookFactBnMeta));
    }
    if (data.containsKey('audio_asset')) {
      context.handle(
          _audioAssetMeta,
          audioAsset.isAcceptableOrUnknown(
              data['audio_asset']!, _audioAssetMeta));
    }
    if (data.containsKey('verification_status')) {
      context.handle(
          _verificationStatusMeta,
          verificationStatus.isAcceptableOrUnknown(
              data['verification_status']!, _verificationStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Word map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Word(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      arabic: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}arabic'])!,
      transliteration: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}transliteration'])!,
      banglaMeaning: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bangla_meaning'])!,
      englishMeaning: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}english_meaning'])!,
      root: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}root']),
      wordType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}word_type'])!,
      occurrenceCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}occurrence_count'])!,
      occurrenceNote: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}occurrence_note']),
      dayNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}day_number'])!,
      orderInDay: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}order_in_day'])!,
      hookFactBn: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hook_fact_bn']),
      audioAsset: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}audio_asset']),
      verificationStatus: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}verification_status'])!,
    );
  }

  @override
  $WordsTable createAlias(String alias) {
    return $WordsTable(attachedDatabase, alias);
  }
}

class Word extends DataClass implements Insertable<Word> {
  final int id;
  final String arabic;
  final String transliteration;
  final String banglaMeaning;
  final String englishMeaning;
  final String? root;
  final String wordType;
  final int occurrenceCount;
  final String? occurrenceNote;
  final int dayNumber;
  final int orderInDay;
  final String? hookFactBn;
  final String? audioAsset;
  final String verificationStatus;
  const Word(
      {required this.id,
      required this.arabic,
      required this.transliteration,
      required this.banglaMeaning,
      required this.englishMeaning,
      this.root,
      required this.wordType,
      required this.occurrenceCount,
      this.occurrenceNote,
      required this.dayNumber,
      required this.orderInDay,
      this.hookFactBn,
      this.audioAsset,
      required this.verificationStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['arabic'] = Variable<String>(arabic);
    map['transliteration'] = Variable<String>(transliteration);
    map['bangla_meaning'] = Variable<String>(banglaMeaning);
    map['english_meaning'] = Variable<String>(englishMeaning);
    if (!nullToAbsent || root != null) {
      map['root'] = Variable<String>(root);
    }
    map['word_type'] = Variable<String>(wordType);
    map['occurrence_count'] = Variable<int>(occurrenceCount);
    if (!nullToAbsent || occurrenceNote != null) {
      map['occurrence_note'] = Variable<String>(occurrenceNote);
    }
    map['day_number'] = Variable<int>(dayNumber);
    map['order_in_day'] = Variable<int>(orderInDay);
    if (!nullToAbsent || hookFactBn != null) {
      map['hook_fact_bn'] = Variable<String>(hookFactBn);
    }
    if (!nullToAbsent || audioAsset != null) {
      map['audio_asset'] = Variable<String>(audioAsset);
    }
    map['verification_status'] = Variable<String>(verificationStatus);
    return map;
  }

  WordsCompanion toCompanion(bool nullToAbsent) {
    return WordsCompanion(
      id: Value(id),
      arabic: Value(arabic),
      transliteration: Value(transliteration),
      banglaMeaning: Value(banglaMeaning),
      englishMeaning: Value(englishMeaning),
      root: root == null && nullToAbsent ? const Value.absent() : Value(root),
      wordType: Value(wordType),
      occurrenceCount: Value(occurrenceCount),
      occurrenceNote: occurrenceNote == null && nullToAbsent
          ? const Value.absent()
          : Value(occurrenceNote),
      dayNumber: Value(dayNumber),
      orderInDay: Value(orderInDay),
      hookFactBn: hookFactBn == null && nullToAbsent
          ? const Value.absent()
          : Value(hookFactBn),
      audioAsset: audioAsset == null && nullToAbsent
          ? const Value.absent()
          : Value(audioAsset),
      verificationStatus: Value(verificationStatus),
    );
  }

  factory Word.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Word(
      id: serializer.fromJson<int>(json['id']),
      arabic: serializer.fromJson<String>(json['arabic']),
      transliteration: serializer.fromJson<String>(json['transliteration']),
      banglaMeaning: serializer.fromJson<String>(json['banglaMeaning']),
      englishMeaning: serializer.fromJson<String>(json['englishMeaning']),
      root: serializer.fromJson<String?>(json['root']),
      wordType: serializer.fromJson<String>(json['wordType']),
      occurrenceCount: serializer.fromJson<int>(json['occurrenceCount']),
      occurrenceNote: serializer.fromJson<String?>(json['occurrenceNote']),
      dayNumber: serializer.fromJson<int>(json['dayNumber']),
      orderInDay: serializer.fromJson<int>(json['orderInDay']),
      hookFactBn: serializer.fromJson<String?>(json['hookFactBn']),
      audioAsset: serializer.fromJson<String?>(json['audioAsset']),
      verificationStatus:
          serializer.fromJson<String>(json['verificationStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'arabic': serializer.toJson<String>(arabic),
      'transliteration': serializer.toJson<String>(transliteration),
      'banglaMeaning': serializer.toJson<String>(banglaMeaning),
      'englishMeaning': serializer.toJson<String>(englishMeaning),
      'root': serializer.toJson<String?>(root),
      'wordType': serializer.toJson<String>(wordType),
      'occurrenceCount': serializer.toJson<int>(occurrenceCount),
      'occurrenceNote': serializer.toJson<String?>(occurrenceNote),
      'dayNumber': serializer.toJson<int>(dayNumber),
      'orderInDay': serializer.toJson<int>(orderInDay),
      'hookFactBn': serializer.toJson<String?>(hookFactBn),
      'audioAsset': serializer.toJson<String?>(audioAsset),
      'verificationStatus': serializer.toJson<String>(verificationStatus),
    };
  }

  Word copyWith(
          {int? id,
          String? arabic,
          String? transliteration,
          String? banglaMeaning,
          String? englishMeaning,
          Value<String?> root = const Value.absent(),
          String? wordType,
          int? occurrenceCount,
          Value<String?> occurrenceNote = const Value.absent(),
          int? dayNumber,
          int? orderInDay,
          Value<String?> hookFactBn = const Value.absent(),
          Value<String?> audioAsset = const Value.absent(),
          String? verificationStatus}) =>
      Word(
        id: id ?? this.id,
        arabic: arabic ?? this.arabic,
        transliteration: transliteration ?? this.transliteration,
        banglaMeaning: banglaMeaning ?? this.banglaMeaning,
        englishMeaning: englishMeaning ?? this.englishMeaning,
        root: root.present ? root.value : this.root,
        wordType: wordType ?? this.wordType,
        occurrenceCount: occurrenceCount ?? this.occurrenceCount,
        occurrenceNote:
            occurrenceNote.present ? occurrenceNote.value : this.occurrenceNote,
        dayNumber: dayNumber ?? this.dayNumber,
        orderInDay: orderInDay ?? this.orderInDay,
        hookFactBn: hookFactBn.present ? hookFactBn.value : this.hookFactBn,
        audioAsset: audioAsset.present ? audioAsset.value : this.audioAsset,
        verificationStatus: verificationStatus ?? this.verificationStatus,
      );
  Word copyWithCompanion(WordsCompanion data) {
    return Word(
      id: data.id.present ? data.id.value : this.id,
      arabic: data.arabic.present ? data.arabic.value : this.arabic,
      transliteration: data.transliteration.present
          ? data.transliteration.value
          : this.transliteration,
      banglaMeaning: data.banglaMeaning.present
          ? data.banglaMeaning.value
          : this.banglaMeaning,
      englishMeaning: data.englishMeaning.present
          ? data.englishMeaning.value
          : this.englishMeaning,
      root: data.root.present ? data.root.value : this.root,
      wordType: data.wordType.present ? data.wordType.value : this.wordType,
      occurrenceCount: data.occurrenceCount.present
          ? data.occurrenceCount.value
          : this.occurrenceCount,
      occurrenceNote: data.occurrenceNote.present
          ? data.occurrenceNote.value
          : this.occurrenceNote,
      dayNumber: data.dayNumber.present ? data.dayNumber.value : this.dayNumber,
      orderInDay:
          data.orderInDay.present ? data.orderInDay.value : this.orderInDay,
      hookFactBn:
          data.hookFactBn.present ? data.hookFactBn.value : this.hookFactBn,
      audioAsset:
          data.audioAsset.present ? data.audioAsset.value : this.audioAsset,
      verificationStatus: data.verificationStatus.present
          ? data.verificationStatus.value
          : this.verificationStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Word(')
          ..write('id: $id, ')
          ..write('arabic: $arabic, ')
          ..write('transliteration: $transliteration, ')
          ..write('banglaMeaning: $banglaMeaning, ')
          ..write('englishMeaning: $englishMeaning, ')
          ..write('root: $root, ')
          ..write('wordType: $wordType, ')
          ..write('occurrenceCount: $occurrenceCount, ')
          ..write('occurrenceNote: $occurrenceNote, ')
          ..write('dayNumber: $dayNumber, ')
          ..write('orderInDay: $orderInDay, ')
          ..write('hookFactBn: $hookFactBn, ')
          ..write('audioAsset: $audioAsset, ')
          ..write('verificationStatus: $verificationStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      arabic,
      transliteration,
      banglaMeaning,
      englishMeaning,
      root,
      wordType,
      occurrenceCount,
      occurrenceNote,
      dayNumber,
      orderInDay,
      hookFactBn,
      audioAsset,
      verificationStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Word &&
          other.id == this.id &&
          other.arabic == this.arabic &&
          other.transliteration == this.transliteration &&
          other.banglaMeaning == this.banglaMeaning &&
          other.englishMeaning == this.englishMeaning &&
          other.root == this.root &&
          other.wordType == this.wordType &&
          other.occurrenceCount == this.occurrenceCount &&
          other.occurrenceNote == this.occurrenceNote &&
          other.dayNumber == this.dayNumber &&
          other.orderInDay == this.orderInDay &&
          other.hookFactBn == this.hookFactBn &&
          other.audioAsset == this.audioAsset &&
          other.verificationStatus == this.verificationStatus);
}

class WordsCompanion extends UpdateCompanion<Word> {
  final Value<int> id;
  final Value<String> arabic;
  final Value<String> transliteration;
  final Value<String> banglaMeaning;
  final Value<String> englishMeaning;
  final Value<String?> root;
  final Value<String> wordType;
  final Value<int> occurrenceCount;
  final Value<String?> occurrenceNote;
  final Value<int> dayNumber;
  final Value<int> orderInDay;
  final Value<String?> hookFactBn;
  final Value<String?> audioAsset;
  final Value<String> verificationStatus;
  const WordsCompanion({
    this.id = const Value.absent(),
    this.arabic = const Value.absent(),
    this.transliteration = const Value.absent(),
    this.banglaMeaning = const Value.absent(),
    this.englishMeaning = const Value.absent(),
    this.root = const Value.absent(),
    this.wordType = const Value.absent(),
    this.occurrenceCount = const Value.absent(),
    this.occurrenceNote = const Value.absent(),
    this.dayNumber = const Value.absent(),
    this.orderInDay = const Value.absent(),
    this.hookFactBn = const Value.absent(),
    this.audioAsset = const Value.absent(),
    this.verificationStatus = const Value.absent(),
  });
  WordsCompanion.insert({
    this.id = const Value.absent(),
    required String arabic,
    required String transliteration,
    required String banglaMeaning,
    required String englishMeaning,
    this.root = const Value.absent(),
    required String wordType,
    required int occurrenceCount,
    this.occurrenceNote = const Value.absent(),
    required int dayNumber,
    required int orderInDay,
    this.hookFactBn = const Value.absent(),
    this.audioAsset = const Value.absent(),
    this.verificationStatus = const Value.absent(),
  })  : arabic = Value(arabic),
        transliteration = Value(transliteration),
        banglaMeaning = Value(banglaMeaning),
        englishMeaning = Value(englishMeaning),
        wordType = Value(wordType),
        occurrenceCount = Value(occurrenceCount),
        dayNumber = Value(dayNumber),
        orderInDay = Value(orderInDay);
  static Insertable<Word> custom({
    Expression<int>? id,
    Expression<String>? arabic,
    Expression<String>? transliteration,
    Expression<String>? banglaMeaning,
    Expression<String>? englishMeaning,
    Expression<String>? root,
    Expression<String>? wordType,
    Expression<int>? occurrenceCount,
    Expression<String>? occurrenceNote,
    Expression<int>? dayNumber,
    Expression<int>? orderInDay,
    Expression<String>? hookFactBn,
    Expression<String>? audioAsset,
    Expression<String>? verificationStatus,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (arabic != null) 'arabic': arabic,
      if (transliteration != null) 'transliteration': transliteration,
      if (banglaMeaning != null) 'bangla_meaning': banglaMeaning,
      if (englishMeaning != null) 'english_meaning': englishMeaning,
      if (root != null) 'root': root,
      if (wordType != null) 'word_type': wordType,
      if (occurrenceCount != null) 'occurrence_count': occurrenceCount,
      if (occurrenceNote != null) 'occurrence_note': occurrenceNote,
      if (dayNumber != null) 'day_number': dayNumber,
      if (orderInDay != null) 'order_in_day': orderInDay,
      if (hookFactBn != null) 'hook_fact_bn': hookFactBn,
      if (audioAsset != null) 'audio_asset': audioAsset,
      if (verificationStatus != null) 'verification_status': verificationStatus,
    });
  }

  WordsCompanion copyWith(
      {Value<int>? id,
      Value<String>? arabic,
      Value<String>? transliteration,
      Value<String>? banglaMeaning,
      Value<String>? englishMeaning,
      Value<String?>? root,
      Value<String>? wordType,
      Value<int>? occurrenceCount,
      Value<String?>? occurrenceNote,
      Value<int>? dayNumber,
      Value<int>? orderInDay,
      Value<String?>? hookFactBn,
      Value<String?>? audioAsset,
      Value<String>? verificationStatus}) {
    return WordsCompanion(
      id: id ?? this.id,
      arabic: arabic ?? this.arabic,
      transliteration: transliteration ?? this.transliteration,
      banglaMeaning: banglaMeaning ?? this.banglaMeaning,
      englishMeaning: englishMeaning ?? this.englishMeaning,
      root: root ?? this.root,
      wordType: wordType ?? this.wordType,
      occurrenceCount: occurrenceCount ?? this.occurrenceCount,
      occurrenceNote: occurrenceNote ?? this.occurrenceNote,
      dayNumber: dayNumber ?? this.dayNumber,
      orderInDay: orderInDay ?? this.orderInDay,
      hookFactBn: hookFactBn ?? this.hookFactBn,
      audioAsset: audioAsset ?? this.audioAsset,
      verificationStatus: verificationStatus ?? this.verificationStatus,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (arabic.present) {
      map['arabic'] = Variable<String>(arabic.value);
    }
    if (transliteration.present) {
      map['transliteration'] = Variable<String>(transliteration.value);
    }
    if (banglaMeaning.present) {
      map['bangla_meaning'] = Variable<String>(banglaMeaning.value);
    }
    if (englishMeaning.present) {
      map['english_meaning'] = Variable<String>(englishMeaning.value);
    }
    if (root.present) {
      map['root'] = Variable<String>(root.value);
    }
    if (wordType.present) {
      map['word_type'] = Variable<String>(wordType.value);
    }
    if (occurrenceCount.present) {
      map['occurrence_count'] = Variable<int>(occurrenceCount.value);
    }
    if (occurrenceNote.present) {
      map['occurrence_note'] = Variable<String>(occurrenceNote.value);
    }
    if (dayNumber.present) {
      map['day_number'] = Variable<int>(dayNumber.value);
    }
    if (orderInDay.present) {
      map['order_in_day'] = Variable<int>(orderInDay.value);
    }
    if (hookFactBn.present) {
      map['hook_fact_bn'] = Variable<String>(hookFactBn.value);
    }
    if (audioAsset.present) {
      map['audio_asset'] = Variable<String>(audioAsset.value);
    }
    if (verificationStatus.present) {
      map['verification_status'] = Variable<String>(verificationStatus.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordsCompanion(')
          ..write('id: $id, ')
          ..write('arabic: $arabic, ')
          ..write('transliteration: $transliteration, ')
          ..write('banglaMeaning: $banglaMeaning, ')
          ..write('englishMeaning: $englishMeaning, ')
          ..write('root: $root, ')
          ..write('wordType: $wordType, ')
          ..write('occurrenceCount: $occurrenceCount, ')
          ..write('occurrenceNote: $occurrenceNote, ')
          ..write('dayNumber: $dayNumber, ')
          ..write('orderInDay: $orderInDay, ')
          ..write('hookFactBn: $hookFactBn, ')
          ..write('audioAsset: $audioAsset, ')
          ..write('verificationStatus: $verificationStatus')
          ..write(')'))
        .toString();
  }
}

class $ExampleAyahsTable extends ExampleAyahs
    with TableInfo<$ExampleAyahsTable, ExampleAyah> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExampleAyahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
      'word_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES words (id)'));
  static const VerificationMeta _surahNoMeta =
      const VerificationMeta('surahNo');
  @override
  late final GeneratedColumn<int> surahNo = GeneratedColumn<int>(
      'surah_no', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _ayahNoMeta = const VerificationMeta('ayahNo');
  @override
  late final GeneratedColumn<int> ayahNo = GeneratedColumn<int>(
      'ayah_no', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _arabicTextMeta =
      const VerificationMeta('arabicText');
  @override
  late final GeneratedColumn<String> arabicText = GeneratedColumn<String>(
      'arabic_text', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _banglaTranslationMeta =
      const VerificationMeta('banglaTranslation');
  @override
  late final GeneratedColumn<String> banglaTranslation =
      GeneratedColumn<String>('bangla_translation', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, wordId, surahNo, ayahNo, arabicText, banglaTranslation];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'example_ayahs';
  @override
  VerificationContext validateIntegrity(Insertable<ExampleAyah> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('word_id')) {
      context.handle(_wordIdMeta,
          wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta));
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('surah_no')) {
      context.handle(_surahNoMeta,
          surahNo.isAcceptableOrUnknown(data['surah_no']!, _surahNoMeta));
    } else if (isInserting) {
      context.missing(_surahNoMeta);
    }
    if (data.containsKey('ayah_no')) {
      context.handle(_ayahNoMeta,
          ayahNo.isAcceptableOrUnknown(data['ayah_no']!, _ayahNoMeta));
    } else if (isInserting) {
      context.missing(_ayahNoMeta);
    }
    if (data.containsKey('arabic_text')) {
      context.handle(
          _arabicTextMeta,
          arabicText.isAcceptableOrUnknown(
              data['arabic_text']!, _arabicTextMeta));
    }
    if (data.containsKey('bangla_translation')) {
      context.handle(
          _banglaTranslationMeta,
          banglaTranslation.isAcceptableOrUnknown(
              data['bangla_translation']!, _banglaTranslationMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExampleAyah map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExampleAyah(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      wordId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}word_id'])!,
      surahNo: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}surah_no'])!,
      ayahNo: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ayah_no'])!,
      arabicText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}arabic_text']),
      banglaTranslation: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}bangla_translation']),
    );
  }

  @override
  $ExampleAyahsTable createAlias(String alias) {
    return $ExampleAyahsTable(attachedDatabase, alias);
  }
}

class ExampleAyah extends DataClass implements Insertable<ExampleAyah> {
  final int id;
  final int wordId;
  final int surahNo;
  final int ayahNo;
  final String? arabicText;
  final String? banglaTranslation;
  const ExampleAyah(
      {required this.id,
      required this.wordId,
      required this.surahNo,
      required this.ayahNo,
      this.arabicText,
      this.banglaTranslation});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['word_id'] = Variable<int>(wordId);
    map['surah_no'] = Variable<int>(surahNo);
    map['ayah_no'] = Variable<int>(ayahNo);
    if (!nullToAbsent || arabicText != null) {
      map['arabic_text'] = Variable<String>(arabicText);
    }
    if (!nullToAbsent || banglaTranslation != null) {
      map['bangla_translation'] = Variable<String>(banglaTranslation);
    }
    return map;
  }

  ExampleAyahsCompanion toCompanion(bool nullToAbsent) {
    return ExampleAyahsCompanion(
      id: Value(id),
      wordId: Value(wordId),
      surahNo: Value(surahNo),
      ayahNo: Value(ayahNo),
      arabicText: arabicText == null && nullToAbsent
          ? const Value.absent()
          : Value(arabicText),
      banglaTranslation: banglaTranslation == null && nullToAbsent
          ? const Value.absent()
          : Value(banglaTranslation),
    );
  }

  factory ExampleAyah.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExampleAyah(
      id: serializer.fromJson<int>(json['id']),
      wordId: serializer.fromJson<int>(json['wordId']),
      surahNo: serializer.fromJson<int>(json['surahNo']),
      ayahNo: serializer.fromJson<int>(json['ayahNo']),
      arabicText: serializer.fromJson<String?>(json['arabicText']),
      banglaTranslation:
          serializer.fromJson<String?>(json['banglaTranslation']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'wordId': serializer.toJson<int>(wordId),
      'surahNo': serializer.toJson<int>(surahNo),
      'ayahNo': serializer.toJson<int>(ayahNo),
      'arabicText': serializer.toJson<String?>(arabicText),
      'banglaTranslation': serializer.toJson<String?>(banglaTranslation),
    };
  }

  ExampleAyah copyWith(
          {int? id,
          int? wordId,
          int? surahNo,
          int? ayahNo,
          Value<String?> arabicText = const Value.absent(),
          Value<String?> banglaTranslation = const Value.absent()}) =>
      ExampleAyah(
        id: id ?? this.id,
        wordId: wordId ?? this.wordId,
        surahNo: surahNo ?? this.surahNo,
        ayahNo: ayahNo ?? this.ayahNo,
        arabicText: arabicText.present ? arabicText.value : this.arabicText,
        banglaTranslation: banglaTranslation.present
            ? banglaTranslation.value
            : this.banglaTranslation,
      );
  ExampleAyah copyWithCompanion(ExampleAyahsCompanion data) {
    return ExampleAyah(
      id: data.id.present ? data.id.value : this.id,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      surahNo: data.surahNo.present ? data.surahNo.value : this.surahNo,
      ayahNo: data.ayahNo.present ? data.ayahNo.value : this.ayahNo,
      arabicText:
          data.arabicText.present ? data.arabicText.value : this.arabicText,
      banglaTranslation: data.banglaTranslation.present
          ? data.banglaTranslation.value
          : this.banglaTranslation,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExampleAyah(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('surahNo: $surahNo, ')
          ..write('ayahNo: $ayahNo, ')
          ..write('arabicText: $arabicText, ')
          ..write('banglaTranslation: $banglaTranslation')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, wordId, surahNo, ayahNo, arabicText, banglaTranslation);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExampleAyah &&
          other.id == this.id &&
          other.wordId == this.wordId &&
          other.surahNo == this.surahNo &&
          other.ayahNo == this.ayahNo &&
          other.arabicText == this.arabicText &&
          other.banglaTranslation == this.banglaTranslation);
}

class ExampleAyahsCompanion extends UpdateCompanion<ExampleAyah> {
  final Value<int> id;
  final Value<int> wordId;
  final Value<int> surahNo;
  final Value<int> ayahNo;
  final Value<String?> arabicText;
  final Value<String?> banglaTranslation;
  const ExampleAyahsCompanion({
    this.id = const Value.absent(),
    this.wordId = const Value.absent(),
    this.surahNo = const Value.absent(),
    this.ayahNo = const Value.absent(),
    this.arabicText = const Value.absent(),
    this.banglaTranslation = const Value.absent(),
  });
  ExampleAyahsCompanion.insert({
    this.id = const Value.absent(),
    required int wordId,
    required int surahNo,
    required int ayahNo,
    this.arabicText = const Value.absent(),
    this.banglaTranslation = const Value.absent(),
  })  : wordId = Value(wordId),
        surahNo = Value(surahNo),
        ayahNo = Value(ayahNo);
  static Insertable<ExampleAyah> custom({
    Expression<int>? id,
    Expression<int>? wordId,
    Expression<int>? surahNo,
    Expression<int>? ayahNo,
    Expression<String>? arabicText,
    Expression<String>? banglaTranslation,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wordId != null) 'word_id': wordId,
      if (surahNo != null) 'surah_no': surahNo,
      if (ayahNo != null) 'ayah_no': ayahNo,
      if (arabicText != null) 'arabic_text': arabicText,
      if (banglaTranslation != null) 'bangla_translation': banglaTranslation,
    });
  }

  ExampleAyahsCompanion copyWith(
      {Value<int>? id,
      Value<int>? wordId,
      Value<int>? surahNo,
      Value<int>? ayahNo,
      Value<String?>? arabicText,
      Value<String?>? banglaTranslation}) {
    return ExampleAyahsCompanion(
      id: id ?? this.id,
      wordId: wordId ?? this.wordId,
      surahNo: surahNo ?? this.surahNo,
      ayahNo: ayahNo ?? this.ayahNo,
      arabicText: arabicText ?? this.arabicText,
      banglaTranslation: banglaTranslation ?? this.banglaTranslation,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (surahNo.present) {
      map['surah_no'] = Variable<int>(surahNo.value);
    }
    if (ayahNo.present) {
      map['ayah_no'] = Variable<int>(ayahNo.value);
    }
    if (arabicText.present) {
      map['arabic_text'] = Variable<String>(arabicText.value);
    }
    if (banglaTranslation.present) {
      map['bangla_translation'] = Variable<String>(banglaTranslation.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExampleAyahsCompanion(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('surahNo: $surahNo, ')
          ..write('ayahNo: $ayahNo, ')
          ..write('arabicText: $arabicText, ')
          ..write('banglaTranslation: $banglaTranslation')
          ..write(')'))
        .toString();
  }
}

class $RefrainsTable extends Refrains with TableInfo<$RefrainsTable, Refrain> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RefrainsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _groupIdMeta =
      const VerificationMeta('groupId');
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
      'group_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _arabicMeta = const VerificationMeta('arabic');
  @override
  late final GeneratedColumn<String> arabic = GeneratedColumn<String>(
      'arabic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _transliterationMeta =
      const VerificationMeta('transliteration');
  @override
  late final GeneratedColumn<String> transliteration = GeneratedColumn<String>(
      'transliteration', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _banglaMeta = const VerificationMeta('bangla');
  @override
  late final GeneratedColumn<String> bangla = GeneratedColumn<String>(
      'bangla', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _englishMeta =
      const VerificationMeta('english');
  @override
  late final GeneratedColumn<String> english = GeneratedColumn<String>(
      'english', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _occurrenceCountMeta =
      const VerificationMeta('occurrenceCount');
  @override
  late final GeneratedColumn<int> occurrenceCount = GeneratedColumn<int>(
      'occurrence_count', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _refSurahMeta =
      const VerificationMeta('refSurah');
  @override
  late final GeneratedColumn<int> refSurah = GeneratedColumn<int>(
      'ref_surah', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _refAyahMeta =
      const VerificationMeta('refAyah');
  @override
  late final GeneratedColumn<int> refAyah = GeneratedColumn<int>(
      'ref_ayah', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _teachingNoteBnMeta =
      const VerificationMeta('teachingNoteBn');
  @override
  late final GeneratedColumn<String> teachingNoteBn = GeneratedColumn<String>(
      'teaching_note_bn', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _verificationStatusMeta =
      const VerificationMeta('verificationStatus');
  @override
  late final GeneratedColumn<String> verificationStatus =
      GeneratedColumn<String>('verification_status', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('unverified'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        groupId,
        arabic,
        transliteration,
        bangla,
        english,
        occurrenceCount,
        refSurah,
        refAyah,
        teachingNoteBn,
        verificationStatus
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'refrains';
  @override
  VerificationContext validateIntegrity(Insertable<Refrain> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(_groupIdMeta,
          groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta));
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('arabic')) {
      context.handle(_arabicMeta,
          arabic.isAcceptableOrUnknown(data['arabic']!, _arabicMeta));
    } else if (isInserting) {
      context.missing(_arabicMeta);
    }
    if (data.containsKey('transliteration')) {
      context.handle(
          _transliterationMeta,
          transliteration.isAcceptableOrUnknown(
              data['transliteration']!, _transliterationMeta));
    } else if (isInserting) {
      context.missing(_transliterationMeta);
    }
    if (data.containsKey('bangla')) {
      context.handle(_banglaMeta,
          bangla.isAcceptableOrUnknown(data['bangla']!, _banglaMeta));
    } else if (isInserting) {
      context.missing(_banglaMeta);
    }
    if (data.containsKey('english')) {
      context.handle(_englishMeta,
          english.isAcceptableOrUnknown(data['english']!, _englishMeta));
    } else if (isInserting) {
      context.missing(_englishMeta);
    }
    if (data.containsKey('occurrence_count')) {
      context.handle(
          _occurrenceCountMeta,
          occurrenceCount.isAcceptableOrUnknown(
              data['occurrence_count']!, _occurrenceCountMeta));
    } else if (isInserting) {
      context.missing(_occurrenceCountMeta);
    }
    if (data.containsKey('ref_surah')) {
      context.handle(_refSurahMeta,
          refSurah.isAcceptableOrUnknown(data['ref_surah']!, _refSurahMeta));
    } else if (isInserting) {
      context.missing(_refSurahMeta);
    }
    if (data.containsKey('ref_ayah')) {
      context.handle(_refAyahMeta,
          refAyah.isAcceptableOrUnknown(data['ref_ayah']!, _refAyahMeta));
    } else if (isInserting) {
      context.missing(_refAyahMeta);
    }
    if (data.containsKey('teaching_note_bn')) {
      context.handle(
          _teachingNoteBnMeta,
          teachingNoteBn.isAcceptableOrUnknown(
              data['teaching_note_bn']!, _teachingNoteBnMeta));
    }
    if (data.containsKey('verification_status')) {
      context.handle(
          _verificationStatusMeta,
          verificationStatus.isAcceptableOrUnknown(
              data['verification_status']!, _verificationStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Refrain map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Refrain(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      groupId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}group_id'])!,
      arabic: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}arabic'])!,
      transliteration: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}transliteration'])!,
      bangla: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bangla'])!,
      english: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}english'])!,
      occurrenceCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}occurrence_count'])!,
      refSurah: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ref_surah'])!,
      refAyah: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ref_ayah'])!,
      teachingNoteBn: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}teaching_note_bn']),
      verificationStatus: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}verification_status'])!,
    );
  }

  @override
  $RefrainsTable createAlias(String alias) {
    return $RefrainsTable(attachedDatabase, alias);
  }
}

class Refrain extends DataClass implements Insertable<Refrain> {
  final int id;
  final int groupId;
  final String arabic;
  final String transliteration;
  final String bangla;
  final String english;
  final int occurrenceCount;
  final int refSurah;
  final int refAyah;
  final String? teachingNoteBn;
  final String verificationStatus;
  const Refrain(
      {required this.id,
      required this.groupId,
      required this.arabic,
      required this.transliteration,
      required this.bangla,
      required this.english,
      required this.occurrenceCount,
      required this.refSurah,
      required this.refAyah,
      this.teachingNoteBn,
      required this.verificationStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['group_id'] = Variable<int>(groupId);
    map['arabic'] = Variable<String>(arabic);
    map['transliteration'] = Variable<String>(transliteration);
    map['bangla'] = Variable<String>(bangla);
    map['english'] = Variable<String>(english);
    map['occurrence_count'] = Variable<int>(occurrenceCount);
    map['ref_surah'] = Variable<int>(refSurah);
    map['ref_ayah'] = Variable<int>(refAyah);
    if (!nullToAbsent || teachingNoteBn != null) {
      map['teaching_note_bn'] = Variable<String>(teachingNoteBn);
    }
    map['verification_status'] = Variable<String>(verificationStatus);
    return map;
  }

  RefrainsCompanion toCompanion(bool nullToAbsent) {
    return RefrainsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      arabic: Value(arabic),
      transliteration: Value(transliteration),
      bangla: Value(bangla),
      english: Value(english),
      occurrenceCount: Value(occurrenceCount),
      refSurah: Value(refSurah),
      refAyah: Value(refAyah),
      teachingNoteBn: teachingNoteBn == null && nullToAbsent
          ? const Value.absent()
          : Value(teachingNoteBn),
      verificationStatus: Value(verificationStatus),
    );
  }

  factory Refrain.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Refrain(
      id: serializer.fromJson<int>(json['id']),
      groupId: serializer.fromJson<int>(json['groupId']),
      arabic: serializer.fromJson<String>(json['arabic']),
      transliteration: serializer.fromJson<String>(json['transliteration']),
      bangla: serializer.fromJson<String>(json['bangla']),
      english: serializer.fromJson<String>(json['english']),
      occurrenceCount: serializer.fromJson<int>(json['occurrenceCount']),
      refSurah: serializer.fromJson<int>(json['refSurah']),
      refAyah: serializer.fromJson<int>(json['refAyah']),
      teachingNoteBn: serializer.fromJson<String?>(json['teachingNoteBn']),
      verificationStatus:
          serializer.fromJson<String>(json['verificationStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'groupId': serializer.toJson<int>(groupId),
      'arabic': serializer.toJson<String>(arabic),
      'transliteration': serializer.toJson<String>(transliteration),
      'bangla': serializer.toJson<String>(bangla),
      'english': serializer.toJson<String>(english),
      'occurrenceCount': serializer.toJson<int>(occurrenceCount),
      'refSurah': serializer.toJson<int>(refSurah),
      'refAyah': serializer.toJson<int>(refAyah),
      'teachingNoteBn': serializer.toJson<String?>(teachingNoteBn),
      'verificationStatus': serializer.toJson<String>(verificationStatus),
    };
  }

  Refrain copyWith(
          {int? id,
          int? groupId,
          String? arabic,
          String? transliteration,
          String? bangla,
          String? english,
          int? occurrenceCount,
          int? refSurah,
          int? refAyah,
          Value<String?> teachingNoteBn = const Value.absent(),
          String? verificationStatus}) =>
      Refrain(
        id: id ?? this.id,
        groupId: groupId ?? this.groupId,
        arabic: arabic ?? this.arabic,
        transliteration: transliteration ?? this.transliteration,
        bangla: bangla ?? this.bangla,
        english: english ?? this.english,
        occurrenceCount: occurrenceCount ?? this.occurrenceCount,
        refSurah: refSurah ?? this.refSurah,
        refAyah: refAyah ?? this.refAyah,
        teachingNoteBn:
            teachingNoteBn.present ? teachingNoteBn.value : this.teachingNoteBn,
        verificationStatus: verificationStatus ?? this.verificationStatus,
      );
  Refrain copyWithCompanion(RefrainsCompanion data) {
    return Refrain(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      arabic: data.arabic.present ? data.arabic.value : this.arabic,
      transliteration: data.transliteration.present
          ? data.transliteration.value
          : this.transliteration,
      bangla: data.bangla.present ? data.bangla.value : this.bangla,
      english: data.english.present ? data.english.value : this.english,
      occurrenceCount: data.occurrenceCount.present
          ? data.occurrenceCount.value
          : this.occurrenceCount,
      refSurah: data.refSurah.present ? data.refSurah.value : this.refSurah,
      refAyah: data.refAyah.present ? data.refAyah.value : this.refAyah,
      teachingNoteBn: data.teachingNoteBn.present
          ? data.teachingNoteBn.value
          : this.teachingNoteBn,
      verificationStatus: data.verificationStatus.present
          ? data.verificationStatus.value
          : this.verificationStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Refrain(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('arabic: $arabic, ')
          ..write('transliteration: $transliteration, ')
          ..write('bangla: $bangla, ')
          ..write('english: $english, ')
          ..write('occurrenceCount: $occurrenceCount, ')
          ..write('refSurah: $refSurah, ')
          ..write('refAyah: $refAyah, ')
          ..write('teachingNoteBn: $teachingNoteBn, ')
          ..write('verificationStatus: $verificationStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      groupId,
      arabic,
      transliteration,
      bangla,
      english,
      occurrenceCount,
      refSurah,
      refAyah,
      teachingNoteBn,
      verificationStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Refrain &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.arabic == this.arabic &&
          other.transliteration == this.transliteration &&
          other.bangla == this.bangla &&
          other.english == this.english &&
          other.occurrenceCount == this.occurrenceCount &&
          other.refSurah == this.refSurah &&
          other.refAyah == this.refAyah &&
          other.teachingNoteBn == this.teachingNoteBn &&
          other.verificationStatus == this.verificationStatus);
}

class RefrainsCompanion extends UpdateCompanion<Refrain> {
  final Value<int> id;
  final Value<int> groupId;
  final Value<String> arabic;
  final Value<String> transliteration;
  final Value<String> bangla;
  final Value<String> english;
  final Value<int> occurrenceCount;
  final Value<int> refSurah;
  final Value<int> refAyah;
  final Value<String?> teachingNoteBn;
  final Value<String> verificationStatus;
  const RefrainsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.arabic = const Value.absent(),
    this.transliteration = const Value.absent(),
    this.bangla = const Value.absent(),
    this.english = const Value.absent(),
    this.occurrenceCount = const Value.absent(),
    this.refSurah = const Value.absent(),
    this.refAyah = const Value.absent(),
    this.teachingNoteBn = const Value.absent(),
    this.verificationStatus = const Value.absent(),
  });
  RefrainsCompanion.insert({
    this.id = const Value.absent(),
    required int groupId,
    required String arabic,
    required String transliteration,
    required String bangla,
    required String english,
    required int occurrenceCount,
    required int refSurah,
    required int refAyah,
    this.teachingNoteBn = const Value.absent(),
    this.verificationStatus = const Value.absent(),
  })  : groupId = Value(groupId),
        arabic = Value(arabic),
        transliteration = Value(transliteration),
        bangla = Value(bangla),
        english = Value(english),
        occurrenceCount = Value(occurrenceCount),
        refSurah = Value(refSurah),
        refAyah = Value(refAyah);
  static Insertable<Refrain> custom({
    Expression<int>? id,
    Expression<int>? groupId,
    Expression<String>? arabic,
    Expression<String>? transliteration,
    Expression<String>? bangla,
    Expression<String>? english,
    Expression<int>? occurrenceCount,
    Expression<int>? refSurah,
    Expression<int>? refAyah,
    Expression<String>? teachingNoteBn,
    Expression<String>? verificationStatus,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (arabic != null) 'arabic': arabic,
      if (transliteration != null) 'transliteration': transliteration,
      if (bangla != null) 'bangla': bangla,
      if (english != null) 'english': english,
      if (occurrenceCount != null) 'occurrence_count': occurrenceCount,
      if (refSurah != null) 'ref_surah': refSurah,
      if (refAyah != null) 'ref_ayah': refAyah,
      if (teachingNoteBn != null) 'teaching_note_bn': teachingNoteBn,
      if (verificationStatus != null) 'verification_status': verificationStatus,
    });
  }

  RefrainsCompanion copyWith(
      {Value<int>? id,
      Value<int>? groupId,
      Value<String>? arabic,
      Value<String>? transliteration,
      Value<String>? bangla,
      Value<String>? english,
      Value<int>? occurrenceCount,
      Value<int>? refSurah,
      Value<int>? refAyah,
      Value<String?>? teachingNoteBn,
      Value<String>? verificationStatus}) {
    return RefrainsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      arabic: arabic ?? this.arabic,
      transliteration: transliteration ?? this.transliteration,
      bangla: bangla ?? this.bangla,
      english: english ?? this.english,
      occurrenceCount: occurrenceCount ?? this.occurrenceCount,
      refSurah: refSurah ?? this.refSurah,
      refAyah: refAyah ?? this.refAyah,
      teachingNoteBn: teachingNoteBn ?? this.teachingNoteBn,
      verificationStatus: verificationStatus ?? this.verificationStatus,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (arabic.present) {
      map['arabic'] = Variable<String>(arabic.value);
    }
    if (transliteration.present) {
      map['transliteration'] = Variable<String>(transliteration.value);
    }
    if (bangla.present) {
      map['bangla'] = Variable<String>(bangla.value);
    }
    if (english.present) {
      map['english'] = Variable<String>(english.value);
    }
    if (occurrenceCount.present) {
      map['occurrence_count'] = Variable<int>(occurrenceCount.value);
    }
    if (refSurah.present) {
      map['ref_surah'] = Variable<int>(refSurah.value);
    }
    if (refAyah.present) {
      map['ref_ayah'] = Variable<int>(refAyah.value);
    }
    if (teachingNoteBn.present) {
      map['teaching_note_bn'] = Variable<String>(teachingNoteBn.value);
    }
    if (verificationStatus.present) {
      map['verification_status'] = Variable<String>(verificationStatus.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RefrainsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('arabic: $arabic, ')
          ..write('transliteration: $transliteration, ')
          ..write('bangla: $bangla, ')
          ..write('english: $english, ')
          ..write('occurrenceCount: $occurrenceCount, ')
          ..write('refSurah: $refSurah, ')
          ..write('refAyah: $refAyah, ')
          ..write('teachingNoteBn: $teachingNoteBn, ')
          ..write('verificationStatus: $verificationStatus')
          ..write(')'))
        .toString();
  }
}

class $Names99Table extends Names99 with TableInfo<$Names99Table, Name99> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $Names99Table(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _arabicMeta = const VerificationMeta('arabic');
  @override
  late final GeneratedColumn<String> arabic = GeneratedColumn<String>(
      'arabic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _transliterationMeta =
      const VerificationMeta('transliteration');
  @override
  late final GeneratedColumn<String> transliteration = GeneratedColumn<String>(
      'transliteration', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _banglaMeta = const VerificationMeta('bangla');
  @override
  late final GeneratedColumn<String> bangla = GeneratedColumn<String>(
      'bangla', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _englishMeta =
      const VerificationMeta('english');
  @override
  late final GeneratedColumn<String> english = GeneratedColumn<String>(
      'english', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _occurrenceCountMeta =
      const VerificationMeta('occurrenceCount');
  @override
  late final GeneratedColumn<int> occurrenceCount = GeneratedColumn<int>(
      'occurrence_count', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _refTextMeta =
      const VerificationMeta('refText');
  @override
  late final GeneratedColumn<String> refText = GeneratedColumn<String>(
      'ref_text', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _hookFactBnMeta =
      const VerificationMeta('hookFactBn');
  @override
  late final GeneratedColumn<String> hookFactBn = GeneratedColumn<String>(
      'hook_fact_bn', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _verificationStatusMeta =
      const VerificationMeta('verificationStatus');
  @override
  late final GeneratedColumn<String> verificationStatus =
      GeneratedColumn<String>('verification_status', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('unverified'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        position,
        arabic,
        transliteration,
        bangla,
        english,
        occurrenceCount,
        refText,
        hookFactBn,
        verificationStatus
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'names99';
  @override
  VerificationContext validateIntegrity(Insertable<Name99> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('arabic')) {
      context.handle(_arabicMeta,
          arabic.isAcceptableOrUnknown(data['arabic']!, _arabicMeta));
    } else if (isInserting) {
      context.missing(_arabicMeta);
    }
    if (data.containsKey('transliteration')) {
      context.handle(
          _transliterationMeta,
          transliteration.isAcceptableOrUnknown(
              data['transliteration']!, _transliterationMeta));
    } else if (isInserting) {
      context.missing(_transliterationMeta);
    }
    if (data.containsKey('bangla')) {
      context.handle(_banglaMeta,
          bangla.isAcceptableOrUnknown(data['bangla']!, _banglaMeta));
    } else if (isInserting) {
      context.missing(_banglaMeta);
    }
    if (data.containsKey('english')) {
      context.handle(_englishMeta,
          english.isAcceptableOrUnknown(data['english']!, _englishMeta));
    } else if (isInserting) {
      context.missing(_englishMeta);
    }
    if (data.containsKey('occurrence_count')) {
      context.handle(
          _occurrenceCountMeta,
          occurrenceCount.isAcceptableOrUnknown(
              data['occurrence_count']!, _occurrenceCountMeta));
    }
    if (data.containsKey('ref_text')) {
      context.handle(_refTextMeta,
          refText.isAcceptableOrUnknown(data['ref_text']!, _refTextMeta));
    }
    if (data.containsKey('hook_fact_bn')) {
      context.handle(
          _hookFactBnMeta,
          hookFactBn.isAcceptableOrUnknown(
              data['hook_fact_bn']!, _hookFactBnMeta));
    }
    if (data.containsKey('verification_status')) {
      context.handle(
          _verificationStatusMeta,
          verificationStatus.isAcceptableOrUnknown(
              data['verification_status']!, _verificationStatusMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Name99 map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Name99(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      arabic: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}arabic'])!,
      transliteration: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}transliteration'])!,
      bangla: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bangla'])!,
      english: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}english'])!,
      occurrenceCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}occurrence_count']),
      refText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ref_text']),
      hookFactBn: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hook_fact_bn']),
      verificationStatus: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}verification_status'])!,
    );
  }

  @override
  $Names99Table createAlias(String alias) {
    return $Names99Table(attachedDatabase, alias);
  }
}

class Name99 extends DataClass implements Insertable<Name99> {
  final int id;
  final int position;
  final String arabic;
  final String transliteration;
  final String bangla;
  final String english;
  final int? occurrenceCount;
  final String? refText;
  final String? hookFactBn;
  final String verificationStatus;
  const Name99(
      {required this.id,
      required this.position,
      required this.arabic,
      required this.transliteration,
      required this.bangla,
      required this.english,
      this.occurrenceCount,
      this.refText,
      this.hookFactBn,
      required this.verificationStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['position'] = Variable<int>(position);
    map['arabic'] = Variable<String>(arabic);
    map['transliteration'] = Variable<String>(transliteration);
    map['bangla'] = Variable<String>(bangla);
    map['english'] = Variable<String>(english);
    if (!nullToAbsent || occurrenceCount != null) {
      map['occurrence_count'] = Variable<int>(occurrenceCount);
    }
    if (!nullToAbsent || refText != null) {
      map['ref_text'] = Variable<String>(refText);
    }
    if (!nullToAbsent || hookFactBn != null) {
      map['hook_fact_bn'] = Variable<String>(hookFactBn);
    }
    map['verification_status'] = Variable<String>(verificationStatus);
    return map;
  }

  Names99Companion toCompanion(bool nullToAbsent) {
    return Names99Companion(
      id: Value(id),
      position: Value(position),
      arabic: Value(arabic),
      transliteration: Value(transliteration),
      bangla: Value(bangla),
      english: Value(english),
      occurrenceCount: occurrenceCount == null && nullToAbsent
          ? const Value.absent()
          : Value(occurrenceCount),
      refText: refText == null && nullToAbsent
          ? const Value.absent()
          : Value(refText),
      hookFactBn: hookFactBn == null && nullToAbsent
          ? const Value.absent()
          : Value(hookFactBn),
      verificationStatus: Value(verificationStatus),
    );
  }

  factory Name99.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Name99(
      id: serializer.fromJson<int>(json['id']),
      position: serializer.fromJson<int>(json['position']),
      arabic: serializer.fromJson<String>(json['arabic']),
      transliteration: serializer.fromJson<String>(json['transliteration']),
      bangla: serializer.fromJson<String>(json['bangla']),
      english: serializer.fromJson<String>(json['english']),
      occurrenceCount: serializer.fromJson<int?>(json['occurrenceCount']),
      refText: serializer.fromJson<String?>(json['refText']),
      hookFactBn: serializer.fromJson<String?>(json['hookFactBn']),
      verificationStatus:
          serializer.fromJson<String>(json['verificationStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'position': serializer.toJson<int>(position),
      'arabic': serializer.toJson<String>(arabic),
      'transliteration': serializer.toJson<String>(transliteration),
      'bangla': serializer.toJson<String>(bangla),
      'english': serializer.toJson<String>(english),
      'occurrenceCount': serializer.toJson<int?>(occurrenceCount),
      'refText': serializer.toJson<String?>(refText),
      'hookFactBn': serializer.toJson<String?>(hookFactBn),
      'verificationStatus': serializer.toJson<String>(verificationStatus),
    };
  }

  Name99 copyWith(
          {int? id,
          int? position,
          String? arabic,
          String? transliteration,
          String? bangla,
          String? english,
          Value<int?> occurrenceCount = const Value.absent(),
          Value<String?> refText = const Value.absent(),
          Value<String?> hookFactBn = const Value.absent(),
          String? verificationStatus}) =>
      Name99(
        id: id ?? this.id,
        position: position ?? this.position,
        arabic: arabic ?? this.arabic,
        transliteration: transliteration ?? this.transliteration,
        bangla: bangla ?? this.bangla,
        english: english ?? this.english,
        occurrenceCount: occurrenceCount.present
            ? occurrenceCount.value
            : this.occurrenceCount,
        refText: refText.present ? refText.value : this.refText,
        hookFactBn: hookFactBn.present ? hookFactBn.value : this.hookFactBn,
        verificationStatus: verificationStatus ?? this.verificationStatus,
      );
  Name99 copyWithCompanion(Names99Companion data) {
    return Name99(
      id: data.id.present ? data.id.value : this.id,
      position: data.position.present ? data.position.value : this.position,
      arabic: data.arabic.present ? data.arabic.value : this.arabic,
      transliteration: data.transliteration.present
          ? data.transliteration.value
          : this.transliteration,
      bangla: data.bangla.present ? data.bangla.value : this.bangla,
      english: data.english.present ? data.english.value : this.english,
      occurrenceCount: data.occurrenceCount.present
          ? data.occurrenceCount.value
          : this.occurrenceCount,
      refText: data.refText.present ? data.refText.value : this.refText,
      hookFactBn:
          data.hookFactBn.present ? data.hookFactBn.value : this.hookFactBn,
      verificationStatus: data.verificationStatus.present
          ? data.verificationStatus.value
          : this.verificationStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Name99(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('arabic: $arabic, ')
          ..write('transliteration: $transliteration, ')
          ..write('bangla: $bangla, ')
          ..write('english: $english, ')
          ..write('occurrenceCount: $occurrenceCount, ')
          ..write('refText: $refText, ')
          ..write('hookFactBn: $hookFactBn, ')
          ..write('verificationStatus: $verificationStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, position, arabic, transliteration, bangla,
      english, occurrenceCount, refText, hookFactBn, verificationStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Name99 &&
          other.id == this.id &&
          other.position == this.position &&
          other.arabic == this.arabic &&
          other.transliteration == this.transliteration &&
          other.bangla == this.bangla &&
          other.english == this.english &&
          other.occurrenceCount == this.occurrenceCount &&
          other.refText == this.refText &&
          other.hookFactBn == this.hookFactBn &&
          other.verificationStatus == this.verificationStatus);
}

class Names99Companion extends UpdateCompanion<Name99> {
  final Value<int> id;
  final Value<int> position;
  final Value<String> arabic;
  final Value<String> transliteration;
  final Value<String> bangla;
  final Value<String> english;
  final Value<int?> occurrenceCount;
  final Value<String?> refText;
  final Value<String?> hookFactBn;
  final Value<String> verificationStatus;
  const Names99Companion({
    this.id = const Value.absent(),
    this.position = const Value.absent(),
    this.arabic = const Value.absent(),
    this.transliteration = const Value.absent(),
    this.bangla = const Value.absent(),
    this.english = const Value.absent(),
    this.occurrenceCount = const Value.absent(),
    this.refText = const Value.absent(),
    this.hookFactBn = const Value.absent(),
    this.verificationStatus = const Value.absent(),
  });
  Names99Companion.insert({
    this.id = const Value.absent(),
    required int position,
    required String arabic,
    required String transliteration,
    required String bangla,
    required String english,
    this.occurrenceCount = const Value.absent(),
    this.refText = const Value.absent(),
    this.hookFactBn = const Value.absent(),
    this.verificationStatus = const Value.absent(),
  })  : position = Value(position),
        arabic = Value(arabic),
        transliteration = Value(transliteration),
        bangla = Value(bangla),
        english = Value(english);
  static Insertable<Name99> custom({
    Expression<int>? id,
    Expression<int>? position,
    Expression<String>? arabic,
    Expression<String>? transliteration,
    Expression<String>? bangla,
    Expression<String>? english,
    Expression<int>? occurrenceCount,
    Expression<String>? refText,
    Expression<String>? hookFactBn,
    Expression<String>? verificationStatus,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (position != null) 'position': position,
      if (arabic != null) 'arabic': arabic,
      if (transliteration != null) 'transliteration': transliteration,
      if (bangla != null) 'bangla': bangla,
      if (english != null) 'english': english,
      if (occurrenceCount != null) 'occurrence_count': occurrenceCount,
      if (refText != null) 'ref_text': refText,
      if (hookFactBn != null) 'hook_fact_bn': hookFactBn,
      if (verificationStatus != null) 'verification_status': verificationStatus,
    });
  }

  Names99Companion copyWith(
      {Value<int>? id,
      Value<int>? position,
      Value<String>? arabic,
      Value<String>? transliteration,
      Value<String>? bangla,
      Value<String>? english,
      Value<int?>? occurrenceCount,
      Value<String?>? refText,
      Value<String?>? hookFactBn,
      Value<String>? verificationStatus}) {
    return Names99Companion(
      id: id ?? this.id,
      position: position ?? this.position,
      arabic: arabic ?? this.arabic,
      transliteration: transliteration ?? this.transliteration,
      bangla: bangla ?? this.bangla,
      english: english ?? this.english,
      occurrenceCount: occurrenceCount ?? this.occurrenceCount,
      refText: refText ?? this.refText,
      hookFactBn: hookFactBn ?? this.hookFactBn,
      verificationStatus: verificationStatus ?? this.verificationStatus,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (arabic.present) {
      map['arabic'] = Variable<String>(arabic.value);
    }
    if (transliteration.present) {
      map['transliteration'] = Variable<String>(transliteration.value);
    }
    if (bangla.present) {
      map['bangla'] = Variable<String>(bangla.value);
    }
    if (english.present) {
      map['english'] = Variable<String>(english.value);
    }
    if (occurrenceCount.present) {
      map['occurrence_count'] = Variable<int>(occurrenceCount.value);
    }
    if (refText.present) {
      map['ref_text'] = Variable<String>(refText.value);
    }
    if (hookFactBn.present) {
      map['hook_fact_bn'] = Variable<String>(hookFactBn.value);
    }
    if (verificationStatus.present) {
      map['verification_status'] = Variable<String>(verificationStatus.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('Names99Companion(')
          ..write('id: $id, ')
          ..write('position: $position, ')
          ..write('arabic: $arabic, ')
          ..write('transliteration: $transliteration, ')
          ..write('bangla: $bangla, ')
          ..write('english: $english, ')
          ..write('occurrenceCount: $occurrenceCount, ')
          ..write('refText: $refText, ')
          ..write('hookFactBn: $hookFactBn, ')
          ..write('verificationStatus: $verificationStatus')
          ..write(')'))
        .toString();
  }
}

class $SurahsTable extends Surahs with TableInfo<$SurahsTable, Surah> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SurahsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _surahNoMeta =
      const VerificationMeta('surahNo');
  @override
  late final GeneratedColumn<int> surahNo = GeneratedColumn<int>(
      'surah_no', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _nameArMeta = const VerificationMeta('nameAr');
  @override
  late final GeneratedColumn<String> nameAr = GeneratedColumn<String>(
      'name_ar', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameBnMeta = const VerificationMeta('nameBn');
  @override
  late final GeneratedColumn<String> nameBn = GeneratedColumn<String>(
      'name_bn', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeaningBnMeta =
      const VerificationMeta('nameMeaningBn');
  @override
  late final GeneratedColumn<String> nameMeaningBn = GeneratedColumn<String>(
      'name_meaning_bn', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ayatCountMeta =
      const VerificationMeta('ayatCount');
  @override
  late final GeneratedColumn<int> ayatCount = GeneratedColumn<int>(
      'ayat_count', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _revelationMeta =
      const VerificationMeta('revelation');
  @override
  late final GeneratedColumn<String> revelation = GeneratedColumn<String>(
      'revelation', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contextNoteBnMeta =
      const VerificationMeta('contextNoteBn');
  @override
  late final GeneratedColumn<String> contextNoteBn = GeneratedColumn<String>(
      'context_note_bn', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        surahNo,
        nameAr,
        nameBn,
        nameMeaningBn,
        ayatCount,
        revelation,
        contextNoteBn
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'surahs';
  @override
  VerificationContext validateIntegrity(Insertable<Surah> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('surah_no')) {
      context.handle(_surahNoMeta,
          surahNo.isAcceptableOrUnknown(data['surah_no']!, _surahNoMeta));
    } else if (isInserting) {
      context.missing(_surahNoMeta);
    }
    if (data.containsKey('name_ar')) {
      context.handle(_nameArMeta,
          nameAr.isAcceptableOrUnknown(data['name_ar']!, _nameArMeta));
    } else if (isInserting) {
      context.missing(_nameArMeta);
    }
    if (data.containsKey('name_bn')) {
      context.handle(_nameBnMeta,
          nameBn.isAcceptableOrUnknown(data['name_bn']!, _nameBnMeta));
    } else if (isInserting) {
      context.missing(_nameBnMeta);
    }
    if (data.containsKey('name_meaning_bn')) {
      context.handle(
          _nameMeaningBnMeta,
          nameMeaningBn.isAcceptableOrUnknown(
              data['name_meaning_bn']!, _nameMeaningBnMeta));
    } else if (isInserting) {
      context.missing(_nameMeaningBnMeta);
    }
    if (data.containsKey('ayat_count')) {
      context.handle(_ayatCountMeta,
          ayatCount.isAcceptableOrUnknown(data['ayat_count']!, _ayatCountMeta));
    } else if (isInserting) {
      context.missing(_ayatCountMeta);
    }
    if (data.containsKey('revelation')) {
      context.handle(
          _revelationMeta,
          revelation.isAcceptableOrUnknown(
              data['revelation']!, _revelationMeta));
    } else if (isInserting) {
      context.missing(_revelationMeta);
    }
    if (data.containsKey('context_note_bn')) {
      context.handle(
          _contextNoteBnMeta,
          contextNoteBn.isAcceptableOrUnknown(
              data['context_note_bn']!, _contextNoteBnMeta));
    } else if (isInserting) {
      context.missing(_contextNoteBnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Surah map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Surah(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      surahNo: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}surah_no'])!,
      nameAr: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name_ar'])!,
      nameBn: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name_bn'])!,
      nameMeaningBn: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}name_meaning_bn'])!,
      ayatCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ayat_count'])!,
      revelation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}revelation'])!,
      contextNoteBn: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}context_note_bn'])!,
    );
  }

  @override
  $SurahsTable createAlias(String alias) {
    return $SurahsTable(attachedDatabase, alias);
  }
}

class Surah extends DataClass implements Insertable<Surah> {
  final int id;
  final int surahNo;
  final String nameAr;
  final String nameBn;
  final String nameMeaningBn;
  final int ayatCount;
  final String revelation;
  final String contextNoteBn;
  const Surah(
      {required this.id,
      required this.surahNo,
      required this.nameAr,
      required this.nameBn,
      required this.nameMeaningBn,
      required this.ayatCount,
      required this.revelation,
      required this.contextNoteBn});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah_no'] = Variable<int>(surahNo);
    map['name_ar'] = Variable<String>(nameAr);
    map['name_bn'] = Variable<String>(nameBn);
    map['name_meaning_bn'] = Variable<String>(nameMeaningBn);
    map['ayat_count'] = Variable<int>(ayatCount);
    map['revelation'] = Variable<String>(revelation);
    map['context_note_bn'] = Variable<String>(contextNoteBn);
    return map;
  }

  SurahsCompanion toCompanion(bool nullToAbsent) {
    return SurahsCompanion(
      id: Value(id),
      surahNo: Value(surahNo),
      nameAr: Value(nameAr),
      nameBn: Value(nameBn),
      nameMeaningBn: Value(nameMeaningBn),
      ayatCount: Value(ayatCount),
      revelation: Value(revelation),
      contextNoteBn: Value(contextNoteBn),
    );
  }

  factory Surah.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Surah(
      id: serializer.fromJson<int>(json['id']),
      surahNo: serializer.fromJson<int>(json['surahNo']),
      nameAr: serializer.fromJson<String>(json['nameAr']),
      nameBn: serializer.fromJson<String>(json['nameBn']),
      nameMeaningBn: serializer.fromJson<String>(json['nameMeaningBn']),
      ayatCount: serializer.fromJson<int>(json['ayatCount']),
      revelation: serializer.fromJson<String>(json['revelation']),
      contextNoteBn: serializer.fromJson<String>(json['contextNoteBn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surahNo': serializer.toJson<int>(surahNo),
      'nameAr': serializer.toJson<String>(nameAr),
      'nameBn': serializer.toJson<String>(nameBn),
      'nameMeaningBn': serializer.toJson<String>(nameMeaningBn),
      'ayatCount': serializer.toJson<int>(ayatCount),
      'revelation': serializer.toJson<String>(revelation),
      'contextNoteBn': serializer.toJson<String>(contextNoteBn),
    };
  }

  Surah copyWith(
          {int? id,
          int? surahNo,
          String? nameAr,
          String? nameBn,
          String? nameMeaningBn,
          int? ayatCount,
          String? revelation,
          String? contextNoteBn}) =>
      Surah(
        id: id ?? this.id,
        surahNo: surahNo ?? this.surahNo,
        nameAr: nameAr ?? this.nameAr,
        nameBn: nameBn ?? this.nameBn,
        nameMeaningBn: nameMeaningBn ?? this.nameMeaningBn,
        ayatCount: ayatCount ?? this.ayatCount,
        revelation: revelation ?? this.revelation,
        contextNoteBn: contextNoteBn ?? this.contextNoteBn,
      );
  Surah copyWithCompanion(SurahsCompanion data) {
    return Surah(
      id: data.id.present ? data.id.value : this.id,
      surahNo: data.surahNo.present ? data.surahNo.value : this.surahNo,
      nameAr: data.nameAr.present ? data.nameAr.value : this.nameAr,
      nameBn: data.nameBn.present ? data.nameBn.value : this.nameBn,
      nameMeaningBn: data.nameMeaningBn.present
          ? data.nameMeaningBn.value
          : this.nameMeaningBn,
      ayatCount: data.ayatCount.present ? data.ayatCount.value : this.ayatCount,
      revelation:
          data.revelation.present ? data.revelation.value : this.revelation,
      contextNoteBn: data.contextNoteBn.present
          ? data.contextNoteBn.value
          : this.contextNoteBn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Surah(')
          ..write('id: $id, ')
          ..write('surahNo: $surahNo, ')
          ..write('nameAr: $nameAr, ')
          ..write('nameBn: $nameBn, ')
          ..write('nameMeaningBn: $nameMeaningBn, ')
          ..write('ayatCount: $ayatCount, ')
          ..write('revelation: $revelation, ')
          ..write('contextNoteBn: $contextNoteBn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, surahNo, nameAr, nameBn, nameMeaningBn,
      ayatCount, revelation, contextNoteBn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Surah &&
          other.id == this.id &&
          other.surahNo == this.surahNo &&
          other.nameAr == this.nameAr &&
          other.nameBn == this.nameBn &&
          other.nameMeaningBn == this.nameMeaningBn &&
          other.ayatCount == this.ayatCount &&
          other.revelation == this.revelation &&
          other.contextNoteBn == this.contextNoteBn);
}

class SurahsCompanion extends UpdateCompanion<Surah> {
  final Value<int> id;
  final Value<int> surahNo;
  final Value<String> nameAr;
  final Value<String> nameBn;
  final Value<String> nameMeaningBn;
  final Value<int> ayatCount;
  final Value<String> revelation;
  final Value<String> contextNoteBn;
  const SurahsCompanion({
    this.id = const Value.absent(),
    this.surahNo = const Value.absent(),
    this.nameAr = const Value.absent(),
    this.nameBn = const Value.absent(),
    this.nameMeaningBn = const Value.absent(),
    this.ayatCount = const Value.absent(),
    this.revelation = const Value.absent(),
    this.contextNoteBn = const Value.absent(),
  });
  SurahsCompanion.insert({
    this.id = const Value.absent(),
    required int surahNo,
    required String nameAr,
    required String nameBn,
    required String nameMeaningBn,
    required int ayatCount,
    required String revelation,
    required String contextNoteBn,
  })  : surahNo = Value(surahNo),
        nameAr = Value(nameAr),
        nameBn = Value(nameBn),
        nameMeaningBn = Value(nameMeaningBn),
        ayatCount = Value(ayatCount),
        revelation = Value(revelation),
        contextNoteBn = Value(contextNoteBn);
  static Insertable<Surah> custom({
    Expression<int>? id,
    Expression<int>? surahNo,
    Expression<String>? nameAr,
    Expression<String>? nameBn,
    Expression<String>? nameMeaningBn,
    Expression<int>? ayatCount,
    Expression<String>? revelation,
    Expression<String>? contextNoteBn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surahNo != null) 'surah_no': surahNo,
      if (nameAr != null) 'name_ar': nameAr,
      if (nameBn != null) 'name_bn': nameBn,
      if (nameMeaningBn != null) 'name_meaning_bn': nameMeaningBn,
      if (ayatCount != null) 'ayat_count': ayatCount,
      if (revelation != null) 'revelation': revelation,
      if (contextNoteBn != null) 'context_note_bn': contextNoteBn,
    });
  }

  SurahsCompanion copyWith(
      {Value<int>? id,
      Value<int>? surahNo,
      Value<String>? nameAr,
      Value<String>? nameBn,
      Value<String>? nameMeaningBn,
      Value<int>? ayatCount,
      Value<String>? revelation,
      Value<String>? contextNoteBn}) {
    return SurahsCompanion(
      id: id ?? this.id,
      surahNo: surahNo ?? this.surahNo,
      nameAr: nameAr ?? this.nameAr,
      nameBn: nameBn ?? this.nameBn,
      nameMeaningBn: nameMeaningBn ?? this.nameMeaningBn,
      ayatCount: ayatCount ?? this.ayatCount,
      revelation: revelation ?? this.revelation,
      contextNoteBn: contextNoteBn ?? this.contextNoteBn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (surahNo.present) {
      map['surah_no'] = Variable<int>(surahNo.value);
    }
    if (nameAr.present) {
      map['name_ar'] = Variable<String>(nameAr.value);
    }
    if (nameBn.present) {
      map['name_bn'] = Variable<String>(nameBn.value);
    }
    if (nameMeaningBn.present) {
      map['name_meaning_bn'] = Variable<String>(nameMeaningBn.value);
    }
    if (ayatCount.present) {
      map['ayat_count'] = Variable<int>(ayatCount.value);
    }
    if (revelation.present) {
      map['revelation'] = Variable<String>(revelation.value);
    }
    if (contextNoteBn.present) {
      map['context_note_bn'] = Variable<String>(contextNoteBn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SurahsCompanion(')
          ..write('id: $id, ')
          ..write('surahNo: $surahNo, ')
          ..write('nameAr: $nameAr, ')
          ..write('nameBn: $nameBn, ')
          ..write('nameMeaningBn: $nameMeaningBn, ')
          ..write('ayatCount: $ayatCount, ')
          ..write('revelation: $revelation, ')
          ..write('contextNoteBn: $contextNoteBn')
          ..write(')'))
        .toString();
  }
}

class $SurahWordsTable extends SurahWords
    with TableInfo<$SurahWordsTable, SurahWord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SurahWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _surahIdMeta =
      const VerificationMeta('surahId');
  @override
  late final GeneratedColumn<int> surahId = GeneratedColumn<int>(
      'surah_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES surahs (id)'));
  static const VerificationMeta _ayahNoMeta = const VerificationMeta('ayahNo');
  @override
  late final GeneratedColumn<int> ayahNo = GeneratedColumn<int>(
      'ayah_no', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _wordPositionMeta =
      const VerificationMeta('wordPosition');
  @override
  late final GeneratedColumn<int> wordPosition = GeneratedColumn<int>(
      'word_position', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _arabicMeta = const VerificationMeta('arabic');
  @override
  late final GeneratedColumn<String> arabic = GeneratedColumn<String>(
      'arabic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _transliterationMeta =
      const VerificationMeta('transliteration');
  @override
  late final GeneratedColumn<String> transliteration = GeneratedColumn<String>(
      'transliteration', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _banglaGlossMeta =
      const VerificationMeta('banglaGloss');
  @override
  late final GeneratedColumn<String> banglaGloss = GeneratedColumn<String>(
      'bangla_gloss', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rootMeta = const VerificationMeta('root');
  @override
  late final GeneratedColumn<String> root = GeneratedColumn<String>(
      'root', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isKnownWordMeta =
      const VerificationMeta('isKnownWord');
  @override
  late final GeneratedColumn<bool> isKnownWord = GeneratedColumn<bool>(
      'is_known_word', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_known_word" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _linkedWordIdMeta =
      const VerificationMeta('linkedWordId');
  @override
  late final GeneratedColumn<int> linkedWordId = GeneratedColumn<int>(
      'linked_word_id', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES words (id)'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        surahId,
        ayahNo,
        wordPosition,
        arabic,
        transliteration,
        banglaGloss,
        root,
        isKnownWord,
        linkedWordId
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'surah_words';
  @override
  VerificationContext validateIntegrity(Insertable<SurahWord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('surah_id')) {
      context.handle(_surahIdMeta,
          surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta));
    } else if (isInserting) {
      context.missing(_surahIdMeta);
    }
    if (data.containsKey('ayah_no')) {
      context.handle(_ayahNoMeta,
          ayahNo.isAcceptableOrUnknown(data['ayah_no']!, _ayahNoMeta));
    } else if (isInserting) {
      context.missing(_ayahNoMeta);
    }
    if (data.containsKey('word_position')) {
      context.handle(
          _wordPositionMeta,
          wordPosition.isAcceptableOrUnknown(
              data['word_position']!, _wordPositionMeta));
    } else if (isInserting) {
      context.missing(_wordPositionMeta);
    }
    if (data.containsKey('arabic')) {
      context.handle(_arabicMeta,
          arabic.isAcceptableOrUnknown(data['arabic']!, _arabicMeta));
    } else if (isInserting) {
      context.missing(_arabicMeta);
    }
    if (data.containsKey('transliteration')) {
      context.handle(
          _transliterationMeta,
          transliteration.isAcceptableOrUnknown(
              data['transliteration']!, _transliterationMeta));
    } else if (isInserting) {
      context.missing(_transliterationMeta);
    }
    if (data.containsKey('bangla_gloss')) {
      context.handle(
          _banglaGlossMeta,
          banglaGloss.isAcceptableOrUnknown(
              data['bangla_gloss']!, _banglaGlossMeta));
    } else if (isInserting) {
      context.missing(_banglaGlossMeta);
    }
    if (data.containsKey('root')) {
      context.handle(
          _rootMeta, root.isAcceptableOrUnknown(data['root']!, _rootMeta));
    }
    if (data.containsKey('is_known_word')) {
      context.handle(
          _isKnownWordMeta,
          isKnownWord.isAcceptableOrUnknown(
              data['is_known_word']!, _isKnownWordMeta));
    }
    if (data.containsKey('linked_word_id')) {
      context.handle(
          _linkedWordIdMeta,
          linkedWordId.isAcceptableOrUnknown(
              data['linked_word_id']!, _linkedWordIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SurahWord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SurahWord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      surahId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}surah_id'])!,
      ayahNo: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ayah_no'])!,
      wordPosition: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}word_position'])!,
      arabic: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}arabic'])!,
      transliteration: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}transliteration'])!,
      banglaGloss: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bangla_gloss'])!,
      root: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}root']),
      isKnownWord: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_known_word'])!,
      linkedWordId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}linked_word_id']),
    );
  }

  @override
  $SurahWordsTable createAlias(String alias) {
    return $SurahWordsTable(attachedDatabase, alias);
  }
}

class SurahWord extends DataClass implements Insertable<SurahWord> {
  final int id;
  final int surahId;
  final int ayahNo;
  final int wordPosition;
  final String arabic;
  final String transliteration;
  final String banglaGloss;
  final String? root;
  final bool isKnownWord;
  final int? linkedWordId;
  const SurahWord(
      {required this.id,
      required this.surahId,
      required this.ayahNo,
      required this.wordPosition,
      required this.arabic,
      required this.transliteration,
      required this.banglaGloss,
      this.root,
      required this.isKnownWord,
      this.linkedWordId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah_id'] = Variable<int>(surahId);
    map['ayah_no'] = Variable<int>(ayahNo);
    map['word_position'] = Variable<int>(wordPosition);
    map['arabic'] = Variable<String>(arabic);
    map['transliteration'] = Variable<String>(transliteration);
    map['bangla_gloss'] = Variable<String>(banglaGloss);
    if (!nullToAbsent || root != null) {
      map['root'] = Variable<String>(root);
    }
    map['is_known_word'] = Variable<bool>(isKnownWord);
    if (!nullToAbsent || linkedWordId != null) {
      map['linked_word_id'] = Variable<int>(linkedWordId);
    }
    return map;
  }

  SurahWordsCompanion toCompanion(bool nullToAbsent) {
    return SurahWordsCompanion(
      id: Value(id),
      surahId: Value(surahId),
      ayahNo: Value(ayahNo),
      wordPosition: Value(wordPosition),
      arabic: Value(arabic),
      transliteration: Value(transliteration),
      banglaGloss: Value(banglaGloss),
      root: root == null && nullToAbsent ? const Value.absent() : Value(root),
      isKnownWord: Value(isKnownWord),
      linkedWordId: linkedWordId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedWordId),
    );
  }

  factory SurahWord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SurahWord(
      id: serializer.fromJson<int>(json['id']),
      surahId: serializer.fromJson<int>(json['surahId']),
      ayahNo: serializer.fromJson<int>(json['ayahNo']),
      wordPosition: serializer.fromJson<int>(json['wordPosition']),
      arabic: serializer.fromJson<String>(json['arabic']),
      transliteration: serializer.fromJson<String>(json['transliteration']),
      banglaGloss: serializer.fromJson<String>(json['banglaGloss']),
      root: serializer.fromJson<String?>(json['root']),
      isKnownWord: serializer.fromJson<bool>(json['isKnownWord']),
      linkedWordId: serializer.fromJson<int?>(json['linkedWordId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surahId': serializer.toJson<int>(surahId),
      'ayahNo': serializer.toJson<int>(ayahNo),
      'wordPosition': serializer.toJson<int>(wordPosition),
      'arabic': serializer.toJson<String>(arabic),
      'transliteration': serializer.toJson<String>(transliteration),
      'banglaGloss': serializer.toJson<String>(banglaGloss),
      'root': serializer.toJson<String?>(root),
      'isKnownWord': serializer.toJson<bool>(isKnownWord),
      'linkedWordId': serializer.toJson<int?>(linkedWordId),
    };
  }

  SurahWord copyWith(
          {int? id,
          int? surahId,
          int? ayahNo,
          int? wordPosition,
          String? arabic,
          String? transliteration,
          String? banglaGloss,
          Value<String?> root = const Value.absent(),
          bool? isKnownWord,
          Value<int?> linkedWordId = const Value.absent()}) =>
      SurahWord(
        id: id ?? this.id,
        surahId: surahId ?? this.surahId,
        ayahNo: ayahNo ?? this.ayahNo,
        wordPosition: wordPosition ?? this.wordPosition,
        arabic: arabic ?? this.arabic,
        transliteration: transliteration ?? this.transliteration,
        banglaGloss: banglaGloss ?? this.banglaGloss,
        root: root.present ? root.value : this.root,
        isKnownWord: isKnownWord ?? this.isKnownWord,
        linkedWordId:
            linkedWordId.present ? linkedWordId.value : this.linkedWordId,
      );
  SurahWord copyWithCompanion(SurahWordsCompanion data) {
    return SurahWord(
      id: data.id.present ? data.id.value : this.id,
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      ayahNo: data.ayahNo.present ? data.ayahNo.value : this.ayahNo,
      wordPosition: data.wordPosition.present
          ? data.wordPosition.value
          : this.wordPosition,
      arabic: data.arabic.present ? data.arabic.value : this.arabic,
      transliteration: data.transliteration.present
          ? data.transliteration.value
          : this.transliteration,
      banglaGloss:
          data.banglaGloss.present ? data.banglaGloss.value : this.banglaGloss,
      root: data.root.present ? data.root.value : this.root,
      isKnownWord:
          data.isKnownWord.present ? data.isKnownWord.value : this.isKnownWord,
      linkedWordId: data.linkedWordId.present
          ? data.linkedWordId.value
          : this.linkedWordId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SurahWord(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('ayahNo: $ayahNo, ')
          ..write('wordPosition: $wordPosition, ')
          ..write('arabic: $arabic, ')
          ..write('transliteration: $transliteration, ')
          ..write('banglaGloss: $banglaGloss, ')
          ..write('root: $root, ')
          ..write('isKnownWord: $isKnownWord, ')
          ..write('linkedWordId: $linkedWordId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, surahId, ayahNo, wordPosition, arabic,
      transliteration, banglaGloss, root, isKnownWord, linkedWordId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SurahWord &&
          other.id == this.id &&
          other.surahId == this.surahId &&
          other.ayahNo == this.ayahNo &&
          other.wordPosition == this.wordPosition &&
          other.arabic == this.arabic &&
          other.transliteration == this.transliteration &&
          other.banglaGloss == this.banglaGloss &&
          other.root == this.root &&
          other.isKnownWord == this.isKnownWord &&
          other.linkedWordId == this.linkedWordId);
}

class SurahWordsCompanion extends UpdateCompanion<SurahWord> {
  final Value<int> id;
  final Value<int> surahId;
  final Value<int> ayahNo;
  final Value<int> wordPosition;
  final Value<String> arabic;
  final Value<String> transliteration;
  final Value<String> banglaGloss;
  final Value<String?> root;
  final Value<bool> isKnownWord;
  final Value<int?> linkedWordId;
  const SurahWordsCompanion({
    this.id = const Value.absent(),
    this.surahId = const Value.absent(),
    this.ayahNo = const Value.absent(),
    this.wordPosition = const Value.absent(),
    this.arabic = const Value.absent(),
    this.transliteration = const Value.absent(),
    this.banglaGloss = const Value.absent(),
    this.root = const Value.absent(),
    this.isKnownWord = const Value.absent(),
    this.linkedWordId = const Value.absent(),
  });
  SurahWordsCompanion.insert({
    this.id = const Value.absent(),
    required int surahId,
    required int ayahNo,
    required int wordPosition,
    required String arabic,
    required String transliteration,
    required String banglaGloss,
    this.root = const Value.absent(),
    this.isKnownWord = const Value.absent(),
    this.linkedWordId = const Value.absent(),
  })  : surahId = Value(surahId),
        ayahNo = Value(ayahNo),
        wordPosition = Value(wordPosition),
        arabic = Value(arabic),
        transliteration = Value(transliteration),
        banglaGloss = Value(banglaGloss);
  static Insertable<SurahWord> custom({
    Expression<int>? id,
    Expression<int>? surahId,
    Expression<int>? ayahNo,
    Expression<int>? wordPosition,
    Expression<String>? arabic,
    Expression<String>? transliteration,
    Expression<String>? banglaGloss,
    Expression<String>? root,
    Expression<bool>? isKnownWord,
    Expression<int>? linkedWordId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surahId != null) 'surah_id': surahId,
      if (ayahNo != null) 'ayah_no': ayahNo,
      if (wordPosition != null) 'word_position': wordPosition,
      if (arabic != null) 'arabic': arabic,
      if (transliteration != null) 'transliteration': transliteration,
      if (banglaGloss != null) 'bangla_gloss': banglaGloss,
      if (root != null) 'root': root,
      if (isKnownWord != null) 'is_known_word': isKnownWord,
      if (linkedWordId != null) 'linked_word_id': linkedWordId,
    });
  }

  SurahWordsCompanion copyWith(
      {Value<int>? id,
      Value<int>? surahId,
      Value<int>? ayahNo,
      Value<int>? wordPosition,
      Value<String>? arabic,
      Value<String>? transliteration,
      Value<String>? banglaGloss,
      Value<String?>? root,
      Value<bool>? isKnownWord,
      Value<int?>? linkedWordId}) {
    return SurahWordsCompanion(
      id: id ?? this.id,
      surahId: surahId ?? this.surahId,
      ayahNo: ayahNo ?? this.ayahNo,
      wordPosition: wordPosition ?? this.wordPosition,
      arabic: arabic ?? this.arabic,
      transliteration: transliteration ?? this.transliteration,
      banglaGloss: banglaGloss ?? this.banglaGloss,
      root: root ?? this.root,
      isKnownWord: isKnownWord ?? this.isKnownWord,
      linkedWordId: linkedWordId ?? this.linkedWordId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (ayahNo.present) {
      map['ayah_no'] = Variable<int>(ayahNo.value);
    }
    if (wordPosition.present) {
      map['word_position'] = Variable<int>(wordPosition.value);
    }
    if (arabic.present) {
      map['arabic'] = Variable<String>(arabic.value);
    }
    if (transliteration.present) {
      map['transliteration'] = Variable<String>(transliteration.value);
    }
    if (banglaGloss.present) {
      map['bangla_gloss'] = Variable<String>(banglaGloss.value);
    }
    if (root.present) {
      map['root'] = Variable<String>(root.value);
    }
    if (isKnownWord.present) {
      map['is_known_word'] = Variable<bool>(isKnownWord.value);
    }
    if (linkedWordId.present) {
      map['linked_word_id'] = Variable<int>(linkedWordId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SurahWordsCompanion(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('ayahNo: $ayahNo, ')
          ..write('wordPosition: $wordPosition, ')
          ..write('arabic: $arabic, ')
          ..write('transliteration: $transliteration, ')
          ..write('banglaGloss: $banglaGloss, ')
          ..write('root: $root, ')
          ..write('isKnownWord: $isKnownWord, ')
          ..write('linkedWordId: $linkedWordId')
          ..write(')'))
        .toString();
  }
}

class $ReviewsTable extends Reviews with TableInfo<$ReviewsTable, Review> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordRefMeta =
      const VerificationMeta('wordRef');
  @override
  late final GeneratedColumn<String> wordRef = GeneratedColumn<String>(
      'word_ref', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bucketMeta = const VerificationMeta('bucket');
  @override
  late final GeneratedColumn<int> bucket = GeneratedColumn<int>(
      'bucket', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _lastReviewedAtMeta =
      const VerificationMeta('lastReviewedAt');
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>('last_reviewed_at', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _nextDueAtMeta =
      const VerificationMeta('nextDueAt');
  @override
  late final GeneratedColumn<DateTime> nextDueAt = GeneratedColumn<DateTime>(
      'next_due_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _totalReviewsMeta =
      const VerificationMeta('totalReviews');
  @override
  late final GeneratedColumn<int> totalReviews = GeneratedColumn<int>(
      'total_reviews', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _totalLapsesMeta =
      const VerificationMeta('totalLapses');
  @override
  late final GeneratedColumn<int> totalLapses = GeneratedColumn<int>(
      'total_lapses', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns =>
      [wordRef, bucket, lastReviewedAt, nextDueAt, totalReviews, totalLapses];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reviews';
  @override
  VerificationContext validateIntegrity(Insertable<Review> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word_ref')) {
      context.handle(_wordRefMeta,
          wordRef.isAcceptableOrUnknown(data['word_ref']!, _wordRefMeta));
    } else if (isInserting) {
      context.missing(_wordRefMeta);
    }
    if (data.containsKey('bucket')) {
      context.handle(_bucketMeta,
          bucket.isAcceptableOrUnknown(data['bucket']!, _bucketMeta));
    } else if (isInserting) {
      context.missing(_bucketMeta);
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
          _lastReviewedAtMeta,
          lastReviewedAt.isAcceptableOrUnknown(
              data['last_reviewed_at']!, _lastReviewedAtMeta));
    } else if (isInserting) {
      context.missing(_lastReviewedAtMeta);
    }
    if (data.containsKey('next_due_at')) {
      context.handle(
          _nextDueAtMeta,
          nextDueAt.isAcceptableOrUnknown(
              data['next_due_at']!, _nextDueAtMeta));
    } else if (isInserting) {
      context.missing(_nextDueAtMeta);
    }
    if (data.containsKey('total_reviews')) {
      context.handle(
          _totalReviewsMeta,
          totalReviews.isAcceptableOrUnknown(
              data['total_reviews']!, _totalReviewsMeta));
    }
    if (data.containsKey('total_lapses')) {
      context.handle(
          _totalLapsesMeta,
          totalLapses.isAcceptableOrUnknown(
              data['total_lapses']!, _totalLapsesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wordRef};
  @override
  Review map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Review(
      wordRef: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}word_ref'])!,
      bucket: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}bucket'])!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_reviewed_at'])!,
      nextDueAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}next_due_at'])!,
      totalReviews: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_reviews'])!,
      totalLapses: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_lapses'])!,
    );
  }

  @override
  $ReviewsTable createAlias(String alias) {
    return $ReviewsTable(attachedDatabase, alias);
  }
}

class Review extends DataClass implements Insertable<Review> {
  final String wordRef;
  final int bucket;
  final DateTime lastReviewedAt;
  final DateTime nextDueAt;
  final int totalReviews;
  final int totalLapses;
  const Review(
      {required this.wordRef,
      required this.bucket,
      required this.lastReviewedAt,
      required this.nextDueAt,
      required this.totalReviews,
      required this.totalLapses});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word_ref'] = Variable<String>(wordRef);
    map['bucket'] = Variable<int>(bucket);
    map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt);
    map['next_due_at'] = Variable<DateTime>(nextDueAt);
    map['total_reviews'] = Variable<int>(totalReviews);
    map['total_lapses'] = Variable<int>(totalLapses);
    return map;
  }

  ReviewsCompanion toCompanion(bool nullToAbsent) {
    return ReviewsCompanion(
      wordRef: Value(wordRef),
      bucket: Value(bucket),
      lastReviewedAt: Value(lastReviewedAt),
      nextDueAt: Value(nextDueAt),
      totalReviews: Value(totalReviews),
      totalLapses: Value(totalLapses),
    );
  }

  factory Review.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Review(
      wordRef: serializer.fromJson<String>(json['wordRef']),
      bucket: serializer.fromJson<int>(json['bucket']),
      lastReviewedAt: serializer.fromJson<DateTime>(json['lastReviewedAt']),
      nextDueAt: serializer.fromJson<DateTime>(json['nextDueAt']),
      totalReviews: serializer.fromJson<int>(json['totalReviews']),
      totalLapses: serializer.fromJson<int>(json['totalLapses']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wordRef': serializer.toJson<String>(wordRef),
      'bucket': serializer.toJson<int>(bucket),
      'lastReviewedAt': serializer.toJson<DateTime>(lastReviewedAt),
      'nextDueAt': serializer.toJson<DateTime>(nextDueAt),
      'totalReviews': serializer.toJson<int>(totalReviews),
      'totalLapses': serializer.toJson<int>(totalLapses),
    };
  }

  Review copyWith(
          {String? wordRef,
          int? bucket,
          DateTime? lastReviewedAt,
          DateTime? nextDueAt,
          int? totalReviews,
          int? totalLapses}) =>
      Review(
        wordRef: wordRef ?? this.wordRef,
        bucket: bucket ?? this.bucket,
        lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
        nextDueAt: nextDueAt ?? this.nextDueAt,
        totalReviews: totalReviews ?? this.totalReviews,
        totalLapses: totalLapses ?? this.totalLapses,
      );
  Review copyWithCompanion(ReviewsCompanion data) {
    return Review(
      wordRef: data.wordRef.present ? data.wordRef.value : this.wordRef,
      bucket: data.bucket.present ? data.bucket.value : this.bucket,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      nextDueAt: data.nextDueAt.present ? data.nextDueAt.value : this.nextDueAt,
      totalReviews: data.totalReviews.present
          ? data.totalReviews.value
          : this.totalReviews,
      totalLapses:
          data.totalLapses.present ? data.totalLapses.value : this.totalLapses,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Review(')
          ..write('wordRef: $wordRef, ')
          ..write('bucket: $bucket, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('totalReviews: $totalReviews, ')
          ..write('totalLapses: $totalLapses')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      wordRef, bucket, lastReviewedAt, nextDueAt, totalReviews, totalLapses);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Review &&
          other.wordRef == this.wordRef &&
          other.bucket == this.bucket &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.nextDueAt == this.nextDueAt &&
          other.totalReviews == this.totalReviews &&
          other.totalLapses == this.totalLapses);
}

class ReviewsCompanion extends UpdateCompanion<Review> {
  final Value<String> wordRef;
  final Value<int> bucket;
  final Value<DateTime> lastReviewedAt;
  final Value<DateTime> nextDueAt;
  final Value<int> totalReviews;
  final Value<int> totalLapses;
  final Value<int> rowid;
  const ReviewsCompanion({
    this.wordRef = const Value.absent(),
    this.bucket = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.nextDueAt = const Value.absent(),
    this.totalReviews = const Value.absent(),
    this.totalLapses = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewsCompanion.insert({
    required String wordRef,
    required int bucket,
    required DateTime lastReviewedAt,
    required DateTime nextDueAt,
    this.totalReviews = const Value.absent(),
    this.totalLapses = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : wordRef = Value(wordRef),
        bucket = Value(bucket),
        lastReviewedAt = Value(lastReviewedAt),
        nextDueAt = Value(nextDueAt);
  static Insertable<Review> custom({
    Expression<String>? wordRef,
    Expression<int>? bucket,
    Expression<DateTime>? lastReviewedAt,
    Expression<DateTime>? nextDueAt,
    Expression<int>? totalReviews,
    Expression<int>? totalLapses,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (wordRef != null) 'word_ref': wordRef,
      if (bucket != null) 'bucket': bucket,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (nextDueAt != null) 'next_due_at': nextDueAt,
      if (totalReviews != null) 'total_reviews': totalReviews,
      if (totalLapses != null) 'total_lapses': totalLapses,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewsCompanion copyWith(
      {Value<String>? wordRef,
      Value<int>? bucket,
      Value<DateTime>? lastReviewedAt,
      Value<DateTime>? nextDueAt,
      Value<int>? totalReviews,
      Value<int>? totalLapses,
      Value<int>? rowid}) {
    return ReviewsCompanion(
      wordRef: wordRef ?? this.wordRef,
      bucket: bucket ?? this.bucket,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      nextDueAt: nextDueAt ?? this.nextDueAt,
      totalReviews: totalReviews ?? this.totalReviews,
      totalLapses: totalLapses ?? this.totalLapses,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wordRef.present) {
      map['word_ref'] = Variable<String>(wordRef.value);
    }
    if (bucket.present) {
      map['bucket'] = Variable<int>(bucket.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
    }
    if (nextDueAt.present) {
      map['next_due_at'] = Variable<DateTime>(nextDueAt.value);
    }
    if (totalReviews.present) {
      map['total_reviews'] = Variable<int>(totalReviews.value);
    }
    if (totalLapses.present) {
      map['total_lapses'] = Variable<int>(totalLapses.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewsCompanion(')
          ..write('wordRef: $wordRef, ')
          ..write('bucket: $bucket, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('totalReviews: $totalReviews, ')
          ..write('totalLapses: $totalLapses, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions with TableInfo<$SessionsTable, Session> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _newLearnedMeta =
      const VerificationMeta('newLearned');
  @override
  late final GeneratedColumn<int> newLearned = GeneratedColumn<int>(
      'new_learned', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _reviewsDoneMeta =
      const VerificationMeta('reviewsDone');
  @override
  late final GeneratedColumn<int> reviewsDone = GeneratedColumn<int>(
      'reviews_done', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _quizCorrectMeta =
      const VerificationMeta('quizCorrect');
  @override
  late final GeneratedColumn<int> quizCorrect = GeneratedColumn<int>(
      'quiz_correct', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _quizTotalMeta =
      const VerificationMeta('quizTotal');
  @override
  late final GeneratedColumn<int> quizTotal = GeneratedColumn<int>(
      'quiz_total', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _secondsSpentMeta =
      const VerificationMeta('secondsSpent');
  @override
  late final GeneratedColumn<int> secondsSpent = GeneratedColumn<int>(
      'seconds_spent', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, date, newLearned, reviewsDone, quizCorrect, quizTotal, secondsSpent];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(Insertable<Session> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('new_learned')) {
      context.handle(
          _newLearnedMeta,
          newLearned.isAcceptableOrUnknown(
              data['new_learned']!, _newLearnedMeta));
    } else if (isInserting) {
      context.missing(_newLearnedMeta);
    }
    if (data.containsKey('reviews_done')) {
      context.handle(
          _reviewsDoneMeta,
          reviewsDone.isAcceptableOrUnknown(
              data['reviews_done']!, _reviewsDoneMeta));
    } else if (isInserting) {
      context.missing(_reviewsDoneMeta);
    }
    if (data.containsKey('quiz_correct')) {
      context.handle(
          _quizCorrectMeta,
          quizCorrect.isAcceptableOrUnknown(
              data['quiz_correct']!, _quizCorrectMeta));
    } else if (isInserting) {
      context.missing(_quizCorrectMeta);
    }
    if (data.containsKey('quiz_total')) {
      context.handle(_quizTotalMeta,
          quizTotal.isAcceptableOrUnknown(data['quiz_total']!, _quizTotalMeta));
    } else if (isInserting) {
      context.missing(_quizTotalMeta);
    }
    if (data.containsKey('seconds_spent')) {
      context.handle(
          _secondsSpentMeta,
          secondsSpent.isAcceptableOrUnknown(
              data['seconds_spent']!, _secondsSpentMeta));
    } else if (isInserting) {
      context.missing(_secondsSpentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Session map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Session(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      newLearned: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}new_learned'])!,
      reviewsDone: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}reviews_done'])!,
      quizCorrect: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quiz_correct'])!,
      quizTotal: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quiz_total'])!,
      secondsSpent: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seconds_spent'])!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class Session extends DataClass implements Insertable<Session> {
  final int id;
  final DateTime date;
  final int newLearned;
  final int reviewsDone;
  final int quizCorrect;
  final int quizTotal;
  final int secondsSpent;
  const Session(
      {required this.id,
      required this.date,
      required this.newLearned,
      required this.reviewsDone,
      required this.quizCorrect,
      required this.quizTotal,
      required this.secondsSpent});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    map['new_learned'] = Variable<int>(newLearned);
    map['reviews_done'] = Variable<int>(reviewsDone);
    map['quiz_correct'] = Variable<int>(quizCorrect);
    map['quiz_total'] = Variable<int>(quizTotal);
    map['seconds_spent'] = Variable<int>(secondsSpent);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      date: Value(date),
      newLearned: Value(newLearned),
      reviewsDone: Value(reviewsDone),
      quizCorrect: Value(quizCorrect),
      quizTotal: Value(quizTotal),
      secondsSpent: Value(secondsSpent),
    );
  }

  factory Session.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Session(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      newLearned: serializer.fromJson<int>(json['newLearned']),
      reviewsDone: serializer.fromJson<int>(json['reviewsDone']),
      quizCorrect: serializer.fromJson<int>(json['quizCorrect']),
      quizTotal: serializer.fromJson<int>(json['quizTotal']),
      secondsSpent: serializer.fromJson<int>(json['secondsSpent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'newLearned': serializer.toJson<int>(newLearned),
      'reviewsDone': serializer.toJson<int>(reviewsDone),
      'quizCorrect': serializer.toJson<int>(quizCorrect),
      'quizTotal': serializer.toJson<int>(quizTotal),
      'secondsSpent': serializer.toJson<int>(secondsSpent),
    };
  }

  Session copyWith(
          {int? id,
          DateTime? date,
          int? newLearned,
          int? reviewsDone,
          int? quizCorrect,
          int? quizTotal,
          int? secondsSpent}) =>
      Session(
        id: id ?? this.id,
        date: date ?? this.date,
        newLearned: newLearned ?? this.newLearned,
        reviewsDone: reviewsDone ?? this.reviewsDone,
        quizCorrect: quizCorrect ?? this.quizCorrect,
        quizTotal: quizTotal ?? this.quizTotal,
        secondsSpent: secondsSpent ?? this.secondsSpent,
      );
  Session copyWithCompanion(SessionsCompanion data) {
    return Session(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      newLearned:
          data.newLearned.present ? data.newLearned.value : this.newLearned,
      reviewsDone:
          data.reviewsDone.present ? data.reviewsDone.value : this.reviewsDone,
      quizCorrect:
          data.quizCorrect.present ? data.quizCorrect.value : this.quizCorrect,
      quizTotal: data.quizTotal.present ? data.quizTotal.value : this.quizTotal,
      secondsSpent: data.secondsSpent.present
          ? data.secondsSpent.value
          : this.secondsSpent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Session(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('newLearned: $newLearned, ')
          ..write('reviewsDone: $reviewsDone, ')
          ..write('quizCorrect: $quizCorrect, ')
          ..write('quizTotal: $quizTotal, ')
          ..write('secondsSpent: $secondsSpent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, date, newLearned, reviewsDone, quizCorrect, quizTotal, secondsSpent);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Session &&
          other.id == this.id &&
          other.date == this.date &&
          other.newLearned == this.newLearned &&
          other.reviewsDone == this.reviewsDone &&
          other.quizCorrect == this.quizCorrect &&
          other.quizTotal == this.quizTotal &&
          other.secondsSpent == this.secondsSpent);
}

class SessionsCompanion extends UpdateCompanion<Session> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<int> newLearned;
  final Value<int> reviewsDone;
  final Value<int> quizCorrect;
  final Value<int> quizTotal;
  final Value<int> secondsSpent;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.newLearned = const Value.absent(),
    this.reviewsDone = const Value.absent(),
    this.quizCorrect = const Value.absent(),
    this.quizTotal = const Value.absent(),
    this.secondsSpent = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime date,
    required int newLearned,
    required int reviewsDone,
    required int quizCorrect,
    required int quizTotal,
    required int secondsSpent,
  })  : date = Value(date),
        newLearned = Value(newLearned),
        reviewsDone = Value(reviewsDone),
        quizCorrect = Value(quizCorrect),
        quizTotal = Value(quizTotal),
        secondsSpent = Value(secondsSpent);
  static Insertable<Session> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<int>? newLearned,
    Expression<int>? reviewsDone,
    Expression<int>? quizCorrect,
    Expression<int>? quizTotal,
    Expression<int>? secondsSpent,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (newLearned != null) 'new_learned': newLearned,
      if (reviewsDone != null) 'reviews_done': reviewsDone,
      if (quizCorrect != null) 'quiz_correct': quizCorrect,
      if (quizTotal != null) 'quiz_total': quizTotal,
      if (secondsSpent != null) 'seconds_spent': secondsSpent,
    });
  }

  SessionsCompanion copyWith(
      {Value<int>? id,
      Value<DateTime>? date,
      Value<int>? newLearned,
      Value<int>? reviewsDone,
      Value<int>? quizCorrect,
      Value<int>? quizTotal,
      Value<int>? secondsSpent}) {
    return SessionsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      newLearned: newLearned ?? this.newLearned,
      reviewsDone: reviewsDone ?? this.reviewsDone,
      quizCorrect: quizCorrect ?? this.quizCorrect,
      quizTotal: quizTotal ?? this.quizTotal,
      secondsSpent: secondsSpent ?? this.secondsSpent,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (newLearned.present) {
      map['new_learned'] = Variable<int>(newLearned.value);
    }
    if (reviewsDone.present) {
      map['reviews_done'] = Variable<int>(reviewsDone.value);
    }
    if (quizCorrect.present) {
      map['quiz_correct'] = Variable<int>(quizCorrect.value);
    }
    if (quizTotal.present) {
      map['quiz_total'] = Variable<int>(quizTotal.value);
    }
    if (secondsSpent.present) {
      map['seconds_spent'] = Variable<int>(secondsSpent.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('newLearned: $newLearned, ')
          ..write('reviewsDone: $reviewsDone, ')
          ..write('quizCorrect: $quizCorrect, ')
          ..write('quizTotal: $quizTotal, ')
          ..write('secondsSpent: $secondsSpent')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(Insertable<Setting> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory Setting.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) => Setting(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BadgesEarnedTable extends BadgesEarned
    with TableInfo<$BadgesEarnedTable, BadgeEarned> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BadgesEarnedTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _badgeIdMeta =
      const VerificationMeta('badgeId');
  @override
  late final GeneratedColumn<String> badgeId = GeneratedColumn<String>(
      'badge_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _earnedAtMeta =
      const VerificationMeta('earnedAt');
  @override
  late final GeneratedColumn<DateTime> earnedAt = GeneratedColumn<DateTime>(
      'earned_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [badgeId, earnedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'badges_earned';
  @override
  VerificationContext validateIntegrity(Insertable<BadgeEarned> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('badge_id')) {
      context.handle(_badgeIdMeta,
          badgeId.isAcceptableOrUnknown(data['badge_id']!, _badgeIdMeta));
    } else if (isInserting) {
      context.missing(_badgeIdMeta);
    }
    if (data.containsKey('earned_at')) {
      context.handle(_earnedAtMeta,
          earnedAt.isAcceptableOrUnknown(data['earned_at']!, _earnedAtMeta));
    } else if (isInserting) {
      context.missing(_earnedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {badgeId};
  @override
  BadgeEarned map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BadgeEarned(
      badgeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}badge_id'])!,
      earnedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}earned_at'])!,
    );
  }

  @override
  $BadgesEarnedTable createAlias(String alias) {
    return $BadgesEarnedTable(attachedDatabase, alias);
  }
}

class BadgeEarned extends DataClass implements Insertable<BadgeEarned> {
  final String badgeId;
  final DateTime earnedAt;
  const BadgeEarned({required this.badgeId, required this.earnedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['badge_id'] = Variable<String>(badgeId);
    map['earned_at'] = Variable<DateTime>(earnedAt);
    return map;
  }

  BadgesEarnedCompanion toCompanion(bool nullToAbsent) {
    return BadgesEarnedCompanion(
      badgeId: Value(badgeId),
      earnedAt: Value(earnedAt),
    );
  }

  factory BadgeEarned.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BadgeEarned(
      badgeId: serializer.fromJson<String>(json['badgeId']),
      earnedAt: serializer.fromJson<DateTime>(json['earnedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'badgeId': serializer.toJson<String>(badgeId),
      'earnedAt': serializer.toJson<DateTime>(earnedAt),
    };
  }

  BadgeEarned copyWith({String? badgeId, DateTime? earnedAt}) => BadgeEarned(
        badgeId: badgeId ?? this.badgeId,
        earnedAt: earnedAt ?? this.earnedAt,
      );
  BadgeEarned copyWithCompanion(BadgesEarnedCompanion data) {
    return BadgeEarned(
      badgeId: data.badgeId.present ? data.badgeId.value : this.badgeId,
      earnedAt: data.earnedAt.present ? data.earnedAt.value : this.earnedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BadgeEarned(')
          ..write('badgeId: $badgeId, ')
          ..write('earnedAt: $earnedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(badgeId, earnedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BadgeEarned &&
          other.badgeId == this.badgeId &&
          other.earnedAt == this.earnedAt);
}

class BadgesEarnedCompanion extends UpdateCompanion<BadgeEarned> {
  final Value<String> badgeId;
  final Value<DateTime> earnedAt;
  final Value<int> rowid;
  const BadgesEarnedCompanion({
    this.badgeId = const Value.absent(),
    this.earnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BadgesEarnedCompanion.insert({
    required String badgeId,
    required DateTime earnedAt,
    this.rowid = const Value.absent(),
  })  : badgeId = Value(badgeId),
        earnedAt = Value(earnedAt);
  static Insertable<BadgeEarned> custom({
    Expression<String>? badgeId,
    Expression<DateTime>? earnedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (badgeId != null) 'badge_id': badgeId,
      if (earnedAt != null) 'earned_at': earnedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BadgesEarnedCompanion copyWith(
      {Value<String>? badgeId, Value<DateTime>? earnedAt, Value<int>? rowid}) {
    return BadgesEarnedCompanion(
      badgeId: badgeId ?? this.badgeId,
      earnedAt: earnedAt ?? this.earnedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (badgeId.present) {
      map['badge_id'] = Variable<String>(badgeId.value);
    }
    if (earnedAt.present) {
      map['earned_at'] = Variable<DateTime>(earnedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BadgesEarnedCompanion(')
          ..write('badgeId: $badgeId, ')
          ..write('earnedAt: $earnedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyPuzzleLogTable extends DailyPuzzleLog
    with TableInfo<$DailyPuzzleLogTable, DailyPuzzleLogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyPuzzleLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _completedMeta =
      const VerificationMeta('completed');
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
      'completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("completed" IN (0, 1))'));
  static const VerificationMeta _streakAfterMeta =
      const VerificationMeta('streakAfter');
  @override
  late final GeneratedColumn<int> streakAfter = GeneratedColumn<int>(
      'streak_after', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [date, completed, streakAfter];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_puzzle_log';
  @override
  VerificationContext validateIntegrity(
      Insertable<DailyPuzzleLogEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('completed')) {
      context.handle(_completedMeta,
          completed.isAcceptableOrUnknown(data['completed']!, _completedMeta));
    } else if (isInserting) {
      context.missing(_completedMeta);
    }
    if (data.containsKey('streak_after')) {
      context.handle(
          _streakAfterMeta,
          streakAfter.isAcceptableOrUnknown(
              data['streak_after']!, _streakAfterMeta));
    } else if (isInserting) {
      context.missing(_streakAfterMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  DailyPuzzleLogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyPuzzleLogEntry(
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      completed: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}completed'])!,
      streakAfter: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}streak_after'])!,
    );
  }

  @override
  $DailyPuzzleLogTable createAlias(String alias) {
    return $DailyPuzzleLogTable(attachedDatabase, alias);
  }
}

class DailyPuzzleLogEntry extends DataClass
    implements Insertable<DailyPuzzleLogEntry> {
  /// ISO-8601 calendar date, e.g. '2026-07-11'.
  final String date;
  final bool completed;
  final int streakAfter;
  const DailyPuzzleLogEntry(
      {required this.date, required this.completed, required this.streakAfter});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<String>(date);
    map['completed'] = Variable<bool>(completed);
    map['streak_after'] = Variable<int>(streakAfter);
    return map;
  }

  DailyPuzzleLogCompanion toCompanion(bool nullToAbsent) {
    return DailyPuzzleLogCompanion(
      date: Value(date),
      completed: Value(completed),
      streakAfter: Value(streakAfter),
    );
  }

  factory DailyPuzzleLogEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyPuzzleLogEntry(
      date: serializer.fromJson<String>(json['date']),
      completed: serializer.fromJson<bool>(json['completed']),
      streakAfter: serializer.fromJson<int>(json['streakAfter']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<String>(date),
      'completed': serializer.toJson<bool>(completed),
      'streakAfter': serializer.toJson<int>(streakAfter),
    };
  }

  DailyPuzzleLogEntry copyWith(
          {String? date, bool? completed, int? streakAfter}) =>
      DailyPuzzleLogEntry(
        date: date ?? this.date,
        completed: completed ?? this.completed,
        streakAfter: streakAfter ?? this.streakAfter,
      );
  DailyPuzzleLogEntry copyWithCompanion(DailyPuzzleLogCompanion data) {
    return DailyPuzzleLogEntry(
      date: data.date.present ? data.date.value : this.date,
      completed: data.completed.present ? data.completed.value : this.completed,
      streakAfter:
          data.streakAfter.present ? data.streakAfter.value : this.streakAfter,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyPuzzleLogEntry(')
          ..write('date: $date, ')
          ..write('completed: $completed, ')
          ..write('streakAfter: $streakAfter')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(date, completed, streakAfter);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyPuzzleLogEntry &&
          other.date == this.date &&
          other.completed == this.completed &&
          other.streakAfter == this.streakAfter);
}

class DailyPuzzleLogCompanion extends UpdateCompanion<DailyPuzzleLogEntry> {
  final Value<String> date;
  final Value<bool> completed;
  final Value<int> streakAfter;
  final Value<int> rowid;
  const DailyPuzzleLogCompanion({
    this.date = const Value.absent(),
    this.completed = const Value.absent(),
    this.streakAfter = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyPuzzleLogCompanion.insert({
    required String date,
    required bool completed,
    required int streakAfter,
    this.rowid = const Value.absent(),
  })  : date = Value(date),
        completed = Value(completed),
        streakAfter = Value(streakAfter);
  static Insertable<DailyPuzzleLogEntry> custom({
    Expression<String>? date,
    Expression<bool>? completed,
    Expression<int>? streakAfter,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (completed != null) 'completed': completed,
      if (streakAfter != null) 'streak_after': streakAfter,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyPuzzleLogCompanion copyWith(
      {Value<String>? date,
      Value<bool>? completed,
      Value<int>? streakAfter,
      Value<int>? rowid}) {
    return DailyPuzzleLogCompanion(
      date: date ?? this.date,
      completed: completed ?? this.completed,
      streakAfter: streakAfter ?? this.streakAfter,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (streakAfter.present) {
      map['streak_after'] = Variable<int>(streakAfter.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyPuzzleLogCompanion(')
          ..write('date: $date, ')
          ..write('completed: $completed, ')
          ..write('streakAfter: $streakAfter, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasbihSessionsTable extends TasbihSessions
    with TableInfo<$TasbihSessionsTable, TasbihSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasbihSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
      'count', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _durationSecondsMeta =
      const VerificationMeta('durationSeconds');
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
      'duration_seconds', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, date, count, durationSeconds];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasbih_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<TasbihSession> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
          _countMeta, count.isAcceptableOrUnknown(data['count']!, _countMeta));
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
          _durationSecondsMeta,
          durationSeconds.isAcceptableOrUnknown(
              data['duration_seconds']!, _durationSecondsMeta));
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TasbihSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TasbihSession(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      count: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}count'])!,
      durationSeconds: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duration_seconds'])!,
    );
  }

  @override
  $TasbihSessionsTable createAlias(String alias) {
    return $TasbihSessionsTable(attachedDatabase, alias);
  }
}

class TasbihSession extends DataClass implements Insertable<TasbihSession> {
  final int id;
  final DateTime date;
  final int count;
  final int durationSeconds;
  const TasbihSession(
      {required this.id,
      required this.date,
      required this.count,
      required this.durationSeconds});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    map['count'] = Variable<int>(count);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    return map;
  }

  TasbihSessionsCompanion toCompanion(bool nullToAbsent) {
    return TasbihSessionsCompanion(
      id: Value(id),
      date: Value(date),
      count: Value(count),
      durationSeconds: Value(durationSeconds),
    );
  }

  factory TasbihSession.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TasbihSession(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      count: serializer.fromJson<int>(json['count']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'count': serializer.toJson<int>(count),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
    };
  }

  TasbihSession copyWith(
          {int? id, DateTime? date, int? count, int? durationSeconds}) =>
      TasbihSession(
        id: id ?? this.id,
        date: date ?? this.date,
        count: count ?? this.count,
        durationSeconds: durationSeconds ?? this.durationSeconds,
      );
  TasbihSession copyWithCompanion(TasbihSessionsCompanion data) {
    return TasbihSession(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      count: data.count.present ? data.count.value : this.count,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TasbihSession(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('count: $count, ')
          ..write('durationSeconds: $durationSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, count, durationSeconds);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TasbihSession &&
          other.id == this.id &&
          other.date == this.date &&
          other.count == this.count &&
          other.durationSeconds == this.durationSeconds);
}

class TasbihSessionsCompanion extends UpdateCompanion<TasbihSession> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<int> count;
  final Value<int> durationSeconds;
  const TasbihSessionsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.count = const Value.absent(),
    this.durationSeconds = const Value.absent(),
  });
  TasbihSessionsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime date,
    required int count,
    required int durationSeconds,
  })  : date = Value(date),
        count = Value(count),
        durationSeconds = Value(durationSeconds);
  static Insertable<TasbihSession> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<int>? count,
    Expression<int>? durationSeconds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (count != null) 'count': count,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
    });
  }

  TasbihSessionsCompanion copyWith(
      {Value<int>? id,
      Value<DateTime>? date,
      Value<int>? count,
      Value<int>? durationSeconds}) {
    return TasbihSessionsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      count: count ?? this.count,
      durationSeconds: durationSeconds ?? this.durationSeconds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasbihSessionsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('count: $count, ')
          ..write('durationSeconds: $durationSeconds')
          ..write(')'))
        .toString();
  }
}

class $RefrainGroupsTable extends RefrainGroups
    with TableInfo<$RefrainGroupsTable, RefrainGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RefrainGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _titleBnMeta =
      const VerificationMeta('titleBn');
  @override
  late final GeneratedColumn<String> titleBn = GeneratedColumn<String>(
      'title_bn', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
      'icon', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
      'sort', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _notesBnMeta =
      const VerificationMeta('notesBn');
  @override
  late final GeneratedColumn<String> notesBn = GeneratedColumn<String>(
      'notes_bn', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [id, titleBn, icon, sort, notesBn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'refrain_groups';
  @override
  VerificationContext validateIntegrity(Insertable<RefrainGroup> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title_bn')) {
      context.handle(_titleBnMeta,
          titleBn.isAcceptableOrUnknown(data['title_bn']!, _titleBnMeta));
    } else if (isInserting) {
      context.missing(_titleBnMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
          _iconMeta, icon.isAcceptableOrUnknown(data['icon']!, _iconMeta));
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('sort')) {
      context.handle(
          _sortMeta, sort.isAcceptableOrUnknown(data['sort']!, _sortMeta));
    } else if (isInserting) {
      context.missing(_sortMeta);
    }
    if (data.containsKey('notes_bn')) {
      context.handle(_notesBnMeta,
          notesBn.isAcceptableOrUnknown(data['notes_bn']!, _notesBnMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RefrainGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RefrainGroup(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      titleBn: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title_bn'])!,
      icon: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icon'])!,
      sort: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort'])!,
      notesBn: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes_bn']),
    );
  }

  @override
  $RefrainGroupsTable createAlias(String alias) {
    return $RefrainGroupsTable(attachedDatabase, alias);
  }
}

class RefrainGroup extends DataClass implements Insertable<RefrainGroup> {
  final int id;
  final String titleBn;
  final String icon;
  final int sort;
  final String? notesBn;
  const RefrainGroup(
      {required this.id,
      required this.titleBn,
      required this.icon,
      required this.sort,
      this.notesBn});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title_bn'] = Variable<String>(titleBn);
    map['icon'] = Variable<String>(icon);
    map['sort'] = Variable<int>(sort);
    if (!nullToAbsent || notesBn != null) {
      map['notes_bn'] = Variable<String>(notesBn);
    }
    return map;
  }

  RefrainGroupsCompanion toCompanion(bool nullToAbsent) {
    return RefrainGroupsCompanion(
      id: Value(id),
      titleBn: Value(titleBn),
      icon: Value(icon),
      sort: Value(sort),
      notesBn: notesBn == null && nullToAbsent
          ? const Value.absent()
          : Value(notesBn),
    );
  }

  factory RefrainGroup.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RefrainGroup(
      id: serializer.fromJson<int>(json['id']),
      titleBn: serializer.fromJson<String>(json['titleBn']),
      icon: serializer.fromJson<String>(json['icon']),
      sort: serializer.fromJson<int>(json['sort']),
      notesBn: serializer.fromJson<String?>(json['notesBn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'titleBn': serializer.toJson<String>(titleBn),
      'icon': serializer.toJson<String>(icon),
      'sort': serializer.toJson<int>(sort),
      'notesBn': serializer.toJson<String?>(notesBn),
    };
  }

  RefrainGroup copyWith(
          {int? id,
          String? titleBn,
          String? icon,
          int? sort,
          Value<String?> notesBn = const Value.absent()}) =>
      RefrainGroup(
        id: id ?? this.id,
        titleBn: titleBn ?? this.titleBn,
        icon: icon ?? this.icon,
        sort: sort ?? this.sort,
        notesBn: notesBn.present ? notesBn.value : this.notesBn,
      );
  RefrainGroup copyWithCompanion(RefrainGroupsCompanion data) {
    return RefrainGroup(
      id: data.id.present ? data.id.value : this.id,
      titleBn: data.titleBn.present ? data.titleBn.value : this.titleBn,
      icon: data.icon.present ? data.icon.value : this.icon,
      sort: data.sort.present ? data.sort.value : this.sort,
      notesBn: data.notesBn.present ? data.notesBn.value : this.notesBn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RefrainGroup(')
          ..write('id: $id, ')
          ..write('titleBn: $titleBn, ')
          ..write('icon: $icon, ')
          ..write('sort: $sort, ')
          ..write('notesBn: $notesBn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, titleBn, icon, sort, notesBn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RefrainGroup &&
          other.id == this.id &&
          other.titleBn == this.titleBn &&
          other.icon == this.icon &&
          other.sort == this.sort &&
          other.notesBn == this.notesBn);
}

class RefrainGroupsCompanion extends UpdateCompanion<RefrainGroup> {
  final Value<int> id;
  final Value<String> titleBn;
  final Value<String> icon;
  final Value<int> sort;
  final Value<String?> notesBn;
  const RefrainGroupsCompanion({
    this.id = const Value.absent(),
    this.titleBn = const Value.absent(),
    this.icon = const Value.absent(),
    this.sort = const Value.absent(),
    this.notesBn = const Value.absent(),
  });
  RefrainGroupsCompanion.insert({
    this.id = const Value.absent(),
    required String titleBn,
    required String icon,
    required int sort,
    this.notesBn = const Value.absent(),
  })  : titleBn = Value(titleBn),
        icon = Value(icon),
        sort = Value(sort);
  static Insertable<RefrainGroup> custom({
    Expression<int>? id,
    Expression<String>? titleBn,
    Expression<String>? icon,
    Expression<int>? sort,
    Expression<String>? notesBn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titleBn != null) 'title_bn': titleBn,
      if (icon != null) 'icon': icon,
      if (sort != null) 'sort': sort,
      if (notesBn != null) 'notes_bn': notesBn,
    });
  }

  RefrainGroupsCompanion copyWith(
      {Value<int>? id,
      Value<String>? titleBn,
      Value<String>? icon,
      Value<int>? sort,
      Value<String?>? notesBn}) {
    return RefrainGroupsCompanion(
      id: id ?? this.id,
      titleBn: titleBn ?? this.titleBn,
      icon: icon ?? this.icon,
      sort: sort ?? this.sort,
      notesBn: notesBn ?? this.notesBn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (titleBn.present) {
      map['title_bn'] = Variable<String>(titleBn.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (notesBn.present) {
      map['notes_bn'] = Variable<String>(notesBn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RefrainGroupsCompanion(')
          ..write('id: $id, ')
          ..write('titleBn: $titleBn, ')
          ..write('icon: $icon, ')
          ..write('sort: $sort, ')
          ..write('notesBn: $notesBn')
          ..write(')'))
        .toString();
  }
}

class $AyahTranslationsTable extends AyahTranslations
    with TableInfo<$AyahTranslationsTable, AyahTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyahTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _surahIdMeta =
      const VerificationMeta('surahId');
  @override
  late final GeneratedColumn<int> surahId = GeneratedColumn<int>(
      'surah_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES surahs (id)'));
  static const VerificationMeta _ayahNoMeta = const VerificationMeta('ayahNo');
  @override
  late final GeneratedColumn<int> ayahNo = GeneratedColumn<int>(
      'ayah_no', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _banglaTextMeta =
      const VerificationMeta('banglaText');
  @override
  late final GeneratedColumn<String> banglaText = GeneratedColumn<String>(
      'bangla_text', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, surahId, ayahNo, banglaText];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayah_translations';
  @override
  VerificationContext validateIntegrity(Insertable<AyahTranslation> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('surah_id')) {
      context.handle(_surahIdMeta,
          surahId.isAcceptableOrUnknown(data['surah_id']!, _surahIdMeta));
    } else if (isInserting) {
      context.missing(_surahIdMeta);
    }
    if (data.containsKey('ayah_no')) {
      context.handle(_ayahNoMeta,
          ayahNo.isAcceptableOrUnknown(data['ayah_no']!, _ayahNoMeta));
    } else if (isInserting) {
      context.missing(_ayahNoMeta);
    }
    if (data.containsKey('bangla_text')) {
      context.handle(
          _banglaTextMeta,
          banglaText.isAcceptableOrUnknown(
              data['bangla_text']!, _banglaTextMeta));
    } else if (isInserting) {
      context.missing(_banglaTextMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AyahTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyahTranslation(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      surahId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}surah_id'])!,
      ayahNo: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ayah_no'])!,
      banglaText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bangla_text'])!,
    );
  }

  @override
  $AyahTranslationsTable createAlias(String alias) {
    return $AyahTranslationsTable(attachedDatabase, alias);
  }
}

class AyahTranslation extends DataClass implements Insertable<AyahTranslation> {
  final int id;
  final int surahId;
  final int ayahNo;
  final String banglaText;
  const AyahTranslation(
      {required this.id,
      required this.surahId,
      required this.ayahNo,
      required this.banglaText});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['surah_id'] = Variable<int>(surahId);
    map['ayah_no'] = Variable<int>(ayahNo);
    map['bangla_text'] = Variable<String>(banglaText);
    return map;
  }

  AyahTranslationsCompanion toCompanion(bool nullToAbsent) {
    return AyahTranslationsCompanion(
      id: Value(id),
      surahId: Value(surahId),
      ayahNo: Value(ayahNo),
      banglaText: Value(banglaText),
    );
  }

  factory AyahTranslation.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyahTranslation(
      id: serializer.fromJson<int>(json['id']),
      surahId: serializer.fromJson<int>(json['surahId']),
      ayahNo: serializer.fromJson<int>(json['ayahNo']),
      banglaText: serializer.fromJson<String>(json['banglaText']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'surahId': serializer.toJson<int>(surahId),
      'ayahNo': serializer.toJson<int>(ayahNo),
      'banglaText': serializer.toJson<String>(banglaText),
    };
  }

  AyahTranslation copyWith(
          {int? id, int? surahId, int? ayahNo, String? banglaText}) =>
      AyahTranslation(
        id: id ?? this.id,
        surahId: surahId ?? this.surahId,
        ayahNo: ayahNo ?? this.ayahNo,
        banglaText: banglaText ?? this.banglaText,
      );
  AyahTranslation copyWithCompanion(AyahTranslationsCompanion data) {
    return AyahTranslation(
      id: data.id.present ? data.id.value : this.id,
      surahId: data.surahId.present ? data.surahId.value : this.surahId,
      ayahNo: data.ayahNo.present ? data.ayahNo.value : this.ayahNo,
      banglaText:
          data.banglaText.present ? data.banglaText.value : this.banglaText,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyahTranslation(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('ayahNo: $ayahNo, ')
          ..write('banglaText: $banglaText')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, surahId, ayahNo, banglaText);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyahTranslation &&
          other.id == this.id &&
          other.surahId == this.surahId &&
          other.ayahNo == this.ayahNo &&
          other.banglaText == this.banglaText);
}

class AyahTranslationsCompanion extends UpdateCompanion<AyahTranslation> {
  final Value<int> id;
  final Value<int> surahId;
  final Value<int> ayahNo;
  final Value<String> banglaText;
  const AyahTranslationsCompanion({
    this.id = const Value.absent(),
    this.surahId = const Value.absent(),
    this.ayahNo = const Value.absent(),
    this.banglaText = const Value.absent(),
  });
  AyahTranslationsCompanion.insert({
    this.id = const Value.absent(),
    required int surahId,
    required int ayahNo,
    required String banglaText,
  })  : surahId = Value(surahId),
        ayahNo = Value(ayahNo),
        banglaText = Value(banglaText);
  static Insertable<AyahTranslation> custom({
    Expression<int>? id,
    Expression<int>? surahId,
    Expression<int>? ayahNo,
    Expression<String>? banglaText,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (surahId != null) 'surah_id': surahId,
      if (ayahNo != null) 'ayah_no': ayahNo,
      if (banglaText != null) 'bangla_text': banglaText,
    });
  }

  AyahTranslationsCompanion copyWith(
      {Value<int>? id,
      Value<int>? surahId,
      Value<int>? ayahNo,
      Value<String>? banglaText}) {
    return AyahTranslationsCompanion(
      id: id ?? this.id,
      surahId: surahId ?? this.surahId,
      ayahNo: ayahNo ?? this.ayahNo,
      banglaText: banglaText ?? this.banglaText,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (surahId.present) {
      map['surah_id'] = Variable<int>(surahId.value);
    }
    if (ayahNo.present) {
      map['ayah_no'] = Variable<int>(ayahNo.value);
    }
    if (banglaText.present) {
      map['bangla_text'] = Variable<String>(banglaText.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahTranslationsCompanion(')
          ..write('id: $id, ')
          ..write('surahId: $surahId, ')
          ..write('ayahNo: $ayahNo, ')
          ..write('banglaText: $banglaText')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WordsTable words = $WordsTable(this);
  late final $ExampleAyahsTable exampleAyahs = $ExampleAyahsTable(this);
  late final $RefrainsTable refrains = $RefrainsTable(this);
  late final $Names99Table names99 = $Names99Table(this);
  late final $SurahsTable surahs = $SurahsTable(this);
  late final $SurahWordsTable surahWords = $SurahWordsTable(this);
  late final $ReviewsTable reviews = $ReviewsTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $BadgesEarnedTable badgesEarned = $BadgesEarnedTable(this);
  late final $DailyPuzzleLogTable dailyPuzzleLog = $DailyPuzzleLogTable(this);
  late final $TasbihSessionsTable tasbihSessions = $TasbihSessionsTable(this);
  late final $RefrainGroupsTable refrainGroups = $RefrainGroupsTable(this);
  late final $AyahTranslationsTable ayahTranslations =
      $AyahTranslationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        words,
        exampleAyahs,
        refrains,
        names99,
        surahs,
        surahWords,
        reviews,
        sessions,
        settings,
        badgesEarned,
        dailyPuzzleLog,
        tasbihSessions,
        refrainGroups,
        ayahTranslations
      ];
}

typedef $$WordsTableCreateCompanionBuilder = WordsCompanion Function({
  Value<int> id,
  required String arabic,
  required String transliteration,
  required String banglaMeaning,
  required String englishMeaning,
  Value<String?> root,
  required String wordType,
  required int occurrenceCount,
  Value<String?> occurrenceNote,
  required int dayNumber,
  required int orderInDay,
  Value<String?> hookFactBn,
  Value<String?> audioAsset,
  Value<String> verificationStatus,
});
typedef $$WordsTableUpdateCompanionBuilder = WordsCompanion Function({
  Value<int> id,
  Value<String> arabic,
  Value<String> transliteration,
  Value<String> banglaMeaning,
  Value<String> englishMeaning,
  Value<String?> root,
  Value<String> wordType,
  Value<int> occurrenceCount,
  Value<String?> occurrenceNote,
  Value<int> dayNumber,
  Value<int> orderInDay,
  Value<String?> hookFactBn,
  Value<String?> audioAsset,
  Value<String> verificationStatus,
});

final class $$WordsTableReferences
    extends BaseReferences<_$AppDatabase, $WordsTable, Word> {
  $$WordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ExampleAyahsTable, List<ExampleAyah>>
      _exampleAyahsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.exampleAyahs,
              aliasName: 'words__id__example_ayahs__word_id');

  $$ExampleAyahsTableProcessedTableManager get exampleAyahsRefs {
    final manager = $$ExampleAyahsTableTableManager($_db, $_db.exampleAyahs)
        .filter((f) => f.wordId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_exampleAyahsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SurahWordsTable, List<SurahWord>>
      _surahWordsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.surahWords,
              aliasName: 'words__id__surah_words__linked_word_id');

  $$SurahWordsTableProcessedTableManager get surahWordsRefs {
    final manager = $$SurahWordsTableTableManager($_db, $_db.surahWords)
        .filter((f) => f.linkedWordId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_surahWordsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$WordsTableFilterComposer extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get arabic => $composableBuilder(
      column: $table.arabic, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transliteration => $composableBuilder(
      column: $table.transliteration,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get banglaMeaning => $composableBuilder(
      column: $table.banglaMeaning, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get englishMeaning => $composableBuilder(
      column: $table.englishMeaning,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get root => $composableBuilder(
      column: $table.root, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get wordType => $composableBuilder(
      column: $table.wordType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get occurrenceCount => $composableBuilder(
      column: $table.occurrenceCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get occurrenceNote => $composableBuilder(
      column: $table.occurrenceNote,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dayNumber => $composableBuilder(
      column: $table.dayNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get orderInDay => $composableBuilder(
      column: $table.orderInDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hookFactBn => $composableBuilder(
      column: $table.hookFactBn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get audioAsset => $composableBuilder(
      column: $table.audioAsset, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get verificationStatus => $composableBuilder(
      column: $table.verificationStatus,
      builder: (column) => ColumnFilters(column));

  Expression<bool> exampleAyahsRefs(
      Expression<bool> Function($$ExampleAyahsTableFilterComposer f) f) {
    final $$ExampleAyahsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.exampleAyahs,
        getReferencedColumn: (t) => t.wordId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ExampleAyahsTableFilterComposer(
              $db: $db,
              $table: $db.exampleAyahs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> surahWordsRefs(
      Expression<bool> Function($$SurahWordsTableFilterComposer f) f) {
    final $$SurahWordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.surahWords,
        getReferencedColumn: (t) => t.linkedWordId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SurahWordsTableFilterComposer(
              $db: $db,
              $table: $db.surahWords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$WordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get arabic => $composableBuilder(
      column: $table.arabic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transliteration => $composableBuilder(
      column: $table.transliteration,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get banglaMeaning => $composableBuilder(
      column: $table.banglaMeaning,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get englishMeaning => $composableBuilder(
      column: $table.englishMeaning,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get root => $composableBuilder(
      column: $table.root, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get wordType => $composableBuilder(
      column: $table.wordType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get occurrenceCount => $composableBuilder(
      column: $table.occurrenceCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get occurrenceNote => $composableBuilder(
      column: $table.occurrenceNote,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dayNumber => $composableBuilder(
      column: $table.dayNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get orderInDay => $composableBuilder(
      column: $table.orderInDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hookFactBn => $composableBuilder(
      column: $table.hookFactBn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get audioAsset => $composableBuilder(
      column: $table.audioAsset, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get verificationStatus => $composableBuilder(
      column: $table.verificationStatus,
      builder: (column) => ColumnOrderings(column));
}

class $$WordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get arabic =>
      $composableBuilder(column: $table.arabic, builder: (column) => column);

  GeneratedColumn<String> get transliteration => $composableBuilder(
      column: $table.transliteration, builder: (column) => column);

  GeneratedColumn<String> get banglaMeaning => $composableBuilder(
      column: $table.banglaMeaning, builder: (column) => column);

  GeneratedColumn<String> get englishMeaning => $composableBuilder(
      column: $table.englishMeaning, builder: (column) => column);

  GeneratedColumn<String> get root =>
      $composableBuilder(column: $table.root, builder: (column) => column);

  GeneratedColumn<String> get wordType =>
      $composableBuilder(column: $table.wordType, builder: (column) => column);

  GeneratedColumn<int> get occurrenceCount => $composableBuilder(
      column: $table.occurrenceCount, builder: (column) => column);

  GeneratedColumn<String> get occurrenceNote => $composableBuilder(
      column: $table.occurrenceNote, builder: (column) => column);

  GeneratedColumn<int> get dayNumber =>
      $composableBuilder(column: $table.dayNumber, builder: (column) => column);

  GeneratedColumn<int> get orderInDay => $composableBuilder(
      column: $table.orderInDay, builder: (column) => column);

  GeneratedColumn<String> get hookFactBn => $composableBuilder(
      column: $table.hookFactBn, builder: (column) => column);

  GeneratedColumn<String> get audioAsset => $composableBuilder(
      column: $table.audioAsset, builder: (column) => column);

  GeneratedColumn<String> get verificationStatus => $composableBuilder(
      column: $table.verificationStatus, builder: (column) => column);

  Expression<T> exampleAyahsRefs<T extends Object>(
      Expression<T> Function($$ExampleAyahsTableAnnotationComposer a) f) {
    final $$ExampleAyahsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.exampleAyahs,
        getReferencedColumn: (t) => t.wordId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ExampleAyahsTableAnnotationComposer(
              $db: $db,
              $table: $db.exampleAyahs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> surahWordsRefs<T extends Object>(
      Expression<T> Function($$SurahWordsTableAnnotationComposer a) f) {
    final $$SurahWordsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.surahWords,
        getReferencedColumn: (t) => t.linkedWordId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SurahWordsTableAnnotationComposer(
              $db: $db,
              $table: $db.surahWords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$WordsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WordsTable,
    Word,
    $$WordsTableFilterComposer,
    $$WordsTableOrderingComposer,
    $$WordsTableAnnotationComposer,
    $$WordsTableCreateCompanionBuilder,
    $$WordsTableUpdateCompanionBuilder,
    (Word, $$WordsTableReferences),
    Word,
    PrefetchHooks Function({bool exampleAyahsRefs, bool surahWordsRefs})> {
  $$WordsTableTableManager(_$AppDatabase db, $WordsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> arabic = const Value.absent(),
            Value<String> transliteration = const Value.absent(),
            Value<String> banglaMeaning = const Value.absent(),
            Value<String> englishMeaning = const Value.absent(),
            Value<String?> root = const Value.absent(),
            Value<String> wordType = const Value.absent(),
            Value<int> occurrenceCount = const Value.absent(),
            Value<String?> occurrenceNote = const Value.absent(),
            Value<int> dayNumber = const Value.absent(),
            Value<int> orderInDay = const Value.absent(),
            Value<String?> hookFactBn = const Value.absent(),
            Value<String?> audioAsset = const Value.absent(),
            Value<String> verificationStatus = const Value.absent(),
          }) =>
              WordsCompanion(
            id: id,
            arabic: arabic,
            transliteration: transliteration,
            banglaMeaning: banglaMeaning,
            englishMeaning: englishMeaning,
            root: root,
            wordType: wordType,
            occurrenceCount: occurrenceCount,
            occurrenceNote: occurrenceNote,
            dayNumber: dayNumber,
            orderInDay: orderInDay,
            hookFactBn: hookFactBn,
            audioAsset: audioAsset,
            verificationStatus: verificationStatus,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String arabic,
            required String transliteration,
            required String banglaMeaning,
            required String englishMeaning,
            Value<String?> root = const Value.absent(),
            required String wordType,
            required int occurrenceCount,
            Value<String?> occurrenceNote = const Value.absent(),
            required int dayNumber,
            required int orderInDay,
            Value<String?> hookFactBn = const Value.absent(),
            Value<String?> audioAsset = const Value.absent(),
            Value<String> verificationStatus = const Value.absent(),
          }) =>
              WordsCompanion.insert(
            id: id,
            arabic: arabic,
            transliteration: transliteration,
            banglaMeaning: banglaMeaning,
            englishMeaning: englishMeaning,
            root: root,
            wordType: wordType,
            occurrenceCount: occurrenceCount,
            occurrenceNote: occurrenceNote,
            dayNumber: dayNumber,
            orderInDay: orderInDay,
            hookFactBn: hookFactBn,
            audioAsset: audioAsset,
            verificationStatus: verificationStatus,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$WordsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {exampleAyahsRefs = false, surahWordsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (exampleAyahsRefs) db.exampleAyahs,
                if (surahWordsRefs) db.surahWords
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (exampleAyahsRefs)
                    await $_getPrefetchedData<Word, $WordsTable, ExampleAyah>(
                        currentTable: table,
                        referencedTable:
                            $$WordsTableReferences._exampleAyahsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$WordsTableReferences(db, table, p0)
                                .exampleAyahsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.wordId == item.id),
                        typedResults: items),
                  if (surahWordsRefs)
                    await $_getPrefetchedData<Word, $WordsTable, SurahWord>(
                        currentTable: table,
                        referencedTable:
                            $$WordsTableReferences._surahWordsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$WordsTableReferences(db, table, p0)
                                .surahWordsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.linkedWordId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$WordsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WordsTable,
    Word,
    $$WordsTableFilterComposer,
    $$WordsTableOrderingComposer,
    $$WordsTableAnnotationComposer,
    $$WordsTableCreateCompanionBuilder,
    $$WordsTableUpdateCompanionBuilder,
    (Word, $$WordsTableReferences),
    Word,
    PrefetchHooks Function({bool exampleAyahsRefs, bool surahWordsRefs})>;
typedef $$ExampleAyahsTableCreateCompanionBuilder = ExampleAyahsCompanion
    Function({
  Value<int> id,
  required int wordId,
  required int surahNo,
  required int ayahNo,
  Value<String?> arabicText,
  Value<String?> banglaTranslation,
});
typedef $$ExampleAyahsTableUpdateCompanionBuilder = ExampleAyahsCompanion
    Function({
  Value<int> id,
  Value<int> wordId,
  Value<int> surahNo,
  Value<int> ayahNo,
  Value<String?> arabicText,
  Value<String?> banglaTranslation,
});

final class $$ExampleAyahsTableReferences
    extends BaseReferences<_$AppDatabase, $ExampleAyahsTable, ExampleAyah> {
  $$ExampleAyahsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('example_ayahs__word_id__words__id');

  $$WordsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<int>('word_id')!;

    final manager = $$WordsTableTableManager($_db, $_db.words)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ExampleAyahsTableFilterComposer
    extends Composer<_$AppDatabase, $ExampleAyahsTable> {
  $$ExampleAyahsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get surahNo => $composableBuilder(
      column: $table.surahNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ayahNo => $composableBuilder(
      column: $table.ayahNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get arabicText => $composableBuilder(
      column: $table.arabicText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get banglaTranslation => $composableBuilder(
      column: $table.banglaTranslation,
      builder: (column) => ColumnFilters(column));

  $$WordsTableFilterComposer get wordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.wordId,
        referencedTable: $db.words,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WordsTableFilterComposer(
              $db: $db,
              $table: $db.words,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ExampleAyahsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExampleAyahsTable> {
  $$ExampleAyahsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get surahNo => $composableBuilder(
      column: $table.surahNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ayahNo => $composableBuilder(
      column: $table.ayahNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get arabicText => $composableBuilder(
      column: $table.arabicText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get banglaTranslation => $composableBuilder(
      column: $table.banglaTranslation,
      builder: (column) => ColumnOrderings(column));

  $$WordsTableOrderingComposer get wordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.wordId,
        referencedTable: $db.words,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WordsTableOrderingComposer(
              $db: $db,
              $table: $db.words,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ExampleAyahsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExampleAyahsTable> {
  $$ExampleAyahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get surahNo =>
      $composableBuilder(column: $table.surahNo, builder: (column) => column);

  GeneratedColumn<int> get ayahNo =>
      $composableBuilder(column: $table.ayahNo, builder: (column) => column);

  GeneratedColumn<String> get arabicText => $composableBuilder(
      column: $table.arabicText, builder: (column) => column);

  GeneratedColumn<String> get banglaTranslation => $composableBuilder(
      column: $table.banglaTranslation, builder: (column) => column);

  $$WordsTableAnnotationComposer get wordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.wordId,
        referencedTable: $db.words,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WordsTableAnnotationComposer(
              $db: $db,
              $table: $db.words,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ExampleAyahsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ExampleAyahsTable,
    ExampleAyah,
    $$ExampleAyahsTableFilterComposer,
    $$ExampleAyahsTableOrderingComposer,
    $$ExampleAyahsTableAnnotationComposer,
    $$ExampleAyahsTableCreateCompanionBuilder,
    $$ExampleAyahsTableUpdateCompanionBuilder,
    (ExampleAyah, $$ExampleAyahsTableReferences),
    ExampleAyah,
    PrefetchHooks Function({bool wordId})> {
  $$ExampleAyahsTableTableManager(_$AppDatabase db, $ExampleAyahsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExampleAyahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExampleAyahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExampleAyahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> wordId = const Value.absent(),
            Value<int> surahNo = const Value.absent(),
            Value<int> ayahNo = const Value.absent(),
            Value<String?> arabicText = const Value.absent(),
            Value<String?> banglaTranslation = const Value.absent(),
          }) =>
              ExampleAyahsCompanion(
            id: id,
            wordId: wordId,
            surahNo: surahNo,
            ayahNo: ayahNo,
            arabicText: arabicText,
            banglaTranslation: banglaTranslation,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int wordId,
            required int surahNo,
            required int ayahNo,
            Value<String?> arabicText = const Value.absent(),
            Value<String?> banglaTranslation = const Value.absent(),
          }) =>
              ExampleAyahsCompanion.insert(
            id: id,
            wordId: wordId,
            surahNo: surahNo,
            ayahNo: ayahNo,
            arabicText: arabicText,
            banglaTranslation: banglaTranslation,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$ExampleAyahsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({wordId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (wordId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.wordId,
                    referencedTable:
                        $$ExampleAyahsTableReferences._wordIdTable(db),
                    referencedColumn:
                        $$ExampleAyahsTableReferences._wordIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ExampleAyahsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ExampleAyahsTable,
    ExampleAyah,
    $$ExampleAyahsTableFilterComposer,
    $$ExampleAyahsTableOrderingComposer,
    $$ExampleAyahsTableAnnotationComposer,
    $$ExampleAyahsTableCreateCompanionBuilder,
    $$ExampleAyahsTableUpdateCompanionBuilder,
    (ExampleAyah, $$ExampleAyahsTableReferences),
    ExampleAyah,
    PrefetchHooks Function({bool wordId})>;
typedef $$RefrainsTableCreateCompanionBuilder = RefrainsCompanion Function({
  Value<int> id,
  required int groupId,
  required String arabic,
  required String transliteration,
  required String bangla,
  required String english,
  required int occurrenceCount,
  required int refSurah,
  required int refAyah,
  Value<String?> teachingNoteBn,
  Value<String> verificationStatus,
});
typedef $$RefrainsTableUpdateCompanionBuilder = RefrainsCompanion Function({
  Value<int> id,
  Value<int> groupId,
  Value<String> arabic,
  Value<String> transliteration,
  Value<String> bangla,
  Value<String> english,
  Value<int> occurrenceCount,
  Value<int> refSurah,
  Value<int> refAyah,
  Value<String?> teachingNoteBn,
  Value<String> verificationStatus,
});

class $$RefrainsTableFilterComposer
    extends Composer<_$AppDatabase, $RefrainsTable> {
  $$RefrainsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get arabic => $composableBuilder(
      column: $table.arabic, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transliteration => $composableBuilder(
      column: $table.transliteration,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bangla => $composableBuilder(
      column: $table.bangla, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get english => $composableBuilder(
      column: $table.english, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get occurrenceCount => $composableBuilder(
      column: $table.occurrenceCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get refSurah => $composableBuilder(
      column: $table.refSurah, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get refAyah => $composableBuilder(
      column: $table.refAyah, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get teachingNoteBn => $composableBuilder(
      column: $table.teachingNoteBn,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get verificationStatus => $composableBuilder(
      column: $table.verificationStatus,
      builder: (column) => ColumnFilters(column));
}

class $$RefrainsTableOrderingComposer
    extends Composer<_$AppDatabase, $RefrainsTable> {
  $$RefrainsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get groupId => $composableBuilder(
      column: $table.groupId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get arabic => $composableBuilder(
      column: $table.arabic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transliteration => $composableBuilder(
      column: $table.transliteration,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bangla => $composableBuilder(
      column: $table.bangla, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get english => $composableBuilder(
      column: $table.english, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get occurrenceCount => $composableBuilder(
      column: $table.occurrenceCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get refSurah => $composableBuilder(
      column: $table.refSurah, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get refAyah => $composableBuilder(
      column: $table.refAyah, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get teachingNoteBn => $composableBuilder(
      column: $table.teachingNoteBn,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get verificationStatus => $composableBuilder(
      column: $table.verificationStatus,
      builder: (column) => ColumnOrderings(column));
}

class $$RefrainsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RefrainsTable> {
  $$RefrainsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get arabic =>
      $composableBuilder(column: $table.arabic, builder: (column) => column);

  GeneratedColumn<String> get transliteration => $composableBuilder(
      column: $table.transliteration, builder: (column) => column);

  GeneratedColumn<String> get bangla =>
      $composableBuilder(column: $table.bangla, builder: (column) => column);

  GeneratedColumn<String> get english =>
      $composableBuilder(column: $table.english, builder: (column) => column);

  GeneratedColumn<int> get occurrenceCount => $composableBuilder(
      column: $table.occurrenceCount, builder: (column) => column);

  GeneratedColumn<int> get refSurah =>
      $composableBuilder(column: $table.refSurah, builder: (column) => column);

  GeneratedColumn<int> get refAyah =>
      $composableBuilder(column: $table.refAyah, builder: (column) => column);

  GeneratedColumn<String> get teachingNoteBn => $composableBuilder(
      column: $table.teachingNoteBn, builder: (column) => column);

  GeneratedColumn<String> get verificationStatus => $composableBuilder(
      column: $table.verificationStatus, builder: (column) => column);
}

class $$RefrainsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RefrainsTable,
    Refrain,
    $$RefrainsTableFilterComposer,
    $$RefrainsTableOrderingComposer,
    $$RefrainsTableAnnotationComposer,
    $$RefrainsTableCreateCompanionBuilder,
    $$RefrainsTableUpdateCompanionBuilder,
    (Refrain, BaseReferences<_$AppDatabase, $RefrainsTable, Refrain>),
    Refrain,
    PrefetchHooks Function()> {
  $$RefrainsTableTableManager(_$AppDatabase db, $RefrainsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RefrainsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RefrainsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RefrainsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> groupId = const Value.absent(),
            Value<String> arabic = const Value.absent(),
            Value<String> transliteration = const Value.absent(),
            Value<String> bangla = const Value.absent(),
            Value<String> english = const Value.absent(),
            Value<int> occurrenceCount = const Value.absent(),
            Value<int> refSurah = const Value.absent(),
            Value<int> refAyah = const Value.absent(),
            Value<String?> teachingNoteBn = const Value.absent(),
            Value<String> verificationStatus = const Value.absent(),
          }) =>
              RefrainsCompanion(
            id: id,
            groupId: groupId,
            arabic: arabic,
            transliteration: transliteration,
            bangla: bangla,
            english: english,
            occurrenceCount: occurrenceCount,
            refSurah: refSurah,
            refAyah: refAyah,
            teachingNoteBn: teachingNoteBn,
            verificationStatus: verificationStatus,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int groupId,
            required String arabic,
            required String transliteration,
            required String bangla,
            required String english,
            required int occurrenceCount,
            required int refSurah,
            required int refAyah,
            Value<String?> teachingNoteBn = const Value.absent(),
            Value<String> verificationStatus = const Value.absent(),
          }) =>
              RefrainsCompanion.insert(
            id: id,
            groupId: groupId,
            arabic: arabic,
            transliteration: transliteration,
            bangla: bangla,
            english: english,
            occurrenceCount: occurrenceCount,
            refSurah: refSurah,
            refAyah: refAyah,
            teachingNoteBn: teachingNoteBn,
            verificationStatus: verificationStatus,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RefrainsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RefrainsTable,
    Refrain,
    $$RefrainsTableFilterComposer,
    $$RefrainsTableOrderingComposer,
    $$RefrainsTableAnnotationComposer,
    $$RefrainsTableCreateCompanionBuilder,
    $$RefrainsTableUpdateCompanionBuilder,
    (Refrain, BaseReferences<_$AppDatabase, $RefrainsTable, Refrain>),
    Refrain,
    PrefetchHooks Function()>;
typedef $$Names99TableCreateCompanionBuilder = Names99Companion Function({
  Value<int> id,
  required int position,
  required String arabic,
  required String transliteration,
  required String bangla,
  required String english,
  Value<int?> occurrenceCount,
  Value<String?> refText,
  Value<String?> hookFactBn,
  Value<String> verificationStatus,
});
typedef $$Names99TableUpdateCompanionBuilder = Names99Companion Function({
  Value<int> id,
  Value<int> position,
  Value<String> arabic,
  Value<String> transliteration,
  Value<String> bangla,
  Value<String> english,
  Value<int?> occurrenceCount,
  Value<String?> refText,
  Value<String?> hookFactBn,
  Value<String> verificationStatus,
});

class $$Names99TableFilterComposer
    extends Composer<_$AppDatabase, $Names99Table> {
  $$Names99TableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get arabic => $composableBuilder(
      column: $table.arabic, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transliteration => $composableBuilder(
      column: $table.transliteration,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bangla => $composableBuilder(
      column: $table.bangla, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get english => $composableBuilder(
      column: $table.english, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get occurrenceCount => $composableBuilder(
      column: $table.occurrenceCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get refText => $composableBuilder(
      column: $table.refText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hookFactBn => $composableBuilder(
      column: $table.hookFactBn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get verificationStatus => $composableBuilder(
      column: $table.verificationStatus,
      builder: (column) => ColumnFilters(column));
}

class $$Names99TableOrderingComposer
    extends Composer<_$AppDatabase, $Names99Table> {
  $$Names99TableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get arabic => $composableBuilder(
      column: $table.arabic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transliteration => $composableBuilder(
      column: $table.transliteration,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bangla => $composableBuilder(
      column: $table.bangla, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get english => $composableBuilder(
      column: $table.english, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get occurrenceCount => $composableBuilder(
      column: $table.occurrenceCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get refText => $composableBuilder(
      column: $table.refText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hookFactBn => $composableBuilder(
      column: $table.hookFactBn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get verificationStatus => $composableBuilder(
      column: $table.verificationStatus,
      builder: (column) => ColumnOrderings(column));
}

class $$Names99TableAnnotationComposer
    extends Composer<_$AppDatabase, $Names99Table> {
  $$Names99TableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get arabic =>
      $composableBuilder(column: $table.arabic, builder: (column) => column);

  GeneratedColumn<String> get transliteration => $composableBuilder(
      column: $table.transliteration, builder: (column) => column);

  GeneratedColumn<String> get bangla =>
      $composableBuilder(column: $table.bangla, builder: (column) => column);

  GeneratedColumn<String> get english =>
      $composableBuilder(column: $table.english, builder: (column) => column);

  GeneratedColumn<int> get occurrenceCount => $composableBuilder(
      column: $table.occurrenceCount, builder: (column) => column);

  GeneratedColumn<String> get refText =>
      $composableBuilder(column: $table.refText, builder: (column) => column);

  GeneratedColumn<String> get hookFactBn => $composableBuilder(
      column: $table.hookFactBn, builder: (column) => column);

  GeneratedColumn<String> get verificationStatus => $composableBuilder(
      column: $table.verificationStatus, builder: (column) => column);
}

class $$Names99TableTableManager extends RootTableManager<
    _$AppDatabase,
    $Names99Table,
    Name99,
    $$Names99TableFilterComposer,
    $$Names99TableOrderingComposer,
    $$Names99TableAnnotationComposer,
    $$Names99TableCreateCompanionBuilder,
    $$Names99TableUpdateCompanionBuilder,
    (Name99, BaseReferences<_$AppDatabase, $Names99Table, Name99>),
    Name99,
    PrefetchHooks Function()> {
  $$Names99TableTableManager(_$AppDatabase db, $Names99Table table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$Names99TableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$Names99TableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$Names99TableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<String> arabic = const Value.absent(),
            Value<String> transliteration = const Value.absent(),
            Value<String> bangla = const Value.absent(),
            Value<String> english = const Value.absent(),
            Value<int?> occurrenceCount = const Value.absent(),
            Value<String?> refText = const Value.absent(),
            Value<String?> hookFactBn = const Value.absent(),
            Value<String> verificationStatus = const Value.absent(),
          }) =>
              Names99Companion(
            id: id,
            position: position,
            arabic: arabic,
            transliteration: transliteration,
            bangla: bangla,
            english: english,
            occurrenceCount: occurrenceCount,
            refText: refText,
            hookFactBn: hookFactBn,
            verificationStatus: verificationStatus,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int position,
            required String arabic,
            required String transliteration,
            required String bangla,
            required String english,
            Value<int?> occurrenceCount = const Value.absent(),
            Value<String?> refText = const Value.absent(),
            Value<String?> hookFactBn = const Value.absent(),
            Value<String> verificationStatus = const Value.absent(),
          }) =>
              Names99Companion.insert(
            id: id,
            position: position,
            arabic: arabic,
            transliteration: transliteration,
            bangla: bangla,
            english: english,
            occurrenceCount: occurrenceCount,
            refText: refText,
            hookFactBn: hookFactBn,
            verificationStatus: verificationStatus,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$Names99TableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $Names99Table,
    Name99,
    $$Names99TableFilterComposer,
    $$Names99TableOrderingComposer,
    $$Names99TableAnnotationComposer,
    $$Names99TableCreateCompanionBuilder,
    $$Names99TableUpdateCompanionBuilder,
    (Name99, BaseReferences<_$AppDatabase, $Names99Table, Name99>),
    Name99,
    PrefetchHooks Function()>;
typedef $$SurahsTableCreateCompanionBuilder = SurahsCompanion Function({
  Value<int> id,
  required int surahNo,
  required String nameAr,
  required String nameBn,
  required String nameMeaningBn,
  required int ayatCount,
  required String revelation,
  required String contextNoteBn,
});
typedef $$SurahsTableUpdateCompanionBuilder = SurahsCompanion Function({
  Value<int> id,
  Value<int> surahNo,
  Value<String> nameAr,
  Value<String> nameBn,
  Value<String> nameMeaningBn,
  Value<int> ayatCount,
  Value<String> revelation,
  Value<String> contextNoteBn,
});

final class $$SurahsTableReferences
    extends BaseReferences<_$AppDatabase, $SurahsTable, Surah> {
  $$SurahsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SurahWordsTable, List<SurahWord>>
      _surahWordsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.surahWords,
              aliasName: 'surahs__id__surah_words__surah_id');

  $$SurahWordsTableProcessedTableManager get surahWordsRefs {
    final manager = $$SurahWordsTableTableManager($_db, $_db.surahWords)
        .filter((f) => f.surahId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_surahWordsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AyahTranslationsTable, List<AyahTranslation>>
      _ayahTranslationsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.ayahTranslations,
              aliasName: 'surahs__id__ayah_translations__surah_id');

  $$AyahTranslationsTableProcessedTableManager get ayahTranslationsRefs {
    final manager =
        $$AyahTranslationsTableTableManager($_db, $_db.ayahTranslations)
            .filter((f) => f.surahId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_ayahTranslationsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$SurahsTableFilterComposer
    extends Composer<_$AppDatabase, $SurahsTable> {
  $$SurahsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get surahNo => $composableBuilder(
      column: $table.surahNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameAr => $composableBuilder(
      column: $table.nameAr, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameBn => $composableBuilder(
      column: $table.nameBn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameMeaningBn => $composableBuilder(
      column: $table.nameMeaningBn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ayatCount => $composableBuilder(
      column: $table.ayatCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get revelation => $composableBuilder(
      column: $table.revelation, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contextNoteBn => $composableBuilder(
      column: $table.contextNoteBn, builder: (column) => ColumnFilters(column));

  Expression<bool> surahWordsRefs(
      Expression<bool> Function($$SurahWordsTableFilterComposer f) f) {
    final $$SurahWordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.surahWords,
        getReferencedColumn: (t) => t.surahId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SurahWordsTableFilterComposer(
              $db: $db,
              $table: $db.surahWords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> ayahTranslationsRefs(
      Expression<bool> Function($$AyahTranslationsTableFilterComposer f) f) {
    final $$AyahTranslationsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.ayahTranslations,
        getReferencedColumn: (t) => t.surahId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AyahTranslationsTableFilterComposer(
              $db: $db,
              $table: $db.ayahTranslations,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SurahsTableOrderingComposer
    extends Composer<_$AppDatabase, $SurahsTable> {
  $$SurahsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get surahNo => $composableBuilder(
      column: $table.surahNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameAr => $composableBuilder(
      column: $table.nameAr, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameBn => $composableBuilder(
      column: $table.nameBn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameMeaningBn => $composableBuilder(
      column: $table.nameMeaningBn,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ayatCount => $composableBuilder(
      column: $table.ayatCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get revelation => $composableBuilder(
      column: $table.revelation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contextNoteBn => $composableBuilder(
      column: $table.contextNoteBn,
      builder: (column) => ColumnOrderings(column));
}

class $$SurahsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SurahsTable> {
  $$SurahsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get surahNo =>
      $composableBuilder(column: $table.surahNo, builder: (column) => column);

  GeneratedColumn<String> get nameAr =>
      $composableBuilder(column: $table.nameAr, builder: (column) => column);

  GeneratedColumn<String> get nameBn =>
      $composableBuilder(column: $table.nameBn, builder: (column) => column);

  GeneratedColumn<String> get nameMeaningBn => $composableBuilder(
      column: $table.nameMeaningBn, builder: (column) => column);

  GeneratedColumn<int> get ayatCount =>
      $composableBuilder(column: $table.ayatCount, builder: (column) => column);

  GeneratedColumn<String> get revelation => $composableBuilder(
      column: $table.revelation, builder: (column) => column);

  GeneratedColumn<String> get contextNoteBn => $composableBuilder(
      column: $table.contextNoteBn, builder: (column) => column);

  Expression<T> surahWordsRefs<T extends Object>(
      Expression<T> Function($$SurahWordsTableAnnotationComposer a) f) {
    final $$SurahWordsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.surahWords,
        getReferencedColumn: (t) => t.surahId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SurahWordsTableAnnotationComposer(
              $db: $db,
              $table: $db.surahWords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> ayahTranslationsRefs<T extends Object>(
      Expression<T> Function($$AyahTranslationsTableAnnotationComposer a) f) {
    final $$AyahTranslationsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.ayahTranslations,
        getReferencedColumn: (t) => t.surahId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AyahTranslationsTableAnnotationComposer(
              $db: $db,
              $table: $db.ayahTranslations,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SurahsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SurahsTable,
    Surah,
    $$SurahsTableFilterComposer,
    $$SurahsTableOrderingComposer,
    $$SurahsTableAnnotationComposer,
    $$SurahsTableCreateCompanionBuilder,
    $$SurahsTableUpdateCompanionBuilder,
    (Surah, $$SurahsTableReferences),
    Surah,
    PrefetchHooks Function({bool surahWordsRefs, bool ayahTranslationsRefs})> {
  $$SurahsTableTableManager(_$AppDatabase db, $SurahsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SurahsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SurahsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SurahsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> surahNo = const Value.absent(),
            Value<String> nameAr = const Value.absent(),
            Value<String> nameBn = const Value.absent(),
            Value<String> nameMeaningBn = const Value.absent(),
            Value<int> ayatCount = const Value.absent(),
            Value<String> revelation = const Value.absent(),
            Value<String> contextNoteBn = const Value.absent(),
          }) =>
              SurahsCompanion(
            id: id,
            surahNo: surahNo,
            nameAr: nameAr,
            nameBn: nameBn,
            nameMeaningBn: nameMeaningBn,
            ayatCount: ayatCount,
            revelation: revelation,
            contextNoteBn: contextNoteBn,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int surahNo,
            required String nameAr,
            required String nameBn,
            required String nameMeaningBn,
            required int ayatCount,
            required String revelation,
            required String contextNoteBn,
          }) =>
              SurahsCompanion.insert(
            id: id,
            surahNo: surahNo,
            nameAr: nameAr,
            nameBn: nameBn,
            nameMeaningBn: nameMeaningBn,
            ayatCount: ayatCount,
            revelation: revelation,
            contextNoteBn: contextNoteBn,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$SurahsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {surahWordsRefs = false, ayahTranslationsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (surahWordsRefs) db.surahWords,
                if (ayahTranslationsRefs) db.ayahTranslations
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (surahWordsRefs)
                    await $_getPrefetchedData<Surah, $SurahsTable, SurahWord>(
                        currentTable: table,
                        referencedTable:
                            $$SurahsTableReferences._surahWordsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SurahsTableReferences(db, table, p0)
                                .surahWordsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.surahId == item.id),
                        typedResults: items),
                  if (ayahTranslationsRefs)
                    await $_getPrefetchedData<Surah, $SurahsTable,
                            AyahTranslation>(
                        currentTable: table,
                        referencedTable: $$SurahsTableReferences
                            ._ayahTranslationsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SurahsTableReferences(db, table, p0)
                                .ayahTranslationsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.surahId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$SurahsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SurahsTable,
    Surah,
    $$SurahsTableFilterComposer,
    $$SurahsTableOrderingComposer,
    $$SurahsTableAnnotationComposer,
    $$SurahsTableCreateCompanionBuilder,
    $$SurahsTableUpdateCompanionBuilder,
    (Surah, $$SurahsTableReferences),
    Surah,
    PrefetchHooks Function({bool surahWordsRefs, bool ayahTranslationsRefs})>;
typedef $$SurahWordsTableCreateCompanionBuilder = SurahWordsCompanion Function({
  Value<int> id,
  required int surahId,
  required int ayahNo,
  required int wordPosition,
  required String arabic,
  required String transliteration,
  required String banglaGloss,
  Value<String?> root,
  Value<bool> isKnownWord,
  Value<int?> linkedWordId,
});
typedef $$SurahWordsTableUpdateCompanionBuilder = SurahWordsCompanion Function({
  Value<int> id,
  Value<int> surahId,
  Value<int> ayahNo,
  Value<int> wordPosition,
  Value<String> arabic,
  Value<String> transliteration,
  Value<String> banglaGloss,
  Value<String?> root,
  Value<bool> isKnownWord,
  Value<int?> linkedWordId,
});

final class $$SurahWordsTableReferences
    extends BaseReferences<_$AppDatabase, $SurahWordsTable, SurahWord> {
  $$SurahWordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SurahsTable _surahIdTable(_$AppDatabase db) =>
      db.surahs.createAlias('surah_words__surah_id__surahs__id');

  $$SurahsTableProcessedTableManager get surahId {
    final $_column = $_itemColumn<int>('surah_id')!;

    final manager = $$SurahsTableTableManager($_db, $_db.surahs)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_surahIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $WordsTable _linkedWordIdTable(_$AppDatabase db) =>
      db.words.createAlias('surah_words__linked_word_id__words__id');

  $$WordsTableProcessedTableManager? get linkedWordId {
    final $_column = $_itemColumn<int>('linked_word_id');
    if ($_column == null) return null;
    final manager = $$WordsTableTableManager($_db, $_db.words)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_linkedWordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SurahWordsTableFilterComposer
    extends Composer<_$AppDatabase, $SurahWordsTable> {
  $$SurahWordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ayahNo => $composableBuilder(
      column: $table.ayahNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wordPosition => $composableBuilder(
      column: $table.wordPosition, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get arabic => $composableBuilder(
      column: $table.arabic, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transliteration => $composableBuilder(
      column: $table.transliteration,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get banglaGloss => $composableBuilder(
      column: $table.banglaGloss, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get root => $composableBuilder(
      column: $table.root, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isKnownWord => $composableBuilder(
      column: $table.isKnownWord, builder: (column) => ColumnFilters(column));

  $$SurahsTableFilterComposer get surahId {
    final $$SurahsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.surahId,
        referencedTable: $db.surahs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SurahsTableFilterComposer(
              $db: $db,
              $table: $db.surahs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$WordsTableFilterComposer get linkedWordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.linkedWordId,
        referencedTable: $db.words,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WordsTableFilterComposer(
              $db: $db,
              $table: $db.words,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SurahWordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SurahWordsTable> {
  $$SurahWordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ayahNo => $composableBuilder(
      column: $table.ayahNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wordPosition => $composableBuilder(
      column: $table.wordPosition,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get arabic => $composableBuilder(
      column: $table.arabic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transliteration => $composableBuilder(
      column: $table.transliteration,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get banglaGloss => $composableBuilder(
      column: $table.banglaGloss, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get root => $composableBuilder(
      column: $table.root, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isKnownWord => $composableBuilder(
      column: $table.isKnownWord, builder: (column) => ColumnOrderings(column));

  $$SurahsTableOrderingComposer get surahId {
    final $$SurahsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.surahId,
        referencedTable: $db.surahs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SurahsTableOrderingComposer(
              $db: $db,
              $table: $db.surahs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$WordsTableOrderingComposer get linkedWordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.linkedWordId,
        referencedTable: $db.words,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WordsTableOrderingComposer(
              $db: $db,
              $table: $db.words,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SurahWordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SurahWordsTable> {
  $$SurahWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ayahNo =>
      $composableBuilder(column: $table.ayahNo, builder: (column) => column);

  GeneratedColumn<int> get wordPosition => $composableBuilder(
      column: $table.wordPosition, builder: (column) => column);

  GeneratedColumn<String> get arabic =>
      $composableBuilder(column: $table.arabic, builder: (column) => column);

  GeneratedColumn<String> get transliteration => $composableBuilder(
      column: $table.transliteration, builder: (column) => column);

  GeneratedColumn<String> get banglaGloss => $composableBuilder(
      column: $table.banglaGloss, builder: (column) => column);

  GeneratedColumn<String> get root =>
      $composableBuilder(column: $table.root, builder: (column) => column);

  GeneratedColumn<bool> get isKnownWord => $composableBuilder(
      column: $table.isKnownWord, builder: (column) => column);

  $$SurahsTableAnnotationComposer get surahId {
    final $$SurahsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.surahId,
        referencedTable: $db.surahs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SurahsTableAnnotationComposer(
              $db: $db,
              $table: $db.surahs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$WordsTableAnnotationComposer get linkedWordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.linkedWordId,
        referencedTable: $db.words,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WordsTableAnnotationComposer(
              $db: $db,
              $table: $db.words,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SurahWordsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SurahWordsTable,
    SurahWord,
    $$SurahWordsTableFilterComposer,
    $$SurahWordsTableOrderingComposer,
    $$SurahWordsTableAnnotationComposer,
    $$SurahWordsTableCreateCompanionBuilder,
    $$SurahWordsTableUpdateCompanionBuilder,
    (SurahWord, $$SurahWordsTableReferences),
    SurahWord,
    PrefetchHooks Function({bool surahId, bool linkedWordId})> {
  $$SurahWordsTableTableManager(_$AppDatabase db, $SurahWordsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SurahWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SurahWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SurahWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> surahId = const Value.absent(),
            Value<int> ayahNo = const Value.absent(),
            Value<int> wordPosition = const Value.absent(),
            Value<String> arabic = const Value.absent(),
            Value<String> transliteration = const Value.absent(),
            Value<String> banglaGloss = const Value.absent(),
            Value<String?> root = const Value.absent(),
            Value<bool> isKnownWord = const Value.absent(),
            Value<int?> linkedWordId = const Value.absent(),
          }) =>
              SurahWordsCompanion(
            id: id,
            surahId: surahId,
            ayahNo: ayahNo,
            wordPosition: wordPosition,
            arabic: arabic,
            transliteration: transliteration,
            banglaGloss: banglaGloss,
            root: root,
            isKnownWord: isKnownWord,
            linkedWordId: linkedWordId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int surahId,
            required int ayahNo,
            required int wordPosition,
            required String arabic,
            required String transliteration,
            required String banglaGloss,
            Value<String?> root = const Value.absent(),
            Value<bool> isKnownWord = const Value.absent(),
            Value<int?> linkedWordId = const Value.absent(),
          }) =>
              SurahWordsCompanion.insert(
            id: id,
            surahId: surahId,
            ayahNo: ayahNo,
            wordPosition: wordPosition,
            arabic: arabic,
            transliteration: transliteration,
            banglaGloss: banglaGloss,
            root: root,
            isKnownWord: isKnownWord,
            linkedWordId: linkedWordId,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SurahWordsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({surahId = false, linkedWordId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (surahId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.surahId,
                    referencedTable:
                        $$SurahWordsTableReferences._surahIdTable(db),
                    referencedColumn:
                        $$SurahWordsTableReferences._surahIdTable(db).id,
                  ) as T;
                }
                if (linkedWordId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.linkedWordId,
                    referencedTable:
                        $$SurahWordsTableReferences._linkedWordIdTable(db),
                    referencedColumn:
                        $$SurahWordsTableReferences._linkedWordIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SurahWordsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SurahWordsTable,
    SurahWord,
    $$SurahWordsTableFilterComposer,
    $$SurahWordsTableOrderingComposer,
    $$SurahWordsTableAnnotationComposer,
    $$SurahWordsTableCreateCompanionBuilder,
    $$SurahWordsTableUpdateCompanionBuilder,
    (SurahWord, $$SurahWordsTableReferences),
    SurahWord,
    PrefetchHooks Function({bool surahId, bool linkedWordId})>;
typedef $$ReviewsTableCreateCompanionBuilder = ReviewsCompanion Function({
  required String wordRef,
  required int bucket,
  required DateTime lastReviewedAt,
  required DateTime nextDueAt,
  Value<int> totalReviews,
  Value<int> totalLapses,
  Value<int> rowid,
});
typedef $$ReviewsTableUpdateCompanionBuilder = ReviewsCompanion Function({
  Value<String> wordRef,
  Value<int> bucket,
  Value<DateTime> lastReviewedAt,
  Value<DateTime> nextDueAt,
  Value<int> totalReviews,
  Value<int> totalLapses,
  Value<int> rowid,
});

class $$ReviewsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get wordRef => $composableBuilder(
      column: $table.wordRef, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get bucket => $composableBuilder(
      column: $table.bucket, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextDueAt => $composableBuilder(
      column: $table.nextDueAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalReviews => $composableBuilder(
      column: $table.totalReviews, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalLapses => $composableBuilder(
      column: $table.totalLapses, builder: (column) => ColumnFilters(column));
}

class $$ReviewsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get wordRef => $composableBuilder(
      column: $table.wordRef, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get bucket => $composableBuilder(
      column: $table.bucket, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextDueAt => $composableBuilder(
      column: $table.nextDueAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalReviews => $composableBuilder(
      column: $table.totalReviews,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalLapses => $composableBuilder(
      column: $table.totalLapses, builder: (column) => ColumnOrderings(column));
}

class $$ReviewsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get wordRef =>
      $composableBuilder(column: $table.wordRef, builder: (column) => column);

  GeneratedColumn<int> get bucket =>
      $composableBuilder(column: $table.bucket, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
      column: $table.lastReviewedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get nextDueAt =>
      $composableBuilder(column: $table.nextDueAt, builder: (column) => column);

  GeneratedColumn<int> get totalReviews => $composableBuilder(
      column: $table.totalReviews, builder: (column) => column);

  GeneratedColumn<int> get totalLapses => $composableBuilder(
      column: $table.totalLapses, builder: (column) => column);
}

class $$ReviewsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ReviewsTable,
    Review,
    $$ReviewsTableFilterComposer,
    $$ReviewsTableOrderingComposer,
    $$ReviewsTableAnnotationComposer,
    $$ReviewsTableCreateCompanionBuilder,
    $$ReviewsTableUpdateCompanionBuilder,
    (Review, BaseReferences<_$AppDatabase, $ReviewsTable, Review>),
    Review,
    PrefetchHooks Function()> {
  $$ReviewsTableTableManager(_$AppDatabase db, $ReviewsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> wordRef = const Value.absent(),
            Value<int> bucket = const Value.absent(),
            Value<DateTime> lastReviewedAt = const Value.absent(),
            Value<DateTime> nextDueAt = const Value.absent(),
            Value<int> totalReviews = const Value.absent(),
            Value<int> totalLapses = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ReviewsCompanion(
            wordRef: wordRef,
            bucket: bucket,
            lastReviewedAt: lastReviewedAt,
            nextDueAt: nextDueAt,
            totalReviews: totalReviews,
            totalLapses: totalLapses,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String wordRef,
            required int bucket,
            required DateTime lastReviewedAt,
            required DateTime nextDueAt,
            Value<int> totalReviews = const Value.absent(),
            Value<int> totalLapses = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ReviewsCompanion.insert(
            wordRef: wordRef,
            bucket: bucket,
            lastReviewedAt: lastReviewedAt,
            nextDueAt: nextDueAt,
            totalReviews: totalReviews,
            totalLapses: totalLapses,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ReviewsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ReviewsTable,
    Review,
    $$ReviewsTableFilterComposer,
    $$ReviewsTableOrderingComposer,
    $$ReviewsTableAnnotationComposer,
    $$ReviewsTableCreateCompanionBuilder,
    $$ReviewsTableUpdateCompanionBuilder,
    (Review, BaseReferences<_$AppDatabase, $ReviewsTable, Review>),
    Review,
    PrefetchHooks Function()>;
typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  required DateTime date,
  required int newLearned,
  required int reviewsDone,
  required int quizCorrect,
  required int quizTotal,
  required int secondsSpent,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  Value<DateTime> date,
  Value<int> newLearned,
  Value<int> reviewsDone,
  Value<int> quizCorrect,
  Value<int> quizTotal,
  Value<int> secondsSpent,
});

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get newLearned => $composableBuilder(
      column: $table.newLearned, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get reviewsDone => $composableBuilder(
      column: $table.reviewsDone, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quizCorrect => $composableBuilder(
      column: $table.quizCorrect, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quizTotal => $composableBuilder(
      column: $table.quizTotal, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get secondsSpent => $composableBuilder(
      column: $table.secondsSpent, builder: (column) => ColumnFilters(column));
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get newLearned => $composableBuilder(
      column: $table.newLearned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get reviewsDone => $composableBuilder(
      column: $table.reviewsDone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quizCorrect => $composableBuilder(
      column: $table.quizCorrect, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quizTotal => $composableBuilder(
      column: $table.quizTotal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get secondsSpent => $composableBuilder(
      column: $table.secondsSpent,
      builder: (column) => ColumnOrderings(column));
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get newLearned => $composableBuilder(
      column: $table.newLearned, builder: (column) => column);

  GeneratedColumn<int> get reviewsDone => $composableBuilder(
      column: $table.reviewsDone, builder: (column) => column);

  GeneratedColumn<int> get quizCorrect => $composableBuilder(
      column: $table.quizCorrect, builder: (column) => column);

  GeneratedColumn<int> get quizTotal =>
      $composableBuilder(column: $table.quizTotal, builder: (column) => column);

  GeneratedColumn<int> get secondsSpent => $composableBuilder(
      column: $table.secondsSpent, builder: (column) => column);
}

class $$SessionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SessionsTable,
    Session,
    $$SessionsTableFilterComposer,
    $$SessionsTableOrderingComposer,
    $$SessionsTableAnnotationComposer,
    $$SessionsTableCreateCompanionBuilder,
    $$SessionsTableUpdateCompanionBuilder,
    (Session, BaseReferences<_$AppDatabase, $SessionsTable, Session>),
    Session,
    PrefetchHooks Function()> {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<int> newLearned = const Value.absent(),
            Value<int> reviewsDone = const Value.absent(),
            Value<int> quizCorrect = const Value.absent(),
            Value<int> quizTotal = const Value.absent(),
            Value<int> secondsSpent = const Value.absent(),
          }) =>
              SessionsCompanion(
            id: id,
            date: date,
            newLearned: newLearned,
            reviewsDone: reviewsDone,
            quizCorrect: quizCorrect,
            quizTotal: quizTotal,
            secondsSpent: secondsSpent,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime date,
            required int newLearned,
            required int reviewsDone,
            required int quizCorrect,
            required int quizTotal,
            required int secondsSpent,
          }) =>
              SessionsCompanion.insert(
            id: id,
            date: date,
            newLearned: newLearned,
            reviewsDone: reviewsDone,
            quizCorrect: quizCorrect,
            quizTotal: quizTotal,
            secondsSpent: secondsSpent,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SessionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SessionsTable,
    Session,
    $$SessionsTableFilterComposer,
    $$SessionsTableOrderingComposer,
    $$SessionsTableAnnotationComposer,
    $$SessionsTableCreateCompanionBuilder,
    $$SessionsTableUpdateCompanionBuilder,
    (Session, BaseReferences<_$AppDatabase, $SessionsTable, Session>),
    Session,
    PrefetchHooks Function()>;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SettingsTable,
    Setting,
    $$SettingsTableFilterComposer,
    $$SettingsTableOrderingComposer,
    $$SettingsTableAnnotationComposer,
    $$SettingsTableCreateCompanionBuilder,
    $$SettingsTableUpdateCompanionBuilder,
    (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
    Setting,
    PrefetchHooks Function()> {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SettingsCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              SettingsCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SettingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SettingsTable,
    Setting,
    $$SettingsTableFilterComposer,
    $$SettingsTableOrderingComposer,
    $$SettingsTableAnnotationComposer,
    $$SettingsTableCreateCompanionBuilder,
    $$SettingsTableUpdateCompanionBuilder,
    (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
    Setting,
    PrefetchHooks Function()>;
typedef $$BadgesEarnedTableCreateCompanionBuilder = BadgesEarnedCompanion
    Function({
  required String badgeId,
  required DateTime earnedAt,
  Value<int> rowid,
});
typedef $$BadgesEarnedTableUpdateCompanionBuilder = BadgesEarnedCompanion
    Function({
  Value<String> badgeId,
  Value<DateTime> earnedAt,
  Value<int> rowid,
});

class $$BadgesEarnedTableFilterComposer
    extends Composer<_$AppDatabase, $BadgesEarnedTable> {
  $$BadgesEarnedTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get badgeId => $composableBuilder(
      column: $table.badgeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get earnedAt => $composableBuilder(
      column: $table.earnedAt, builder: (column) => ColumnFilters(column));
}

class $$BadgesEarnedTableOrderingComposer
    extends Composer<_$AppDatabase, $BadgesEarnedTable> {
  $$BadgesEarnedTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get badgeId => $composableBuilder(
      column: $table.badgeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get earnedAt => $composableBuilder(
      column: $table.earnedAt, builder: (column) => ColumnOrderings(column));
}

class $$BadgesEarnedTableAnnotationComposer
    extends Composer<_$AppDatabase, $BadgesEarnedTable> {
  $$BadgesEarnedTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get badgeId =>
      $composableBuilder(column: $table.badgeId, builder: (column) => column);

  GeneratedColumn<DateTime> get earnedAt =>
      $composableBuilder(column: $table.earnedAt, builder: (column) => column);
}

class $$BadgesEarnedTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BadgesEarnedTable,
    BadgeEarned,
    $$BadgesEarnedTableFilterComposer,
    $$BadgesEarnedTableOrderingComposer,
    $$BadgesEarnedTableAnnotationComposer,
    $$BadgesEarnedTableCreateCompanionBuilder,
    $$BadgesEarnedTableUpdateCompanionBuilder,
    (
      BadgeEarned,
      BaseReferences<_$AppDatabase, $BadgesEarnedTable, BadgeEarned>
    ),
    BadgeEarned,
    PrefetchHooks Function()> {
  $$BadgesEarnedTableTableManager(_$AppDatabase db, $BadgesEarnedTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BadgesEarnedTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BadgesEarnedTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BadgesEarnedTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> badgeId = const Value.absent(),
            Value<DateTime> earnedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BadgesEarnedCompanion(
            badgeId: badgeId,
            earnedAt: earnedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String badgeId,
            required DateTime earnedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              BadgesEarnedCompanion.insert(
            badgeId: badgeId,
            earnedAt: earnedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BadgesEarnedTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BadgesEarnedTable,
    BadgeEarned,
    $$BadgesEarnedTableFilterComposer,
    $$BadgesEarnedTableOrderingComposer,
    $$BadgesEarnedTableAnnotationComposer,
    $$BadgesEarnedTableCreateCompanionBuilder,
    $$BadgesEarnedTableUpdateCompanionBuilder,
    (
      BadgeEarned,
      BaseReferences<_$AppDatabase, $BadgesEarnedTable, BadgeEarned>
    ),
    BadgeEarned,
    PrefetchHooks Function()>;
typedef $$DailyPuzzleLogTableCreateCompanionBuilder = DailyPuzzleLogCompanion
    Function({
  required String date,
  required bool completed,
  required int streakAfter,
  Value<int> rowid,
});
typedef $$DailyPuzzleLogTableUpdateCompanionBuilder = DailyPuzzleLogCompanion
    Function({
  Value<String> date,
  Value<bool> completed,
  Value<int> streakAfter,
  Value<int> rowid,
});

class $$DailyPuzzleLogTableFilterComposer
    extends Composer<_$AppDatabase, $DailyPuzzleLogTable> {
  $$DailyPuzzleLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get streakAfter => $composableBuilder(
      column: $table.streakAfter, builder: (column) => ColumnFilters(column));
}

class $$DailyPuzzleLogTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyPuzzleLogTable> {
  $$DailyPuzzleLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get streakAfter => $composableBuilder(
      column: $table.streakAfter, builder: (column) => ColumnOrderings(column));
}

class $$DailyPuzzleLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyPuzzleLogTable> {
  $$DailyPuzzleLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<int> get streakAfter => $composableBuilder(
      column: $table.streakAfter, builder: (column) => column);
}

class $$DailyPuzzleLogTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DailyPuzzleLogTable,
    DailyPuzzleLogEntry,
    $$DailyPuzzleLogTableFilterComposer,
    $$DailyPuzzleLogTableOrderingComposer,
    $$DailyPuzzleLogTableAnnotationComposer,
    $$DailyPuzzleLogTableCreateCompanionBuilder,
    $$DailyPuzzleLogTableUpdateCompanionBuilder,
    (
      DailyPuzzleLogEntry,
      BaseReferences<_$AppDatabase, $DailyPuzzleLogTable, DailyPuzzleLogEntry>
    ),
    DailyPuzzleLogEntry,
    PrefetchHooks Function()> {
  $$DailyPuzzleLogTableTableManager(
      _$AppDatabase db, $DailyPuzzleLogTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyPuzzleLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyPuzzleLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyPuzzleLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> date = const Value.absent(),
            Value<bool> completed = const Value.absent(),
            Value<int> streakAfter = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DailyPuzzleLogCompanion(
            date: date,
            completed: completed,
            streakAfter: streakAfter,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String date,
            required bool completed,
            required int streakAfter,
            Value<int> rowid = const Value.absent(),
          }) =>
              DailyPuzzleLogCompanion.insert(
            date: date,
            completed: completed,
            streakAfter: streakAfter,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DailyPuzzleLogTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DailyPuzzleLogTable,
    DailyPuzzleLogEntry,
    $$DailyPuzzleLogTableFilterComposer,
    $$DailyPuzzleLogTableOrderingComposer,
    $$DailyPuzzleLogTableAnnotationComposer,
    $$DailyPuzzleLogTableCreateCompanionBuilder,
    $$DailyPuzzleLogTableUpdateCompanionBuilder,
    (
      DailyPuzzleLogEntry,
      BaseReferences<_$AppDatabase, $DailyPuzzleLogTable, DailyPuzzleLogEntry>
    ),
    DailyPuzzleLogEntry,
    PrefetchHooks Function()>;
typedef $$TasbihSessionsTableCreateCompanionBuilder = TasbihSessionsCompanion
    Function({
  Value<int> id,
  required DateTime date,
  required int count,
  required int durationSeconds,
});
typedef $$TasbihSessionsTableUpdateCompanionBuilder = TasbihSessionsCompanion
    Function({
  Value<int> id,
  Value<DateTime> date,
  Value<int> count,
  Value<int> durationSeconds,
});

class $$TasbihSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $TasbihSessionsTable> {
  $$TasbihSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get count => $composableBuilder(
      column: $table.count, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get durationSeconds => $composableBuilder(
      column: $table.durationSeconds,
      builder: (column) => ColumnFilters(column));
}

class $$TasbihSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TasbihSessionsTable> {
  $$TasbihSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get count => $composableBuilder(
      column: $table.count, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
      column: $table.durationSeconds,
      builder: (column) => ColumnOrderings(column));
}

class $$TasbihSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TasbihSessionsTable> {
  $$TasbihSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
      column: $table.durationSeconds, builder: (column) => column);
}

class $$TasbihSessionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TasbihSessionsTable,
    TasbihSession,
    $$TasbihSessionsTableFilterComposer,
    $$TasbihSessionsTableOrderingComposer,
    $$TasbihSessionsTableAnnotationComposer,
    $$TasbihSessionsTableCreateCompanionBuilder,
    $$TasbihSessionsTableUpdateCompanionBuilder,
    (
      TasbihSession,
      BaseReferences<_$AppDatabase, $TasbihSessionsTable, TasbihSession>
    ),
    TasbihSession,
    PrefetchHooks Function()> {
  $$TasbihSessionsTableTableManager(
      _$AppDatabase db, $TasbihSessionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasbihSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasbihSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasbihSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<int> count = const Value.absent(),
            Value<int> durationSeconds = const Value.absent(),
          }) =>
              TasbihSessionsCompanion(
            id: id,
            date: date,
            count: count,
            durationSeconds: durationSeconds,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime date,
            required int count,
            required int durationSeconds,
          }) =>
              TasbihSessionsCompanion.insert(
            id: id,
            date: date,
            count: count,
            durationSeconds: durationSeconds,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TasbihSessionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TasbihSessionsTable,
    TasbihSession,
    $$TasbihSessionsTableFilterComposer,
    $$TasbihSessionsTableOrderingComposer,
    $$TasbihSessionsTableAnnotationComposer,
    $$TasbihSessionsTableCreateCompanionBuilder,
    $$TasbihSessionsTableUpdateCompanionBuilder,
    (
      TasbihSession,
      BaseReferences<_$AppDatabase, $TasbihSessionsTable, TasbihSession>
    ),
    TasbihSession,
    PrefetchHooks Function()>;
typedef $$RefrainGroupsTableCreateCompanionBuilder = RefrainGroupsCompanion
    Function({
  Value<int> id,
  required String titleBn,
  required String icon,
  required int sort,
  Value<String?> notesBn,
});
typedef $$RefrainGroupsTableUpdateCompanionBuilder = RefrainGroupsCompanion
    Function({
  Value<int> id,
  Value<String> titleBn,
  Value<String> icon,
  Value<int> sort,
  Value<String?> notesBn,
});

class $$RefrainGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $RefrainGroupsTable> {
  $$RefrainGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get titleBn => $composableBuilder(
      column: $table.titleBn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get icon => $composableBuilder(
      column: $table.icon, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sort => $composableBuilder(
      column: $table.sort, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notesBn => $composableBuilder(
      column: $table.notesBn, builder: (column) => ColumnFilters(column));
}

class $$RefrainGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $RefrainGroupsTable> {
  $$RefrainGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get titleBn => $composableBuilder(
      column: $table.titleBn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get icon => $composableBuilder(
      column: $table.icon, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sort => $composableBuilder(
      column: $table.sort, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notesBn => $composableBuilder(
      column: $table.notesBn, builder: (column) => ColumnOrderings(column));
}

class $$RefrainGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RefrainGroupsTable> {
  $$RefrainGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get titleBn =>
      $composableBuilder(column: $table.titleBn, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<String> get notesBn =>
      $composableBuilder(column: $table.notesBn, builder: (column) => column);
}

class $$RefrainGroupsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RefrainGroupsTable,
    RefrainGroup,
    $$RefrainGroupsTableFilterComposer,
    $$RefrainGroupsTableOrderingComposer,
    $$RefrainGroupsTableAnnotationComposer,
    $$RefrainGroupsTableCreateCompanionBuilder,
    $$RefrainGroupsTableUpdateCompanionBuilder,
    (
      RefrainGroup,
      BaseReferences<_$AppDatabase, $RefrainGroupsTable, RefrainGroup>
    ),
    RefrainGroup,
    PrefetchHooks Function()> {
  $$RefrainGroupsTableTableManager(_$AppDatabase db, $RefrainGroupsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RefrainGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RefrainGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RefrainGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> titleBn = const Value.absent(),
            Value<String> icon = const Value.absent(),
            Value<int> sort = const Value.absent(),
            Value<String?> notesBn = const Value.absent(),
          }) =>
              RefrainGroupsCompanion(
            id: id,
            titleBn: titleBn,
            icon: icon,
            sort: sort,
            notesBn: notesBn,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String titleBn,
            required String icon,
            required int sort,
            Value<String?> notesBn = const Value.absent(),
          }) =>
              RefrainGroupsCompanion.insert(
            id: id,
            titleBn: titleBn,
            icon: icon,
            sort: sort,
            notesBn: notesBn,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RefrainGroupsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RefrainGroupsTable,
    RefrainGroup,
    $$RefrainGroupsTableFilterComposer,
    $$RefrainGroupsTableOrderingComposer,
    $$RefrainGroupsTableAnnotationComposer,
    $$RefrainGroupsTableCreateCompanionBuilder,
    $$RefrainGroupsTableUpdateCompanionBuilder,
    (
      RefrainGroup,
      BaseReferences<_$AppDatabase, $RefrainGroupsTable, RefrainGroup>
    ),
    RefrainGroup,
    PrefetchHooks Function()>;
typedef $$AyahTranslationsTableCreateCompanionBuilder
    = AyahTranslationsCompanion Function({
  Value<int> id,
  required int surahId,
  required int ayahNo,
  required String banglaText,
});
typedef $$AyahTranslationsTableUpdateCompanionBuilder
    = AyahTranslationsCompanion Function({
  Value<int> id,
  Value<int> surahId,
  Value<int> ayahNo,
  Value<String> banglaText,
});

final class $$AyahTranslationsTableReferences extends BaseReferences<
    _$AppDatabase, $AyahTranslationsTable, AyahTranslation> {
  $$AyahTranslationsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $SurahsTable _surahIdTable(_$AppDatabase db) =>
      db.surahs.createAlias('ayah_translations__surah_id__surahs__id');

  $$SurahsTableProcessedTableManager get surahId {
    final $_column = $_itemColumn<int>('surah_id')!;

    final manager = $$SurahsTableTableManager($_db, $_db.surahs)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_surahIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$AyahTranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $AyahTranslationsTable> {
  $$AyahTranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ayahNo => $composableBuilder(
      column: $table.ayahNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get banglaText => $composableBuilder(
      column: $table.banglaText, builder: (column) => ColumnFilters(column));

  $$SurahsTableFilterComposer get surahId {
    final $$SurahsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.surahId,
        referencedTable: $db.surahs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SurahsTableFilterComposer(
              $db: $db,
              $table: $db.surahs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AyahTranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $AyahTranslationsTable> {
  $$AyahTranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ayahNo => $composableBuilder(
      column: $table.ayahNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get banglaText => $composableBuilder(
      column: $table.banglaText, builder: (column) => ColumnOrderings(column));

  $$SurahsTableOrderingComposer get surahId {
    final $$SurahsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.surahId,
        referencedTable: $db.surahs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SurahsTableOrderingComposer(
              $db: $db,
              $table: $db.surahs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AyahTranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AyahTranslationsTable> {
  $$AyahTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ayahNo =>
      $composableBuilder(column: $table.ayahNo, builder: (column) => column);

  GeneratedColumn<String> get banglaText => $composableBuilder(
      column: $table.banglaText, builder: (column) => column);

  $$SurahsTableAnnotationComposer get surahId {
    final $$SurahsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.surahId,
        referencedTable: $db.surahs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SurahsTableAnnotationComposer(
              $db: $db,
              $table: $db.surahs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AyahTranslationsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AyahTranslationsTable,
    AyahTranslation,
    $$AyahTranslationsTableFilterComposer,
    $$AyahTranslationsTableOrderingComposer,
    $$AyahTranslationsTableAnnotationComposer,
    $$AyahTranslationsTableCreateCompanionBuilder,
    $$AyahTranslationsTableUpdateCompanionBuilder,
    (AyahTranslation, $$AyahTranslationsTableReferences),
    AyahTranslation,
    PrefetchHooks Function({bool surahId})> {
  $$AyahTranslationsTableTableManager(
      _$AppDatabase db, $AyahTranslationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyahTranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyahTranslationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyahTranslationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> surahId = const Value.absent(),
            Value<int> ayahNo = const Value.absent(),
            Value<String> banglaText = const Value.absent(),
          }) =>
              AyahTranslationsCompanion(
            id: id,
            surahId: surahId,
            ayahNo: ayahNo,
            banglaText: banglaText,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int surahId,
            required int ayahNo,
            required String banglaText,
          }) =>
              AyahTranslationsCompanion.insert(
            id: id,
            surahId: surahId,
            ayahNo: ayahNo,
            banglaText: banglaText,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$AyahTranslationsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({surahId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (surahId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.surahId,
                    referencedTable:
                        $$AyahTranslationsTableReferences._surahIdTable(db),
                    referencedColumn:
                        $$AyahTranslationsTableReferences._surahIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$AyahTranslationsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AyahTranslationsTable,
    AyahTranslation,
    $$AyahTranslationsTableFilterComposer,
    $$AyahTranslationsTableOrderingComposer,
    $$AyahTranslationsTableAnnotationComposer,
    $$AyahTranslationsTableCreateCompanionBuilder,
    $$AyahTranslationsTableUpdateCompanionBuilder,
    (AyahTranslation, $$AyahTranslationsTableReferences),
    AyahTranslation,
    PrefetchHooks Function({bool surahId})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db, _db.words);
  $$ExampleAyahsTableTableManager get exampleAyahs =>
      $$ExampleAyahsTableTableManager(_db, _db.exampleAyahs);
  $$RefrainsTableTableManager get refrains =>
      $$RefrainsTableTableManager(_db, _db.refrains);
  $$Names99TableTableManager get names99 =>
      $$Names99TableTableManager(_db, _db.names99);
  $$SurahsTableTableManager get surahs =>
      $$SurahsTableTableManager(_db, _db.surahs);
  $$SurahWordsTableTableManager get surahWords =>
      $$SurahWordsTableTableManager(_db, _db.surahWords);
  $$ReviewsTableTableManager get reviews =>
      $$ReviewsTableTableManager(_db, _db.reviews);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$BadgesEarnedTableTableManager get badgesEarned =>
      $$BadgesEarnedTableTableManager(_db, _db.badgesEarned);
  $$DailyPuzzleLogTableTableManager get dailyPuzzleLog =>
      $$DailyPuzzleLogTableTableManager(_db, _db.dailyPuzzleLog);
  $$TasbihSessionsTableTableManager get tasbihSessions =>
      $$TasbihSessionsTableTableManager(_db, _db.tasbihSessions);
  $$RefrainGroupsTableTableManager get refrainGroups =>
      $$RefrainGroupsTableTableManager(_db, _db.refrainGroups);
  $$AyahTranslationsTableTableManager get ayahTranslations =>
      $$AyahTranslationsTableTableManager(_db, _db.ayahTranslations);
}
