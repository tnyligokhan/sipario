// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, Customer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameFoldedMeta = const VerificationMeta(
    'nameFolded',
  );
  @override
  late final GeneratedColumn<String> nameFolded = GeneratedColumn<String>(
    'name_folded',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _balanceKurusMeta = const VerificationMeta(
    'balanceKurus',
  );
  @override
  late final GeneratedColumn<int> balanceKurus = GeneratedColumn<int>(
    'balance_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _favoriteProductIdsMeta =
      const VerificationMeta('favoriteProductIds');
  @override
  late final GeneratedColumn<String> favoriteProductIds =
      GeneratedColumn<String>(
        'favorite_product_ids',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _productOptionsJsonMeta =
      const VerificationMeta('productOptionsJson');
  @override
  late final GeneratedColumn<String> productOptionsJson =
      GeneratedColumn<String>(
        'product_options_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _productPricesJsonMeta = const VerificationMeta(
    'productPricesJson',
  );
  @override
  late final GeneratedColumn<String> productPricesJson =
      GeneratedColumn<String>(
        'product_prices_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _blacklistedAtMeta = const VerificationMeta(
    'blacklistedAt',
  );
  @override
  late final GeneratedColumn<String> blacklistedAt = GeneratedColumn<String>(
    'blacklisted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedOccurredAtMeta = const VerificationMeta(
    'updatedOccurredAt',
  );
  @override
  late final GeneratedColumn<String> updatedOccurredAt =
      GeneratedColumn<String>(
        'updated_occurred_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _updatedDeviceIdMeta = const VerificationMeta(
    'updatedDeviceId',
  );
  @override
  late final GeneratedColumn<String> updatedDeviceId = GeneratedColumn<String>(
    'updated_device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    nameFolded,
    note,
    code,
    balanceKurus,
    favoriteProductIds,
    productOptionsJson,
    productPricesJson,
    blacklistedAt,
    updatedOccurredAt,
    updatedDeviceId,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Customer> instance, {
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
    if (data.containsKey('name_folded')) {
      context.handle(
        _nameFoldedMeta,
        nameFolded.isAcceptableOrUnknown(data['name_folded']!, _nameFoldedMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('balance_kurus')) {
      context.handle(
        _balanceKurusMeta,
        balanceKurus.isAcceptableOrUnknown(
          data['balance_kurus']!,
          _balanceKurusMeta,
        ),
      );
    }
    if (data.containsKey('favorite_product_ids')) {
      context.handle(
        _favoriteProductIdsMeta,
        favoriteProductIds.isAcceptableOrUnknown(
          data['favorite_product_ids']!,
          _favoriteProductIdsMeta,
        ),
      );
    }
    if (data.containsKey('product_options_json')) {
      context.handle(
        _productOptionsJsonMeta,
        productOptionsJson.isAcceptableOrUnknown(
          data['product_options_json']!,
          _productOptionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('product_prices_json')) {
      context.handle(
        _productPricesJsonMeta,
        productPricesJson.isAcceptableOrUnknown(
          data['product_prices_json']!,
          _productPricesJsonMeta,
        ),
      );
    }
    if (data.containsKey('blacklisted_at')) {
      context.handle(
        _blacklistedAtMeta,
        blacklistedAt.isAcceptableOrUnknown(
          data['blacklisted_at']!,
          _blacklistedAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_occurred_at')) {
      context.handle(
        _updatedOccurredAtMeta,
        updatedOccurredAt.isAcceptableOrUnknown(
          data['updated_occurred_at']!,
          _updatedOccurredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedOccurredAtMeta);
    }
    if (data.containsKey('updated_device_id')) {
      context.handle(
        _updatedDeviceIdMeta,
        updatedDeviceId.isAcceptableOrUnknown(
          data['updated_device_id']!,
          _updatedDeviceIdMeta,
        ),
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
  Customer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Customer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nameFolded: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_folded'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      ),
      balanceKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_kurus'],
      )!,
      favoriteProductIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}favorite_product_ids'],
      ),
      productOptionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_options_json'],
      ),
      productPricesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_prices_json'],
      ),
      blacklistedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blacklisted_at'],
      ),
      updatedOccurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_occurred_at'],
      )!,
      updatedDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_device_id'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }
}

class Customer extends DataClass implements Insertable<Customer> {
  final String id;
  final String name;

  /// ARAMA VE SIRALAMA ANAHTARI (v28, 2026-09-12) — `name`in Türkçe katlanmış ASCII karşılığı.
  ///
  /// NEDEN AYRI KOLON, sorgu anında `lower()` DEĞİL: SQLite'ın `lower()`ı da `LIKE`ı da yalnız
  /// ASCII'yi katlar; Türkçe harfler için hiçbir yerleşik çözüm YOKTUR. Katlamayı Dart'ta bir kez
  /// yapıp SAKLAMAK, her sorguda yapılamayacak olanı mümkün kılar (gerekçe ve saha ölçümü
  /// `ad_anahtari.dart`ta).
  ///
  /// NOT NULL DEFAULT '': yükseltmede kolon boş doğar, göç adımı Dart tarafında DOLDURUR.
  /// Nullable bırakmak "boş mu, henüz hesaplanmadı mı" ayrımını her sorguya taşırdı.
  final String nameFolded;
  final String? note;

  /// MÜŞTERİ KODU (100, 101, 102…) — kiracı içinde sıralı, SUNUCU atar (v11, 2026-07-29).
  ///
  /// Nullable ve istemci tarafından ÜRETİLMEZ: sıra numarası tek bir dağıtıcı ister. İki cihaz
  /// çevrimdışıyken kendi numarasını üretseydi ikisi de aynı sayıyı alır, senkronda biri
  /// değiştirilmek zorunda kalırdı — bayinin kâğıda yazdığı numara ertesi gün başka bir müşteriye
  /// ait olurdu. Bu yüzden kod, senkron cevabıyla GELİR; henüz senkronlanmamış müşteride `null`
  /// durur ve arayüz yerine nötr bir işaret çizer (uydurma numara YAZILMAZ).
  final int? code;

  /// OKUMA-MODELİ ÖNBELLEĞİ (DECISIONS: kaynak defterdir). Native arayan-tanıma bunu tek satır okur.
  final int balanceKurus;

  /// FAVORİ ÜRÜNLER — bu müşterinin "her zamanki" ürünleri (kullanıcı isteği 2026-08-11).
  /// İçerik JSON DİZİDİR: `["urun-1","urun-2"]`. null/boş = favori yok.
  ///
  /// NEDEN AYRI TABLO DEĞİL (karar verildi): müşteri satırı zaten LWW ile senkronlanıyor ve
  /// favori listesi tam olarak "bu müşterinin bir alanı"dır — iki cihaz farklı liste yazarsa
  /// çözüm LWW'nin kendisidir. Ayrı bir senkron varlığı (yeni entity_type, yeni tombstone,
  /// yeni çakışma kuralı, yeni pull dalı) bu bayi ölçeğinde taşınmayacak bir maliyettir.
  ///
  /// SIRA BAYİNİN TERCİHİDİR ve korunur (küme değil, DİZİ): bayi en çok sattığını başa alır.
  /// Çözümleme TEK yerdedir (`customer_repository.dart::favoriIdleriCoz`) ve bozuk/eski metinde
  /// çökmez, boş listeye düşer — sahadaki bir cihazda elle bozulmuş bir alan, müşteri ekranının
  /// tamamını açılmaz yapamaz.
  final String? favoriteProductIds;

  /// ÜRÜN TERCİHLERİ (kullanıcı isteği 2026-08-18) — JSON nesne: `{urunId: {cikarilan, eklenen}}`.
  ///
  /// "İşletmede her seferinde bunu sormak istemeyebilir": aynı müşteri her hafta "soğansız"
  /// diyor. Tercih burada durur ve o ürün o müşteriye eklenirken KENDİLİĞİNDEN uygulanır.
  ///
  /// [favoriteProductIds] ile AYNI gerekçeyle müşterinin bir ALANIDIR (ayrı senkron varlığı
  /// değil): tam olarak "bu müşterinin bir tercihi"dir ve iki cihaz farklı yazarsa çözüm LWW'nin
  /// kendisidir. Çözümleme TEK yerdedir (`data/urun_secenekleri.dart`) ve bozuk metinde çökmez.
  final String? productOptionsJson;

  /// MÜŞTERİYE ÖZEL BİRİM FİYAT (saha, 2026-11-05) — JSON nesne: `{urunId: kurus}`.
  ///
  /// [productOptionsJson] ile aynı gerekçeyle müşterinin bir ALANIDIR. Çözümleme TEK yerdedir
  /// (`data/musteri_fiyatlari.dart`). Fiyat sipariş anında satıra kopyalanır; bu alanın değişmesi
  /// eski siparişleri etkilemez.
  final String? productPricesJson;

  /// KARA LİSTE damgası (null = kara listede değil) — v12.
  ///
  /// `deletedAt` İLE KARIŞTIRILMAMALI, ikisi ayrı karardır: silinen müşteri listeden DÜŞER,
  /// kara listedeki müşteri listede KALIR ve rozetiyle görünür. Bayi ödemeyen müşteriyi gözden
  /// kaybetmek istemez — tam tersine görünsün ki borcunu takip etsin; kısıtlanan tek şey ona
  /// YENİ SİPARİŞ açmaktır.
  final String? blacklistedAt;
  final String updatedOccurredAt;
  final String? updatedDeviceId;
  final String? deletedAt;
  const Customer({
    required this.id,
    required this.name,
    required this.nameFolded,
    this.note,
    this.code,
    required this.balanceKurus,
    this.favoriteProductIds,
    this.productOptionsJson,
    this.productPricesJson,
    this.blacklistedAt,
    required this.updatedOccurredAt,
    this.updatedDeviceId,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['name_folded'] = Variable<String>(nameFolded);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<int>(code);
    }
    map['balance_kurus'] = Variable<int>(balanceKurus);
    if (!nullToAbsent || favoriteProductIds != null) {
      map['favorite_product_ids'] = Variable<String>(favoriteProductIds);
    }
    if (!nullToAbsent || productOptionsJson != null) {
      map['product_options_json'] = Variable<String>(productOptionsJson);
    }
    if (!nullToAbsent || productPricesJson != null) {
      map['product_prices_json'] = Variable<String>(productPricesJson);
    }
    if (!nullToAbsent || blacklistedAt != null) {
      map['blacklisted_at'] = Variable<String>(blacklistedAt);
    }
    map['updated_occurred_at'] = Variable<String>(updatedOccurredAt);
    if (!nullToAbsent || updatedDeviceId != null) {
      map['updated_device_id'] = Variable<String>(updatedDeviceId);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      name: Value(name),
      nameFolded: Value(nameFolded),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      balanceKurus: Value(balanceKurus),
      favoriteProductIds: favoriteProductIds == null && nullToAbsent
          ? const Value.absent()
          : Value(favoriteProductIds),
      productOptionsJson: productOptionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(productOptionsJson),
      productPricesJson: productPricesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(productPricesJson),
      blacklistedAt: blacklistedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(blacklistedAt),
      updatedOccurredAt: Value(updatedOccurredAt),
      updatedDeviceId: updatedDeviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedDeviceId),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Customer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Customer(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      nameFolded: serializer.fromJson<String>(json['nameFolded']),
      note: serializer.fromJson<String?>(json['note']),
      code: serializer.fromJson<int?>(json['code']),
      balanceKurus: serializer.fromJson<int>(json['balanceKurus']),
      favoriteProductIds: serializer.fromJson<String?>(
        json['favoriteProductIds'],
      ),
      productOptionsJson: serializer.fromJson<String?>(
        json['productOptionsJson'],
      ),
      productPricesJson: serializer.fromJson<String?>(
        json['productPricesJson'],
      ),
      blacklistedAt: serializer.fromJson<String?>(json['blacklistedAt']),
      updatedOccurredAt: serializer.fromJson<String>(json['updatedOccurredAt']),
      updatedDeviceId: serializer.fromJson<String?>(json['updatedDeviceId']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'nameFolded': serializer.toJson<String>(nameFolded),
      'note': serializer.toJson<String?>(note),
      'code': serializer.toJson<int?>(code),
      'balanceKurus': serializer.toJson<int>(balanceKurus),
      'favoriteProductIds': serializer.toJson<String?>(favoriteProductIds),
      'productOptionsJson': serializer.toJson<String?>(productOptionsJson),
      'productPricesJson': serializer.toJson<String?>(productPricesJson),
      'blacklistedAt': serializer.toJson<String?>(blacklistedAt),
      'updatedOccurredAt': serializer.toJson<String>(updatedOccurredAt),
      'updatedDeviceId': serializer.toJson<String?>(updatedDeviceId),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  Customer copyWith({
    String? id,
    String? name,
    String? nameFolded,
    Value<String?> note = const Value.absent(),
    Value<int?> code = const Value.absent(),
    int? balanceKurus,
    Value<String?> favoriteProductIds = const Value.absent(),
    Value<String?> productOptionsJson = const Value.absent(),
    Value<String?> productPricesJson = const Value.absent(),
    Value<String?> blacklistedAt = const Value.absent(),
    String? updatedOccurredAt,
    Value<String?> updatedDeviceId = const Value.absent(),
    Value<String?> deletedAt = const Value.absent(),
  }) => Customer(
    id: id ?? this.id,
    name: name ?? this.name,
    nameFolded: nameFolded ?? this.nameFolded,
    note: note.present ? note.value : this.note,
    code: code.present ? code.value : this.code,
    balanceKurus: balanceKurus ?? this.balanceKurus,
    favoriteProductIds: favoriteProductIds.present
        ? favoriteProductIds.value
        : this.favoriteProductIds,
    productOptionsJson: productOptionsJson.present
        ? productOptionsJson.value
        : this.productOptionsJson,
    productPricesJson: productPricesJson.present
        ? productPricesJson.value
        : this.productPricesJson,
    blacklistedAt: blacklistedAt.present
        ? blacklistedAt.value
        : this.blacklistedAt,
    updatedOccurredAt: updatedOccurredAt ?? this.updatedOccurredAt,
    updatedDeviceId: updatedDeviceId.present
        ? updatedDeviceId.value
        : this.updatedDeviceId,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Customer copyWithCompanion(CustomersCompanion data) {
    return Customer(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      nameFolded: data.nameFolded.present
          ? data.nameFolded.value
          : this.nameFolded,
      note: data.note.present ? data.note.value : this.note,
      code: data.code.present ? data.code.value : this.code,
      balanceKurus: data.balanceKurus.present
          ? data.balanceKurus.value
          : this.balanceKurus,
      favoriteProductIds: data.favoriteProductIds.present
          ? data.favoriteProductIds.value
          : this.favoriteProductIds,
      productOptionsJson: data.productOptionsJson.present
          ? data.productOptionsJson.value
          : this.productOptionsJson,
      productPricesJson: data.productPricesJson.present
          ? data.productPricesJson.value
          : this.productPricesJson,
      blacklistedAt: data.blacklistedAt.present
          ? data.blacklistedAt.value
          : this.blacklistedAt,
      updatedOccurredAt: data.updatedOccurredAt.present
          ? data.updatedOccurredAt.value
          : this.updatedOccurredAt,
      updatedDeviceId: data.updatedDeviceId.present
          ? data.updatedDeviceId.value
          : this.updatedDeviceId,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Customer(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nameFolded: $nameFolded, ')
          ..write('note: $note, ')
          ..write('code: $code, ')
          ..write('balanceKurus: $balanceKurus, ')
          ..write('favoriteProductIds: $favoriteProductIds, ')
          ..write('productOptionsJson: $productOptionsJson, ')
          ..write('productPricesJson: $productPricesJson, ')
          ..write('blacklistedAt: $blacklistedAt, ')
          ..write('updatedOccurredAt: $updatedOccurredAt, ')
          ..write('updatedDeviceId: $updatedDeviceId, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    nameFolded,
    note,
    code,
    balanceKurus,
    favoriteProductIds,
    productOptionsJson,
    productPricesJson,
    blacklistedAt,
    updatedOccurredAt,
    updatedDeviceId,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Customer &&
          other.id == this.id &&
          other.name == this.name &&
          other.nameFolded == this.nameFolded &&
          other.note == this.note &&
          other.code == this.code &&
          other.balanceKurus == this.balanceKurus &&
          other.favoriteProductIds == this.favoriteProductIds &&
          other.productOptionsJson == this.productOptionsJson &&
          other.productPricesJson == this.productPricesJson &&
          other.blacklistedAt == this.blacklistedAt &&
          other.updatedOccurredAt == this.updatedOccurredAt &&
          other.updatedDeviceId == this.updatedDeviceId &&
          other.deletedAt == this.deletedAt);
}

class CustomersCompanion extends UpdateCompanion<Customer> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> nameFolded;
  final Value<String?> note;
  final Value<int?> code;
  final Value<int> balanceKurus;
  final Value<String?> favoriteProductIds;
  final Value<String?> productOptionsJson;
  final Value<String?> productPricesJson;
  final Value<String?> blacklistedAt;
  final Value<String> updatedOccurredAt;
  final Value<String?> updatedDeviceId;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.nameFolded = const Value.absent(),
    this.note = const Value.absent(),
    this.code = const Value.absent(),
    this.balanceKurus = const Value.absent(),
    this.favoriteProductIds = const Value.absent(),
    this.productOptionsJson = const Value.absent(),
    this.productPricesJson = const Value.absent(),
    this.blacklistedAt = const Value.absent(),
    this.updatedOccurredAt = const Value.absent(),
    this.updatedDeviceId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomersCompanion.insert({
    required String id,
    required String name,
    this.nameFolded = const Value.absent(),
    this.note = const Value.absent(),
    this.code = const Value.absent(),
    this.balanceKurus = const Value.absent(),
    this.favoriteProductIds = const Value.absent(),
    this.productOptionsJson = const Value.absent(),
    this.productPricesJson = const Value.absent(),
    this.blacklistedAt = const Value.absent(),
    required String updatedOccurredAt,
    this.updatedDeviceId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       updatedOccurredAt = Value(updatedOccurredAt);
  static Insertable<Customer> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? nameFolded,
    Expression<String>? note,
    Expression<int>? code,
    Expression<int>? balanceKurus,
    Expression<String>? favoriteProductIds,
    Expression<String>? productOptionsJson,
    Expression<String>? productPricesJson,
    Expression<String>? blacklistedAt,
    Expression<String>? updatedOccurredAt,
    Expression<String>? updatedDeviceId,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (nameFolded != null) 'name_folded': nameFolded,
      if (note != null) 'note': note,
      if (code != null) 'code': code,
      if (balanceKurus != null) 'balance_kurus': balanceKurus,
      if (favoriteProductIds != null)
        'favorite_product_ids': favoriteProductIds,
      if (productOptionsJson != null)
        'product_options_json': productOptionsJson,
      if (productPricesJson != null) 'product_prices_json': productPricesJson,
      if (blacklistedAt != null) 'blacklisted_at': blacklistedAt,
      if (updatedOccurredAt != null) 'updated_occurred_at': updatedOccurredAt,
      if (updatedDeviceId != null) 'updated_device_id': updatedDeviceId,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? nameFolded,
    Value<String?>? note,
    Value<int?>? code,
    Value<int>? balanceKurus,
    Value<String?>? favoriteProductIds,
    Value<String?>? productOptionsJson,
    Value<String?>? productPricesJson,
    Value<String?>? blacklistedAt,
    Value<String>? updatedOccurredAt,
    Value<String?>? updatedDeviceId,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return CustomersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      nameFolded: nameFolded ?? this.nameFolded,
      note: note ?? this.note,
      code: code ?? this.code,
      balanceKurus: balanceKurus ?? this.balanceKurus,
      favoriteProductIds: favoriteProductIds ?? this.favoriteProductIds,
      productOptionsJson: productOptionsJson ?? this.productOptionsJson,
      productPricesJson: productPricesJson ?? this.productPricesJson,
      blacklistedAt: blacklistedAt ?? this.blacklistedAt,
      updatedOccurredAt: updatedOccurredAt ?? this.updatedOccurredAt,
      updatedDeviceId: updatedDeviceId ?? this.updatedDeviceId,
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
    if (nameFolded.present) {
      map['name_folded'] = Variable<String>(nameFolded.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (balanceKurus.present) {
      map['balance_kurus'] = Variable<int>(balanceKurus.value);
    }
    if (favoriteProductIds.present) {
      map['favorite_product_ids'] = Variable<String>(favoriteProductIds.value);
    }
    if (productOptionsJson.present) {
      map['product_options_json'] = Variable<String>(productOptionsJson.value);
    }
    if (productPricesJson.present) {
      map['product_prices_json'] = Variable<String>(productPricesJson.value);
    }
    if (blacklistedAt.present) {
      map['blacklisted_at'] = Variable<String>(blacklistedAt.value);
    }
    if (updatedOccurredAt.present) {
      map['updated_occurred_at'] = Variable<String>(updatedOccurredAt.value);
    }
    if (updatedDeviceId.present) {
      map['updated_device_id'] = Variable<String>(updatedDeviceId.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nameFolded: $nameFolded, ')
          ..write('note: $note, ')
          ..write('code: $code, ')
          ..write('balanceKurus: $balanceKurus, ')
          ..write('favoriteProductIds: $favoriteProductIds, ')
          ..write('productOptionsJson: $productOptionsJson, ')
          ..write('productPricesJson: $productPricesJson, ')
          ..write('blacklistedAt: $blacklistedAt, ')
          ..write('updatedOccurredAt: $updatedOccurredAt, ')
          ..write('updatedDeviceId: $updatedDeviceId, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomerPhonesTable extends CustomerPhones
    with TableInfo<$CustomerPhonesTable, CustomerPhone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomerPhonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneE164Meta = const VerificationMeta(
    'phoneE164',
  );
  @override
  late final GeneratedColumn<String> phoneE164 = GeneratedColumn<String>(
    'phone_e164',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneLast10Meta = const VerificationMeta(
    'phoneLast10',
  );
  @override
  late final GeneratedColumn<String> phoneLast10 = GeneratedColumn<String>(
    'phone_last10',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPrimaryMeta = const VerificationMeta(
    'isPrimary',
  );
  @override
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
    'is_primary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_primary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedOccurredAtMeta = const VerificationMeta(
    'updatedOccurredAt',
  );
  @override
  late final GeneratedColumn<String> updatedOccurredAt =
      GeneratedColumn<String>(
        'updated_occurred_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _updatedDeviceIdMeta = const VerificationMeta(
    'updatedDeviceId',
  );
  @override
  late final GeneratedColumn<String> updatedDeviceId = GeneratedColumn<String>(
    'updated_device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    customerId,
    phoneE164,
    phoneLast10,
    label,
    isPrimary,
    updatedOccurredAt,
    updatedDeviceId,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customer_phones';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomerPhone> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('phone_e164')) {
      context.handle(
        _phoneE164Meta,
        phoneE164.isAcceptableOrUnknown(data['phone_e164']!, _phoneE164Meta),
      );
    } else if (isInserting) {
      context.missing(_phoneE164Meta);
    }
    if (data.containsKey('phone_last10')) {
      context.handle(
        _phoneLast10Meta,
        phoneLast10.isAcceptableOrUnknown(
          data['phone_last10']!,
          _phoneLast10Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_phoneLast10Meta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('is_primary')) {
      context.handle(
        _isPrimaryMeta,
        isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta),
      );
    }
    if (data.containsKey('updated_occurred_at')) {
      context.handle(
        _updatedOccurredAtMeta,
        updatedOccurredAt.isAcceptableOrUnknown(
          data['updated_occurred_at']!,
          _updatedOccurredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedOccurredAtMeta);
    }
    if (data.containsKey('updated_device_id')) {
      context.handle(
        _updatedDeviceIdMeta,
        updatedDeviceId.isAcceptableOrUnknown(
          data['updated_device_id']!,
          _updatedDeviceIdMeta,
        ),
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
  CustomerPhone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerPhone(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      phoneE164: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_e164'],
      )!,
      phoneLast10: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_last10'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      isPrimary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_primary'],
      )!,
      updatedOccurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_occurred_at'],
      )!,
      updatedDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_device_id'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $CustomerPhonesTable createAlias(String alias) {
    return $CustomerPhonesTable(attachedDatabase, alias);
  }
}

class CustomerPhone extends DataClass implements Insertable<CustomerPhone> {
  final String id;
  final String customerId;
  final String phoneE164;
  final String phoneLast10;
  final String? label;
  final bool isPrimary;
  final String updatedOccurredAt;
  final String? updatedDeviceId;
  final String? deletedAt;
  const CustomerPhone({
    required this.id,
    required this.customerId,
    required this.phoneE164,
    required this.phoneLast10,
    this.label,
    required this.isPrimary,
    required this.updatedOccurredAt,
    this.updatedDeviceId,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['customer_id'] = Variable<String>(customerId);
    map['phone_e164'] = Variable<String>(phoneE164);
    map['phone_last10'] = Variable<String>(phoneLast10);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    map['is_primary'] = Variable<bool>(isPrimary);
    map['updated_occurred_at'] = Variable<String>(updatedOccurredAt);
    if (!nullToAbsent || updatedDeviceId != null) {
      map['updated_device_id'] = Variable<String>(updatedDeviceId);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  CustomerPhonesCompanion toCompanion(bool nullToAbsent) {
    return CustomerPhonesCompanion(
      id: Value(id),
      customerId: Value(customerId),
      phoneE164: Value(phoneE164),
      phoneLast10: Value(phoneLast10),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      isPrimary: Value(isPrimary),
      updatedOccurredAt: Value(updatedOccurredAt),
      updatedDeviceId: updatedDeviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedDeviceId),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory CustomerPhone.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerPhone(
      id: serializer.fromJson<String>(json['id']),
      customerId: serializer.fromJson<String>(json['customerId']),
      phoneE164: serializer.fromJson<String>(json['phoneE164']),
      phoneLast10: serializer.fromJson<String>(json['phoneLast10']),
      label: serializer.fromJson<String?>(json['label']),
      isPrimary: serializer.fromJson<bool>(json['isPrimary']),
      updatedOccurredAt: serializer.fromJson<String>(json['updatedOccurredAt']),
      updatedDeviceId: serializer.fromJson<String?>(json['updatedDeviceId']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'customerId': serializer.toJson<String>(customerId),
      'phoneE164': serializer.toJson<String>(phoneE164),
      'phoneLast10': serializer.toJson<String>(phoneLast10),
      'label': serializer.toJson<String?>(label),
      'isPrimary': serializer.toJson<bool>(isPrimary),
      'updatedOccurredAt': serializer.toJson<String>(updatedOccurredAt),
      'updatedDeviceId': serializer.toJson<String?>(updatedDeviceId),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  CustomerPhone copyWith({
    String? id,
    String? customerId,
    String? phoneE164,
    String? phoneLast10,
    Value<String?> label = const Value.absent(),
    bool? isPrimary,
    String? updatedOccurredAt,
    Value<String?> updatedDeviceId = const Value.absent(),
    Value<String?> deletedAt = const Value.absent(),
  }) => CustomerPhone(
    id: id ?? this.id,
    customerId: customerId ?? this.customerId,
    phoneE164: phoneE164 ?? this.phoneE164,
    phoneLast10: phoneLast10 ?? this.phoneLast10,
    label: label.present ? label.value : this.label,
    isPrimary: isPrimary ?? this.isPrimary,
    updatedOccurredAt: updatedOccurredAt ?? this.updatedOccurredAt,
    updatedDeviceId: updatedDeviceId.present
        ? updatedDeviceId.value
        : this.updatedDeviceId,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  CustomerPhone copyWithCompanion(CustomerPhonesCompanion data) {
    return CustomerPhone(
      id: data.id.present ? data.id.value : this.id,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      phoneE164: data.phoneE164.present ? data.phoneE164.value : this.phoneE164,
      phoneLast10: data.phoneLast10.present
          ? data.phoneLast10.value
          : this.phoneLast10,
      label: data.label.present ? data.label.value : this.label,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      updatedOccurredAt: data.updatedOccurredAt.present
          ? data.updatedOccurredAt.value
          : this.updatedOccurredAt,
      updatedDeviceId: data.updatedDeviceId.present
          ? data.updatedDeviceId.value
          : this.updatedDeviceId,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerPhone(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('phoneE164: $phoneE164, ')
          ..write('phoneLast10: $phoneLast10, ')
          ..write('label: $label, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('updatedOccurredAt: $updatedOccurredAt, ')
          ..write('updatedDeviceId: $updatedDeviceId, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    customerId,
    phoneE164,
    phoneLast10,
    label,
    isPrimary,
    updatedOccurredAt,
    updatedDeviceId,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerPhone &&
          other.id == this.id &&
          other.customerId == this.customerId &&
          other.phoneE164 == this.phoneE164 &&
          other.phoneLast10 == this.phoneLast10 &&
          other.label == this.label &&
          other.isPrimary == this.isPrimary &&
          other.updatedOccurredAt == this.updatedOccurredAt &&
          other.updatedDeviceId == this.updatedDeviceId &&
          other.deletedAt == this.deletedAt);
}

class CustomerPhonesCompanion extends UpdateCompanion<CustomerPhone> {
  final Value<String> id;
  final Value<String> customerId;
  final Value<String> phoneE164;
  final Value<String> phoneLast10;
  final Value<String?> label;
  final Value<bool> isPrimary;
  final Value<String> updatedOccurredAt;
  final Value<String?> updatedDeviceId;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const CustomerPhonesCompanion({
    this.id = const Value.absent(),
    this.customerId = const Value.absent(),
    this.phoneE164 = const Value.absent(),
    this.phoneLast10 = const Value.absent(),
    this.label = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.updatedOccurredAt = const Value.absent(),
    this.updatedDeviceId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomerPhonesCompanion.insert({
    required String id,
    required String customerId,
    required String phoneE164,
    required String phoneLast10,
    this.label = const Value.absent(),
    this.isPrimary = const Value.absent(),
    required String updatedOccurredAt,
    this.updatedDeviceId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       customerId = Value(customerId),
       phoneE164 = Value(phoneE164),
       phoneLast10 = Value(phoneLast10),
       updatedOccurredAt = Value(updatedOccurredAt);
  static Insertable<CustomerPhone> custom({
    Expression<String>? id,
    Expression<String>? customerId,
    Expression<String>? phoneE164,
    Expression<String>? phoneLast10,
    Expression<String>? label,
    Expression<bool>? isPrimary,
    Expression<String>? updatedOccurredAt,
    Expression<String>? updatedDeviceId,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerId != null) 'customer_id': customerId,
      if (phoneE164 != null) 'phone_e164': phoneE164,
      if (phoneLast10 != null) 'phone_last10': phoneLast10,
      if (label != null) 'label': label,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (updatedOccurredAt != null) 'updated_occurred_at': updatedOccurredAt,
      if (updatedDeviceId != null) 'updated_device_id': updatedDeviceId,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomerPhonesCompanion copyWith({
    Value<String>? id,
    Value<String>? customerId,
    Value<String>? phoneE164,
    Value<String>? phoneLast10,
    Value<String?>? label,
    Value<bool>? isPrimary,
    Value<String>? updatedOccurredAt,
    Value<String?>? updatedDeviceId,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return CustomerPhonesCompanion(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      phoneE164: phoneE164 ?? this.phoneE164,
      phoneLast10: phoneLast10 ?? this.phoneLast10,
      label: label ?? this.label,
      isPrimary: isPrimary ?? this.isPrimary,
      updatedOccurredAt: updatedOccurredAt ?? this.updatedOccurredAt,
      updatedDeviceId: updatedDeviceId ?? this.updatedDeviceId,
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
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (phoneE164.present) {
      map['phone_e164'] = Variable<String>(phoneE164.value);
    }
    if (phoneLast10.present) {
      map['phone_last10'] = Variable<String>(phoneLast10.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (updatedOccurredAt.present) {
      map['updated_occurred_at'] = Variable<String>(updatedOccurredAt.value);
    }
    if (updatedDeviceId.present) {
      map['updated_device_id'] = Variable<String>(updatedDeviceId.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomerPhonesCompanion(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('phoneE164: $phoneE164, ')
          ..write('phoneLast10: $phoneLast10, ')
          ..write('label: $label, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('updatedOccurredAt: $updatedOccurredAt, ')
          ..write('updatedDeviceId: $updatedDeviceId, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomerAddressesTable extends CustomerAddresses
    with TableInfo<$CustomerAddressesTable, CustomerAddressesData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomerAddressesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressTextMeta = const VerificationMeta(
    'addressText',
  );
  @override
  late final GeneratedColumn<String> addressText = GeneratedColumn<String>(
    'address_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  @override
  late final GeneratedColumn<String> region = GeneratedColumn<String>(
    'region',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPrimaryMeta = const VerificationMeta(
    'isPrimary',
  );
  @override
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
    'is_primary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_primary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedOccurredAtMeta = const VerificationMeta(
    'updatedOccurredAt',
  );
  @override
  late final GeneratedColumn<String> updatedOccurredAt =
      GeneratedColumn<String>(
        'updated_occurred_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _updatedDeviceIdMeta = const VerificationMeta(
    'updatedDeviceId',
  );
  @override
  late final GeneratedColumn<String> updatedDeviceId = GeneratedColumn<String>(
    'updated_device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    customerId,
    label,
    addressText,
    region,
    lat,
    lng,
    isPrimary,
    updatedOccurredAt,
    updatedDeviceId,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customer_addresses';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomerAddressesData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('address_text')) {
      context.handle(
        _addressTextMeta,
        addressText.isAcceptableOrUnknown(
          data['address_text']!,
          _addressTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_addressTextMeta);
    }
    if (data.containsKey('region')) {
      context.handle(
        _regionMeta,
        region.isAcceptableOrUnknown(data['region']!, _regionMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    }
    if (data.containsKey('is_primary')) {
      context.handle(
        _isPrimaryMeta,
        isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta),
      );
    }
    if (data.containsKey('updated_occurred_at')) {
      context.handle(
        _updatedOccurredAtMeta,
        updatedOccurredAt.isAcceptableOrUnknown(
          data['updated_occurred_at']!,
          _updatedOccurredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedOccurredAtMeta);
    }
    if (data.containsKey('updated_device_id')) {
      context.handle(
        _updatedDeviceIdMeta,
        updatedDeviceId.isAcceptableOrUnknown(
          data['updated_device_id']!,
          _updatedDeviceIdMeta,
        ),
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
  CustomerAddressesData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerAddressesData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      addressText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address_text'],
      )!,
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region'],
      ),
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      ),
      isPrimary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_primary'],
      )!,
      updatedOccurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_occurred_at'],
      )!,
      updatedDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_device_id'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $CustomerAddressesTable createAlias(String alias) {
    return $CustomerAddressesTable(attachedDatabase, alias);
  }
}

class CustomerAddressesData extends DataClass
    implements Insertable<CustomerAddressesData> {
  final String id;
  final String customerId;
  final String? label;
  final String addressText;

  /// Bölge/semt (tasarım: "Bölge" — Kepez/Muratpaşa/Lara). Adres satırının yanında gösterilir.
  final String? region;
  final double? lat;
  final double? lng;
  final bool isPrimary;
  final String updatedOccurredAt;
  final String? updatedDeviceId;
  final String? deletedAt;
  const CustomerAddressesData({
    required this.id,
    required this.customerId,
    this.label,
    required this.addressText,
    this.region,
    this.lat,
    this.lng,
    required this.isPrimary,
    required this.updatedOccurredAt,
    this.updatedDeviceId,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['customer_id'] = Variable<String>(customerId);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    map['address_text'] = Variable<String>(addressText);
    if (!nullToAbsent || region != null) {
      map['region'] = Variable<String>(region);
    }
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    map['is_primary'] = Variable<bool>(isPrimary);
    map['updated_occurred_at'] = Variable<String>(updatedOccurredAt);
    if (!nullToAbsent || updatedDeviceId != null) {
      map['updated_device_id'] = Variable<String>(updatedDeviceId);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  CustomerAddressesCompanion toCompanion(bool nullToAbsent) {
    return CustomerAddressesCompanion(
      id: Value(id),
      customerId: Value(customerId),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      addressText: Value(addressText),
      region: region == null && nullToAbsent
          ? const Value.absent()
          : Value(region),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
      isPrimary: Value(isPrimary),
      updatedOccurredAt: Value(updatedOccurredAt),
      updatedDeviceId: updatedDeviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedDeviceId),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory CustomerAddressesData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerAddressesData(
      id: serializer.fromJson<String>(json['id']),
      customerId: serializer.fromJson<String>(json['customerId']),
      label: serializer.fromJson<String?>(json['label']),
      addressText: serializer.fromJson<String>(json['addressText']),
      region: serializer.fromJson<String?>(json['region']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
      isPrimary: serializer.fromJson<bool>(json['isPrimary']),
      updatedOccurredAt: serializer.fromJson<String>(json['updatedOccurredAt']),
      updatedDeviceId: serializer.fromJson<String?>(json['updatedDeviceId']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'customerId': serializer.toJson<String>(customerId),
      'label': serializer.toJson<String?>(label),
      'addressText': serializer.toJson<String>(addressText),
      'region': serializer.toJson<String?>(region),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
      'isPrimary': serializer.toJson<bool>(isPrimary),
      'updatedOccurredAt': serializer.toJson<String>(updatedOccurredAt),
      'updatedDeviceId': serializer.toJson<String?>(updatedDeviceId),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  CustomerAddressesData copyWith({
    String? id,
    String? customerId,
    Value<String?> label = const Value.absent(),
    String? addressText,
    Value<String?> region = const Value.absent(),
    Value<double?> lat = const Value.absent(),
    Value<double?> lng = const Value.absent(),
    bool? isPrimary,
    String? updatedOccurredAt,
    Value<String?> updatedDeviceId = const Value.absent(),
    Value<String?> deletedAt = const Value.absent(),
  }) => CustomerAddressesData(
    id: id ?? this.id,
    customerId: customerId ?? this.customerId,
    label: label.present ? label.value : this.label,
    addressText: addressText ?? this.addressText,
    region: region.present ? region.value : this.region,
    lat: lat.present ? lat.value : this.lat,
    lng: lng.present ? lng.value : this.lng,
    isPrimary: isPrimary ?? this.isPrimary,
    updatedOccurredAt: updatedOccurredAt ?? this.updatedOccurredAt,
    updatedDeviceId: updatedDeviceId.present
        ? updatedDeviceId.value
        : this.updatedDeviceId,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  CustomerAddressesData copyWithCompanion(CustomerAddressesCompanion data) {
    return CustomerAddressesData(
      id: data.id.present ? data.id.value : this.id,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      label: data.label.present ? data.label.value : this.label,
      addressText: data.addressText.present
          ? data.addressText.value
          : this.addressText,
      region: data.region.present ? data.region.value : this.region,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      updatedOccurredAt: data.updatedOccurredAt.present
          ? data.updatedOccurredAt.value
          : this.updatedOccurredAt,
      updatedDeviceId: data.updatedDeviceId.present
          ? data.updatedDeviceId.value
          : this.updatedDeviceId,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerAddressesData(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('label: $label, ')
          ..write('addressText: $addressText, ')
          ..write('region: $region, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('updatedOccurredAt: $updatedOccurredAt, ')
          ..write('updatedDeviceId: $updatedDeviceId, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    customerId,
    label,
    addressText,
    region,
    lat,
    lng,
    isPrimary,
    updatedOccurredAt,
    updatedDeviceId,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerAddressesData &&
          other.id == this.id &&
          other.customerId == this.customerId &&
          other.label == this.label &&
          other.addressText == this.addressText &&
          other.region == this.region &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.isPrimary == this.isPrimary &&
          other.updatedOccurredAt == this.updatedOccurredAt &&
          other.updatedDeviceId == this.updatedDeviceId &&
          other.deletedAt == this.deletedAt);
}

class CustomerAddressesCompanion
    extends UpdateCompanion<CustomerAddressesData> {
  final Value<String> id;
  final Value<String> customerId;
  final Value<String?> label;
  final Value<String> addressText;
  final Value<String?> region;
  final Value<double?> lat;
  final Value<double?> lng;
  final Value<bool> isPrimary;
  final Value<String> updatedOccurredAt;
  final Value<String?> updatedDeviceId;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const CustomerAddressesCompanion({
    this.id = const Value.absent(),
    this.customerId = const Value.absent(),
    this.label = const Value.absent(),
    this.addressText = const Value.absent(),
    this.region = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.updatedOccurredAt = const Value.absent(),
    this.updatedDeviceId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomerAddressesCompanion.insert({
    required String id,
    required String customerId,
    this.label = const Value.absent(),
    required String addressText,
    this.region = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.isPrimary = const Value.absent(),
    required String updatedOccurredAt,
    this.updatedDeviceId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       customerId = Value(customerId),
       addressText = Value(addressText),
       updatedOccurredAt = Value(updatedOccurredAt);
  static Insertable<CustomerAddressesData> custom({
    Expression<String>? id,
    Expression<String>? customerId,
    Expression<String>? label,
    Expression<String>? addressText,
    Expression<String>? region,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<bool>? isPrimary,
    Expression<String>? updatedOccurredAt,
    Expression<String>? updatedDeviceId,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerId != null) 'customer_id': customerId,
      if (label != null) 'label': label,
      if (addressText != null) 'address_text': addressText,
      if (region != null) 'region': region,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (updatedOccurredAt != null) 'updated_occurred_at': updatedOccurredAt,
      if (updatedDeviceId != null) 'updated_device_id': updatedDeviceId,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomerAddressesCompanion copyWith({
    Value<String>? id,
    Value<String>? customerId,
    Value<String?>? label,
    Value<String>? addressText,
    Value<String?>? region,
    Value<double?>? lat,
    Value<double?>? lng,
    Value<bool>? isPrimary,
    Value<String>? updatedOccurredAt,
    Value<String?>? updatedDeviceId,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return CustomerAddressesCompanion(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      label: label ?? this.label,
      addressText: addressText ?? this.addressText,
      region: region ?? this.region,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      isPrimary: isPrimary ?? this.isPrimary,
      updatedOccurredAt: updatedOccurredAt ?? this.updatedOccurredAt,
      updatedDeviceId: updatedDeviceId ?? this.updatedDeviceId,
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
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (addressText.present) {
      map['address_text'] = Variable<String>(addressText.value);
    }
    if (region.present) {
      map['region'] = Variable<String>(region.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (updatedOccurredAt.present) {
      map['updated_occurred_at'] = Variable<String>(updatedOccurredAt.value);
    }
    if (updatedDeviceId.present) {
      map['updated_device_id'] = Variable<String>(updatedDeviceId.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomerAddressesCompanion(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('label: $label, ')
          ..write('addressText: $addressText, ')
          ..write('region: $region, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('updatedOccurredAt: $updatedOccurredAt, ')
          ..write('updatedDeviceId: $updatedDeviceId, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductsTable extends Products with TableInfo<$ProductsTable, Product> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _unitPriceKurusMeta = const VerificationMeta(
    'unitPriceKurus',
  );
  @override
  late final GeneratedColumn<int> unitPriceKurus = GeneratedColumn<int>(
    'unit_price_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('adet'),
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageLocalPathMeta = const VerificationMeta(
    'imageLocalPath',
  );
  @override
  late final GeneratedColumn<String> imageLocalPath = GeneratedColumn<String>(
    'image_local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _optionsJsonMeta = const VerificationMeta(
    'optionsJson',
  );
  @override
  late final GeneratedColumn<String> optionsJson = GeneratedColumn<String>(
    'options_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedOccurredAtMeta = const VerificationMeta(
    'updatedOccurredAt',
  );
  @override
  late final GeneratedColumn<String> updatedOccurredAt =
      GeneratedColumn<String>(
        'updated_occurred_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _updatedDeviceIdMeta = const VerificationMeta(
    'updatedDeviceId',
  );
  @override
  late final GeneratedColumn<String> updatedDeviceId = GeneratedColumn<String>(
    'updated_device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    unitPriceKurus,
    unit,
    barcode,
    imageUrl,
    imageLocalPath,
    optionsJson,
    category,
    isActive,
    updatedOccurredAt,
    updatedDeviceId,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(
    Insertable<Product> instance, {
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
    if (data.containsKey('unit_price_kurus')) {
      context.handle(
        _unitPriceKurusMeta,
        unitPriceKurus.isAcceptableOrUnknown(
          data['unit_price_kurus']!,
          _unitPriceKurusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unitPriceKurusMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('image_local_path')) {
      context.handle(
        _imageLocalPathMeta,
        imageLocalPath.isAcceptableOrUnknown(
          data['image_local_path']!,
          _imageLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('options_json')) {
      context.handle(
        _optionsJsonMeta,
        optionsJson.isAcceptableOrUnknown(
          data['options_json']!,
          _optionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('updated_occurred_at')) {
      context.handle(
        _updatedOccurredAtMeta,
        updatedOccurredAt.isAcceptableOrUnknown(
          data['updated_occurred_at']!,
          _updatedOccurredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedOccurredAtMeta);
    }
    if (data.containsKey('updated_device_id')) {
      context.handle(
        _updatedDeviceIdMeta,
        updatedDeviceId.isAcceptableOrUnknown(
          data['updated_device_id']!,
          _updatedDeviceIdMeta,
        ),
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
  Product map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Product(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      unitPriceKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_price_kurus'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      imageLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_local_path'],
      ),
      optionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options_json'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      updatedOccurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_occurred_at'],
      )!,
      updatedDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_device_id'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }
}

class Product extends DataClass implements Insertable<Product> {
  final String id;
  final String name;
  final int unitPriceKurus;
  final String unit;

  /// Barkod (tasarım: POS'ta okutarak ekleme). TEKİL DEĞİL — çevrimdışı iki cihaz aynı barkodu
  /// girerse kayıt reddedilip kaybolurdu; UI uyarır, veri kabul edilir (sunucuda da aynı çizgi).
  final String? barcode;

  /// Sunucudan gelen görsel İŞARETÇİSİ (blob değil). Yükleme boru hattı (nesne deposu) AÇIK iş.
  final String? imageUrl;

  /// YALNIZ CİHAZ-YEREL: kullanıcının bu cihazda seçtiği görselin dosya yolu. Senkronlanmaz
  /// (sunucu payload'ında karşılığı yok) — imageUrl gelene kadar POS karosunu doldurur.
  final String? imageLocalPath;

  /// SEÇENEK LİSTESİ (kullanıcı isteği 2026-08-18) — JSON dizi: `[{ad, varsayilan, ekKurus}]`.
  ///
  /// Ürünün İÇİNDEKİLERİ + eklenebilir ekstralar. "Dürümde soğan var mı?" sorusunun cevabı
  /// burada durur ve sipariş alan kişi tek dokunuşla çıkarır. null = ürünün seçeneği yok — su
  /// bayisi gibi işletmelerde ürünlerin çoğu böyledir ve hiçbir ekranda ek gürültü doğurmaz.
  ///
  /// Gerekçe ve biçim `data/urun_secenekleri.dart` başlığında.
  final String? optionsJson;

  /// KATEGORİ (dilim 8, 2026-12-15): `su|tup|icecek|gida|temizlik|ekipman` — liste
  /// `data/urun_kategorileri.dart`. null = kategorisiz (eski ürün); uydurulmaz, "Gıda"ya sürülmez.
  final String? category;
  final bool isActive;
  final String updatedOccurredAt;
  final String? updatedDeviceId;
  final String? deletedAt;
  const Product({
    required this.id,
    required this.name,
    required this.unitPriceKurus,
    required this.unit,
    this.barcode,
    this.imageUrl,
    this.imageLocalPath,
    this.optionsJson,
    this.category,
    required this.isActive,
    required this.updatedOccurredAt,
    this.updatedDeviceId,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['unit_price_kurus'] = Variable<int>(unitPriceKurus);
    map['unit'] = Variable<String>(unit);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || imageLocalPath != null) {
      map['image_local_path'] = Variable<String>(imageLocalPath);
    }
    if (!nullToAbsent || optionsJson != null) {
      map['options_json'] = Variable<String>(optionsJson);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['updated_occurred_at'] = Variable<String>(updatedOccurredAt);
    if (!nullToAbsent || updatedDeviceId != null) {
      map['updated_device_id'] = Variable<String>(updatedDeviceId);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      name: Value(name),
      unitPriceKurus: Value(unitPriceKurus),
      unit: Value(unit),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      imageLocalPath: imageLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(imageLocalPath),
      optionsJson: optionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(optionsJson),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      isActive: Value(isActive),
      updatedOccurredAt: Value(updatedOccurredAt),
      updatedDeviceId: updatedDeviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedDeviceId),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Product.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Product(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      unitPriceKurus: serializer.fromJson<int>(json['unitPriceKurus']),
      unit: serializer.fromJson<String>(json['unit']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      imageLocalPath: serializer.fromJson<String?>(json['imageLocalPath']),
      optionsJson: serializer.fromJson<String?>(json['optionsJson']),
      category: serializer.fromJson<String?>(json['category']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      updatedOccurredAt: serializer.fromJson<String>(json['updatedOccurredAt']),
      updatedDeviceId: serializer.fromJson<String?>(json['updatedDeviceId']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'unitPriceKurus': serializer.toJson<int>(unitPriceKurus),
      'unit': serializer.toJson<String>(unit),
      'barcode': serializer.toJson<String?>(barcode),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'imageLocalPath': serializer.toJson<String?>(imageLocalPath),
      'optionsJson': serializer.toJson<String?>(optionsJson),
      'category': serializer.toJson<String?>(category),
      'isActive': serializer.toJson<bool>(isActive),
      'updatedOccurredAt': serializer.toJson<String>(updatedOccurredAt),
      'updatedDeviceId': serializer.toJson<String?>(updatedDeviceId),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  Product copyWith({
    String? id,
    String? name,
    int? unitPriceKurus,
    String? unit,
    Value<String?> barcode = const Value.absent(),
    Value<String?> imageUrl = const Value.absent(),
    Value<String?> imageLocalPath = const Value.absent(),
    Value<String?> optionsJson = const Value.absent(),
    Value<String?> category = const Value.absent(),
    bool? isActive,
    String? updatedOccurredAt,
    Value<String?> updatedDeviceId = const Value.absent(),
    Value<String?> deletedAt = const Value.absent(),
  }) => Product(
    id: id ?? this.id,
    name: name ?? this.name,
    unitPriceKurus: unitPriceKurus ?? this.unitPriceKurus,
    unit: unit ?? this.unit,
    barcode: barcode.present ? barcode.value : this.barcode,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    imageLocalPath: imageLocalPath.present
        ? imageLocalPath.value
        : this.imageLocalPath,
    optionsJson: optionsJson.present ? optionsJson.value : this.optionsJson,
    category: category.present ? category.value : this.category,
    isActive: isActive ?? this.isActive,
    updatedOccurredAt: updatedOccurredAt ?? this.updatedOccurredAt,
    updatedDeviceId: updatedDeviceId.present
        ? updatedDeviceId.value
        : this.updatedDeviceId,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Product copyWithCompanion(ProductsCompanion data) {
    return Product(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      unitPriceKurus: data.unitPriceKurus.present
          ? data.unitPriceKurus.value
          : this.unitPriceKurus,
      unit: data.unit.present ? data.unit.value : this.unit,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      imageLocalPath: data.imageLocalPath.present
          ? data.imageLocalPath.value
          : this.imageLocalPath,
      optionsJson: data.optionsJson.present
          ? data.optionsJson.value
          : this.optionsJson,
      category: data.category.present ? data.category.value : this.category,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      updatedOccurredAt: data.updatedOccurredAt.present
          ? data.updatedOccurredAt.value
          : this.updatedOccurredAt,
      updatedDeviceId: data.updatedDeviceId.present
          ? data.updatedDeviceId.value
          : this.updatedDeviceId,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Product(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('unitPriceKurus: $unitPriceKurus, ')
          ..write('unit: $unit, ')
          ..write('barcode: $barcode, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('imageLocalPath: $imageLocalPath, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('category: $category, ')
          ..write('isActive: $isActive, ')
          ..write('updatedOccurredAt: $updatedOccurredAt, ')
          ..write('updatedDeviceId: $updatedDeviceId, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    unitPriceKurus,
    unit,
    barcode,
    imageUrl,
    imageLocalPath,
    optionsJson,
    category,
    isActive,
    updatedOccurredAt,
    updatedDeviceId,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == this.id &&
          other.name == this.name &&
          other.unitPriceKurus == this.unitPriceKurus &&
          other.unit == this.unit &&
          other.barcode == this.barcode &&
          other.imageUrl == this.imageUrl &&
          other.imageLocalPath == this.imageLocalPath &&
          other.optionsJson == this.optionsJson &&
          other.category == this.category &&
          other.isActive == this.isActive &&
          other.updatedOccurredAt == this.updatedOccurredAt &&
          other.updatedDeviceId == this.updatedDeviceId &&
          other.deletedAt == this.deletedAt);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> unitPriceKurus;
  final Value<String> unit;
  final Value<String?> barcode;
  final Value<String?> imageUrl;
  final Value<String?> imageLocalPath;
  final Value<String?> optionsJson;
  final Value<String?> category;
  final Value<bool> isActive;
  final Value<String> updatedOccurredAt;
  final Value<String?> updatedDeviceId;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.unitPriceKurus = const Value.absent(),
    this.unit = const Value.absent(),
    this.barcode = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.imageLocalPath = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.category = const Value.absent(),
    this.isActive = const Value.absent(),
    this.updatedOccurredAt = const Value.absent(),
    this.updatedDeviceId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsCompanion.insert({
    required String id,
    required String name,
    required int unitPriceKurus,
    this.unit = const Value.absent(),
    this.barcode = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.imageLocalPath = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.category = const Value.absent(),
    this.isActive = const Value.absent(),
    required String updatedOccurredAt,
    this.updatedDeviceId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       unitPriceKurus = Value(unitPriceKurus),
       updatedOccurredAt = Value(updatedOccurredAt);
  static Insertable<Product> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? unitPriceKurus,
    Expression<String>? unit,
    Expression<String>? barcode,
    Expression<String>? imageUrl,
    Expression<String>? imageLocalPath,
    Expression<String>? optionsJson,
    Expression<String>? category,
    Expression<bool>? isActive,
    Expression<String>? updatedOccurredAt,
    Expression<String>? updatedDeviceId,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (unitPriceKurus != null) 'unit_price_kurus': unitPriceKurus,
      if (unit != null) 'unit': unit,
      if (barcode != null) 'barcode': barcode,
      if (imageUrl != null) 'image_url': imageUrl,
      if (imageLocalPath != null) 'image_local_path': imageLocalPath,
      if (optionsJson != null) 'options_json': optionsJson,
      if (category != null) 'category': category,
      if (isActive != null) 'is_active': isActive,
      if (updatedOccurredAt != null) 'updated_occurred_at': updatedOccurredAt,
      if (updatedDeviceId != null) 'updated_device_id': updatedDeviceId,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? unitPriceKurus,
    Value<String>? unit,
    Value<String?>? barcode,
    Value<String?>? imageUrl,
    Value<String?>? imageLocalPath,
    Value<String?>? optionsJson,
    Value<String?>? category,
    Value<bool>? isActive,
    Value<String>? updatedOccurredAt,
    Value<String?>? updatedDeviceId,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ProductsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      unitPriceKurus: unitPriceKurus ?? this.unitPriceKurus,
      unit: unit ?? this.unit,
      barcode: barcode ?? this.barcode,
      imageUrl: imageUrl ?? this.imageUrl,
      imageLocalPath: imageLocalPath ?? this.imageLocalPath,
      optionsJson: optionsJson ?? this.optionsJson,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
      updatedOccurredAt: updatedOccurredAt ?? this.updatedOccurredAt,
      updatedDeviceId: updatedDeviceId ?? this.updatedDeviceId,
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
    if (unitPriceKurus.present) {
      map['unit_price_kurus'] = Variable<int>(unitPriceKurus.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (imageLocalPath.present) {
      map['image_local_path'] = Variable<String>(imageLocalPath.value);
    }
    if (optionsJson.present) {
      map['options_json'] = Variable<String>(optionsJson.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (updatedOccurredAt.present) {
      map['updated_occurred_at'] = Variable<String>(updatedOccurredAt.value);
    }
    if (updatedDeviceId.present) {
      map['updated_device_id'] = Variable<String>(updatedDeviceId.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('unitPriceKurus: $unitPriceKurus, ')
          ..write('unit: $unit, ')
          ..write('barcode: $barcode, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('imageLocalPath: $imageLocalPath, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('category: $category, ')
          ..write('isActive: $isActive, ')
          ..write('updatedOccurredAt: $updatedOccurredAt, ')
          ..write('updatedDeviceId: $updatedDeviceId, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrdersTable extends Orders with TableInfo<$OrdersTable, Order> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _assignedUserIdMeta = const VerificationMeta(
    'assignedUserId',
  );
  @override
  late final GeneratedColumn<String> assignedUserId = GeneratedColumn<String>(
    'assigned_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deliveredByUserIdMeta = const VerificationMeta(
    'deliveredByUserId',
  );
  @override
  late final GeneratedColumn<String> deliveredByUserId =
      GeneratedColumn<String>(
        'delivered_by_user_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _deliveredAtMeta = const VerificationMeta(
    'deliveredAt',
  );
  @override
  late final GeneratedColumn<String> deliveredAt = GeneratedColumn<String>(
    'delivered_at',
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
    defaultValue: const Constant('open'),
  );
  static const VerificationMeta _totalKurusMeta = const VerificationMeta(
    'totalKurus',
  );
  @override
  late final GeneratedColumn<int> totalKurus = GeneratedColumn<int>(
    'total_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _paymentTypeMeta = const VerificationMeta(
    'paymentType',
  );
  @override
  late final GeneratedColumn<String> paymentType = GeneratedColumn<String>(
    'payment_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _sortIndexMeta = const VerificationMeta(
    'sortIndex',
  );
  @override
  late final GeneratedColumn<int> sortIndex = GeneratedColumn<int>(
    'sort_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<String> occurredAt = GeneratedColumn<String>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdDeviceIdMeta = const VerificationMeta(
    'createdDeviceId',
  );
  @override
  late final GeneratedColumn<String> createdDeviceId = GeneratedColumn<String>(
    'created_device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    customerId,
    code,
    assignedUserId,
    deliveredByUserId,
    deliveredAt,
    status,
    totalKurus,
    paymentType,
    note,
    sortIndex,
    occurredAt,
    createdDeviceId,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<Order> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('assigned_user_id')) {
      context.handle(
        _assignedUserIdMeta,
        assignedUserId.isAcceptableOrUnknown(
          data['assigned_user_id']!,
          _assignedUserIdMeta,
        ),
      );
    }
    if (data.containsKey('delivered_by_user_id')) {
      context.handle(
        _deliveredByUserIdMeta,
        deliveredByUserId.isAcceptableOrUnknown(
          data['delivered_by_user_id']!,
          _deliveredByUserIdMeta,
        ),
      );
    }
    if (data.containsKey('delivered_at')) {
      context.handle(
        _deliveredAtMeta,
        deliveredAt.isAcceptableOrUnknown(
          data['delivered_at']!,
          _deliveredAtMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('total_kurus')) {
      context.handle(
        _totalKurusMeta,
        totalKurus.isAcceptableOrUnknown(data['total_kurus']!, _totalKurusMeta),
      );
    }
    if (data.containsKey('payment_type')) {
      context.handle(
        _paymentTypeMeta,
        paymentType.isAcceptableOrUnknown(
          data['payment_type']!,
          _paymentTypeMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('sort_index')) {
      context.handle(
        _sortIndexMeta,
        sortIndex.isAcceptableOrUnknown(data['sort_index']!, _sortIndexMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('created_device_id')) {
      context.handle(
        _createdDeviceIdMeta,
        createdDeviceId.isAcceptableOrUnknown(
          data['created_device_id']!,
          _createdDeviceIdMeta,
        ),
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
  Order map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Order(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      ),
      assignedUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assigned_user_id'],
      ),
      deliveredByUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivered_by_user_id'],
      ),
      deliveredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivered_at'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      totalKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_kurus'],
      )!,
      paymentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_type'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      sortIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_index'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at'],
      )!,
      createdDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_device_id'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $OrdersTable createAlias(String alias) {
    return $OrdersTable(attachedDatabase, alias);
  }
}

class Order extends DataClass implements Insertable<Order> {
  final String id;
  final String? customerId;

  /// SİPARİŞ KODU (#248) — kiracı içinde sıralı, SUNUCU atar (v11, 2026-07-29).
  /// Gerekçe ve null davranışı `Customers.code` ile birebir aynıdır.
  final int? code;

  /// ÖNBELLEK — kaynak assigned/unassigned order_events (FAZ 4). Hangi kuryeye atandığı; en son
  /// atama olayından türer. Tek kişilik bayide UI'da hiç görünmez (BRIEF), sunucu her zaman destekler.
  final String? assignedUserId;

  /// ÖNBELLEK — kaynak `delivered` order olayının payload'ı. TESLİMİ FİİLEN KİM YAPTI
  /// (2026-08-20 kullanıcı kararı: "uygulamada yapılan her işlem giriş yapılan hesaba bağlanır").
  ///
  /// [assignedUserId] İLE KARIŞTIRILMAZ ve ikisi de gereklidir: atama bir NİYETTİR ("bunu Ali
  /// götürecek"), bu alan bir OLGUDUR ("götüren patron oldu"). Gün özeti teslimat sayısını ve
  /// günün veresiyesini atamadan okuduğu sürece, patronun kendi yaptığı teslimat Ali'nin
  /// hesabına yazılıyordu — üstelik parası (`ledger_entries.collected_by_user_id`) patronda
  /// kalarak: aynı olayın iki yarısı iki ayrı kişiye gidiyordu.
  ///
  /// ESKİ SATIRLARDA NULL'dur ve okuma katmanı null'da atamaya düşer: o teslimlerin kim
  /// tarafından yapıldığı kayıtlı DEĞİLDİR ve uydurulmaz — geçmiş günler eskisi gibi görünür.
  final String? deliveredByUserId;

  /// ÖNBELLEK — yalnız bu cihazda; en son `delivered` olayının `occurred_at`ı (v41, 2026-12-17).
  /// TESLİMİN GÜNÜ buradan okunur, [occurredAt]dan DEĞİL: dün açılıp bugün teslim edilen
  /// sipariş dünün teslimatlarına ve cirosuna yazılıyordu (kullanıcı bildirdi). Sunucu bu alanı
  /// göndermez; `_recompute` ve `teslimZamanlariniTazele` olay günlüğünden türetir.
  final String? deliveredAt;

  /// ÖNBELLEK — kaynak order_events (DECISIONS). status: open|delivered|cancelled.
  final String status;
  final int totalKurus;
  final String? paymentType;
  final String? note;

  /// ÖNBELLEK — kaynak `sort_set` order_events. Elle sıralama (sürükle-bırak rota sırası);
  /// assigned_user_id ile birebir aynı türetme deseni, iki cihaz aynı sırayı bulur.
  final int? sortIndex;
  final String occurredAt;
  final String? createdDeviceId;
  final String? deletedAt;
  const Order({
    required this.id,
    this.customerId,
    this.code,
    this.assignedUserId,
    this.deliveredByUserId,
    this.deliveredAt,
    required this.status,
    required this.totalKurus,
    this.paymentType,
    this.note,
    this.sortIndex,
    required this.occurredAt,
    this.createdDeviceId,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<int>(code);
    }
    if (!nullToAbsent || assignedUserId != null) {
      map['assigned_user_id'] = Variable<String>(assignedUserId);
    }
    if (!nullToAbsent || deliveredByUserId != null) {
      map['delivered_by_user_id'] = Variable<String>(deliveredByUserId);
    }
    if (!nullToAbsent || deliveredAt != null) {
      map['delivered_at'] = Variable<String>(deliveredAt);
    }
    map['status'] = Variable<String>(status);
    map['total_kurus'] = Variable<int>(totalKurus);
    if (!nullToAbsent || paymentType != null) {
      map['payment_type'] = Variable<String>(paymentType);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || sortIndex != null) {
      map['sort_index'] = Variable<int>(sortIndex);
    }
    map['occurred_at'] = Variable<String>(occurredAt);
    if (!nullToAbsent || createdDeviceId != null) {
      map['created_device_id'] = Variable<String>(createdDeviceId);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  OrdersCompanion toCompanion(bool nullToAbsent) {
    return OrdersCompanion(
      id: Value(id),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      assignedUserId: assignedUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(assignedUserId),
      deliveredByUserId: deliveredByUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveredByUserId),
      deliveredAt: deliveredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveredAt),
      status: Value(status),
      totalKurus: Value(totalKurus),
      paymentType: paymentType == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentType),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      sortIndex: sortIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(sortIndex),
      occurredAt: Value(occurredAt),
      createdDeviceId: createdDeviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(createdDeviceId),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Order.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Order(
      id: serializer.fromJson<String>(json['id']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      code: serializer.fromJson<int?>(json['code']),
      assignedUserId: serializer.fromJson<String?>(json['assignedUserId']),
      deliveredByUserId: serializer.fromJson<String?>(
        json['deliveredByUserId'],
      ),
      deliveredAt: serializer.fromJson<String?>(json['deliveredAt']),
      status: serializer.fromJson<String>(json['status']),
      totalKurus: serializer.fromJson<int>(json['totalKurus']),
      paymentType: serializer.fromJson<String?>(json['paymentType']),
      note: serializer.fromJson<String?>(json['note']),
      sortIndex: serializer.fromJson<int?>(json['sortIndex']),
      occurredAt: serializer.fromJson<String>(json['occurredAt']),
      createdDeviceId: serializer.fromJson<String?>(json['createdDeviceId']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'customerId': serializer.toJson<String?>(customerId),
      'code': serializer.toJson<int?>(code),
      'assignedUserId': serializer.toJson<String?>(assignedUserId),
      'deliveredByUserId': serializer.toJson<String?>(deliveredByUserId),
      'deliveredAt': serializer.toJson<String?>(deliveredAt),
      'status': serializer.toJson<String>(status),
      'totalKurus': serializer.toJson<int>(totalKurus),
      'paymentType': serializer.toJson<String?>(paymentType),
      'note': serializer.toJson<String?>(note),
      'sortIndex': serializer.toJson<int?>(sortIndex),
      'occurredAt': serializer.toJson<String>(occurredAt),
      'createdDeviceId': serializer.toJson<String?>(createdDeviceId),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  Order copyWith({
    String? id,
    Value<String?> customerId = const Value.absent(),
    Value<int?> code = const Value.absent(),
    Value<String?> assignedUserId = const Value.absent(),
    Value<String?> deliveredByUserId = const Value.absent(),
    Value<String?> deliveredAt = const Value.absent(),
    String? status,
    int? totalKurus,
    Value<String?> paymentType = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<int?> sortIndex = const Value.absent(),
    String? occurredAt,
    Value<String?> createdDeviceId = const Value.absent(),
    Value<String?> deletedAt = const Value.absent(),
  }) => Order(
    id: id ?? this.id,
    customerId: customerId.present ? customerId.value : this.customerId,
    code: code.present ? code.value : this.code,
    assignedUserId: assignedUserId.present
        ? assignedUserId.value
        : this.assignedUserId,
    deliveredByUserId: deliveredByUserId.present
        ? deliveredByUserId.value
        : this.deliveredByUserId,
    deliveredAt: deliveredAt.present ? deliveredAt.value : this.deliveredAt,
    status: status ?? this.status,
    totalKurus: totalKurus ?? this.totalKurus,
    paymentType: paymentType.present ? paymentType.value : this.paymentType,
    note: note.present ? note.value : this.note,
    sortIndex: sortIndex.present ? sortIndex.value : this.sortIndex,
    occurredAt: occurredAt ?? this.occurredAt,
    createdDeviceId: createdDeviceId.present
        ? createdDeviceId.value
        : this.createdDeviceId,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Order copyWithCompanion(OrdersCompanion data) {
    return Order(
      id: data.id.present ? data.id.value : this.id,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      code: data.code.present ? data.code.value : this.code,
      assignedUserId: data.assignedUserId.present
          ? data.assignedUserId.value
          : this.assignedUserId,
      deliveredByUserId: data.deliveredByUserId.present
          ? data.deliveredByUserId.value
          : this.deliveredByUserId,
      deliveredAt: data.deliveredAt.present
          ? data.deliveredAt.value
          : this.deliveredAt,
      status: data.status.present ? data.status.value : this.status,
      totalKurus: data.totalKurus.present
          ? data.totalKurus.value
          : this.totalKurus,
      paymentType: data.paymentType.present
          ? data.paymentType.value
          : this.paymentType,
      note: data.note.present ? data.note.value : this.note,
      sortIndex: data.sortIndex.present ? data.sortIndex.value : this.sortIndex,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      createdDeviceId: data.createdDeviceId.present
          ? data.createdDeviceId.value
          : this.createdDeviceId,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Order(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('code: $code, ')
          ..write('assignedUserId: $assignedUserId, ')
          ..write('deliveredByUserId: $deliveredByUserId, ')
          ..write('deliveredAt: $deliveredAt, ')
          ..write('status: $status, ')
          ..write('totalKurus: $totalKurus, ')
          ..write('paymentType: $paymentType, ')
          ..write('note: $note, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdDeviceId: $createdDeviceId, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    customerId,
    code,
    assignedUserId,
    deliveredByUserId,
    deliveredAt,
    status,
    totalKurus,
    paymentType,
    note,
    sortIndex,
    occurredAt,
    createdDeviceId,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Order &&
          other.id == this.id &&
          other.customerId == this.customerId &&
          other.code == this.code &&
          other.assignedUserId == this.assignedUserId &&
          other.deliveredByUserId == this.deliveredByUserId &&
          other.deliveredAt == this.deliveredAt &&
          other.status == this.status &&
          other.totalKurus == this.totalKurus &&
          other.paymentType == this.paymentType &&
          other.note == this.note &&
          other.sortIndex == this.sortIndex &&
          other.occurredAt == this.occurredAt &&
          other.createdDeviceId == this.createdDeviceId &&
          other.deletedAt == this.deletedAt);
}

class OrdersCompanion extends UpdateCompanion<Order> {
  final Value<String> id;
  final Value<String?> customerId;
  final Value<int?> code;
  final Value<String?> assignedUserId;
  final Value<String?> deliveredByUserId;
  final Value<String?> deliveredAt;
  final Value<String> status;
  final Value<int> totalKurus;
  final Value<String?> paymentType;
  final Value<String?> note;
  final Value<int?> sortIndex;
  final Value<String> occurredAt;
  final Value<String?> createdDeviceId;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const OrdersCompanion({
    this.id = const Value.absent(),
    this.customerId = const Value.absent(),
    this.code = const Value.absent(),
    this.assignedUserId = const Value.absent(),
    this.deliveredByUserId = const Value.absent(),
    this.deliveredAt = const Value.absent(),
    this.status = const Value.absent(),
    this.totalKurus = const Value.absent(),
    this.paymentType = const Value.absent(),
    this.note = const Value.absent(),
    this.sortIndex = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.createdDeviceId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrdersCompanion.insert({
    required String id,
    this.customerId = const Value.absent(),
    this.code = const Value.absent(),
    this.assignedUserId = const Value.absent(),
    this.deliveredByUserId = const Value.absent(),
    this.deliveredAt = const Value.absent(),
    this.status = const Value.absent(),
    this.totalKurus = const Value.absent(),
    this.paymentType = const Value.absent(),
    this.note = const Value.absent(),
    this.sortIndex = const Value.absent(),
    required String occurredAt,
    this.createdDeviceId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurredAt = Value(occurredAt);
  static Insertable<Order> custom({
    Expression<String>? id,
    Expression<String>? customerId,
    Expression<int>? code,
    Expression<String>? assignedUserId,
    Expression<String>? deliveredByUserId,
    Expression<String>? deliveredAt,
    Expression<String>? status,
    Expression<int>? totalKurus,
    Expression<String>? paymentType,
    Expression<String>? note,
    Expression<int>? sortIndex,
    Expression<String>? occurredAt,
    Expression<String>? createdDeviceId,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerId != null) 'customer_id': customerId,
      if (code != null) 'code': code,
      if (assignedUserId != null) 'assigned_user_id': assignedUserId,
      if (deliveredByUserId != null) 'delivered_by_user_id': deliveredByUserId,
      if (deliveredAt != null) 'delivered_at': deliveredAt,
      if (status != null) 'status': status,
      if (totalKurus != null) 'total_kurus': totalKurus,
      if (paymentType != null) 'payment_type': paymentType,
      if (note != null) 'note': note,
      if (sortIndex != null) 'sort_index': sortIndex,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (createdDeviceId != null) 'created_device_id': createdDeviceId,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrdersCompanion copyWith({
    Value<String>? id,
    Value<String?>? customerId,
    Value<int?>? code,
    Value<String?>? assignedUserId,
    Value<String?>? deliveredByUserId,
    Value<String?>? deliveredAt,
    Value<String>? status,
    Value<int>? totalKurus,
    Value<String?>? paymentType,
    Value<String?>? note,
    Value<int?>? sortIndex,
    Value<String>? occurredAt,
    Value<String?>? createdDeviceId,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return OrdersCompanion(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      code: code ?? this.code,
      assignedUserId: assignedUserId ?? this.assignedUserId,
      deliveredByUserId: deliveredByUserId ?? this.deliveredByUserId,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      status: status ?? this.status,
      totalKurus: totalKurus ?? this.totalKurus,
      paymentType: paymentType ?? this.paymentType,
      note: note ?? this.note,
      sortIndex: sortIndex ?? this.sortIndex,
      occurredAt: occurredAt ?? this.occurredAt,
      createdDeviceId: createdDeviceId ?? this.createdDeviceId,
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
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (assignedUserId.present) {
      map['assigned_user_id'] = Variable<String>(assignedUserId.value);
    }
    if (deliveredByUserId.present) {
      map['delivered_by_user_id'] = Variable<String>(deliveredByUserId.value);
    }
    if (deliveredAt.present) {
      map['delivered_at'] = Variable<String>(deliveredAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (totalKurus.present) {
      map['total_kurus'] = Variable<int>(totalKurus.value);
    }
    if (paymentType.present) {
      map['payment_type'] = Variable<String>(paymentType.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (sortIndex.present) {
      map['sort_index'] = Variable<int>(sortIndex.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<String>(occurredAt.value);
    }
    if (createdDeviceId.present) {
      map['created_device_id'] = Variable<String>(createdDeviceId.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrdersCompanion(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('code: $code, ')
          ..write('assignedUserId: $assignedUserId, ')
          ..write('deliveredByUserId: $deliveredByUserId, ')
          ..write('deliveredAt: $deliveredAt, ')
          ..write('status: $status, ')
          ..write('totalKurus: $totalKurus, ')
          ..write('paymentType: $paymentType, ')
          ..write('note: $note, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdDeviceId: $createdDeviceId, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrderLinesTable extends OrderLines
    with TableInfo<$OrderLinesTable, OrderLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitPriceKurusMeta = const VerificationMeta(
    'unitPriceKurus',
  );
  @override
  late final GeneratedColumn<int> unitPriceKurus = GeneratedColumn<int>(
    'unit_price_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _optionsJsonMeta = const VerificationMeta(
    'optionsJson',
  );
  @override
  late final GeneratedColumn<String> optionsJson = GeneratedColumn<String>(
    'options_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<int> qty = GeneratedColumn<int>(
    'qty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _discountKurusMeta = const VerificationMeta(
    'discountKurus',
  );
  @override
  late final GeneratedColumn<int> discountKurus = GeneratedColumn<int>(
    'discount_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lineTotalKurusMeta = const VerificationMeta(
    'lineTotalKurus',
  );
  @override
  late final GeneratedColumn<int> lineTotalKurus = GeneratedColumn<int>(
    'line_total_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    orderId,
    productId,
    productName,
    unitPriceKurus,
    unit,
    note,
    optionsJson,
    isCustom,
    qty,
    discountKurus,
    lineTotalKurus,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderLine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('unit_price_kurus')) {
      context.handle(
        _unitPriceKurusMeta,
        unitPriceKurus.isAcceptableOrUnknown(
          data['unit_price_kurus']!,
          _unitPriceKurusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unitPriceKurusMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('options_json')) {
      context.handle(
        _optionsJsonMeta,
        optionsJson.isAcceptableOrUnknown(
          data['options_json']!,
          _optionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    if (data.containsKey('qty')) {
      context.handle(
        _qtyMeta,
        qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta),
      );
    } else if (isInserting) {
      context.missing(_qtyMeta);
    }
    if (data.containsKey('discount_kurus')) {
      context.handle(
        _discountKurusMeta,
        discountKurus.isAcceptableOrUnknown(
          data['discount_kurus']!,
          _discountKurusMeta,
        ),
      );
    }
    if (data.containsKey('line_total_kurus')) {
      context.handle(
        _lineTotalKurusMeta,
        lineTotalKurus.isAcceptableOrUnknown(
          data['line_total_kurus']!,
          _lineTotalKurusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lineTotalKurusMeta);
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
  OrderLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderLine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
      productName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name'],
      )!,
      unitPriceKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_price_kurus'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      optionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options_json'],
      ),
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
      qty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qty'],
      )!,
      discountKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}discount_kurus'],
      )!,
      lineTotalKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_total_kurus'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $OrderLinesTable createAlias(String alias) {
    return $OrderLinesTable(attachedDatabase, alias);
  }
}

class OrderLine extends DataClass implements Insertable<OrderLine> {
  final String id;
  final String orderId;
  final String? productId;

  /// SATIRDA saklanır (DECISIONS: siparişin çekildiği andaki gerçek).
  final String productName;
  final int unitPriceKurus;

  /// Birim de satırda saklanır (fiyat/ad ile aynı gerekçe: o anki gerçek).
  final String? unit;

  /// SATIR NOTU (kullanıcı isteği 2026-08-11) — "buzlu olsun", "kapıya bırak", "faturalı".
  ///
  /// `Orders.note` İLE KARIŞTIRILMAMALI: o siparişin tamamına ait tek nottur ("zili çalma"),
  /// bu ise TEK KALEME aittir. İkisini aynı alana yazmak, üç kalemlik bir siparişte hangi
  /// kalemin notlu olduğunu kaybettirirdi — kurye kapıda yanlış ürünü teslim eder.
  /// Satırda saklanır (ad/fiyat/birim ile aynı gerekçe: siparişin çekildiği andaki gerçek).
  final String? note;

  /// SEÇİLEN SEÇENEKLER (kullanıcı isteği 2026-08-18) — JSON: `{cikarilan:[…], eklenen:[…]}`.
  ///
  /// SATIRDA saklanır ve KENDİ KENDİNE YETER: çıkarılan malzemenin adı ve eklenenin FİYATI
  /// burada durur, ürüne bakılarak çözülmez ([unitPriceKurus]/[productName] ile aynı kural —
  /// "siparişin çekildiği andaki gerçek"). Menü yarın değişse bile dünkü sipariş "soğansız" der.
  ///
  /// ⚠️ [note] ALANI DA DOLDURULUR: seçimin insan okunur özeti oraya yazılır, çünkü sipariş
  /// detayı, kurye ekranı ve geçmiş o alanı ZATEN çiziyor. Yapılandırılmış veri makine için,
  /// not metni ekranlar için — ikisi aynı gerçeğin iki okuyucusuna bakar.
  final String? optionsJson;

  /// "Serbest satır" (katalogda olmayan tek seferlik iş). AÇIK bayrak: productId'nin null olması
  /// yeterli ayırt edici değildir (silinmiş ürünün satırı da null olabilir).
  final bool isCustom;
  final int qty;

  /// SATIR İSKONTOSU (saha, 2026-11-05) — satırın tamamından düşülen kuruş.
  /// [lineTotalKurus] bundan SONRAKİ tutardır: `unitPriceKurus * qty - discountKurus`.
  final int discountKurus;
  final int lineTotalKurus;
  final String? deletedAt;
  const OrderLine({
    required this.id,
    required this.orderId,
    this.productId,
    required this.productName,
    required this.unitPriceKurus,
    this.unit,
    this.note,
    this.optionsJson,
    required this.isCustom,
    required this.qty,
    required this.discountKurus,
    required this.lineTotalKurus,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['order_id'] = Variable<String>(orderId);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    map['product_name'] = Variable<String>(productName);
    map['unit_price_kurus'] = Variable<int>(unitPriceKurus);
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || optionsJson != null) {
      map['options_json'] = Variable<String>(optionsJson);
    }
    map['is_custom'] = Variable<bool>(isCustom);
    map['qty'] = Variable<int>(qty);
    map['discount_kurus'] = Variable<int>(discountKurus);
    map['line_total_kurus'] = Variable<int>(lineTotalKurus);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  OrderLinesCompanion toCompanion(bool nullToAbsent) {
    return OrderLinesCompanion(
      id: Value(id),
      orderId: Value(orderId),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      productName: Value(productName),
      unitPriceKurus: Value(unitPriceKurus),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      optionsJson: optionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(optionsJson),
      isCustom: Value(isCustom),
      qty: Value(qty),
      discountKurus: Value(discountKurus),
      lineTotalKurus: Value(lineTotalKurus),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory OrderLine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderLine(
      id: serializer.fromJson<String>(json['id']),
      orderId: serializer.fromJson<String>(json['orderId']),
      productId: serializer.fromJson<String?>(json['productId']),
      productName: serializer.fromJson<String>(json['productName']),
      unitPriceKurus: serializer.fromJson<int>(json['unitPriceKurus']),
      unit: serializer.fromJson<String?>(json['unit']),
      note: serializer.fromJson<String?>(json['note']),
      optionsJson: serializer.fromJson<String?>(json['optionsJson']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
      qty: serializer.fromJson<int>(json['qty']),
      discountKurus: serializer.fromJson<int>(json['discountKurus']),
      lineTotalKurus: serializer.fromJson<int>(json['lineTotalKurus']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'orderId': serializer.toJson<String>(orderId),
      'productId': serializer.toJson<String?>(productId),
      'productName': serializer.toJson<String>(productName),
      'unitPriceKurus': serializer.toJson<int>(unitPriceKurus),
      'unit': serializer.toJson<String?>(unit),
      'note': serializer.toJson<String?>(note),
      'optionsJson': serializer.toJson<String?>(optionsJson),
      'isCustom': serializer.toJson<bool>(isCustom),
      'qty': serializer.toJson<int>(qty),
      'discountKurus': serializer.toJson<int>(discountKurus),
      'lineTotalKurus': serializer.toJson<int>(lineTotalKurus),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  OrderLine copyWith({
    String? id,
    String? orderId,
    Value<String?> productId = const Value.absent(),
    String? productName,
    int? unitPriceKurus,
    Value<String?> unit = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> optionsJson = const Value.absent(),
    bool? isCustom,
    int? qty,
    int? discountKurus,
    int? lineTotalKurus,
    Value<String?> deletedAt = const Value.absent(),
  }) => OrderLine(
    id: id ?? this.id,
    orderId: orderId ?? this.orderId,
    productId: productId.present ? productId.value : this.productId,
    productName: productName ?? this.productName,
    unitPriceKurus: unitPriceKurus ?? this.unitPriceKurus,
    unit: unit.present ? unit.value : this.unit,
    note: note.present ? note.value : this.note,
    optionsJson: optionsJson.present ? optionsJson.value : this.optionsJson,
    isCustom: isCustom ?? this.isCustom,
    qty: qty ?? this.qty,
    discountKurus: discountKurus ?? this.discountKurus,
    lineTotalKurus: lineTotalKurus ?? this.lineTotalKurus,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  OrderLine copyWithCompanion(OrderLinesCompanion data) {
    return OrderLine(
      id: data.id.present ? data.id.value : this.id,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      productId: data.productId.present ? data.productId.value : this.productId,
      productName: data.productName.present
          ? data.productName.value
          : this.productName,
      unitPriceKurus: data.unitPriceKurus.present
          ? data.unitPriceKurus.value
          : this.unitPriceKurus,
      unit: data.unit.present ? data.unit.value : this.unit,
      note: data.note.present ? data.note.value : this.note,
      optionsJson: data.optionsJson.present
          ? data.optionsJson.value
          : this.optionsJson,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
      qty: data.qty.present ? data.qty.value : this.qty,
      discountKurus: data.discountKurus.present
          ? data.discountKurus.value
          : this.discountKurus,
      lineTotalKurus: data.lineTotalKurus.present
          ? data.lineTotalKurus.value
          : this.lineTotalKurus,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderLine(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('productId: $productId, ')
          ..write('productName: $productName, ')
          ..write('unitPriceKurus: $unitPriceKurus, ')
          ..write('unit: $unit, ')
          ..write('note: $note, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('isCustom: $isCustom, ')
          ..write('qty: $qty, ')
          ..write('discountKurus: $discountKurus, ')
          ..write('lineTotalKurus: $lineTotalKurus, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    orderId,
    productId,
    productName,
    unitPriceKurus,
    unit,
    note,
    optionsJson,
    isCustom,
    qty,
    discountKurus,
    lineTotalKurus,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderLine &&
          other.id == this.id &&
          other.orderId == this.orderId &&
          other.productId == this.productId &&
          other.productName == this.productName &&
          other.unitPriceKurus == this.unitPriceKurus &&
          other.unit == this.unit &&
          other.note == this.note &&
          other.optionsJson == this.optionsJson &&
          other.isCustom == this.isCustom &&
          other.qty == this.qty &&
          other.discountKurus == this.discountKurus &&
          other.lineTotalKurus == this.lineTotalKurus &&
          other.deletedAt == this.deletedAt);
}

class OrderLinesCompanion extends UpdateCompanion<OrderLine> {
  final Value<String> id;
  final Value<String> orderId;
  final Value<String?> productId;
  final Value<String> productName;
  final Value<int> unitPriceKurus;
  final Value<String?> unit;
  final Value<String?> note;
  final Value<String?> optionsJson;
  final Value<bool> isCustom;
  final Value<int> qty;
  final Value<int> discountKurus;
  final Value<int> lineTotalKurus;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const OrderLinesCompanion({
    this.id = const Value.absent(),
    this.orderId = const Value.absent(),
    this.productId = const Value.absent(),
    this.productName = const Value.absent(),
    this.unitPriceKurus = const Value.absent(),
    this.unit = const Value.absent(),
    this.note = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.qty = const Value.absent(),
    this.discountKurus = const Value.absent(),
    this.lineTotalKurus = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrderLinesCompanion.insert({
    required String id,
    required String orderId,
    this.productId = const Value.absent(),
    required String productName,
    required int unitPriceKurus,
    this.unit = const Value.absent(),
    this.note = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.isCustom = const Value.absent(),
    required int qty,
    this.discountKurus = const Value.absent(),
    required int lineTotalKurus,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       orderId = Value(orderId),
       productName = Value(productName),
       unitPriceKurus = Value(unitPriceKurus),
       qty = Value(qty),
       lineTotalKurus = Value(lineTotalKurus);
  static Insertable<OrderLine> custom({
    Expression<String>? id,
    Expression<String>? orderId,
    Expression<String>? productId,
    Expression<String>? productName,
    Expression<int>? unitPriceKurus,
    Expression<String>? unit,
    Expression<String>? note,
    Expression<String>? optionsJson,
    Expression<bool>? isCustom,
    Expression<int>? qty,
    Expression<int>? discountKurus,
    Expression<int>? lineTotalKurus,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (orderId != null) 'order_id': orderId,
      if (productId != null) 'product_id': productId,
      if (productName != null) 'product_name': productName,
      if (unitPriceKurus != null) 'unit_price_kurus': unitPriceKurus,
      if (unit != null) 'unit': unit,
      if (note != null) 'note': note,
      if (optionsJson != null) 'options_json': optionsJson,
      if (isCustom != null) 'is_custom': isCustom,
      if (qty != null) 'qty': qty,
      if (discountKurus != null) 'discount_kurus': discountKurus,
      if (lineTotalKurus != null) 'line_total_kurus': lineTotalKurus,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrderLinesCompanion copyWith({
    Value<String>? id,
    Value<String>? orderId,
    Value<String?>? productId,
    Value<String>? productName,
    Value<int>? unitPriceKurus,
    Value<String?>? unit,
    Value<String?>? note,
    Value<String?>? optionsJson,
    Value<bool>? isCustom,
    Value<int>? qty,
    Value<int>? discountKurus,
    Value<int>? lineTotalKurus,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return OrderLinesCompanion(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      unitPriceKurus: unitPriceKurus ?? this.unitPriceKurus,
      unit: unit ?? this.unit,
      note: note ?? this.note,
      optionsJson: optionsJson ?? this.optionsJson,
      isCustom: isCustom ?? this.isCustom,
      qty: qty ?? this.qty,
      discountKurus: discountKurus ?? this.discountKurus,
      lineTotalKurus: lineTotalKurus ?? this.lineTotalKurus,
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
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (unitPriceKurus.present) {
      map['unit_price_kurus'] = Variable<int>(unitPriceKurus.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (optionsJson.present) {
      map['options_json'] = Variable<String>(optionsJson.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (qty.present) {
      map['qty'] = Variable<int>(qty.value);
    }
    if (discountKurus.present) {
      map['discount_kurus'] = Variable<int>(discountKurus.value);
    }
    if (lineTotalKurus.present) {
      map['line_total_kurus'] = Variable<int>(lineTotalKurus.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderLinesCompanion(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('productId: $productId, ')
          ..write('productName: $productName, ')
          ..write('unitPriceKurus: $unitPriceKurus, ')
          ..write('unit: $unit, ')
          ..write('note: $note, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('isCustom: $isCustom, ')
          ..write('qty: $qty, ')
          ..write('discountKurus: $discountKurus, ')
          ..write('lineTotalKurus: $lineTotalKurus, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrderEventsTable extends OrderEvents
    with TableInfo<$OrderEventsTable, OrderEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientEventIdMeta = const VerificationMeta(
    'clientEventId',
  );
  @override
  late final GeneratedColumn<String> clientEventId = GeneratedColumn<String>(
    'client_event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<String> occurredAt = GeneratedColumn<String>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    orderId,
    eventType,
    payload,
    clientEventId,
    occurredAt,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    }
    if (data.containsKey('client_event_id')) {
      context.handle(
        _clientEventIdMeta,
        clientEventId.isAcceptableOrUnknown(
          data['client_event_id']!,
          _clientEventIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientEventIdMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {clientEventId},
  ];
  @override
  OrderEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      ),
      clientEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_event_id'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      ),
    );
  }

  @override
  $OrderEventsTable createAlias(String alias) {
    return $OrderEventsTable(attachedDatabase, alias);
  }
}

class OrderEvent extends DataClass implements Insertable<OrderEvent> {
  final String id;
  final String orderId;
  final String eventType;
  final String? payload;
  final String clientEventId;
  final String occurredAt;
  final String? deviceId;
  const OrderEvent({
    required this.id,
    required this.orderId,
    required this.eventType,
    this.payload,
    required this.clientEventId,
    required this.occurredAt,
    this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['order_id'] = Variable<String>(orderId);
    map['event_type'] = Variable<String>(eventType);
    if (!nullToAbsent || payload != null) {
      map['payload'] = Variable<String>(payload);
    }
    map['client_event_id'] = Variable<String>(clientEventId);
    map['occurred_at'] = Variable<String>(occurredAt);
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    return map;
  }

  OrderEventsCompanion toCompanion(bool nullToAbsent) {
    return OrderEventsCompanion(
      id: Value(id),
      orderId: Value(orderId),
      eventType: Value(eventType),
      payload: payload == null && nullToAbsent
          ? const Value.absent()
          : Value(payload),
      clientEventId: Value(clientEventId),
      occurredAt: Value(occurredAt),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
    );
  }

  factory OrderEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderEvent(
      id: serializer.fromJson<String>(json['id']),
      orderId: serializer.fromJson<String>(json['orderId']),
      eventType: serializer.fromJson<String>(json['eventType']),
      payload: serializer.fromJson<String?>(json['payload']),
      clientEventId: serializer.fromJson<String>(json['clientEventId']),
      occurredAt: serializer.fromJson<String>(json['occurredAt']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'orderId': serializer.toJson<String>(orderId),
      'eventType': serializer.toJson<String>(eventType),
      'payload': serializer.toJson<String?>(payload),
      'clientEventId': serializer.toJson<String>(clientEventId),
      'occurredAt': serializer.toJson<String>(occurredAt),
      'deviceId': serializer.toJson<String?>(deviceId),
    };
  }

  OrderEvent copyWith({
    String? id,
    String? orderId,
    String? eventType,
    Value<String?> payload = const Value.absent(),
    String? clientEventId,
    String? occurredAt,
    Value<String?> deviceId = const Value.absent(),
  }) => OrderEvent(
    id: id ?? this.id,
    orderId: orderId ?? this.orderId,
    eventType: eventType ?? this.eventType,
    payload: payload.present ? payload.value : this.payload,
    clientEventId: clientEventId ?? this.clientEventId,
    occurredAt: occurredAt ?? this.occurredAt,
    deviceId: deviceId.present ? deviceId.value : this.deviceId,
  );
  OrderEvent copyWithCompanion(OrderEventsCompanion data) {
    return OrderEvent(
      id: data.id.present ? data.id.value : this.id,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      payload: data.payload.present ? data.payload.value : this.payload,
      clientEventId: data.clientEventId.present
          ? data.clientEventId.value
          : this.clientEventId,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderEvent(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('eventType: $eventType, ')
          ..write('payload: $payload, ')
          ..write('clientEventId: $clientEventId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    orderId,
    eventType,
    payload,
    clientEventId,
    occurredAt,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderEvent &&
          other.id == this.id &&
          other.orderId == this.orderId &&
          other.eventType == this.eventType &&
          other.payload == this.payload &&
          other.clientEventId == this.clientEventId &&
          other.occurredAt == this.occurredAt &&
          other.deviceId == this.deviceId);
}

class OrderEventsCompanion extends UpdateCompanion<OrderEvent> {
  final Value<String> id;
  final Value<String> orderId;
  final Value<String> eventType;
  final Value<String?> payload;
  final Value<String> clientEventId;
  final Value<String> occurredAt;
  final Value<String?> deviceId;
  final Value<int> rowid;
  const OrderEventsCompanion({
    this.id = const Value.absent(),
    this.orderId = const Value.absent(),
    this.eventType = const Value.absent(),
    this.payload = const Value.absent(),
    this.clientEventId = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrderEventsCompanion.insert({
    required String id,
    required String orderId,
    required String eventType,
    this.payload = const Value.absent(),
    required String clientEventId,
    required String occurredAt,
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       orderId = Value(orderId),
       eventType = Value(eventType),
       clientEventId = Value(clientEventId),
       occurredAt = Value(occurredAt);
  static Insertable<OrderEvent> custom({
    Expression<String>? id,
    Expression<String>? orderId,
    Expression<String>? eventType,
    Expression<String>? payload,
    Expression<String>? clientEventId,
    Expression<String>? occurredAt,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (orderId != null) 'order_id': orderId,
      if (eventType != null) 'event_type': eventType,
      if (payload != null) 'payload': payload,
      if (clientEventId != null) 'client_event_id': clientEventId,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrderEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? orderId,
    Value<String>? eventType,
    Value<String?>? payload,
    Value<String>? clientEventId,
    Value<String>? occurredAt,
    Value<String?>? deviceId,
    Value<int>? rowid,
  }) {
    return OrderEventsCompanion(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      eventType: eventType ?? this.eventType,
      payload: payload ?? this.payload,
      clientEventId: clientEventId ?? this.clientEventId,
      occurredAt: occurredAt ?? this.occurredAt,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (clientEventId.present) {
      map['client_event_id'] = Variable<String>(clientEventId.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<String>(occurredAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderEventsCompanion(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('eventType: $eventType, ')
          ..write('payload: $payload, ')
          ..write('clientEventId: $clientEventId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LedgerEntriesTable extends LedgerEntries
    with TableInfo<$LedgerEntriesTable, LedgerEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _entryTypeMeta = const VerificationMeta(
    'entryType',
  );
  @override
  late final GeneratedColumn<String> entryType = GeneratedColumn<String>(
    'entry_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountKurusMeta = const VerificationMeta(
    'amountKurus',
  );
  @override
  late final GeneratedColumn<int> amountKurus = GeneratedColumn<int>(
    'amount_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentTypeMeta = const VerificationMeta(
    'paymentType',
  );
  @override
  late final GeneratedColumn<String> paymentType = GeneratedColumn<String>(
    'payment_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _collectedByUserIdMeta = const VerificationMeta(
    'collectedByUserId',
  );
  @override
  late final GeneratedColumn<String> collectedByUserId =
      GeneratedColumn<String>(
        'collected_by_user_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _relatedOrderIdMeta = const VerificationMeta(
    'relatedOrderId',
  );
  @override
  late final GeneratedColumn<String> relatedOrderId = GeneratedColumn<String>(
    'related_order_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reversesEntryIdMeta = const VerificationMeta(
    'reversesEntryId',
  );
  @override
  late final GeneratedColumn<String> reversesEntryId = GeneratedColumn<String>(
    'reverses_entry_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<String> occurredAt = GeneratedColumn<String>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientEventIdMeta = const VerificationMeta(
    'clientEventId',
  );
  @override
  late final GeneratedColumn<String> clientEventId = GeneratedColumn<String>(
    'client_event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    customerId,
    entryType,
    amountKurus,
    paymentType,
    collectedByUserId,
    relatedOrderId,
    reversesEntryId,
    note,
    category,
    occurredAt,
    deviceId,
    clientEventId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LedgerEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('entry_type')) {
      context.handle(
        _entryTypeMeta,
        entryType.isAcceptableOrUnknown(data['entry_type']!, _entryTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entryTypeMeta);
    }
    if (data.containsKey('amount_kurus')) {
      context.handle(
        _amountKurusMeta,
        amountKurus.isAcceptableOrUnknown(
          data['amount_kurus']!,
          _amountKurusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountKurusMeta);
    }
    if (data.containsKey('payment_type')) {
      context.handle(
        _paymentTypeMeta,
        paymentType.isAcceptableOrUnknown(
          data['payment_type']!,
          _paymentTypeMeta,
        ),
      );
    }
    if (data.containsKey('collected_by_user_id')) {
      context.handle(
        _collectedByUserIdMeta,
        collectedByUserId.isAcceptableOrUnknown(
          data['collected_by_user_id']!,
          _collectedByUserIdMeta,
        ),
      );
    }
    if (data.containsKey('related_order_id')) {
      context.handle(
        _relatedOrderIdMeta,
        relatedOrderId.isAcceptableOrUnknown(
          data['related_order_id']!,
          _relatedOrderIdMeta,
        ),
      );
    }
    if (data.containsKey('reverses_entry_id')) {
      context.handle(
        _reversesEntryIdMeta,
        reversesEntryId.isAcceptableOrUnknown(
          data['reverses_entry_id']!,
          _reversesEntryIdMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    if (data.containsKey('client_event_id')) {
      context.handle(
        _clientEventIdMeta,
        clientEventId.isAcceptableOrUnknown(
          data['client_event_id']!,
          _clientEventIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientEventIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LedgerEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      entryType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_type'],
      )!,
      amountKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_kurus'],
      )!,
      paymentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_type'],
      ),
      collectedByUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collected_by_user_id'],
      ),
      relatedOrderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}related_order_id'],
      ),
      reversesEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reverses_entry_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      ),
      clientEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_event_id'],
      )!,
    );
  }

  @override
  $LedgerEntriesTable createAlias(String alias) {
    return $LedgerEntriesTable(attachedDatabase, alias);
  }
}

class LedgerEntry extends DataClass implements Insertable<LedgerEntry> {
  final String id;
  final String? customerId;
  final String entryType;
  final int amountKurus;
  final String? paymentType;

  /// FAZ 4: tahsilatı KİM aldı (kasa devri mutabakatının dayanağı). Nullable + geriye null; kasa
  /// özeti etkilenmez (hâlâ payment_type bazlı). Kuryenin beklenen nakiti bu alandan hesaplanır.
  final String? collectedByUserId;
  final String? relatedOrderId;
  final String? reversesEntryId;
  final String? note;

  /// Gider kategorisi (Yakıt, Yemek…; dilim 6, 2026-12-11). Yalnız 'expense' satırında dolu;
  /// eski kayıtlarda null kalır ve "Diğer"e sürülmez (sunucu kısıtı da aynı).
  final String? category;
  final String occurredAt;
  final String? deviceId;
  final String clientEventId;
  const LedgerEntry({
    required this.id,
    this.customerId,
    required this.entryType,
    required this.amountKurus,
    this.paymentType,
    this.collectedByUserId,
    this.relatedOrderId,
    this.reversesEntryId,
    this.note,
    this.category,
    required this.occurredAt,
    this.deviceId,
    required this.clientEventId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    map['entry_type'] = Variable<String>(entryType);
    map['amount_kurus'] = Variable<int>(amountKurus);
    if (!nullToAbsent || paymentType != null) {
      map['payment_type'] = Variable<String>(paymentType);
    }
    if (!nullToAbsent || collectedByUserId != null) {
      map['collected_by_user_id'] = Variable<String>(collectedByUserId);
    }
    if (!nullToAbsent || relatedOrderId != null) {
      map['related_order_id'] = Variable<String>(relatedOrderId);
    }
    if (!nullToAbsent || reversesEntryId != null) {
      map['reverses_entry_id'] = Variable<String>(reversesEntryId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['occurred_at'] = Variable<String>(occurredAt);
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    map['client_event_id'] = Variable<String>(clientEventId);
    return map;
  }

  LedgerEntriesCompanion toCompanion(bool nullToAbsent) {
    return LedgerEntriesCompanion(
      id: Value(id),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      entryType: Value(entryType),
      amountKurus: Value(amountKurus),
      paymentType: paymentType == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentType),
      collectedByUserId: collectedByUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(collectedByUserId),
      relatedOrderId: relatedOrderId == null && nullToAbsent
          ? const Value.absent()
          : Value(relatedOrderId),
      reversesEntryId: reversesEntryId == null && nullToAbsent
          ? const Value.absent()
          : Value(reversesEntryId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      occurredAt: Value(occurredAt),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
      clientEventId: Value(clientEventId),
    );
  }

  factory LedgerEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerEntry(
      id: serializer.fromJson<String>(json['id']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      entryType: serializer.fromJson<String>(json['entryType']),
      amountKurus: serializer.fromJson<int>(json['amountKurus']),
      paymentType: serializer.fromJson<String?>(json['paymentType']),
      collectedByUserId: serializer.fromJson<String?>(
        json['collectedByUserId'],
      ),
      relatedOrderId: serializer.fromJson<String?>(json['relatedOrderId']),
      reversesEntryId: serializer.fromJson<String?>(json['reversesEntryId']),
      note: serializer.fromJson<String?>(json['note']),
      category: serializer.fromJson<String?>(json['category']),
      occurredAt: serializer.fromJson<String>(json['occurredAt']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
      clientEventId: serializer.fromJson<String>(json['clientEventId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'customerId': serializer.toJson<String?>(customerId),
      'entryType': serializer.toJson<String>(entryType),
      'amountKurus': serializer.toJson<int>(amountKurus),
      'paymentType': serializer.toJson<String?>(paymentType),
      'collectedByUserId': serializer.toJson<String?>(collectedByUserId),
      'relatedOrderId': serializer.toJson<String?>(relatedOrderId),
      'reversesEntryId': serializer.toJson<String?>(reversesEntryId),
      'note': serializer.toJson<String?>(note),
      'category': serializer.toJson<String?>(category),
      'occurredAt': serializer.toJson<String>(occurredAt),
      'deviceId': serializer.toJson<String?>(deviceId),
      'clientEventId': serializer.toJson<String>(clientEventId),
    };
  }

  LedgerEntry copyWith({
    String? id,
    Value<String?> customerId = const Value.absent(),
    String? entryType,
    int? amountKurus,
    Value<String?> paymentType = const Value.absent(),
    Value<String?> collectedByUserId = const Value.absent(),
    Value<String?> relatedOrderId = const Value.absent(),
    Value<String?> reversesEntryId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> category = const Value.absent(),
    String? occurredAt,
    Value<String?> deviceId = const Value.absent(),
    String? clientEventId,
  }) => LedgerEntry(
    id: id ?? this.id,
    customerId: customerId.present ? customerId.value : this.customerId,
    entryType: entryType ?? this.entryType,
    amountKurus: amountKurus ?? this.amountKurus,
    paymentType: paymentType.present ? paymentType.value : this.paymentType,
    collectedByUserId: collectedByUserId.present
        ? collectedByUserId.value
        : this.collectedByUserId,
    relatedOrderId: relatedOrderId.present
        ? relatedOrderId.value
        : this.relatedOrderId,
    reversesEntryId: reversesEntryId.present
        ? reversesEntryId.value
        : this.reversesEntryId,
    note: note.present ? note.value : this.note,
    category: category.present ? category.value : this.category,
    occurredAt: occurredAt ?? this.occurredAt,
    deviceId: deviceId.present ? deviceId.value : this.deviceId,
    clientEventId: clientEventId ?? this.clientEventId,
  );
  LedgerEntry copyWithCompanion(LedgerEntriesCompanion data) {
    return LedgerEntry(
      id: data.id.present ? data.id.value : this.id,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      entryType: data.entryType.present ? data.entryType.value : this.entryType,
      amountKurus: data.amountKurus.present
          ? data.amountKurus.value
          : this.amountKurus,
      paymentType: data.paymentType.present
          ? data.paymentType.value
          : this.paymentType,
      collectedByUserId: data.collectedByUserId.present
          ? data.collectedByUserId.value
          : this.collectedByUserId,
      relatedOrderId: data.relatedOrderId.present
          ? data.relatedOrderId.value
          : this.relatedOrderId,
      reversesEntryId: data.reversesEntryId.present
          ? data.reversesEntryId.value
          : this.reversesEntryId,
      note: data.note.present ? data.note.value : this.note,
      category: data.category.present ? data.category.value : this.category,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      clientEventId: data.clientEventId.present
          ? data.clientEventId.value
          : this.clientEventId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEntry(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('entryType: $entryType, ')
          ..write('amountKurus: $amountKurus, ')
          ..write('paymentType: $paymentType, ')
          ..write('collectedByUserId: $collectedByUserId, ')
          ..write('relatedOrderId: $relatedOrderId, ')
          ..write('reversesEntryId: $reversesEntryId, ')
          ..write('note: $note, ')
          ..write('category: $category, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('clientEventId: $clientEventId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    customerId,
    entryType,
    amountKurus,
    paymentType,
    collectedByUserId,
    relatedOrderId,
    reversesEntryId,
    note,
    category,
    occurredAt,
    deviceId,
    clientEventId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerEntry &&
          other.id == this.id &&
          other.customerId == this.customerId &&
          other.entryType == this.entryType &&
          other.amountKurus == this.amountKurus &&
          other.paymentType == this.paymentType &&
          other.collectedByUserId == this.collectedByUserId &&
          other.relatedOrderId == this.relatedOrderId &&
          other.reversesEntryId == this.reversesEntryId &&
          other.note == this.note &&
          other.category == this.category &&
          other.occurredAt == this.occurredAt &&
          other.deviceId == this.deviceId &&
          other.clientEventId == this.clientEventId);
}

class LedgerEntriesCompanion extends UpdateCompanion<LedgerEntry> {
  final Value<String> id;
  final Value<String?> customerId;
  final Value<String> entryType;
  final Value<int> amountKurus;
  final Value<String?> paymentType;
  final Value<String?> collectedByUserId;
  final Value<String?> relatedOrderId;
  final Value<String?> reversesEntryId;
  final Value<String?> note;
  final Value<String?> category;
  final Value<String> occurredAt;
  final Value<String?> deviceId;
  final Value<String> clientEventId;
  final Value<int> rowid;
  const LedgerEntriesCompanion({
    this.id = const Value.absent(),
    this.customerId = const Value.absent(),
    this.entryType = const Value.absent(),
    this.amountKurus = const Value.absent(),
    this.paymentType = const Value.absent(),
    this.collectedByUserId = const Value.absent(),
    this.relatedOrderId = const Value.absent(),
    this.reversesEntryId = const Value.absent(),
    this.note = const Value.absent(),
    this.category = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.clientEventId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgerEntriesCompanion.insert({
    required String id,
    this.customerId = const Value.absent(),
    required String entryType,
    required int amountKurus,
    this.paymentType = const Value.absent(),
    this.collectedByUserId = const Value.absent(),
    this.relatedOrderId = const Value.absent(),
    this.reversesEntryId = const Value.absent(),
    this.note = const Value.absent(),
    this.category = const Value.absent(),
    required String occurredAt,
    this.deviceId = const Value.absent(),
    required String clientEventId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entryType = Value(entryType),
       amountKurus = Value(amountKurus),
       occurredAt = Value(occurredAt),
       clientEventId = Value(clientEventId);
  static Insertable<LedgerEntry> custom({
    Expression<String>? id,
    Expression<String>? customerId,
    Expression<String>? entryType,
    Expression<int>? amountKurus,
    Expression<String>? paymentType,
    Expression<String>? collectedByUserId,
    Expression<String>? relatedOrderId,
    Expression<String>? reversesEntryId,
    Expression<String>? note,
    Expression<String>? category,
    Expression<String>? occurredAt,
    Expression<String>? deviceId,
    Expression<String>? clientEventId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerId != null) 'customer_id': customerId,
      if (entryType != null) 'entry_type': entryType,
      if (amountKurus != null) 'amount_kurus': amountKurus,
      if (paymentType != null) 'payment_type': paymentType,
      if (collectedByUserId != null) 'collected_by_user_id': collectedByUserId,
      if (relatedOrderId != null) 'related_order_id': relatedOrderId,
      if (reversesEntryId != null) 'reverses_entry_id': reversesEntryId,
      if (note != null) 'note': note,
      if (category != null) 'category': category,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (deviceId != null) 'device_id': deviceId,
      if (clientEventId != null) 'client_event_id': clientEventId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgerEntriesCompanion copyWith({
    Value<String>? id,
    Value<String?>? customerId,
    Value<String>? entryType,
    Value<int>? amountKurus,
    Value<String?>? paymentType,
    Value<String?>? collectedByUserId,
    Value<String?>? relatedOrderId,
    Value<String?>? reversesEntryId,
    Value<String?>? note,
    Value<String?>? category,
    Value<String>? occurredAt,
    Value<String?>? deviceId,
    Value<String>? clientEventId,
    Value<int>? rowid,
  }) {
    return LedgerEntriesCompanion(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      entryType: entryType ?? this.entryType,
      amountKurus: amountKurus ?? this.amountKurus,
      paymentType: paymentType ?? this.paymentType,
      collectedByUserId: collectedByUserId ?? this.collectedByUserId,
      relatedOrderId: relatedOrderId ?? this.relatedOrderId,
      reversesEntryId: reversesEntryId ?? this.reversesEntryId,
      note: note ?? this.note,
      category: category ?? this.category,
      occurredAt: occurredAt ?? this.occurredAt,
      deviceId: deviceId ?? this.deviceId,
      clientEventId: clientEventId ?? this.clientEventId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (entryType.present) {
      map['entry_type'] = Variable<String>(entryType.value);
    }
    if (amountKurus.present) {
      map['amount_kurus'] = Variable<int>(amountKurus.value);
    }
    if (paymentType.present) {
      map['payment_type'] = Variable<String>(paymentType.value);
    }
    if (collectedByUserId.present) {
      map['collected_by_user_id'] = Variable<String>(collectedByUserId.value);
    }
    if (relatedOrderId.present) {
      map['related_order_id'] = Variable<String>(relatedOrderId.value);
    }
    if (reversesEntryId.present) {
      map['reverses_entry_id'] = Variable<String>(reversesEntryId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<String>(occurredAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (clientEventId.present) {
      map['client_event_id'] = Variable<String>(clientEventId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEntriesCompanion(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('entryType: $entryType, ')
          ..write('amountKurus: $amountKurus, ')
          ..write('paymentType: $paymentType, ')
          ..write('collectedByUserId: $collectedByUserId, ')
          ..write('relatedOrderId: $relatedOrderId, ')
          ..write('reversesEntryId: $reversesEntryId, ')
          ..write('note: $note, ')
          ..write('category: $category, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('clientEventId: $clientEventId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CashHandoversTable extends CashHandovers
    with TableInfo<$CashHandoversTable, CashHandover> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashHandoversTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromUserIdMeta = const VerificationMeta(
    'fromUserId',
  );
  @override
  late final GeneratedColumn<String> fromUserId = GeneratedColumn<String>(
    'from_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toUserIdMeta = const VerificationMeta(
    'toUserId',
  );
  @override
  late final GeneratedColumn<String> toUserId = GeneratedColumn<String>(
    'to_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countedCashKurusMeta = const VerificationMeta(
    'countedCashKurus',
  );
  @override
  late final GeneratedColumn<int> countedCashKurus = GeneratedColumn<int>(
    'counted_cash_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedCashKurusMeta = const VerificationMeta(
    'expectedCashKurus',
  );
  @override
  late final GeneratedColumn<int> expectedCashKurus = GeneratedColumn<int>(
    'expected_cash_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diffKurusMeta = const VerificationMeta(
    'diffKurus',
  );
  @override
  late final GeneratedColumn<int> diffKurus = GeneratedColumn<int>(
    'diff_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<String> periodStart = GeneratedColumn<String>(
    'period_start',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reversesHandoverIdMeta =
      const VerificationMeta('reversesHandoverId');
  @override
  late final GeneratedColumn<String> reversesHandoverId =
      GeneratedColumn<String>(
        'reverses_handover_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<String> occurredAt = GeneratedColumn<String>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fromUserId,
    toUserId,
    countedCashKurus,
    expectedCashKurus,
    diffKurus,
    periodStart,
    reversesHandoverId,
    occurredAt,
    deviceId,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_handovers';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashHandover> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('from_user_id')) {
      context.handle(
        _fromUserIdMeta,
        fromUserId.isAcceptableOrUnknown(
          data['from_user_id']!,
          _fromUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fromUserIdMeta);
    }
    if (data.containsKey('to_user_id')) {
      context.handle(
        _toUserIdMeta,
        toUserId.isAcceptableOrUnknown(data['to_user_id']!, _toUserIdMeta),
      );
    }
    if (data.containsKey('counted_cash_kurus')) {
      context.handle(
        _countedCashKurusMeta,
        countedCashKurus.isAcceptableOrUnknown(
          data['counted_cash_kurus']!,
          _countedCashKurusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_countedCashKurusMeta);
    }
    if (data.containsKey('expected_cash_kurus')) {
      context.handle(
        _expectedCashKurusMeta,
        expectedCashKurus.isAcceptableOrUnknown(
          data['expected_cash_kurus']!,
          _expectedCashKurusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedCashKurusMeta);
    }
    if (data.containsKey('diff_kurus')) {
      context.handle(
        _diffKurusMeta,
        diffKurus.isAcceptableOrUnknown(data['diff_kurus']!, _diffKurusMeta),
      );
    } else if (isInserting) {
      context.missing(_diffKurusMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    }
    if (data.containsKey('reverses_handover_id')) {
      context.handle(
        _reversesHandoverIdMeta,
        reversesHandoverId.isAcceptableOrUnknown(
          data['reverses_handover_id']!,
          _reversesHandoverIdMeta,
        ),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashHandover map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashHandover(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fromUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_user_id'],
      )!,
      toUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_user_id'],
      ),
      countedCashKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}counted_cash_kurus'],
      )!,
      expectedCashKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_cash_kurus'],
      )!,
      diffKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diff_kurus'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_start'],
      ),
      reversesHandoverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reverses_handover_id'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $CashHandoversTable createAlias(String alias) {
    return $CashHandoversTable(attachedDatabase, alias);
  }
}

class CashHandover extends DataClass implements Insertable<CashHandover> {
  final String id;
  final String fromUserId;
  final String? toUserId;
  final int countedCashKurus;
  final int expectedCashKurus;
  final int diffKurus;
  final String? periodStart;

  /// İPTAL KAYDI (kullanıcı kararı 2026-08-13): dolu ise bu satır bir devri GERİ ALIR ve iptal
  /// edilen devrin id'sini taşır. `ledger_entries.reversesEntryId` deseninin birebir aynısı.
  ///
  /// NEDEN KOLON, NEDEN SİLME DEĞİL: BRIEF kırmızı çizgi #2 — para kayıtları silinmez/ezilmez.
  /// Yanlış alınmış bir ara tahsilat gerçekten OLMUŞ bir olaydır (patron kuryeden para aldı,
  /// sonra iade etti); satırı yok etmek defterin "ne olduğunu" değil "ne olduğunu sandığımızı"
  /// anlatır hâle getirirdi. İptal, ters işaretli İKİNCİ bir satırdır: orijinal kanıt olarak
  /// yerinde durur, toplam kendiliğinden düzelir.
  ///
  /// NEDEN `day_closings.cash_handover_id` gibi İLİŞKİDEN türetilemedi: orada ilişkinin sahibi
  /// KARŞI TARAFTIR (kapanış deviri işaret eder) ve o yüzden kolon gereksizdi. Burada geri alan
  /// da alınan da aynı tablodadır; ilişkiyi taşıyacak başka bir yer yok.
  final String? reversesHandoverId;
  final String occurredAt;
  final String? deviceId;
  final String? note;
  const CashHandover({
    required this.id,
    required this.fromUserId,
    this.toUserId,
    required this.countedCashKurus,
    required this.expectedCashKurus,
    required this.diffKurus,
    this.periodStart,
    this.reversesHandoverId,
    required this.occurredAt,
    this.deviceId,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['from_user_id'] = Variable<String>(fromUserId);
    if (!nullToAbsent || toUserId != null) {
      map['to_user_id'] = Variable<String>(toUserId);
    }
    map['counted_cash_kurus'] = Variable<int>(countedCashKurus);
    map['expected_cash_kurus'] = Variable<int>(expectedCashKurus);
    map['diff_kurus'] = Variable<int>(diffKurus);
    if (!nullToAbsent || periodStart != null) {
      map['period_start'] = Variable<String>(periodStart);
    }
    if (!nullToAbsent || reversesHandoverId != null) {
      map['reverses_handover_id'] = Variable<String>(reversesHandoverId);
    }
    map['occurred_at'] = Variable<String>(occurredAt);
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  CashHandoversCompanion toCompanion(bool nullToAbsent) {
    return CashHandoversCompanion(
      id: Value(id),
      fromUserId: Value(fromUserId),
      toUserId: toUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(toUserId),
      countedCashKurus: Value(countedCashKurus),
      expectedCashKurus: Value(expectedCashKurus),
      diffKurus: Value(diffKurus),
      periodStart: periodStart == null && nullToAbsent
          ? const Value.absent()
          : Value(periodStart),
      reversesHandoverId: reversesHandoverId == null && nullToAbsent
          ? const Value.absent()
          : Value(reversesHandoverId),
      occurredAt: Value(occurredAt),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory CashHandover.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashHandover(
      id: serializer.fromJson<String>(json['id']),
      fromUserId: serializer.fromJson<String>(json['fromUserId']),
      toUserId: serializer.fromJson<String?>(json['toUserId']),
      countedCashKurus: serializer.fromJson<int>(json['countedCashKurus']),
      expectedCashKurus: serializer.fromJson<int>(json['expectedCashKurus']),
      diffKurus: serializer.fromJson<int>(json['diffKurus']),
      periodStart: serializer.fromJson<String?>(json['periodStart']),
      reversesHandoverId: serializer.fromJson<String?>(
        json['reversesHandoverId'],
      ),
      occurredAt: serializer.fromJson<String>(json['occurredAt']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fromUserId': serializer.toJson<String>(fromUserId),
      'toUserId': serializer.toJson<String?>(toUserId),
      'countedCashKurus': serializer.toJson<int>(countedCashKurus),
      'expectedCashKurus': serializer.toJson<int>(expectedCashKurus),
      'diffKurus': serializer.toJson<int>(diffKurus),
      'periodStart': serializer.toJson<String?>(periodStart),
      'reversesHandoverId': serializer.toJson<String?>(reversesHandoverId),
      'occurredAt': serializer.toJson<String>(occurredAt),
      'deviceId': serializer.toJson<String?>(deviceId),
      'note': serializer.toJson<String?>(note),
    };
  }

  CashHandover copyWith({
    String? id,
    String? fromUserId,
    Value<String?> toUserId = const Value.absent(),
    int? countedCashKurus,
    int? expectedCashKurus,
    int? diffKurus,
    Value<String?> periodStart = const Value.absent(),
    Value<String?> reversesHandoverId = const Value.absent(),
    String? occurredAt,
    Value<String?> deviceId = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => CashHandover(
    id: id ?? this.id,
    fromUserId: fromUserId ?? this.fromUserId,
    toUserId: toUserId.present ? toUserId.value : this.toUserId,
    countedCashKurus: countedCashKurus ?? this.countedCashKurus,
    expectedCashKurus: expectedCashKurus ?? this.expectedCashKurus,
    diffKurus: diffKurus ?? this.diffKurus,
    periodStart: periodStart.present ? periodStart.value : this.periodStart,
    reversesHandoverId: reversesHandoverId.present
        ? reversesHandoverId.value
        : this.reversesHandoverId,
    occurredAt: occurredAt ?? this.occurredAt,
    deviceId: deviceId.present ? deviceId.value : this.deviceId,
    note: note.present ? note.value : this.note,
  );
  CashHandover copyWithCompanion(CashHandoversCompanion data) {
    return CashHandover(
      id: data.id.present ? data.id.value : this.id,
      fromUserId: data.fromUserId.present
          ? data.fromUserId.value
          : this.fromUserId,
      toUserId: data.toUserId.present ? data.toUserId.value : this.toUserId,
      countedCashKurus: data.countedCashKurus.present
          ? data.countedCashKurus.value
          : this.countedCashKurus,
      expectedCashKurus: data.expectedCashKurus.present
          ? data.expectedCashKurus.value
          : this.expectedCashKurus,
      diffKurus: data.diffKurus.present ? data.diffKurus.value : this.diffKurus,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      reversesHandoverId: data.reversesHandoverId.present
          ? data.reversesHandoverId.value
          : this.reversesHandoverId,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashHandover(')
          ..write('id: $id, ')
          ..write('fromUserId: $fromUserId, ')
          ..write('toUserId: $toUserId, ')
          ..write('countedCashKurus: $countedCashKurus, ')
          ..write('expectedCashKurus: $expectedCashKurus, ')
          ..write('diffKurus: $diffKurus, ')
          ..write('periodStart: $periodStart, ')
          ..write('reversesHandoverId: $reversesHandoverId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fromUserId,
    toUserId,
    countedCashKurus,
    expectedCashKurus,
    diffKurus,
    periodStart,
    reversesHandoverId,
    occurredAt,
    deviceId,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashHandover &&
          other.id == this.id &&
          other.fromUserId == this.fromUserId &&
          other.toUserId == this.toUserId &&
          other.countedCashKurus == this.countedCashKurus &&
          other.expectedCashKurus == this.expectedCashKurus &&
          other.diffKurus == this.diffKurus &&
          other.periodStart == this.periodStart &&
          other.reversesHandoverId == this.reversesHandoverId &&
          other.occurredAt == this.occurredAt &&
          other.deviceId == this.deviceId &&
          other.note == this.note);
}

class CashHandoversCompanion extends UpdateCompanion<CashHandover> {
  final Value<String> id;
  final Value<String> fromUserId;
  final Value<String?> toUserId;
  final Value<int> countedCashKurus;
  final Value<int> expectedCashKurus;
  final Value<int> diffKurus;
  final Value<String?> periodStart;
  final Value<String?> reversesHandoverId;
  final Value<String> occurredAt;
  final Value<String?> deviceId;
  final Value<String?> note;
  final Value<int> rowid;
  const CashHandoversCompanion({
    this.id = const Value.absent(),
    this.fromUserId = const Value.absent(),
    this.toUserId = const Value.absent(),
    this.countedCashKurus = const Value.absent(),
    this.expectedCashKurus = const Value.absent(),
    this.diffKurus = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.reversesHandoverId = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CashHandoversCompanion.insert({
    required String id,
    required String fromUserId,
    this.toUserId = const Value.absent(),
    required int countedCashKurus,
    required int expectedCashKurus,
    required int diffKurus,
    this.periodStart = const Value.absent(),
    this.reversesHandoverId = const Value.absent(),
    required String occurredAt,
    this.deviceId = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fromUserId = Value(fromUserId),
       countedCashKurus = Value(countedCashKurus),
       expectedCashKurus = Value(expectedCashKurus),
       diffKurus = Value(diffKurus),
       occurredAt = Value(occurredAt);
  static Insertable<CashHandover> custom({
    Expression<String>? id,
    Expression<String>? fromUserId,
    Expression<String>? toUserId,
    Expression<int>? countedCashKurus,
    Expression<int>? expectedCashKurus,
    Expression<int>? diffKurus,
    Expression<String>? periodStart,
    Expression<String>? reversesHandoverId,
    Expression<String>? occurredAt,
    Expression<String>? deviceId,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fromUserId != null) 'from_user_id': fromUserId,
      if (toUserId != null) 'to_user_id': toUserId,
      if (countedCashKurus != null) 'counted_cash_kurus': countedCashKurus,
      if (expectedCashKurus != null) 'expected_cash_kurus': expectedCashKurus,
      if (diffKurus != null) 'diff_kurus': diffKurus,
      if (periodStart != null) 'period_start': periodStart,
      if (reversesHandoverId != null)
        'reverses_handover_id': reversesHandoverId,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (deviceId != null) 'device_id': deviceId,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CashHandoversCompanion copyWith({
    Value<String>? id,
    Value<String>? fromUserId,
    Value<String?>? toUserId,
    Value<int>? countedCashKurus,
    Value<int>? expectedCashKurus,
    Value<int>? diffKurus,
    Value<String?>? periodStart,
    Value<String?>? reversesHandoverId,
    Value<String>? occurredAt,
    Value<String?>? deviceId,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return CashHandoversCompanion(
      id: id ?? this.id,
      fromUserId: fromUserId ?? this.fromUserId,
      toUserId: toUserId ?? this.toUserId,
      countedCashKurus: countedCashKurus ?? this.countedCashKurus,
      expectedCashKurus: expectedCashKurus ?? this.expectedCashKurus,
      diffKurus: diffKurus ?? this.diffKurus,
      periodStart: periodStart ?? this.periodStart,
      reversesHandoverId: reversesHandoverId ?? this.reversesHandoverId,
      occurredAt: occurredAt ?? this.occurredAt,
      deviceId: deviceId ?? this.deviceId,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fromUserId.present) {
      map['from_user_id'] = Variable<String>(fromUserId.value);
    }
    if (toUserId.present) {
      map['to_user_id'] = Variable<String>(toUserId.value);
    }
    if (countedCashKurus.present) {
      map['counted_cash_kurus'] = Variable<int>(countedCashKurus.value);
    }
    if (expectedCashKurus.present) {
      map['expected_cash_kurus'] = Variable<int>(expectedCashKurus.value);
    }
    if (diffKurus.present) {
      map['diff_kurus'] = Variable<int>(diffKurus.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<String>(periodStart.value);
    }
    if (reversesHandoverId.present) {
      map['reverses_handover_id'] = Variable<String>(reversesHandoverId.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<String>(occurredAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashHandoversCompanion(')
          ..write('id: $id, ')
          ..write('fromUserId: $fromUserId, ')
          ..write('toUserId: $toUserId, ')
          ..write('countedCashKurus: $countedCashKurus, ')
          ..write('expectedCashKurus: $expectedCashKurus, ')
          ..write('diffKurus: $diffKurus, ')
          ..write('periodStart: $periodStart, ')
          ..write('reversesHandoverId: $reversesHandoverId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courierCanCustomersMeta =
      const VerificationMeta('courierCanCustomers');
  @override
  late final GeneratedColumn<bool> courierCanCustomers = GeneratedColumn<bool>(
    'courier_can_customers',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_can_customers" IN (0, 1))',
    ),
  );
  static const VerificationMeta _courierCanOrdersMeta = const VerificationMeta(
    'courierCanOrders',
  );
  @override
  late final GeneratedColumn<bool> courierCanOrders = GeneratedColumn<bool>(
    'courier_can_orders',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_can_orders" IN (0, 1))',
    ),
  );
  static const VerificationMeta _courierCanCollectMeta = const VerificationMeta(
    'courierCanCollect',
  );
  @override
  late final GeneratedColumn<bool> courierCanCollect = GeneratedColumn<bool>(
    'courier_can_collect',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_can_collect" IN (0, 1))',
    ),
  );
  static const VerificationMeta _courierCanDiscountMeta =
      const VerificationMeta('courierCanDiscount');
  @override
  late final GeneratedColumn<bool> courierCanDiscount = GeneratedColumn<bool>(
    'courier_can_discount',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_can_discount" IN (0, 1))',
    ),
  );
  static const VerificationMeta _courierCanDayEndMeta = const VerificationMeta(
    'courierCanDayEnd',
  );
  @override
  late final GeneratedColumn<bool> courierCanDayEnd = GeneratedColumn<bool>(
    'courier_can_day_end',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_can_day_end" IN (0, 1))',
    ),
  );
  static const VerificationMeta _courierCanSeeAllOrdersMeta =
      const VerificationMeta('courierCanSeeAllOrders');
  @override
  late final GeneratedColumn<bool> courierCanSeeAllOrders =
      GeneratedColumn<bool>(
        'courier_can_see_all_orders',
        aliasedName,
        true,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("courier_can_see_all_orders" IN (0, 1))',
        ),
      );
  static const VerificationMeta _courierCanViewHistoryMeta =
      const VerificationMeta('courierCanViewHistory');
  @override
  late final GeneratedColumn<bool> courierCanViewHistory =
      GeneratedColumn<bool>(
        'courier_can_view_history',
        aliasedName,
        true,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("courier_can_view_history" IN (0, 1))',
        ),
      );
  static const VerificationMeta _courierCanExpenseMeta = const VerificationMeta(
    'courierCanExpense',
  );
  @override
  late final GeneratedColumn<bool> courierCanExpense = GeneratedColumn<bool>(
    'courier_can_expense',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_can_expense" IN (0, 1))',
    ),
  );
  static const VerificationMeta _courierPhoneMaskMeta = const VerificationMeta(
    'courierPhoneMask',
  );
  @override
  late final GeneratedColumn<bool> courierPhoneMask = GeneratedColumn<bool>(
    'courier_phone_mask',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_phone_mask" IN (0, 1))',
    ),
  );
  static const VerificationMeta _courierCanCustomerLedgerMeta =
      const VerificationMeta('courierCanCustomerLedger');
  @override
  late final GeneratedColumn<bool> courierCanCustomerLedger =
      GeneratedColumn<bool>(
        'courier_can_customer_ledger',
        aliasedName,
        true,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("courier_can_customer_ledger" IN (0, 1))',
        ),
      );
  static const VerificationMeta _courierCanDebtReminderMeta =
      const VerificationMeta('courierCanDebtReminder');
  @override
  late final GeneratedColumn<bool> courierCanDebtReminder =
      GeneratedColumn<bool>(
        'courier_can_debt_reminder',
        aliasedName,
        true,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("courier_can_debt_reminder" IN (0, 1))',
        ),
      );
  static const VerificationMeta _courierCanToggleStockMeta =
      const VerificationMeta('courierCanToggleStock');
  @override
  late final GeneratedColumn<bool> courierCanToggleStock =
      GeneratedColumn<bool>(
        'courier_can_toggle_stock',
        aliasedName,
        true,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("courier_can_toggle_stock" IN (0, 1))',
        ),
      );
  static const VerificationMeta _courierCanCallLogMeta = const VerificationMeta(
    'courierCanCallLog',
  );
  @override
  late final GeneratedColumn<bool> courierCanCallLog = GeneratedColumn<bool>(
    'courier_can_call_log',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_can_call_log" IN (0, 1))',
    ),
  );
  static const VerificationMeta _courierCanSeeAllCustomersMeta =
      const VerificationMeta('courierCanSeeAllCustomers');
  @override
  late final GeneratedColumn<bool> courierCanSeeAllCustomers =
      GeneratedColumn<bool>(
        'courier_can_see_all_customers',
        aliasedName,
        true,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("courier_can_see_all_customers" IN (0, 1))',
        ),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    role,
    status,
    username,
    phone,
    courierCanCustomers,
    courierCanOrders,
    courierCanCollect,
    courierCanDiscount,
    courierCanDayEnd,
    courierCanSeeAllOrders,
    courierCanViewHistory,
    courierCanExpense,
    courierPhoneMask,
    courierCanCustomerLedger,
    courierCanDebtReminder,
    courierCanToggleStock,
    courierCanCallLog,
    courierCanSeeAllCustomers,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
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
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('courier_can_customers')) {
      context.handle(
        _courierCanCustomersMeta,
        courierCanCustomers.isAcceptableOrUnknown(
          data['courier_can_customers']!,
          _courierCanCustomersMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_orders')) {
      context.handle(
        _courierCanOrdersMeta,
        courierCanOrders.isAcceptableOrUnknown(
          data['courier_can_orders']!,
          _courierCanOrdersMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_collect')) {
      context.handle(
        _courierCanCollectMeta,
        courierCanCollect.isAcceptableOrUnknown(
          data['courier_can_collect']!,
          _courierCanCollectMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_discount')) {
      context.handle(
        _courierCanDiscountMeta,
        courierCanDiscount.isAcceptableOrUnknown(
          data['courier_can_discount']!,
          _courierCanDiscountMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_day_end')) {
      context.handle(
        _courierCanDayEndMeta,
        courierCanDayEnd.isAcceptableOrUnknown(
          data['courier_can_day_end']!,
          _courierCanDayEndMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_see_all_orders')) {
      context.handle(
        _courierCanSeeAllOrdersMeta,
        courierCanSeeAllOrders.isAcceptableOrUnknown(
          data['courier_can_see_all_orders']!,
          _courierCanSeeAllOrdersMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_view_history')) {
      context.handle(
        _courierCanViewHistoryMeta,
        courierCanViewHistory.isAcceptableOrUnknown(
          data['courier_can_view_history']!,
          _courierCanViewHistoryMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_expense')) {
      context.handle(
        _courierCanExpenseMeta,
        courierCanExpense.isAcceptableOrUnknown(
          data['courier_can_expense']!,
          _courierCanExpenseMeta,
        ),
      );
    }
    if (data.containsKey('courier_phone_mask')) {
      context.handle(
        _courierPhoneMaskMeta,
        courierPhoneMask.isAcceptableOrUnknown(
          data['courier_phone_mask']!,
          _courierPhoneMaskMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_customer_ledger')) {
      context.handle(
        _courierCanCustomerLedgerMeta,
        courierCanCustomerLedger.isAcceptableOrUnknown(
          data['courier_can_customer_ledger']!,
          _courierCanCustomerLedgerMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_debt_reminder')) {
      context.handle(
        _courierCanDebtReminderMeta,
        courierCanDebtReminder.isAcceptableOrUnknown(
          data['courier_can_debt_reminder']!,
          _courierCanDebtReminderMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_toggle_stock')) {
      context.handle(
        _courierCanToggleStockMeta,
        courierCanToggleStock.isAcceptableOrUnknown(
          data['courier_can_toggle_stock']!,
          _courierCanToggleStockMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_call_log')) {
      context.handle(
        _courierCanCallLogMeta,
        courierCanCallLog.isAcceptableOrUnknown(
          data['courier_can_call_log']!,
          _courierCanCallLogMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_see_all_customers')) {
      context.handle(
        _courierCanSeeAllCustomersMeta,
        courierCanSeeAllCustomers.isAcceptableOrUnknown(
          data['courier_can_see_all_customers']!,
          _courierCanSeeAllCustomersMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      courierCanCustomers: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_customers'],
      ),
      courierCanOrders: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_orders'],
      ),
      courierCanCollect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_collect'],
      ),
      courierCanDiscount: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_discount'],
      ),
      courierCanDayEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_day_end'],
      ),
      courierCanSeeAllOrders: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_see_all_orders'],
      ),
      courierCanViewHistory: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_view_history'],
      ),
      courierCanExpense: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_expense'],
      ),
      courierPhoneMask: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_phone_mask'],
      ),
      courierCanCustomerLedger: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_customer_ledger'],
      ),
      courierCanDebtReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_debt_reminder'],
      ),
      courierCanToggleStock: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_toggle_stock'],
      ),
      courierCanCallLog: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_call_log'],
      ),
      courierCanSeeAllCustomers: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_see_all_customers'],
      ),
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final String id;
  final String name;
  final String role;
  final String status;

  /// Kullanıcının GİRİŞ ADI (kullanıcı isteği 2026-08-04 — Kuryeler ekranı gösterir ve düzenler).
  /// Sır değildir: patron kuryeye zaten kendisi söyler, unuttuğunda soracağı yer burasıdır.
  /// PAROLA BURADA YOK ve hiç olmayacak — parola yalnız YAZILIR (`/team/{id}/credentials`),
  /// hiçbir yönde okunmaz. Eski sunucu alanı göndermezse boş kalır.
  final String username;

  /// Kurye telefonu (tasarım: Kuryeler ekranı gösterir/düzenler). Bayinin KENDİ personel iletişim
  /// bilgisidir; e-posta/parola hâlâ sunucuda kalır ve team bloğuna hiç girmez.
  final String? phone;
  final bool? courierCanCustomers;
  final bool? courierCanOrders;
  final bool? courierCanCollect;
  final bool? courierCanDiscount;
  final bool? courierCanDayEnd;
  final bool? courierCanSeeAllOrders;
  final bool? courierCanViewHistory;
  final bool? courierCanExpense;
  final bool? courierPhoneMask;
  final bool? courierCanCustomerLedger;
  final bool? courierCanDebtReminder;
  final bool? courierCanToggleStock;
  final bool? courierCanCallLog;

  /// v27 (2026-08-22) — kurye TÜM müşterileri görebilir mi. `null` = bayi varsayılanını devral.
  /// Gerekçe [TenantSettings.courierCanSeeAllCustomers] üzerinde.
  final bool? courierCanSeeAllCustomers;
  const User({
    required this.id,
    required this.name,
    required this.role,
    required this.status,
    required this.username,
    this.phone,
    this.courierCanCustomers,
    this.courierCanOrders,
    this.courierCanCollect,
    this.courierCanDiscount,
    this.courierCanDayEnd,
    this.courierCanSeeAllOrders,
    this.courierCanViewHistory,
    this.courierCanExpense,
    this.courierPhoneMask,
    this.courierCanCustomerLedger,
    this.courierCanDebtReminder,
    this.courierCanToggleStock,
    this.courierCanCallLog,
    this.courierCanSeeAllCustomers,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['role'] = Variable<String>(role);
    map['status'] = Variable<String>(status);
    map['username'] = Variable<String>(username);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || courierCanCustomers != null) {
      map['courier_can_customers'] = Variable<bool>(courierCanCustomers);
    }
    if (!nullToAbsent || courierCanOrders != null) {
      map['courier_can_orders'] = Variable<bool>(courierCanOrders);
    }
    if (!nullToAbsent || courierCanCollect != null) {
      map['courier_can_collect'] = Variable<bool>(courierCanCollect);
    }
    if (!nullToAbsent || courierCanDiscount != null) {
      map['courier_can_discount'] = Variable<bool>(courierCanDiscount);
    }
    if (!nullToAbsent || courierCanDayEnd != null) {
      map['courier_can_day_end'] = Variable<bool>(courierCanDayEnd);
    }
    if (!nullToAbsent || courierCanSeeAllOrders != null) {
      map['courier_can_see_all_orders'] = Variable<bool>(
        courierCanSeeAllOrders,
      );
    }
    if (!nullToAbsent || courierCanViewHistory != null) {
      map['courier_can_view_history'] = Variable<bool>(courierCanViewHistory);
    }
    if (!nullToAbsent || courierCanExpense != null) {
      map['courier_can_expense'] = Variable<bool>(courierCanExpense);
    }
    if (!nullToAbsent || courierPhoneMask != null) {
      map['courier_phone_mask'] = Variable<bool>(courierPhoneMask);
    }
    if (!nullToAbsent || courierCanCustomerLedger != null) {
      map['courier_can_customer_ledger'] = Variable<bool>(
        courierCanCustomerLedger,
      );
    }
    if (!nullToAbsent || courierCanDebtReminder != null) {
      map['courier_can_debt_reminder'] = Variable<bool>(courierCanDebtReminder);
    }
    if (!nullToAbsent || courierCanToggleStock != null) {
      map['courier_can_toggle_stock'] = Variable<bool>(courierCanToggleStock);
    }
    if (!nullToAbsent || courierCanCallLog != null) {
      map['courier_can_call_log'] = Variable<bool>(courierCanCallLog);
    }
    if (!nullToAbsent || courierCanSeeAllCustomers != null) {
      map['courier_can_see_all_customers'] = Variable<bool>(
        courierCanSeeAllCustomers,
      );
    }
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      name: Value(name),
      role: Value(role),
      status: Value(status),
      username: Value(username),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      courierCanCustomers: courierCanCustomers == null && nullToAbsent
          ? const Value.absent()
          : Value(courierCanCustomers),
      courierCanOrders: courierCanOrders == null && nullToAbsent
          ? const Value.absent()
          : Value(courierCanOrders),
      courierCanCollect: courierCanCollect == null && nullToAbsent
          ? const Value.absent()
          : Value(courierCanCollect),
      courierCanDiscount: courierCanDiscount == null && nullToAbsent
          ? const Value.absent()
          : Value(courierCanDiscount),
      courierCanDayEnd: courierCanDayEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(courierCanDayEnd),
      courierCanSeeAllOrders: courierCanSeeAllOrders == null && nullToAbsent
          ? const Value.absent()
          : Value(courierCanSeeAllOrders),
      courierCanViewHistory: courierCanViewHistory == null && nullToAbsent
          ? const Value.absent()
          : Value(courierCanViewHistory),
      courierCanExpense: courierCanExpense == null && nullToAbsent
          ? const Value.absent()
          : Value(courierCanExpense),
      courierPhoneMask: courierPhoneMask == null && nullToAbsent
          ? const Value.absent()
          : Value(courierPhoneMask),
      courierCanCustomerLedger: courierCanCustomerLedger == null && nullToAbsent
          ? const Value.absent()
          : Value(courierCanCustomerLedger),
      courierCanDebtReminder: courierCanDebtReminder == null && nullToAbsent
          ? const Value.absent()
          : Value(courierCanDebtReminder),
      courierCanToggleStock: courierCanToggleStock == null && nullToAbsent
          ? const Value.absent()
          : Value(courierCanToggleStock),
      courierCanCallLog: courierCanCallLog == null && nullToAbsent
          ? const Value.absent()
          : Value(courierCanCallLog),
      courierCanSeeAllCustomers:
          courierCanSeeAllCustomers == null && nullToAbsent
          ? const Value.absent()
          : Value(courierCanSeeAllCustomers),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      role: serializer.fromJson<String>(json['role']),
      status: serializer.fromJson<String>(json['status']),
      username: serializer.fromJson<String>(json['username']),
      phone: serializer.fromJson<String?>(json['phone']),
      courierCanCustomers: serializer.fromJson<bool?>(
        json['courierCanCustomers'],
      ),
      courierCanOrders: serializer.fromJson<bool?>(json['courierCanOrders']),
      courierCanCollect: serializer.fromJson<bool?>(json['courierCanCollect']),
      courierCanDiscount: serializer.fromJson<bool?>(
        json['courierCanDiscount'],
      ),
      courierCanDayEnd: serializer.fromJson<bool?>(json['courierCanDayEnd']),
      courierCanSeeAllOrders: serializer.fromJson<bool?>(
        json['courierCanSeeAllOrders'],
      ),
      courierCanViewHistory: serializer.fromJson<bool?>(
        json['courierCanViewHistory'],
      ),
      courierCanExpense: serializer.fromJson<bool?>(json['courierCanExpense']),
      courierPhoneMask: serializer.fromJson<bool?>(json['courierPhoneMask']),
      courierCanCustomerLedger: serializer.fromJson<bool?>(
        json['courierCanCustomerLedger'],
      ),
      courierCanDebtReminder: serializer.fromJson<bool?>(
        json['courierCanDebtReminder'],
      ),
      courierCanToggleStock: serializer.fromJson<bool?>(
        json['courierCanToggleStock'],
      ),
      courierCanCallLog: serializer.fromJson<bool?>(json['courierCanCallLog']),
      courierCanSeeAllCustomers: serializer.fromJson<bool?>(
        json['courierCanSeeAllCustomers'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'role': serializer.toJson<String>(role),
      'status': serializer.toJson<String>(status),
      'username': serializer.toJson<String>(username),
      'phone': serializer.toJson<String?>(phone),
      'courierCanCustomers': serializer.toJson<bool?>(courierCanCustomers),
      'courierCanOrders': serializer.toJson<bool?>(courierCanOrders),
      'courierCanCollect': serializer.toJson<bool?>(courierCanCollect),
      'courierCanDiscount': serializer.toJson<bool?>(courierCanDiscount),
      'courierCanDayEnd': serializer.toJson<bool?>(courierCanDayEnd),
      'courierCanSeeAllOrders': serializer.toJson<bool?>(
        courierCanSeeAllOrders,
      ),
      'courierCanViewHistory': serializer.toJson<bool?>(courierCanViewHistory),
      'courierCanExpense': serializer.toJson<bool?>(courierCanExpense),
      'courierPhoneMask': serializer.toJson<bool?>(courierPhoneMask),
      'courierCanCustomerLedger': serializer.toJson<bool?>(
        courierCanCustomerLedger,
      ),
      'courierCanDebtReminder': serializer.toJson<bool?>(
        courierCanDebtReminder,
      ),
      'courierCanToggleStock': serializer.toJson<bool?>(courierCanToggleStock),
      'courierCanCallLog': serializer.toJson<bool?>(courierCanCallLog),
      'courierCanSeeAllCustomers': serializer.toJson<bool?>(
        courierCanSeeAllCustomers,
      ),
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? role,
    String? status,
    String? username,
    Value<String?> phone = const Value.absent(),
    Value<bool?> courierCanCustomers = const Value.absent(),
    Value<bool?> courierCanOrders = const Value.absent(),
    Value<bool?> courierCanCollect = const Value.absent(),
    Value<bool?> courierCanDiscount = const Value.absent(),
    Value<bool?> courierCanDayEnd = const Value.absent(),
    Value<bool?> courierCanSeeAllOrders = const Value.absent(),
    Value<bool?> courierCanViewHistory = const Value.absent(),
    Value<bool?> courierCanExpense = const Value.absent(),
    Value<bool?> courierPhoneMask = const Value.absent(),
    Value<bool?> courierCanCustomerLedger = const Value.absent(),
    Value<bool?> courierCanDebtReminder = const Value.absent(),
    Value<bool?> courierCanToggleStock = const Value.absent(),
    Value<bool?> courierCanCallLog = const Value.absent(),
    Value<bool?> courierCanSeeAllCustomers = const Value.absent(),
  }) => User(
    id: id ?? this.id,
    name: name ?? this.name,
    role: role ?? this.role,
    status: status ?? this.status,
    username: username ?? this.username,
    phone: phone.present ? phone.value : this.phone,
    courierCanCustomers: courierCanCustomers.present
        ? courierCanCustomers.value
        : this.courierCanCustomers,
    courierCanOrders: courierCanOrders.present
        ? courierCanOrders.value
        : this.courierCanOrders,
    courierCanCollect: courierCanCollect.present
        ? courierCanCollect.value
        : this.courierCanCollect,
    courierCanDiscount: courierCanDiscount.present
        ? courierCanDiscount.value
        : this.courierCanDiscount,
    courierCanDayEnd: courierCanDayEnd.present
        ? courierCanDayEnd.value
        : this.courierCanDayEnd,
    courierCanSeeAllOrders: courierCanSeeAllOrders.present
        ? courierCanSeeAllOrders.value
        : this.courierCanSeeAllOrders,
    courierCanViewHistory: courierCanViewHistory.present
        ? courierCanViewHistory.value
        : this.courierCanViewHistory,
    courierCanExpense: courierCanExpense.present
        ? courierCanExpense.value
        : this.courierCanExpense,
    courierPhoneMask: courierPhoneMask.present
        ? courierPhoneMask.value
        : this.courierPhoneMask,
    courierCanCustomerLedger: courierCanCustomerLedger.present
        ? courierCanCustomerLedger.value
        : this.courierCanCustomerLedger,
    courierCanDebtReminder: courierCanDebtReminder.present
        ? courierCanDebtReminder.value
        : this.courierCanDebtReminder,
    courierCanToggleStock: courierCanToggleStock.present
        ? courierCanToggleStock.value
        : this.courierCanToggleStock,
    courierCanCallLog: courierCanCallLog.present
        ? courierCanCallLog.value
        : this.courierCanCallLog,
    courierCanSeeAllCustomers: courierCanSeeAllCustomers.present
        ? courierCanSeeAllCustomers.value
        : this.courierCanSeeAllCustomers,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      role: data.role.present ? data.role.value : this.role,
      status: data.status.present ? data.status.value : this.status,
      username: data.username.present ? data.username.value : this.username,
      phone: data.phone.present ? data.phone.value : this.phone,
      courierCanCustomers: data.courierCanCustomers.present
          ? data.courierCanCustomers.value
          : this.courierCanCustomers,
      courierCanOrders: data.courierCanOrders.present
          ? data.courierCanOrders.value
          : this.courierCanOrders,
      courierCanCollect: data.courierCanCollect.present
          ? data.courierCanCollect.value
          : this.courierCanCollect,
      courierCanDiscount: data.courierCanDiscount.present
          ? data.courierCanDiscount.value
          : this.courierCanDiscount,
      courierCanDayEnd: data.courierCanDayEnd.present
          ? data.courierCanDayEnd.value
          : this.courierCanDayEnd,
      courierCanSeeAllOrders: data.courierCanSeeAllOrders.present
          ? data.courierCanSeeAllOrders.value
          : this.courierCanSeeAllOrders,
      courierCanViewHistory: data.courierCanViewHistory.present
          ? data.courierCanViewHistory.value
          : this.courierCanViewHistory,
      courierCanExpense: data.courierCanExpense.present
          ? data.courierCanExpense.value
          : this.courierCanExpense,
      courierPhoneMask: data.courierPhoneMask.present
          ? data.courierPhoneMask.value
          : this.courierPhoneMask,
      courierCanCustomerLedger: data.courierCanCustomerLedger.present
          ? data.courierCanCustomerLedger.value
          : this.courierCanCustomerLedger,
      courierCanDebtReminder: data.courierCanDebtReminder.present
          ? data.courierCanDebtReminder.value
          : this.courierCanDebtReminder,
      courierCanToggleStock: data.courierCanToggleStock.present
          ? data.courierCanToggleStock.value
          : this.courierCanToggleStock,
      courierCanCallLog: data.courierCanCallLog.present
          ? data.courierCanCallLog.value
          : this.courierCanCallLog,
      courierCanSeeAllCustomers: data.courierCanSeeAllCustomers.present
          ? data.courierCanSeeAllCustomers.value
          : this.courierCanSeeAllCustomers,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('status: $status, ')
          ..write('username: $username, ')
          ..write('phone: $phone, ')
          ..write('courierCanCustomers: $courierCanCustomers, ')
          ..write('courierCanOrders: $courierCanOrders, ')
          ..write('courierCanCollect: $courierCanCollect, ')
          ..write('courierCanDiscount: $courierCanDiscount, ')
          ..write('courierCanDayEnd: $courierCanDayEnd, ')
          ..write('courierCanSeeAllOrders: $courierCanSeeAllOrders, ')
          ..write('courierCanViewHistory: $courierCanViewHistory, ')
          ..write('courierCanExpense: $courierCanExpense, ')
          ..write('courierPhoneMask: $courierPhoneMask, ')
          ..write('courierCanCustomerLedger: $courierCanCustomerLedger, ')
          ..write('courierCanDebtReminder: $courierCanDebtReminder, ')
          ..write('courierCanToggleStock: $courierCanToggleStock, ')
          ..write('courierCanCallLog: $courierCanCallLog, ')
          ..write('courierCanSeeAllCustomers: $courierCanSeeAllCustomers')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    role,
    status,
    username,
    phone,
    courierCanCustomers,
    courierCanOrders,
    courierCanCollect,
    courierCanDiscount,
    courierCanDayEnd,
    courierCanSeeAllOrders,
    courierCanViewHistory,
    courierCanExpense,
    courierPhoneMask,
    courierCanCustomerLedger,
    courierCanDebtReminder,
    courierCanToggleStock,
    courierCanCallLog,
    courierCanSeeAllCustomers,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.name == this.name &&
          other.role == this.role &&
          other.status == this.status &&
          other.username == this.username &&
          other.phone == this.phone &&
          other.courierCanCustomers == this.courierCanCustomers &&
          other.courierCanOrders == this.courierCanOrders &&
          other.courierCanCollect == this.courierCanCollect &&
          other.courierCanDiscount == this.courierCanDiscount &&
          other.courierCanDayEnd == this.courierCanDayEnd &&
          other.courierCanSeeAllOrders == this.courierCanSeeAllOrders &&
          other.courierCanViewHistory == this.courierCanViewHistory &&
          other.courierCanExpense == this.courierCanExpense &&
          other.courierPhoneMask == this.courierPhoneMask &&
          other.courierCanCustomerLedger == this.courierCanCustomerLedger &&
          other.courierCanDebtReminder == this.courierCanDebtReminder &&
          other.courierCanToggleStock == this.courierCanToggleStock &&
          other.courierCanCallLog == this.courierCanCallLog &&
          other.courierCanSeeAllCustomers == this.courierCanSeeAllCustomers);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> role;
  final Value<String> status;
  final Value<String> username;
  final Value<String?> phone;
  final Value<bool?> courierCanCustomers;
  final Value<bool?> courierCanOrders;
  final Value<bool?> courierCanCollect;
  final Value<bool?> courierCanDiscount;
  final Value<bool?> courierCanDayEnd;
  final Value<bool?> courierCanSeeAllOrders;
  final Value<bool?> courierCanViewHistory;
  final Value<bool?> courierCanExpense;
  final Value<bool?> courierPhoneMask;
  final Value<bool?> courierCanCustomerLedger;
  final Value<bool?> courierCanDebtReminder;
  final Value<bool?> courierCanToggleStock;
  final Value<bool?> courierCanCallLog;
  final Value<bool?> courierCanSeeAllCustomers;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.role = const Value.absent(),
    this.status = const Value.absent(),
    this.username = const Value.absent(),
    this.phone = const Value.absent(),
    this.courierCanCustomers = const Value.absent(),
    this.courierCanOrders = const Value.absent(),
    this.courierCanCollect = const Value.absent(),
    this.courierCanDiscount = const Value.absent(),
    this.courierCanDayEnd = const Value.absent(),
    this.courierCanSeeAllOrders = const Value.absent(),
    this.courierCanViewHistory = const Value.absent(),
    this.courierCanExpense = const Value.absent(),
    this.courierPhoneMask = const Value.absent(),
    this.courierCanCustomerLedger = const Value.absent(),
    this.courierCanDebtReminder = const Value.absent(),
    this.courierCanToggleStock = const Value.absent(),
    this.courierCanCallLog = const Value.absent(),
    this.courierCanSeeAllCustomers = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String id,
    required String name,
    required String role,
    required String status,
    this.username = const Value.absent(),
    this.phone = const Value.absent(),
    this.courierCanCustomers = const Value.absent(),
    this.courierCanOrders = const Value.absent(),
    this.courierCanCollect = const Value.absent(),
    this.courierCanDiscount = const Value.absent(),
    this.courierCanDayEnd = const Value.absent(),
    this.courierCanSeeAllOrders = const Value.absent(),
    this.courierCanViewHistory = const Value.absent(),
    this.courierCanExpense = const Value.absent(),
    this.courierPhoneMask = const Value.absent(),
    this.courierCanCustomerLedger = const Value.absent(),
    this.courierCanDebtReminder = const Value.absent(),
    this.courierCanToggleStock = const Value.absent(),
    this.courierCanCallLog = const Value.absent(),
    this.courierCanSeeAllCustomers = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       role = Value(role),
       status = Value(status);
  static Insertable<User> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? role,
    Expression<String>? status,
    Expression<String>? username,
    Expression<String>? phone,
    Expression<bool>? courierCanCustomers,
    Expression<bool>? courierCanOrders,
    Expression<bool>? courierCanCollect,
    Expression<bool>? courierCanDiscount,
    Expression<bool>? courierCanDayEnd,
    Expression<bool>? courierCanSeeAllOrders,
    Expression<bool>? courierCanViewHistory,
    Expression<bool>? courierCanExpense,
    Expression<bool>? courierPhoneMask,
    Expression<bool>? courierCanCustomerLedger,
    Expression<bool>? courierCanDebtReminder,
    Expression<bool>? courierCanToggleStock,
    Expression<bool>? courierCanCallLog,
    Expression<bool>? courierCanSeeAllCustomers,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (role != null) 'role': role,
      if (status != null) 'status': status,
      if (username != null) 'username': username,
      if (phone != null) 'phone': phone,
      if (courierCanCustomers != null)
        'courier_can_customers': courierCanCustomers,
      if (courierCanOrders != null) 'courier_can_orders': courierCanOrders,
      if (courierCanCollect != null) 'courier_can_collect': courierCanCollect,
      if (courierCanDiscount != null)
        'courier_can_discount': courierCanDiscount,
      if (courierCanDayEnd != null) 'courier_can_day_end': courierCanDayEnd,
      if (courierCanSeeAllOrders != null)
        'courier_can_see_all_orders': courierCanSeeAllOrders,
      if (courierCanViewHistory != null)
        'courier_can_view_history': courierCanViewHistory,
      if (courierCanExpense != null) 'courier_can_expense': courierCanExpense,
      if (courierPhoneMask != null) 'courier_phone_mask': courierPhoneMask,
      if (courierCanCustomerLedger != null)
        'courier_can_customer_ledger': courierCanCustomerLedger,
      if (courierCanDebtReminder != null)
        'courier_can_debt_reminder': courierCanDebtReminder,
      if (courierCanToggleStock != null)
        'courier_can_toggle_stock': courierCanToggleStock,
      if (courierCanCallLog != null) 'courier_can_call_log': courierCanCallLog,
      if (courierCanSeeAllCustomers != null)
        'courier_can_see_all_customers': courierCanSeeAllCustomers,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? role,
    Value<String>? status,
    Value<String>? username,
    Value<String?>? phone,
    Value<bool?>? courierCanCustomers,
    Value<bool?>? courierCanOrders,
    Value<bool?>? courierCanCollect,
    Value<bool?>? courierCanDiscount,
    Value<bool?>? courierCanDayEnd,
    Value<bool?>? courierCanSeeAllOrders,
    Value<bool?>? courierCanViewHistory,
    Value<bool?>? courierCanExpense,
    Value<bool?>? courierPhoneMask,
    Value<bool?>? courierCanCustomerLedger,
    Value<bool?>? courierCanDebtReminder,
    Value<bool?>? courierCanToggleStock,
    Value<bool?>? courierCanCallLog,
    Value<bool?>? courierCanSeeAllCustomers,
    Value<int>? rowid,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      status: status ?? this.status,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      courierCanCustomers: courierCanCustomers ?? this.courierCanCustomers,
      courierCanOrders: courierCanOrders ?? this.courierCanOrders,
      courierCanCollect: courierCanCollect ?? this.courierCanCollect,
      courierCanDiscount: courierCanDiscount ?? this.courierCanDiscount,
      courierCanDayEnd: courierCanDayEnd ?? this.courierCanDayEnd,
      courierCanSeeAllOrders:
          courierCanSeeAllOrders ?? this.courierCanSeeAllOrders,
      courierCanViewHistory:
          courierCanViewHistory ?? this.courierCanViewHistory,
      courierCanExpense: courierCanExpense ?? this.courierCanExpense,
      courierPhoneMask: courierPhoneMask ?? this.courierPhoneMask,
      courierCanCustomerLedger:
          courierCanCustomerLedger ?? this.courierCanCustomerLedger,
      courierCanDebtReminder:
          courierCanDebtReminder ?? this.courierCanDebtReminder,
      courierCanToggleStock:
          courierCanToggleStock ?? this.courierCanToggleStock,
      courierCanCallLog: courierCanCallLog ?? this.courierCanCallLog,
      courierCanSeeAllCustomers:
          courierCanSeeAllCustomers ?? this.courierCanSeeAllCustomers,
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
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (courierCanCustomers.present) {
      map['courier_can_customers'] = Variable<bool>(courierCanCustomers.value);
    }
    if (courierCanOrders.present) {
      map['courier_can_orders'] = Variable<bool>(courierCanOrders.value);
    }
    if (courierCanCollect.present) {
      map['courier_can_collect'] = Variable<bool>(courierCanCollect.value);
    }
    if (courierCanDiscount.present) {
      map['courier_can_discount'] = Variable<bool>(courierCanDiscount.value);
    }
    if (courierCanDayEnd.present) {
      map['courier_can_day_end'] = Variable<bool>(courierCanDayEnd.value);
    }
    if (courierCanSeeAllOrders.present) {
      map['courier_can_see_all_orders'] = Variable<bool>(
        courierCanSeeAllOrders.value,
      );
    }
    if (courierCanViewHistory.present) {
      map['courier_can_view_history'] = Variable<bool>(
        courierCanViewHistory.value,
      );
    }
    if (courierCanExpense.present) {
      map['courier_can_expense'] = Variable<bool>(courierCanExpense.value);
    }
    if (courierPhoneMask.present) {
      map['courier_phone_mask'] = Variable<bool>(courierPhoneMask.value);
    }
    if (courierCanCustomerLedger.present) {
      map['courier_can_customer_ledger'] = Variable<bool>(
        courierCanCustomerLedger.value,
      );
    }
    if (courierCanDebtReminder.present) {
      map['courier_can_debt_reminder'] = Variable<bool>(
        courierCanDebtReminder.value,
      );
    }
    if (courierCanToggleStock.present) {
      map['courier_can_toggle_stock'] = Variable<bool>(
        courierCanToggleStock.value,
      );
    }
    if (courierCanCallLog.present) {
      map['courier_can_call_log'] = Variable<bool>(courierCanCallLog.value);
    }
    if (courierCanSeeAllCustomers.present) {
      map['courier_can_see_all_customers'] = Variable<bool>(
        courierCanSeeAllCustomers.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('status: $status, ')
          ..write('username: $username, ')
          ..write('phone: $phone, ')
          ..write('courierCanCustomers: $courierCanCustomers, ')
          ..write('courierCanOrders: $courierCanOrders, ')
          ..write('courierCanCollect: $courierCanCollect, ')
          ..write('courierCanDiscount: $courierCanDiscount, ')
          ..write('courierCanDayEnd: $courierCanDayEnd, ')
          ..write('courierCanSeeAllOrders: $courierCanSeeAllOrders, ')
          ..write('courierCanViewHistory: $courierCanViewHistory, ')
          ..write('courierCanExpense: $courierCanExpense, ')
          ..write('courierPhoneMask: $courierPhoneMask, ')
          ..write('courierCanCustomerLedger: $courierCanCustomerLedger, ')
          ..write('courierCanDebtReminder: $courierCanDebtReminder, ')
          ..write('courierCanToggleStock: $courierCanToggleStock, ')
          ..write('courierCanCallLog: $courierCanCallLog, ')
          ..write('courierCanSeeAllCustomers: $courierCanSeeAllCustomers, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TenantSettingsTable extends TenantSettings
    with TableInfo<$TenantSettingsTable, TenantSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TenantSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _businessNameMeta = const VerificationMeta(
    'businessName',
  );
  @override
  late final GeneratedColumn<String> businessName = GeneratedColumn<String>(
    'business_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerNameMeta = const VerificationMeta(
    'ownerName',
  );
  @override
  late final GeneratedColumn<String> ownerName = GeneratedColumn<String>(
    'owner_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _whatsappMeta = const VerificationMeta(
    'whatsapp',
  );
  @override
  late final GeneratedColumn<String> whatsapp = GeneratedColumn<String>(
    'whatsapp',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressTextMeta = const VerificationMeta(
    'addressText',
  );
  @override
  late final GeneratedColumn<String> addressText = GeneratedColumn<String>(
    'address_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taxOfficeMeta = const VerificationMeta(
    'taxOffice',
  );
  @override
  late final GeneratedColumn<String> taxOffice = GeneratedColumn<String>(
    'tax_office',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taxNumberMeta = const VerificationMeta(
    'taxNumber',
  );
  @override
  late final GeneratedColumn<String> taxNumber = GeneratedColumn<String>(
    'tax_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _opensAtMeta = const VerificationMeta(
    'opensAt',
  );
  @override
  late final GeneratedColumn<String> opensAt = GeneratedColumn<String>(
    'opens_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closesAtMeta = const VerificationMeta(
    'closesAt',
  );
  @override
  late final GeneratedColumn<String> closesAt = GeneratedColumn<String>(
    'closes_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receiptNoteMeta = const VerificationMeta(
    'receiptNote',
  );
  @override
  late final GeneratedColumn<String> receiptNote = GeneratedColumn<String>(
    'receipt_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ibanMeta = const VerificationMeta('iban');
  @override
  late final GeneratedColumn<String> iban = GeneratedColumn<String>(
    'iban',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ibanOwnerNameMeta = const VerificationMeta(
    'ibanOwnerName',
  );
  @override
  late final GeneratedColumn<String> ibanOwnerName = GeneratedColumn<String>(
    'iban_owner_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderTemplateMeta = const VerificationMeta(
    'reminderTemplate',
  );
  @override
  late final GeneratedColumn<String> reminderTemplate = GeneratedColumn<String>(
    'reminder_template',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courierCanCustomersMeta =
      const VerificationMeta('courierCanCustomers');
  @override
  late final GeneratedColumn<bool> courierCanCustomers = GeneratedColumn<bool>(
    'courier_can_customers',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_can_customers" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _courierCanOrdersMeta = const VerificationMeta(
    'courierCanOrders',
  );
  @override
  late final GeneratedColumn<bool> courierCanOrders = GeneratedColumn<bool>(
    'courier_can_orders',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_can_orders" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _courierCanCollectMeta = const VerificationMeta(
    'courierCanCollect',
  );
  @override
  late final GeneratedColumn<bool> courierCanCollect = GeneratedColumn<bool>(
    'courier_can_collect',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_can_collect" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _courierCanDiscountMeta =
      const VerificationMeta('courierCanDiscount');
  @override
  late final GeneratedColumn<bool> courierCanDiscount = GeneratedColumn<bool>(
    'courier_can_discount',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_can_discount" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _courierCanDayEndMeta = const VerificationMeta(
    'courierCanDayEnd',
  );
  @override
  late final GeneratedColumn<bool> courierCanDayEnd = GeneratedColumn<bool>(
    'courier_can_day_end',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_can_day_end" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _courierCanSeeAllOrdersMeta =
      const VerificationMeta('courierCanSeeAllOrders');
  @override
  late final GeneratedColumn<bool> courierCanSeeAllOrders =
      GeneratedColumn<bool>(
        'courier_can_see_all_orders',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("courier_can_see_all_orders" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _courierCanViewHistoryMeta =
      const VerificationMeta('courierCanViewHistory');
  @override
  late final GeneratedColumn<bool> courierCanViewHistory =
      GeneratedColumn<bool>(
        'courier_can_view_history',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("courier_can_view_history" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _courierCanExpenseMeta = const VerificationMeta(
    'courierCanExpense',
  );
  @override
  late final GeneratedColumn<bool> courierCanExpense = GeneratedColumn<bool>(
    'courier_can_expense',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_can_expense" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _courierPhoneMaskMeta = const VerificationMeta(
    'courierPhoneMask',
  );
  @override
  late final GeneratedColumn<bool> courierPhoneMask = GeneratedColumn<bool>(
    'courier_phone_mask',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_phone_mask" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _courierCanCustomerLedgerMeta =
      const VerificationMeta('courierCanCustomerLedger');
  @override
  late final GeneratedColumn<bool> courierCanCustomerLedger =
      GeneratedColumn<bool>(
        'courier_can_customer_ledger',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("courier_can_customer_ledger" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _courierCanDebtReminderMeta =
      const VerificationMeta('courierCanDebtReminder');
  @override
  late final GeneratedColumn<bool> courierCanDebtReminder =
      GeneratedColumn<bool>(
        'courier_can_debt_reminder',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("courier_can_debt_reminder" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _courierCanToggleStockMeta =
      const VerificationMeta('courierCanToggleStock');
  @override
  late final GeneratedColumn<bool> courierCanToggleStock =
      GeneratedColumn<bool>(
        'courier_can_toggle_stock',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("courier_can_toggle_stock" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _courierCanCallLogMeta = const VerificationMeta(
    'courierCanCallLog',
  );
  @override
  late final GeneratedColumn<bool> courierCanCallLog = GeneratedColumn<bool>(
    'courier_can_call_log',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("courier_can_call_log" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _courierCanSeeAllCustomersMeta =
      const VerificationMeta('courierCanSeeAllCustomers');
  @override
  late final GeneratedColumn<bool> courierCanSeeAllCustomers =
      GeneratedColumn<bool>(
        'courier_can_see_all_customers',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("courier_can_see_all_customers" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _preparedProductsMeta = const VerificationMeta(
    'preparedProducts',
  );
  @override
  late final GeneratedColumn<bool> preparedProducts = GeneratedColumn<bool>(
    'prepared_products',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("prepared_products" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _soloBusinessMeta = const VerificationMeta(
    'soloBusiness',
  );
  @override
  late final GeneratedColumn<bool> soloBusiness = GeneratedColumn<bool>(
    'solo_business',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("solo_business" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _workingDaysMeta = const VerificationMeta(
    'workingDays',
  );
  @override
  late final GeneratedColumn<String> workingDays = GeneratedColumn<String>(
    'working_days',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shopLatMeta = const VerificationMeta(
    'shopLat',
  );
  @override
  late final GeneratedColumn<double> shopLat = GeneratedColumn<double>(
    'shop_lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shopLngMeta = const VerificationMeta(
    'shopLng',
  );
  @override
  late final GeneratedColumn<double> shopLng = GeneratedColumn<double>(
    'shop_lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expenseCategoriesJsonMeta =
      const VerificationMeta('expenseCategoriesJson');
  @override
  late final GeneratedColumn<String> expenseCategoriesJson =
      GeneratedColumn<String>(
        'expense_categories_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _messageTemplatesJsonMeta =
      const VerificationMeta('messageTemplatesJson');
  @override
  late final GeneratedColumn<String> messageTemplatesJson =
      GeneratedColumn<String>(
        'message_templates_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _productCategoriesJsonMeta =
      const VerificationMeta('productCategoriesJson');
  @override
  late final GeneratedColumn<String> productCategoriesJson =
      GeneratedColumn<String>(
        'product_categories_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _orderCodeDisplayMeta = const VerificationMeta(
    'orderCodeDisplay',
  );
  @override
  late final GeneratedColumn<String> orderCodeDisplay = GeneratedColumn<String>(
    'order_code_display',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('musteri'),
  );
  static const VerificationMeta _updatedOccurredAtMeta = const VerificationMeta(
    'updatedOccurredAt',
  );
  @override
  late final GeneratedColumn<String> updatedOccurredAt =
      GeneratedColumn<String>(
        'updated_occurred_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _updatedDeviceIdMeta = const VerificationMeta(
    'updatedDeviceId',
  );
  @override
  late final GeneratedColumn<String> updatedDeviceId = GeneratedColumn<String>(
    'updated_device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    businessName,
    ownerName,
    phone,
    whatsapp,
    addressText,
    taxOffice,
    taxNumber,
    opensAt,
    closesAt,
    receiptNote,
    iban,
    ibanOwnerName,
    reminderTemplate,
    courierCanCustomers,
    courierCanOrders,
    courierCanCollect,
    courierCanDiscount,
    courierCanDayEnd,
    courierCanSeeAllOrders,
    courierCanViewHistory,
    courierCanExpense,
    courierPhoneMask,
    courierCanCustomerLedger,
    courierCanDebtReminder,
    courierCanToggleStock,
    courierCanCallLog,
    courierCanSeeAllCustomers,
    preparedProducts,
    soloBusiness,
    workingDays,
    shopLat,
    shopLng,
    expenseCategoriesJson,
    messageTemplatesJson,
    productCategoriesJson,
    orderCodeDisplay,
    updatedOccurredAt,
    updatedDeviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tenant_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<TenantSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('business_name')) {
      context.handle(
        _businessNameMeta,
        businessName.isAcceptableOrUnknown(
          data['business_name']!,
          _businessNameMeta,
        ),
      );
    }
    if (data.containsKey('owner_name')) {
      context.handle(
        _ownerNameMeta,
        ownerName.isAcceptableOrUnknown(data['owner_name']!, _ownerNameMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('whatsapp')) {
      context.handle(
        _whatsappMeta,
        whatsapp.isAcceptableOrUnknown(data['whatsapp']!, _whatsappMeta),
      );
    }
    if (data.containsKey('address_text')) {
      context.handle(
        _addressTextMeta,
        addressText.isAcceptableOrUnknown(
          data['address_text']!,
          _addressTextMeta,
        ),
      );
    }
    if (data.containsKey('tax_office')) {
      context.handle(
        _taxOfficeMeta,
        taxOffice.isAcceptableOrUnknown(data['tax_office']!, _taxOfficeMeta),
      );
    }
    if (data.containsKey('tax_number')) {
      context.handle(
        _taxNumberMeta,
        taxNumber.isAcceptableOrUnknown(data['tax_number']!, _taxNumberMeta),
      );
    }
    if (data.containsKey('opens_at')) {
      context.handle(
        _opensAtMeta,
        opensAt.isAcceptableOrUnknown(data['opens_at']!, _opensAtMeta),
      );
    }
    if (data.containsKey('closes_at')) {
      context.handle(
        _closesAtMeta,
        closesAt.isAcceptableOrUnknown(data['closes_at']!, _closesAtMeta),
      );
    }
    if (data.containsKey('receipt_note')) {
      context.handle(
        _receiptNoteMeta,
        receiptNote.isAcceptableOrUnknown(
          data['receipt_note']!,
          _receiptNoteMeta,
        ),
      );
    }
    if (data.containsKey('iban')) {
      context.handle(
        _ibanMeta,
        iban.isAcceptableOrUnknown(data['iban']!, _ibanMeta),
      );
    }
    if (data.containsKey('iban_owner_name')) {
      context.handle(
        _ibanOwnerNameMeta,
        ibanOwnerName.isAcceptableOrUnknown(
          data['iban_owner_name']!,
          _ibanOwnerNameMeta,
        ),
      );
    }
    if (data.containsKey('reminder_template')) {
      context.handle(
        _reminderTemplateMeta,
        reminderTemplate.isAcceptableOrUnknown(
          data['reminder_template']!,
          _reminderTemplateMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_customers')) {
      context.handle(
        _courierCanCustomersMeta,
        courierCanCustomers.isAcceptableOrUnknown(
          data['courier_can_customers']!,
          _courierCanCustomersMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_orders')) {
      context.handle(
        _courierCanOrdersMeta,
        courierCanOrders.isAcceptableOrUnknown(
          data['courier_can_orders']!,
          _courierCanOrdersMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_collect')) {
      context.handle(
        _courierCanCollectMeta,
        courierCanCollect.isAcceptableOrUnknown(
          data['courier_can_collect']!,
          _courierCanCollectMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_discount')) {
      context.handle(
        _courierCanDiscountMeta,
        courierCanDiscount.isAcceptableOrUnknown(
          data['courier_can_discount']!,
          _courierCanDiscountMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_day_end')) {
      context.handle(
        _courierCanDayEndMeta,
        courierCanDayEnd.isAcceptableOrUnknown(
          data['courier_can_day_end']!,
          _courierCanDayEndMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_see_all_orders')) {
      context.handle(
        _courierCanSeeAllOrdersMeta,
        courierCanSeeAllOrders.isAcceptableOrUnknown(
          data['courier_can_see_all_orders']!,
          _courierCanSeeAllOrdersMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_view_history')) {
      context.handle(
        _courierCanViewHistoryMeta,
        courierCanViewHistory.isAcceptableOrUnknown(
          data['courier_can_view_history']!,
          _courierCanViewHistoryMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_expense')) {
      context.handle(
        _courierCanExpenseMeta,
        courierCanExpense.isAcceptableOrUnknown(
          data['courier_can_expense']!,
          _courierCanExpenseMeta,
        ),
      );
    }
    if (data.containsKey('courier_phone_mask')) {
      context.handle(
        _courierPhoneMaskMeta,
        courierPhoneMask.isAcceptableOrUnknown(
          data['courier_phone_mask']!,
          _courierPhoneMaskMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_customer_ledger')) {
      context.handle(
        _courierCanCustomerLedgerMeta,
        courierCanCustomerLedger.isAcceptableOrUnknown(
          data['courier_can_customer_ledger']!,
          _courierCanCustomerLedgerMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_debt_reminder')) {
      context.handle(
        _courierCanDebtReminderMeta,
        courierCanDebtReminder.isAcceptableOrUnknown(
          data['courier_can_debt_reminder']!,
          _courierCanDebtReminderMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_toggle_stock')) {
      context.handle(
        _courierCanToggleStockMeta,
        courierCanToggleStock.isAcceptableOrUnknown(
          data['courier_can_toggle_stock']!,
          _courierCanToggleStockMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_call_log')) {
      context.handle(
        _courierCanCallLogMeta,
        courierCanCallLog.isAcceptableOrUnknown(
          data['courier_can_call_log']!,
          _courierCanCallLogMeta,
        ),
      );
    }
    if (data.containsKey('courier_can_see_all_customers')) {
      context.handle(
        _courierCanSeeAllCustomersMeta,
        courierCanSeeAllCustomers.isAcceptableOrUnknown(
          data['courier_can_see_all_customers']!,
          _courierCanSeeAllCustomersMeta,
        ),
      );
    }
    if (data.containsKey('prepared_products')) {
      context.handle(
        _preparedProductsMeta,
        preparedProducts.isAcceptableOrUnknown(
          data['prepared_products']!,
          _preparedProductsMeta,
        ),
      );
    }
    if (data.containsKey('solo_business')) {
      context.handle(
        _soloBusinessMeta,
        soloBusiness.isAcceptableOrUnknown(
          data['solo_business']!,
          _soloBusinessMeta,
        ),
      );
    }
    if (data.containsKey('working_days')) {
      context.handle(
        _workingDaysMeta,
        workingDays.isAcceptableOrUnknown(
          data['working_days']!,
          _workingDaysMeta,
        ),
      );
    }
    if (data.containsKey('shop_lat')) {
      context.handle(
        _shopLatMeta,
        shopLat.isAcceptableOrUnknown(data['shop_lat']!, _shopLatMeta),
      );
    }
    if (data.containsKey('shop_lng')) {
      context.handle(
        _shopLngMeta,
        shopLng.isAcceptableOrUnknown(data['shop_lng']!, _shopLngMeta),
      );
    }
    if (data.containsKey('expense_categories_json')) {
      context.handle(
        _expenseCategoriesJsonMeta,
        expenseCategoriesJson.isAcceptableOrUnknown(
          data['expense_categories_json']!,
          _expenseCategoriesJsonMeta,
        ),
      );
    }
    if (data.containsKey('message_templates_json')) {
      context.handle(
        _messageTemplatesJsonMeta,
        messageTemplatesJson.isAcceptableOrUnknown(
          data['message_templates_json']!,
          _messageTemplatesJsonMeta,
        ),
      );
    }
    if (data.containsKey('product_categories_json')) {
      context.handle(
        _productCategoriesJsonMeta,
        productCategoriesJson.isAcceptableOrUnknown(
          data['product_categories_json']!,
          _productCategoriesJsonMeta,
        ),
      );
    }
    if (data.containsKey('order_code_display')) {
      context.handle(
        _orderCodeDisplayMeta,
        orderCodeDisplay.isAcceptableOrUnknown(
          data['order_code_display']!,
          _orderCodeDisplayMeta,
        ),
      );
    }
    if (data.containsKey('updated_occurred_at')) {
      context.handle(
        _updatedOccurredAtMeta,
        updatedOccurredAt.isAcceptableOrUnknown(
          data['updated_occurred_at']!,
          _updatedOccurredAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_device_id')) {
      context.handle(
        _updatedDeviceIdMeta,
        updatedDeviceId.isAcceptableOrUnknown(
          data['updated_device_id']!,
          _updatedDeviceIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TenantSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TenantSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      businessName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_name'],
      ),
      ownerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_name'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      whatsapp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}whatsapp'],
      ),
      addressText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address_text'],
      ),
      taxOffice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tax_office'],
      ),
      taxNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tax_number'],
      ),
      opensAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opens_at'],
      ),
      closesAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}closes_at'],
      ),
      receiptNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_note'],
      ),
      iban: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}iban'],
      ),
      ibanOwnerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}iban_owner_name'],
      ),
      reminderTemplate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_template'],
      ),
      courierCanCustomers: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_customers'],
      )!,
      courierCanOrders: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_orders'],
      )!,
      courierCanCollect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_collect'],
      )!,
      courierCanDiscount: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_discount'],
      )!,
      courierCanDayEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_day_end'],
      )!,
      courierCanSeeAllOrders: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_see_all_orders'],
      )!,
      courierCanViewHistory: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_view_history'],
      )!,
      courierCanExpense: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_expense'],
      )!,
      courierPhoneMask: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_phone_mask'],
      )!,
      courierCanCustomerLedger: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_customer_ledger'],
      )!,
      courierCanDebtReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_debt_reminder'],
      )!,
      courierCanToggleStock: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_toggle_stock'],
      )!,
      courierCanCallLog: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_call_log'],
      )!,
      courierCanSeeAllCustomers: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}courier_can_see_all_customers'],
      )!,
      preparedProducts: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}prepared_products'],
      )!,
      soloBusiness: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}solo_business'],
      )!,
      workingDays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}working_days'],
      ),
      shopLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}shop_lat'],
      ),
      shopLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}shop_lng'],
      ),
      expenseCategoriesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expense_categories_json'],
      ),
      messageTemplatesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_templates_json'],
      ),
      productCategoriesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_categories_json'],
      ),
      orderCodeDisplay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_code_display'],
      )!,
      updatedOccurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_occurred_at'],
      ),
      updatedDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_device_id'],
      ),
    );
  }

  @override
  $TenantSettingsTable createAlias(String alias) {
    return $TenantSettingsTable(attachedDatabase, alias);
  }
}

class TenantSetting extends DataClass implements Insertable<TenantSetting> {
  final int id;
  final String? businessName;
  final String? ownerName;
  final String? phone;
  final String? whatsapp;
  final String? addressText;
  final String? taxOffice;
  final String? taxNumber;
  final String? opensAt;
  final String? closesAt;
  final String? receiptNote;

  /// Bayinin KENDİ IBAN'ı (kullanıcı isteği 2026-08-04) — borçluya gönderilen WhatsApp
  /// hatırlatmasında geçer. Boşluksuz ve BÜYÜK harf saklanır (sunucu da normalleştirir);
  /// null = tanımlı değil, hatırlatma düğmesi o zaman nedenini söyleyip durur.
  final String? iban;

  /// IBAN ALICI ADI (kullanıcı isteği 2026-08-06) — hesap sahibinin AD SOYADI.
  ///
  /// NEDEN AYRI ALAN: hesap sahibi çoğu zaman ŞAHIS adıdır ("Mehmet Yılmaz"), işletme adıyla
  /// ("Merkez Su Bayii") aynı değildir; banka uygulaması havale ekranında ad soyad ister ve
  /// işletme adını yazan müşteri işlemi tamamlayamaz. Boşsa mesajda işletme adına DÜŞÜLÜR —
  /// güncelleme öncesi davranış budur, hiçbir bayi "Alıcı" satırını bu sürümle kaybetmemeli.
  final String? ibanOwnerName;

  /// BORÇ HATIRLATMA ŞABLONU (kullanıcı isteği 2026-08-06) — bayinin kendi mesaj metni.
  ///
  /// null/boş = VARSAYILAN metin (`borc_hatirlatma.dart`). Varsayılanı buraya kopyalamak,
  /// metni ileride iyileştirdiğimizde şablona hiç dokunmamış bayilerde eski metni dondururdu.
  /// Yer tutucular (`*musteriadi*`, `*siparistutar*`, `*ibanodemebilgileri*` …) gönderim anında
  /// çözülür; IBAN ve alıcı adı SABİT bloktur, metnin içinde düzenlenemez.
  final String? reminderTemplate;

  /// KURYE VE ROL YETKİ MATRİSİ — bayinin açıp kapatabildiği dinamik yetkiler.
  /// KİRACI düzeyindedir (kurye başına değil): 1–3 kişilik bayide kişi bazlı yetki, her yeni
  /// kuryede unutulan bir kurulum adımı doğururdu. Varsayılanlar sunucudakiyle AYNI olmalı —
  /// senkron gelmeden önce ekran bir kare boyunca bu değerleri gösterir.
  final bool courierCanCustomers;
  final bool courierCanOrders;
  final bool courierCanCollect;
  final bool courierCanDiscount;
  final bool courierCanDayEnd;
  final bool courierCanSeeAllOrders;
  final bool courierCanViewHistory;
  final bool courierCanExpense;
  final bool courierPhoneMask;
  final bool courierCanCustomerLedger;
  final bool courierCanDebtReminder;
  final bool courierCanToggleStock;
  final bool courierCanCallLog;

  /// KURYE TÜM MÜŞTERİLERİ GÖREBİLİR Mİ (kullanıcı kararı 2026-08-22).
  ///
  /// KAPALIYKEN müşteri listesi kuryenin KENDİ siparişlerinin müşterileriyle sınırlanır.
  /// `courierCanCustomers`tan AYRI BİR SORUDUR ve karıştırılmamalı: o "ekleyip düzenleyebilir
  /// mi", bu "kimleri görebilir". Bugüne kadar ikincisinin cevabı sorulmadan "hepsi"ydi.
  ///
  /// ⚠️ VARSAYILAN KAPALI ve bu bir DAVRANIŞ DEĞİŞİKLİĞİDİR — isteğin kendisi kısıtlamadır.
  /// Gerekçenin tamamı sunucu migration'ında (`..._add_courier_can_see_all_customers.php`).
  ///
  /// KISITLAMA EKRANDA UYGULANIR, SENKRONDA DEĞİL: müşteriler telefona inmeye devam eder
  /// (offline-first). Sunucuda süzmek, kuryeye ATANAN siparişin müşterisi henüz inmemişse
  /// kapıda adressiz bırakırdı — kırmızı çizgi #3.
  final bool courierCanSeeAllCustomers;

  /// İŞLETMEDE HAZIRLANAN ÜRÜN VAR MI? (kullanıcı kararı 2026-08-18) — ürün seçenekleri
  /// ("içinde şu olsun olmasın") özelliğinin KİRACI DÜZEYİNDEKİ anahtarı.
  ///
  /// ══ NEDEN GEREKLİ ═══════════════════════════════════════════════════════════════════════
  /// Bu uygulamayı ÇOK FARKLI işletmeler kullanır: su bayii, tüp bayii, market, dönerci,
  /// tostçu. Su bayisinde "içindekiler" diye bir kavram YOKTUR ve ürün formunda o bölümü her
  /// ürün için çizmek, 12 üründe 12 kez cevapsız bir soru sormaktır.
  ///
  /// ══ NEDEN "İŞLETME TÜRÜ" DEĞİL, YETENEK ═══════════════════════════════════════════════
  /// Tek bir tür etiketi ("market" / "dönerci") bu ürünü tarif EDEMEZ: kullanıcının verdiği
  /// örnek tam da bunu gösteriyor — küçük bir bakkal hem paketli ürün satar HEM tost yapar.
  /// Tür bir etikettir; davranışı belirleyen şey YETENEKTİR. İleride gelecek kurulum sihirbazı
  /// "işletmen ne?" diye sorup bu yeteneği AYARLAYACAK; ekranlar türü değil yeteneği okur.
  ///
  /// ⚠️ VARSAYILAN KAPALI ve bu bilinçli: bu üründeki bayilerin çoğunluğu (BRIEF) su/tüp
  /// bayisidir; azınlık için herkese gürültü eklemek yanlış yöndür. Açan bayi Ayarlar →
  /// İşletme → "Ürün içerikleri" satırından açar; sihirbaz geldiğinde ilk kurulumda sorulacak.
  ///
  /// KAPALI OLMASI VERİYİ SİLMEZ: ürünlerin kayıtlı malzeme listeleri yerinde kalır, yalnız
  /// düzenleyici gizlenir. Yeniden açıldığında hepsi geri gelir.
  final bool preparedProducts;

  /// BAYİNİN GİDER KATEGORİLERİ (saha, 2026-11-05) — JSON dizi. null = bayi düzenlemedi, varsayılan
  /// liste gösterilir. Çözümleme TEK yerdedir (`data/gider_kategorileri.dart`).
  /// TEK KİŞİLİK İŞLETME (dilim 8, 2026-12-15): açıkken kurye adımları gizlenir (atama hedefi
  /// yok sayılır). Varsayılan kapalı: bugünkü davranış korunur.
  final bool soloBusiness;

  /// Açık günler, Pazartesiden yedi hane ('1111110'). null = bilinmiyor, 'her gün' sayılır.
  final String? workingDays;

  /// DÜKKÂN KONUMU (2026-12-16): ikisi birlikte dolu ya da boş. Sipariş haritasında dükkân
  /// işareti olarak çizilir.
  final double? shopLat;
  final double? shopLng;
  final String? expenseCategoriesJson;

  /// MÜŞTERİYE GİDEN BİLGİLENDİRME MESAJLARI (kullanıcı isteği 2026-11-06) — JSON nesne: bayinin
  /// değiştirdiği hazır metinler ve kendi eklediği mesajlar. null = hiçbirine dokunulmadı. Çözümleme
  /// TEK yerdedir (`data/mesaj_sablonlari.dart`). Borç hatırlatma burada DEĞİL, [reminderTemplate].
  final String? messageTemplatesJson;

  /// Bayinin ürün kategorileri `[{id, ad}]` (v42, 2026-12-17). null = yerleşik altı kategori
  /// (`data/urun_kategorileri.dart`).
  final String? productCategoriesJson;

  /// Sipariş SATIRINDA hangi kod görünsün: `musteri` (varsayılan) | `siparis`.
  /// Bayi tercihidir ve KİRACI düzeyindedir — cihaz-yerel olsaydı iki telefonlu bayi aynı
  /// listede iki farklı numara görürdü. Sipariş kodu her hâlükârda DETAYDA görünür.
  final String orderCodeDisplay;
  final String? updatedOccurredAt;
  final String? updatedDeviceId;
  const TenantSetting({
    required this.id,
    this.businessName,
    this.ownerName,
    this.phone,
    this.whatsapp,
    this.addressText,
    this.taxOffice,
    this.taxNumber,
    this.opensAt,
    this.closesAt,
    this.receiptNote,
    this.iban,
    this.ibanOwnerName,
    this.reminderTemplate,
    required this.courierCanCustomers,
    required this.courierCanOrders,
    required this.courierCanCollect,
    required this.courierCanDiscount,
    required this.courierCanDayEnd,
    required this.courierCanSeeAllOrders,
    required this.courierCanViewHistory,
    required this.courierCanExpense,
    required this.courierPhoneMask,
    required this.courierCanCustomerLedger,
    required this.courierCanDebtReminder,
    required this.courierCanToggleStock,
    required this.courierCanCallLog,
    required this.courierCanSeeAllCustomers,
    required this.preparedProducts,
    required this.soloBusiness,
    this.workingDays,
    this.shopLat,
    this.shopLng,
    this.expenseCategoriesJson,
    this.messageTemplatesJson,
    this.productCategoriesJson,
    required this.orderCodeDisplay,
    this.updatedOccurredAt,
    this.updatedDeviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || businessName != null) {
      map['business_name'] = Variable<String>(businessName);
    }
    if (!nullToAbsent || ownerName != null) {
      map['owner_name'] = Variable<String>(ownerName);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || whatsapp != null) {
      map['whatsapp'] = Variable<String>(whatsapp);
    }
    if (!nullToAbsent || addressText != null) {
      map['address_text'] = Variable<String>(addressText);
    }
    if (!nullToAbsent || taxOffice != null) {
      map['tax_office'] = Variable<String>(taxOffice);
    }
    if (!nullToAbsent || taxNumber != null) {
      map['tax_number'] = Variable<String>(taxNumber);
    }
    if (!nullToAbsent || opensAt != null) {
      map['opens_at'] = Variable<String>(opensAt);
    }
    if (!nullToAbsent || closesAt != null) {
      map['closes_at'] = Variable<String>(closesAt);
    }
    if (!nullToAbsent || receiptNote != null) {
      map['receipt_note'] = Variable<String>(receiptNote);
    }
    if (!nullToAbsent || iban != null) {
      map['iban'] = Variable<String>(iban);
    }
    if (!nullToAbsent || ibanOwnerName != null) {
      map['iban_owner_name'] = Variable<String>(ibanOwnerName);
    }
    if (!nullToAbsent || reminderTemplate != null) {
      map['reminder_template'] = Variable<String>(reminderTemplate);
    }
    map['courier_can_customers'] = Variable<bool>(courierCanCustomers);
    map['courier_can_orders'] = Variable<bool>(courierCanOrders);
    map['courier_can_collect'] = Variable<bool>(courierCanCollect);
    map['courier_can_discount'] = Variable<bool>(courierCanDiscount);
    map['courier_can_day_end'] = Variable<bool>(courierCanDayEnd);
    map['courier_can_see_all_orders'] = Variable<bool>(courierCanSeeAllOrders);
    map['courier_can_view_history'] = Variable<bool>(courierCanViewHistory);
    map['courier_can_expense'] = Variable<bool>(courierCanExpense);
    map['courier_phone_mask'] = Variable<bool>(courierPhoneMask);
    map['courier_can_customer_ledger'] = Variable<bool>(
      courierCanCustomerLedger,
    );
    map['courier_can_debt_reminder'] = Variable<bool>(courierCanDebtReminder);
    map['courier_can_toggle_stock'] = Variable<bool>(courierCanToggleStock);
    map['courier_can_call_log'] = Variable<bool>(courierCanCallLog);
    map['courier_can_see_all_customers'] = Variable<bool>(
      courierCanSeeAllCustomers,
    );
    map['prepared_products'] = Variable<bool>(preparedProducts);
    map['solo_business'] = Variable<bool>(soloBusiness);
    if (!nullToAbsent || workingDays != null) {
      map['working_days'] = Variable<String>(workingDays);
    }
    if (!nullToAbsent || shopLat != null) {
      map['shop_lat'] = Variable<double>(shopLat);
    }
    if (!nullToAbsent || shopLng != null) {
      map['shop_lng'] = Variable<double>(shopLng);
    }
    if (!nullToAbsent || expenseCategoriesJson != null) {
      map['expense_categories_json'] = Variable<String>(expenseCategoriesJson);
    }
    if (!nullToAbsent || messageTemplatesJson != null) {
      map['message_templates_json'] = Variable<String>(messageTemplatesJson);
    }
    if (!nullToAbsent || productCategoriesJson != null) {
      map['product_categories_json'] = Variable<String>(productCategoriesJson);
    }
    map['order_code_display'] = Variable<String>(orderCodeDisplay);
    if (!nullToAbsent || updatedOccurredAt != null) {
      map['updated_occurred_at'] = Variable<String>(updatedOccurredAt);
    }
    if (!nullToAbsent || updatedDeviceId != null) {
      map['updated_device_id'] = Variable<String>(updatedDeviceId);
    }
    return map;
  }

  TenantSettingsCompanion toCompanion(bool nullToAbsent) {
    return TenantSettingsCompanion(
      id: Value(id),
      businessName: businessName == null && nullToAbsent
          ? const Value.absent()
          : Value(businessName),
      ownerName: ownerName == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerName),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      whatsapp: whatsapp == null && nullToAbsent
          ? const Value.absent()
          : Value(whatsapp),
      addressText: addressText == null && nullToAbsent
          ? const Value.absent()
          : Value(addressText),
      taxOffice: taxOffice == null && nullToAbsent
          ? const Value.absent()
          : Value(taxOffice),
      taxNumber: taxNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(taxNumber),
      opensAt: opensAt == null && nullToAbsent
          ? const Value.absent()
          : Value(opensAt),
      closesAt: closesAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closesAt),
      receiptNote: receiptNote == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptNote),
      iban: iban == null && nullToAbsent ? const Value.absent() : Value(iban),
      ibanOwnerName: ibanOwnerName == null && nullToAbsent
          ? const Value.absent()
          : Value(ibanOwnerName),
      reminderTemplate: reminderTemplate == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderTemplate),
      courierCanCustomers: Value(courierCanCustomers),
      courierCanOrders: Value(courierCanOrders),
      courierCanCollect: Value(courierCanCollect),
      courierCanDiscount: Value(courierCanDiscount),
      courierCanDayEnd: Value(courierCanDayEnd),
      courierCanSeeAllOrders: Value(courierCanSeeAllOrders),
      courierCanViewHistory: Value(courierCanViewHistory),
      courierCanExpense: Value(courierCanExpense),
      courierPhoneMask: Value(courierPhoneMask),
      courierCanCustomerLedger: Value(courierCanCustomerLedger),
      courierCanDebtReminder: Value(courierCanDebtReminder),
      courierCanToggleStock: Value(courierCanToggleStock),
      courierCanCallLog: Value(courierCanCallLog),
      courierCanSeeAllCustomers: Value(courierCanSeeAllCustomers),
      preparedProducts: Value(preparedProducts),
      soloBusiness: Value(soloBusiness),
      workingDays: workingDays == null && nullToAbsent
          ? const Value.absent()
          : Value(workingDays),
      shopLat: shopLat == null && nullToAbsent
          ? const Value.absent()
          : Value(shopLat),
      shopLng: shopLng == null && nullToAbsent
          ? const Value.absent()
          : Value(shopLng),
      expenseCategoriesJson: expenseCategoriesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(expenseCategoriesJson),
      messageTemplatesJson: messageTemplatesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(messageTemplatesJson),
      productCategoriesJson: productCategoriesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(productCategoriesJson),
      orderCodeDisplay: Value(orderCodeDisplay),
      updatedOccurredAt: updatedOccurredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedOccurredAt),
      updatedDeviceId: updatedDeviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedDeviceId),
    );
  }

  factory TenantSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TenantSetting(
      id: serializer.fromJson<int>(json['id']),
      businessName: serializer.fromJson<String?>(json['businessName']),
      ownerName: serializer.fromJson<String?>(json['ownerName']),
      phone: serializer.fromJson<String?>(json['phone']),
      whatsapp: serializer.fromJson<String?>(json['whatsapp']),
      addressText: serializer.fromJson<String?>(json['addressText']),
      taxOffice: serializer.fromJson<String?>(json['taxOffice']),
      taxNumber: serializer.fromJson<String?>(json['taxNumber']),
      opensAt: serializer.fromJson<String?>(json['opensAt']),
      closesAt: serializer.fromJson<String?>(json['closesAt']),
      receiptNote: serializer.fromJson<String?>(json['receiptNote']),
      iban: serializer.fromJson<String?>(json['iban']),
      ibanOwnerName: serializer.fromJson<String?>(json['ibanOwnerName']),
      reminderTemplate: serializer.fromJson<String?>(json['reminderTemplate']),
      courierCanCustomers: serializer.fromJson<bool>(
        json['courierCanCustomers'],
      ),
      courierCanOrders: serializer.fromJson<bool>(json['courierCanOrders']),
      courierCanCollect: serializer.fromJson<bool>(json['courierCanCollect']),
      courierCanDiscount: serializer.fromJson<bool>(json['courierCanDiscount']),
      courierCanDayEnd: serializer.fromJson<bool>(json['courierCanDayEnd']),
      courierCanSeeAllOrders: serializer.fromJson<bool>(
        json['courierCanSeeAllOrders'],
      ),
      courierCanViewHistory: serializer.fromJson<bool>(
        json['courierCanViewHistory'],
      ),
      courierCanExpense: serializer.fromJson<bool>(json['courierCanExpense']),
      courierPhoneMask: serializer.fromJson<bool>(json['courierPhoneMask']),
      courierCanCustomerLedger: serializer.fromJson<bool>(
        json['courierCanCustomerLedger'],
      ),
      courierCanDebtReminder: serializer.fromJson<bool>(
        json['courierCanDebtReminder'],
      ),
      courierCanToggleStock: serializer.fromJson<bool>(
        json['courierCanToggleStock'],
      ),
      courierCanCallLog: serializer.fromJson<bool>(json['courierCanCallLog']),
      courierCanSeeAllCustomers: serializer.fromJson<bool>(
        json['courierCanSeeAllCustomers'],
      ),
      preparedProducts: serializer.fromJson<bool>(json['preparedProducts']),
      soloBusiness: serializer.fromJson<bool>(json['soloBusiness']),
      workingDays: serializer.fromJson<String?>(json['workingDays']),
      shopLat: serializer.fromJson<double?>(json['shopLat']),
      shopLng: serializer.fromJson<double?>(json['shopLng']),
      expenseCategoriesJson: serializer.fromJson<String?>(
        json['expenseCategoriesJson'],
      ),
      messageTemplatesJson: serializer.fromJson<String?>(
        json['messageTemplatesJson'],
      ),
      productCategoriesJson: serializer.fromJson<String?>(
        json['productCategoriesJson'],
      ),
      orderCodeDisplay: serializer.fromJson<String>(json['orderCodeDisplay']),
      updatedOccurredAt: serializer.fromJson<String?>(
        json['updatedOccurredAt'],
      ),
      updatedDeviceId: serializer.fromJson<String?>(json['updatedDeviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'businessName': serializer.toJson<String?>(businessName),
      'ownerName': serializer.toJson<String?>(ownerName),
      'phone': serializer.toJson<String?>(phone),
      'whatsapp': serializer.toJson<String?>(whatsapp),
      'addressText': serializer.toJson<String?>(addressText),
      'taxOffice': serializer.toJson<String?>(taxOffice),
      'taxNumber': serializer.toJson<String?>(taxNumber),
      'opensAt': serializer.toJson<String?>(opensAt),
      'closesAt': serializer.toJson<String?>(closesAt),
      'receiptNote': serializer.toJson<String?>(receiptNote),
      'iban': serializer.toJson<String?>(iban),
      'ibanOwnerName': serializer.toJson<String?>(ibanOwnerName),
      'reminderTemplate': serializer.toJson<String?>(reminderTemplate),
      'courierCanCustomers': serializer.toJson<bool>(courierCanCustomers),
      'courierCanOrders': serializer.toJson<bool>(courierCanOrders),
      'courierCanCollect': serializer.toJson<bool>(courierCanCollect),
      'courierCanDiscount': serializer.toJson<bool>(courierCanDiscount),
      'courierCanDayEnd': serializer.toJson<bool>(courierCanDayEnd),
      'courierCanSeeAllOrders': serializer.toJson<bool>(courierCanSeeAllOrders),
      'courierCanViewHistory': serializer.toJson<bool>(courierCanViewHistory),
      'courierCanExpense': serializer.toJson<bool>(courierCanExpense),
      'courierPhoneMask': serializer.toJson<bool>(courierPhoneMask),
      'courierCanCustomerLedger': serializer.toJson<bool>(
        courierCanCustomerLedger,
      ),
      'courierCanDebtReminder': serializer.toJson<bool>(courierCanDebtReminder),
      'courierCanToggleStock': serializer.toJson<bool>(courierCanToggleStock),
      'courierCanCallLog': serializer.toJson<bool>(courierCanCallLog),
      'courierCanSeeAllCustomers': serializer.toJson<bool>(
        courierCanSeeAllCustomers,
      ),
      'preparedProducts': serializer.toJson<bool>(preparedProducts),
      'soloBusiness': serializer.toJson<bool>(soloBusiness),
      'workingDays': serializer.toJson<String?>(workingDays),
      'shopLat': serializer.toJson<double?>(shopLat),
      'shopLng': serializer.toJson<double?>(shopLng),
      'expenseCategoriesJson': serializer.toJson<String?>(
        expenseCategoriesJson,
      ),
      'messageTemplatesJson': serializer.toJson<String?>(messageTemplatesJson),
      'productCategoriesJson': serializer.toJson<String?>(
        productCategoriesJson,
      ),
      'orderCodeDisplay': serializer.toJson<String>(orderCodeDisplay),
      'updatedOccurredAt': serializer.toJson<String?>(updatedOccurredAt),
      'updatedDeviceId': serializer.toJson<String?>(updatedDeviceId),
    };
  }

  TenantSetting copyWith({
    int? id,
    Value<String?> businessName = const Value.absent(),
    Value<String?> ownerName = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> whatsapp = const Value.absent(),
    Value<String?> addressText = const Value.absent(),
    Value<String?> taxOffice = const Value.absent(),
    Value<String?> taxNumber = const Value.absent(),
    Value<String?> opensAt = const Value.absent(),
    Value<String?> closesAt = const Value.absent(),
    Value<String?> receiptNote = const Value.absent(),
    Value<String?> iban = const Value.absent(),
    Value<String?> ibanOwnerName = const Value.absent(),
    Value<String?> reminderTemplate = const Value.absent(),
    bool? courierCanCustomers,
    bool? courierCanOrders,
    bool? courierCanCollect,
    bool? courierCanDiscount,
    bool? courierCanDayEnd,
    bool? courierCanSeeAllOrders,
    bool? courierCanViewHistory,
    bool? courierCanExpense,
    bool? courierPhoneMask,
    bool? courierCanCustomerLedger,
    bool? courierCanDebtReminder,
    bool? courierCanToggleStock,
    bool? courierCanCallLog,
    bool? courierCanSeeAllCustomers,
    bool? preparedProducts,
    bool? soloBusiness,
    Value<String?> workingDays = const Value.absent(),
    Value<double?> shopLat = const Value.absent(),
    Value<double?> shopLng = const Value.absent(),
    Value<String?> expenseCategoriesJson = const Value.absent(),
    Value<String?> messageTemplatesJson = const Value.absent(),
    Value<String?> productCategoriesJson = const Value.absent(),
    String? orderCodeDisplay,
    Value<String?> updatedOccurredAt = const Value.absent(),
    Value<String?> updatedDeviceId = const Value.absent(),
  }) => TenantSetting(
    id: id ?? this.id,
    businessName: businessName.present ? businessName.value : this.businessName,
    ownerName: ownerName.present ? ownerName.value : this.ownerName,
    phone: phone.present ? phone.value : this.phone,
    whatsapp: whatsapp.present ? whatsapp.value : this.whatsapp,
    addressText: addressText.present ? addressText.value : this.addressText,
    taxOffice: taxOffice.present ? taxOffice.value : this.taxOffice,
    taxNumber: taxNumber.present ? taxNumber.value : this.taxNumber,
    opensAt: opensAt.present ? opensAt.value : this.opensAt,
    closesAt: closesAt.present ? closesAt.value : this.closesAt,
    receiptNote: receiptNote.present ? receiptNote.value : this.receiptNote,
    iban: iban.present ? iban.value : this.iban,
    ibanOwnerName: ibanOwnerName.present
        ? ibanOwnerName.value
        : this.ibanOwnerName,
    reminderTemplate: reminderTemplate.present
        ? reminderTemplate.value
        : this.reminderTemplate,
    courierCanCustomers: courierCanCustomers ?? this.courierCanCustomers,
    courierCanOrders: courierCanOrders ?? this.courierCanOrders,
    courierCanCollect: courierCanCollect ?? this.courierCanCollect,
    courierCanDiscount: courierCanDiscount ?? this.courierCanDiscount,
    courierCanDayEnd: courierCanDayEnd ?? this.courierCanDayEnd,
    courierCanSeeAllOrders:
        courierCanSeeAllOrders ?? this.courierCanSeeAllOrders,
    courierCanViewHistory: courierCanViewHistory ?? this.courierCanViewHistory,
    courierCanExpense: courierCanExpense ?? this.courierCanExpense,
    courierPhoneMask: courierPhoneMask ?? this.courierPhoneMask,
    courierCanCustomerLedger:
        courierCanCustomerLedger ?? this.courierCanCustomerLedger,
    courierCanDebtReminder:
        courierCanDebtReminder ?? this.courierCanDebtReminder,
    courierCanToggleStock: courierCanToggleStock ?? this.courierCanToggleStock,
    courierCanCallLog: courierCanCallLog ?? this.courierCanCallLog,
    courierCanSeeAllCustomers:
        courierCanSeeAllCustomers ?? this.courierCanSeeAllCustomers,
    preparedProducts: preparedProducts ?? this.preparedProducts,
    soloBusiness: soloBusiness ?? this.soloBusiness,
    workingDays: workingDays.present ? workingDays.value : this.workingDays,
    shopLat: shopLat.present ? shopLat.value : this.shopLat,
    shopLng: shopLng.present ? shopLng.value : this.shopLng,
    expenseCategoriesJson: expenseCategoriesJson.present
        ? expenseCategoriesJson.value
        : this.expenseCategoriesJson,
    messageTemplatesJson: messageTemplatesJson.present
        ? messageTemplatesJson.value
        : this.messageTemplatesJson,
    productCategoriesJson: productCategoriesJson.present
        ? productCategoriesJson.value
        : this.productCategoriesJson,
    orderCodeDisplay: orderCodeDisplay ?? this.orderCodeDisplay,
    updatedOccurredAt: updatedOccurredAt.present
        ? updatedOccurredAt.value
        : this.updatedOccurredAt,
    updatedDeviceId: updatedDeviceId.present
        ? updatedDeviceId.value
        : this.updatedDeviceId,
  );
  TenantSetting copyWithCompanion(TenantSettingsCompanion data) {
    return TenantSetting(
      id: data.id.present ? data.id.value : this.id,
      businessName: data.businessName.present
          ? data.businessName.value
          : this.businessName,
      ownerName: data.ownerName.present ? data.ownerName.value : this.ownerName,
      phone: data.phone.present ? data.phone.value : this.phone,
      whatsapp: data.whatsapp.present ? data.whatsapp.value : this.whatsapp,
      addressText: data.addressText.present
          ? data.addressText.value
          : this.addressText,
      taxOffice: data.taxOffice.present ? data.taxOffice.value : this.taxOffice,
      taxNumber: data.taxNumber.present ? data.taxNumber.value : this.taxNumber,
      opensAt: data.opensAt.present ? data.opensAt.value : this.opensAt,
      closesAt: data.closesAt.present ? data.closesAt.value : this.closesAt,
      receiptNote: data.receiptNote.present
          ? data.receiptNote.value
          : this.receiptNote,
      iban: data.iban.present ? data.iban.value : this.iban,
      ibanOwnerName: data.ibanOwnerName.present
          ? data.ibanOwnerName.value
          : this.ibanOwnerName,
      reminderTemplate: data.reminderTemplate.present
          ? data.reminderTemplate.value
          : this.reminderTemplate,
      courierCanCustomers: data.courierCanCustomers.present
          ? data.courierCanCustomers.value
          : this.courierCanCustomers,
      courierCanOrders: data.courierCanOrders.present
          ? data.courierCanOrders.value
          : this.courierCanOrders,
      courierCanCollect: data.courierCanCollect.present
          ? data.courierCanCollect.value
          : this.courierCanCollect,
      courierCanDiscount: data.courierCanDiscount.present
          ? data.courierCanDiscount.value
          : this.courierCanDiscount,
      courierCanDayEnd: data.courierCanDayEnd.present
          ? data.courierCanDayEnd.value
          : this.courierCanDayEnd,
      courierCanSeeAllOrders: data.courierCanSeeAllOrders.present
          ? data.courierCanSeeAllOrders.value
          : this.courierCanSeeAllOrders,
      courierCanViewHistory: data.courierCanViewHistory.present
          ? data.courierCanViewHistory.value
          : this.courierCanViewHistory,
      courierCanExpense: data.courierCanExpense.present
          ? data.courierCanExpense.value
          : this.courierCanExpense,
      courierPhoneMask: data.courierPhoneMask.present
          ? data.courierPhoneMask.value
          : this.courierPhoneMask,
      courierCanCustomerLedger: data.courierCanCustomerLedger.present
          ? data.courierCanCustomerLedger.value
          : this.courierCanCustomerLedger,
      courierCanDebtReminder: data.courierCanDebtReminder.present
          ? data.courierCanDebtReminder.value
          : this.courierCanDebtReminder,
      courierCanToggleStock: data.courierCanToggleStock.present
          ? data.courierCanToggleStock.value
          : this.courierCanToggleStock,
      courierCanCallLog: data.courierCanCallLog.present
          ? data.courierCanCallLog.value
          : this.courierCanCallLog,
      courierCanSeeAllCustomers: data.courierCanSeeAllCustomers.present
          ? data.courierCanSeeAllCustomers.value
          : this.courierCanSeeAllCustomers,
      preparedProducts: data.preparedProducts.present
          ? data.preparedProducts.value
          : this.preparedProducts,
      soloBusiness: data.soloBusiness.present
          ? data.soloBusiness.value
          : this.soloBusiness,
      workingDays: data.workingDays.present
          ? data.workingDays.value
          : this.workingDays,
      shopLat: data.shopLat.present ? data.shopLat.value : this.shopLat,
      shopLng: data.shopLng.present ? data.shopLng.value : this.shopLng,
      expenseCategoriesJson: data.expenseCategoriesJson.present
          ? data.expenseCategoriesJson.value
          : this.expenseCategoriesJson,
      messageTemplatesJson: data.messageTemplatesJson.present
          ? data.messageTemplatesJson.value
          : this.messageTemplatesJson,
      productCategoriesJson: data.productCategoriesJson.present
          ? data.productCategoriesJson.value
          : this.productCategoriesJson,
      orderCodeDisplay: data.orderCodeDisplay.present
          ? data.orderCodeDisplay.value
          : this.orderCodeDisplay,
      updatedOccurredAt: data.updatedOccurredAt.present
          ? data.updatedOccurredAt.value
          : this.updatedOccurredAt,
      updatedDeviceId: data.updatedDeviceId.present
          ? data.updatedDeviceId.value
          : this.updatedDeviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TenantSetting(')
          ..write('id: $id, ')
          ..write('businessName: $businessName, ')
          ..write('ownerName: $ownerName, ')
          ..write('phone: $phone, ')
          ..write('whatsapp: $whatsapp, ')
          ..write('addressText: $addressText, ')
          ..write('taxOffice: $taxOffice, ')
          ..write('taxNumber: $taxNumber, ')
          ..write('opensAt: $opensAt, ')
          ..write('closesAt: $closesAt, ')
          ..write('receiptNote: $receiptNote, ')
          ..write('iban: $iban, ')
          ..write('ibanOwnerName: $ibanOwnerName, ')
          ..write('reminderTemplate: $reminderTemplate, ')
          ..write('courierCanCustomers: $courierCanCustomers, ')
          ..write('courierCanOrders: $courierCanOrders, ')
          ..write('courierCanCollect: $courierCanCollect, ')
          ..write('courierCanDiscount: $courierCanDiscount, ')
          ..write('courierCanDayEnd: $courierCanDayEnd, ')
          ..write('courierCanSeeAllOrders: $courierCanSeeAllOrders, ')
          ..write('courierCanViewHistory: $courierCanViewHistory, ')
          ..write('courierCanExpense: $courierCanExpense, ')
          ..write('courierPhoneMask: $courierPhoneMask, ')
          ..write('courierCanCustomerLedger: $courierCanCustomerLedger, ')
          ..write('courierCanDebtReminder: $courierCanDebtReminder, ')
          ..write('courierCanToggleStock: $courierCanToggleStock, ')
          ..write('courierCanCallLog: $courierCanCallLog, ')
          ..write('courierCanSeeAllCustomers: $courierCanSeeAllCustomers, ')
          ..write('preparedProducts: $preparedProducts, ')
          ..write('soloBusiness: $soloBusiness, ')
          ..write('workingDays: $workingDays, ')
          ..write('shopLat: $shopLat, ')
          ..write('shopLng: $shopLng, ')
          ..write('expenseCategoriesJson: $expenseCategoriesJson, ')
          ..write('messageTemplatesJson: $messageTemplatesJson, ')
          ..write('productCategoriesJson: $productCategoriesJson, ')
          ..write('orderCodeDisplay: $orderCodeDisplay, ')
          ..write('updatedOccurredAt: $updatedOccurredAt, ')
          ..write('updatedDeviceId: $updatedDeviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    businessName,
    ownerName,
    phone,
    whatsapp,
    addressText,
    taxOffice,
    taxNumber,
    opensAt,
    closesAt,
    receiptNote,
    iban,
    ibanOwnerName,
    reminderTemplate,
    courierCanCustomers,
    courierCanOrders,
    courierCanCollect,
    courierCanDiscount,
    courierCanDayEnd,
    courierCanSeeAllOrders,
    courierCanViewHistory,
    courierCanExpense,
    courierPhoneMask,
    courierCanCustomerLedger,
    courierCanDebtReminder,
    courierCanToggleStock,
    courierCanCallLog,
    courierCanSeeAllCustomers,
    preparedProducts,
    soloBusiness,
    workingDays,
    shopLat,
    shopLng,
    expenseCategoriesJson,
    messageTemplatesJson,
    productCategoriesJson,
    orderCodeDisplay,
    updatedOccurredAt,
    updatedDeviceId,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TenantSetting &&
          other.id == this.id &&
          other.businessName == this.businessName &&
          other.ownerName == this.ownerName &&
          other.phone == this.phone &&
          other.whatsapp == this.whatsapp &&
          other.addressText == this.addressText &&
          other.taxOffice == this.taxOffice &&
          other.taxNumber == this.taxNumber &&
          other.opensAt == this.opensAt &&
          other.closesAt == this.closesAt &&
          other.receiptNote == this.receiptNote &&
          other.iban == this.iban &&
          other.ibanOwnerName == this.ibanOwnerName &&
          other.reminderTemplate == this.reminderTemplate &&
          other.courierCanCustomers == this.courierCanCustomers &&
          other.courierCanOrders == this.courierCanOrders &&
          other.courierCanCollect == this.courierCanCollect &&
          other.courierCanDiscount == this.courierCanDiscount &&
          other.courierCanDayEnd == this.courierCanDayEnd &&
          other.courierCanSeeAllOrders == this.courierCanSeeAllOrders &&
          other.courierCanViewHistory == this.courierCanViewHistory &&
          other.courierCanExpense == this.courierCanExpense &&
          other.courierPhoneMask == this.courierPhoneMask &&
          other.courierCanCustomerLedger == this.courierCanCustomerLedger &&
          other.courierCanDebtReminder == this.courierCanDebtReminder &&
          other.courierCanToggleStock == this.courierCanToggleStock &&
          other.courierCanCallLog == this.courierCanCallLog &&
          other.courierCanSeeAllCustomers == this.courierCanSeeAllCustomers &&
          other.preparedProducts == this.preparedProducts &&
          other.soloBusiness == this.soloBusiness &&
          other.workingDays == this.workingDays &&
          other.shopLat == this.shopLat &&
          other.shopLng == this.shopLng &&
          other.expenseCategoriesJson == this.expenseCategoriesJson &&
          other.messageTemplatesJson == this.messageTemplatesJson &&
          other.productCategoriesJson == this.productCategoriesJson &&
          other.orderCodeDisplay == this.orderCodeDisplay &&
          other.updatedOccurredAt == this.updatedOccurredAt &&
          other.updatedDeviceId == this.updatedDeviceId);
}

class TenantSettingsCompanion extends UpdateCompanion<TenantSetting> {
  final Value<int> id;
  final Value<String?> businessName;
  final Value<String?> ownerName;
  final Value<String?> phone;
  final Value<String?> whatsapp;
  final Value<String?> addressText;
  final Value<String?> taxOffice;
  final Value<String?> taxNumber;
  final Value<String?> opensAt;
  final Value<String?> closesAt;
  final Value<String?> receiptNote;
  final Value<String?> iban;
  final Value<String?> ibanOwnerName;
  final Value<String?> reminderTemplate;
  final Value<bool> courierCanCustomers;
  final Value<bool> courierCanOrders;
  final Value<bool> courierCanCollect;
  final Value<bool> courierCanDiscount;
  final Value<bool> courierCanDayEnd;
  final Value<bool> courierCanSeeAllOrders;
  final Value<bool> courierCanViewHistory;
  final Value<bool> courierCanExpense;
  final Value<bool> courierPhoneMask;
  final Value<bool> courierCanCustomerLedger;
  final Value<bool> courierCanDebtReminder;
  final Value<bool> courierCanToggleStock;
  final Value<bool> courierCanCallLog;
  final Value<bool> courierCanSeeAllCustomers;
  final Value<bool> preparedProducts;
  final Value<bool> soloBusiness;
  final Value<String?> workingDays;
  final Value<double?> shopLat;
  final Value<double?> shopLng;
  final Value<String?> expenseCategoriesJson;
  final Value<String?> messageTemplatesJson;
  final Value<String?> productCategoriesJson;
  final Value<String> orderCodeDisplay;
  final Value<String?> updatedOccurredAt;
  final Value<String?> updatedDeviceId;
  const TenantSettingsCompanion({
    this.id = const Value.absent(),
    this.businessName = const Value.absent(),
    this.ownerName = const Value.absent(),
    this.phone = const Value.absent(),
    this.whatsapp = const Value.absent(),
    this.addressText = const Value.absent(),
    this.taxOffice = const Value.absent(),
    this.taxNumber = const Value.absent(),
    this.opensAt = const Value.absent(),
    this.closesAt = const Value.absent(),
    this.receiptNote = const Value.absent(),
    this.iban = const Value.absent(),
    this.ibanOwnerName = const Value.absent(),
    this.reminderTemplate = const Value.absent(),
    this.courierCanCustomers = const Value.absent(),
    this.courierCanOrders = const Value.absent(),
    this.courierCanCollect = const Value.absent(),
    this.courierCanDiscount = const Value.absent(),
    this.courierCanDayEnd = const Value.absent(),
    this.courierCanSeeAllOrders = const Value.absent(),
    this.courierCanViewHistory = const Value.absent(),
    this.courierCanExpense = const Value.absent(),
    this.courierPhoneMask = const Value.absent(),
    this.courierCanCustomerLedger = const Value.absent(),
    this.courierCanDebtReminder = const Value.absent(),
    this.courierCanToggleStock = const Value.absent(),
    this.courierCanCallLog = const Value.absent(),
    this.courierCanSeeAllCustomers = const Value.absent(),
    this.preparedProducts = const Value.absent(),
    this.soloBusiness = const Value.absent(),
    this.workingDays = const Value.absent(),
    this.shopLat = const Value.absent(),
    this.shopLng = const Value.absent(),
    this.expenseCategoriesJson = const Value.absent(),
    this.messageTemplatesJson = const Value.absent(),
    this.productCategoriesJson = const Value.absent(),
    this.orderCodeDisplay = const Value.absent(),
    this.updatedOccurredAt = const Value.absent(),
    this.updatedDeviceId = const Value.absent(),
  });
  TenantSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.businessName = const Value.absent(),
    this.ownerName = const Value.absent(),
    this.phone = const Value.absent(),
    this.whatsapp = const Value.absent(),
    this.addressText = const Value.absent(),
    this.taxOffice = const Value.absent(),
    this.taxNumber = const Value.absent(),
    this.opensAt = const Value.absent(),
    this.closesAt = const Value.absent(),
    this.receiptNote = const Value.absent(),
    this.iban = const Value.absent(),
    this.ibanOwnerName = const Value.absent(),
    this.reminderTemplate = const Value.absent(),
    this.courierCanCustomers = const Value.absent(),
    this.courierCanOrders = const Value.absent(),
    this.courierCanCollect = const Value.absent(),
    this.courierCanDiscount = const Value.absent(),
    this.courierCanDayEnd = const Value.absent(),
    this.courierCanSeeAllOrders = const Value.absent(),
    this.courierCanViewHistory = const Value.absent(),
    this.courierCanExpense = const Value.absent(),
    this.courierPhoneMask = const Value.absent(),
    this.courierCanCustomerLedger = const Value.absent(),
    this.courierCanDebtReminder = const Value.absent(),
    this.courierCanToggleStock = const Value.absent(),
    this.courierCanCallLog = const Value.absent(),
    this.courierCanSeeAllCustomers = const Value.absent(),
    this.preparedProducts = const Value.absent(),
    this.soloBusiness = const Value.absent(),
    this.workingDays = const Value.absent(),
    this.shopLat = const Value.absent(),
    this.shopLng = const Value.absent(),
    this.expenseCategoriesJson = const Value.absent(),
    this.messageTemplatesJson = const Value.absent(),
    this.productCategoriesJson = const Value.absent(),
    this.orderCodeDisplay = const Value.absent(),
    this.updatedOccurredAt = const Value.absent(),
    this.updatedDeviceId = const Value.absent(),
  });
  static Insertable<TenantSetting> custom({
    Expression<int>? id,
    Expression<String>? businessName,
    Expression<String>? ownerName,
    Expression<String>? phone,
    Expression<String>? whatsapp,
    Expression<String>? addressText,
    Expression<String>? taxOffice,
    Expression<String>? taxNumber,
    Expression<String>? opensAt,
    Expression<String>? closesAt,
    Expression<String>? receiptNote,
    Expression<String>? iban,
    Expression<String>? ibanOwnerName,
    Expression<String>? reminderTemplate,
    Expression<bool>? courierCanCustomers,
    Expression<bool>? courierCanOrders,
    Expression<bool>? courierCanCollect,
    Expression<bool>? courierCanDiscount,
    Expression<bool>? courierCanDayEnd,
    Expression<bool>? courierCanSeeAllOrders,
    Expression<bool>? courierCanViewHistory,
    Expression<bool>? courierCanExpense,
    Expression<bool>? courierPhoneMask,
    Expression<bool>? courierCanCustomerLedger,
    Expression<bool>? courierCanDebtReminder,
    Expression<bool>? courierCanToggleStock,
    Expression<bool>? courierCanCallLog,
    Expression<bool>? courierCanSeeAllCustomers,
    Expression<bool>? preparedProducts,
    Expression<bool>? soloBusiness,
    Expression<String>? workingDays,
    Expression<double>? shopLat,
    Expression<double>? shopLng,
    Expression<String>? expenseCategoriesJson,
    Expression<String>? messageTemplatesJson,
    Expression<String>? productCategoriesJson,
    Expression<String>? orderCodeDisplay,
    Expression<String>? updatedOccurredAt,
    Expression<String>? updatedDeviceId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessName != null) 'business_name': businessName,
      if (ownerName != null) 'owner_name': ownerName,
      if (phone != null) 'phone': phone,
      if (whatsapp != null) 'whatsapp': whatsapp,
      if (addressText != null) 'address_text': addressText,
      if (taxOffice != null) 'tax_office': taxOffice,
      if (taxNumber != null) 'tax_number': taxNumber,
      if (opensAt != null) 'opens_at': opensAt,
      if (closesAt != null) 'closes_at': closesAt,
      if (receiptNote != null) 'receipt_note': receiptNote,
      if (iban != null) 'iban': iban,
      if (ibanOwnerName != null) 'iban_owner_name': ibanOwnerName,
      if (reminderTemplate != null) 'reminder_template': reminderTemplate,
      if (courierCanCustomers != null)
        'courier_can_customers': courierCanCustomers,
      if (courierCanOrders != null) 'courier_can_orders': courierCanOrders,
      if (courierCanCollect != null) 'courier_can_collect': courierCanCollect,
      if (courierCanDiscount != null)
        'courier_can_discount': courierCanDiscount,
      if (courierCanDayEnd != null) 'courier_can_day_end': courierCanDayEnd,
      if (courierCanSeeAllOrders != null)
        'courier_can_see_all_orders': courierCanSeeAllOrders,
      if (courierCanViewHistory != null)
        'courier_can_view_history': courierCanViewHistory,
      if (courierCanExpense != null) 'courier_can_expense': courierCanExpense,
      if (courierPhoneMask != null) 'courier_phone_mask': courierPhoneMask,
      if (courierCanCustomerLedger != null)
        'courier_can_customer_ledger': courierCanCustomerLedger,
      if (courierCanDebtReminder != null)
        'courier_can_debt_reminder': courierCanDebtReminder,
      if (courierCanToggleStock != null)
        'courier_can_toggle_stock': courierCanToggleStock,
      if (courierCanCallLog != null) 'courier_can_call_log': courierCanCallLog,
      if (courierCanSeeAllCustomers != null)
        'courier_can_see_all_customers': courierCanSeeAllCustomers,
      if (preparedProducts != null) 'prepared_products': preparedProducts,
      if (soloBusiness != null) 'solo_business': soloBusiness,
      if (workingDays != null) 'working_days': workingDays,
      if (shopLat != null) 'shop_lat': shopLat,
      if (shopLng != null) 'shop_lng': shopLng,
      if (expenseCategoriesJson != null)
        'expense_categories_json': expenseCategoriesJson,
      if (messageTemplatesJson != null)
        'message_templates_json': messageTemplatesJson,
      if (productCategoriesJson != null)
        'product_categories_json': productCategoriesJson,
      if (orderCodeDisplay != null) 'order_code_display': orderCodeDisplay,
      if (updatedOccurredAt != null) 'updated_occurred_at': updatedOccurredAt,
      if (updatedDeviceId != null) 'updated_device_id': updatedDeviceId,
    });
  }

  TenantSettingsCompanion copyWith({
    Value<int>? id,
    Value<String?>? businessName,
    Value<String?>? ownerName,
    Value<String?>? phone,
    Value<String?>? whatsapp,
    Value<String?>? addressText,
    Value<String?>? taxOffice,
    Value<String?>? taxNumber,
    Value<String?>? opensAt,
    Value<String?>? closesAt,
    Value<String?>? receiptNote,
    Value<String?>? iban,
    Value<String?>? ibanOwnerName,
    Value<String?>? reminderTemplate,
    Value<bool>? courierCanCustomers,
    Value<bool>? courierCanOrders,
    Value<bool>? courierCanCollect,
    Value<bool>? courierCanDiscount,
    Value<bool>? courierCanDayEnd,
    Value<bool>? courierCanSeeAllOrders,
    Value<bool>? courierCanViewHistory,
    Value<bool>? courierCanExpense,
    Value<bool>? courierPhoneMask,
    Value<bool>? courierCanCustomerLedger,
    Value<bool>? courierCanDebtReminder,
    Value<bool>? courierCanToggleStock,
    Value<bool>? courierCanCallLog,
    Value<bool>? courierCanSeeAllCustomers,
    Value<bool>? preparedProducts,
    Value<bool>? soloBusiness,
    Value<String?>? workingDays,
    Value<double?>? shopLat,
    Value<double?>? shopLng,
    Value<String?>? expenseCategoriesJson,
    Value<String?>? messageTemplatesJson,
    Value<String?>? productCategoriesJson,
    Value<String>? orderCodeDisplay,
    Value<String?>? updatedOccurredAt,
    Value<String?>? updatedDeviceId,
  }) {
    return TenantSettingsCompanion(
      id: id ?? this.id,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      addressText: addressText ?? this.addressText,
      taxOffice: taxOffice ?? this.taxOffice,
      taxNumber: taxNumber ?? this.taxNumber,
      opensAt: opensAt ?? this.opensAt,
      closesAt: closesAt ?? this.closesAt,
      receiptNote: receiptNote ?? this.receiptNote,
      iban: iban ?? this.iban,
      ibanOwnerName: ibanOwnerName ?? this.ibanOwnerName,
      reminderTemplate: reminderTemplate ?? this.reminderTemplate,
      courierCanCustomers: courierCanCustomers ?? this.courierCanCustomers,
      courierCanOrders: courierCanOrders ?? this.courierCanOrders,
      courierCanCollect: courierCanCollect ?? this.courierCanCollect,
      courierCanDiscount: courierCanDiscount ?? this.courierCanDiscount,
      courierCanDayEnd: courierCanDayEnd ?? this.courierCanDayEnd,
      courierCanSeeAllOrders:
          courierCanSeeAllOrders ?? this.courierCanSeeAllOrders,
      courierCanViewHistory:
          courierCanViewHistory ?? this.courierCanViewHistory,
      courierCanExpense: courierCanExpense ?? this.courierCanExpense,
      courierPhoneMask: courierPhoneMask ?? this.courierPhoneMask,
      courierCanCustomerLedger:
          courierCanCustomerLedger ?? this.courierCanCustomerLedger,
      courierCanDebtReminder:
          courierCanDebtReminder ?? this.courierCanDebtReminder,
      courierCanToggleStock:
          courierCanToggleStock ?? this.courierCanToggleStock,
      courierCanCallLog: courierCanCallLog ?? this.courierCanCallLog,
      courierCanSeeAllCustomers:
          courierCanSeeAllCustomers ?? this.courierCanSeeAllCustomers,
      preparedProducts: preparedProducts ?? this.preparedProducts,
      soloBusiness: soloBusiness ?? this.soloBusiness,
      workingDays: workingDays ?? this.workingDays,
      shopLat: shopLat ?? this.shopLat,
      shopLng: shopLng ?? this.shopLng,
      expenseCategoriesJson:
          expenseCategoriesJson ?? this.expenseCategoriesJson,
      messageTemplatesJson: messageTemplatesJson ?? this.messageTemplatesJson,
      productCategoriesJson:
          productCategoriesJson ?? this.productCategoriesJson,
      orderCodeDisplay: orderCodeDisplay ?? this.orderCodeDisplay,
      updatedOccurredAt: updatedOccurredAt ?? this.updatedOccurredAt,
      updatedDeviceId: updatedDeviceId ?? this.updatedDeviceId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (businessName.present) {
      map['business_name'] = Variable<String>(businessName.value);
    }
    if (ownerName.present) {
      map['owner_name'] = Variable<String>(ownerName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (whatsapp.present) {
      map['whatsapp'] = Variable<String>(whatsapp.value);
    }
    if (addressText.present) {
      map['address_text'] = Variable<String>(addressText.value);
    }
    if (taxOffice.present) {
      map['tax_office'] = Variable<String>(taxOffice.value);
    }
    if (taxNumber.present) {
      map['tax_number'] = Variable<String>(taxNumber.value);
    }
    if (opensAt.present) {
      map['opens_at'] = Variable<String>(opensAt.value);
    }
    if (closesAt.present) {
      map['closes_at'] = Variable<String>(closesAt.value);
    }
    if (receiptNote.present) {
      map['receipt_note'] = Variable<String>(receiptNote.value);
    }
    if (iban.present) {
      map['iban'] = Variable<String>(iban.value);
    }
    if (ibanOwnerName.present) {
      map['iban_owner_name'] = Variable<String>(ibanOwnerName.value);
    }
    if (reminderTemplate.present) {
      map['reminder_template'] = Variable<String>(reminderTemplate.value);
    }
    if (courierCanCustomers.present) {
      map['courier_can_customers'] = Variable<bool>(courierCanCustomers.value);
    }
    if (courierCanOrders.present) {
      map['courier_can_orders'] = Variable<bool>(courierCanOrders.value);
    }
    if (courierCanCollect.present) {
      map['courier_can_collect'] = Variable<bool>(courierCanCollect.value);
    }
    if (courierCanDiscount.present) {
      map['courier_can_discount'] = Variable<bool>(courierCanDiscount.value);
    }
    if (courierCanDayEnd.present) {
      map['courier_can_day_end'] = Variable<bool>(courierCanDayEnd.value);
    }
    if (courierCanSeeAllOrders.present) {
      map['courier_can_see_all_orders'] = Variable<bool>(
        courierCanSeeAllOrders.value,
      );
    }
    if (courierCanViewHistory.present) {
      map['courier_can_view_history'] = Variable<bool>(
        courierCanViewHistory.value,
      );
    }
    if (courierCanExpense.present) {
      map['courier_can_expense'] = Variable<bool>(courierCanExpense.value);
    }
    if (courierPhoneMask.present) {
      map['courier_phone_mask'] = Variable<bool>(courierPhoneMask.value);
    }
    if (courierCanCustomerLedger.present) {
      map['courier_can_customer_ledger'] = Variable<bool>(
        courierCanCustomerLedger.value,
      );
    }
    if (courierCanDebtReminder.present) {
      map['courier_can_debt_reminder'] = Variable<bool>(
        courierCanDebtReminder.value,
      );
    }
    if (courierCanToggleStock.present) {
      map['courier_can_toggle_stock'] = Variable<bool>(
        courierCanToggleStock.value,
      );
    }
    if (courierCanCallLog.present) {
      map['courier_can_call_log'] = Variable<bool>(courierCanCallLog.value);
    }
    if (courierCanSeeAllCustomers.present) {
      map['courier_can_see_all_customers'] = Variable<bool>(
        courierCanSeeAllCustomers.value,
      );
    }
    if (preparedProducts.present) {
      map['prepared_products'] = Variable<bool>(preparedProducts.value);
    }
    if (soloBusiness.present) {
      map['solo_business'] = Variable<bool>(soloBusiness.value);
    }
    if (workingDays.present) {
      map['working_days'] = Variable<String>(workingDays.value);
    }
    if (shopLat.present) {
      map['shop_lat'] = Variable<double>(shopLat.value);
    }
    if (shopLng.present) {
      map['shop_lng'] = Variable<double>(shopLng.value);
    }
    if (expenseCategoriesJson.present) {
      map['expense_categories_json'] = Variable<String>(
        expenseCategoriesJson.value,
      );
    }
    if (messageTemplatesJson.present) {
      map['message_templates_json'] = Variable<String>(
        messageTemplatesJson.value,
      );
    }
    if (productCategoriesJson.present) {
      map['product_categories_json'] = Variable<String>(
        productCategoriesJson.value,
      );
    }
    if (orderCodeDisplay.present) {
      map['order_code_display'] = Variable<String>(orderCodeDisplay.value);
    }
    if (updatedOccurredAt.present) {
      map['updated_occurred_at'] = Variable<String>(updatedOccurredAt.value);
    }
    if (updatedDeviceId.present) {
      map['updated_device_id'] = Variable<String>(updatedDeviceId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TenantSettingsCompanion(')
          ..write('id: $id, ')
          ..write('businessName: $businessName, ')
          ..write('ownerName: $ownerName, ')
          ..write('phone: $phone, ')
          ..write('whatsapp: $whatsapp, ')
          ..write('addressText: $addressText, ')
          ..write('taxOffice: $taxOffice, ')
          ..write('taxNumber: $taxNumber, ')
          ..write('opensAt: $opensAt, ')
          ..write('closesAt: $closesAt, ')
          ..write('receiptNote: $receiptNote, ')
          ..write('iban: $iban, ')
          ..write('ibanOwnerName: $ibanOwnerName, ')
          ..write('reminderTemplate: $reminderTemplate, ')
          ..write('courierCanCustomers: $courierCanCustomers, ')
          ..write('courierCanOrders: $courierCanOrders, ')
          ..write('courierCanCollect: $courierCanCollect, ')
          ..write('courierCanDiscount: $courierCanDiscount, ')
          ..write('courierCanDayEnd: $courierCanDayEnd, ')
          ..write('courierCanSeeAllOrders: $courierCanSeeAllOrders, ')
          ..write('courierCanViewHistory: $courierCanViewHistory, ')
          ..write('courierCanExpense: $courierCanExpense, ')
          ..write('courierPhoneMask: $courierPhoneMask, ')
          ..write('courierCanCustomerLedger: $courierCanCustomerLedger, ')
          ..write('courierCanDebtReminder: $courierCanDebtReminder, ')
          ..write('courierCanToggleStock: $courierCanToggleStock, ')
          ..write('courierCanCallLog: $courierCanCallLog, ')
          ..write('courierCanSeeAllCustomers: $courierCanSeeAllCustomers, ')
          ..write('preparedProducts: $preparedProducts, ')
          ..write('soloBusiness: $soloBusiness, ')
          ..write('workingDays: $workingDays, ')
          ..write('shopLat: $shopLat, ')
          ..write('shopLng: $shopLng, ')
          ..write('expenseCategoriesJson: $expenseCategoriesJson, ')
          ..write('messageTemplatesJson: $messageTemplatesJson, ')
          ..write('productCategoriesJson: $productCategoriesJson, ')
          ..write('orderCodeDisplay: $orderCodeDisplay, ')
          ..write('updatedOccurredAt: $updatedOccurredAt, ')
          ..write('updatedDeviceId: $updatedDeviceId')
          ..write(')'))
        .toString();
  }
}

class $ExemptNumbersTable extends ExemptNumbers
    with TableInfo<$ExemptNumbersTable, ExemptNumber> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExemptNumbersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneE164Meta = const VerificationMeta(
    'phoneE164',
  );
  @override
  late final GeneratedColumn<String> phoneE164 = GeneratedColumn<String>(
    'phone_e164',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneLast10Meta = const VerificationMeta(
    'phoneLast10',
  );
  @override
  late final GeneratedColumn<String> phoneLast10 = GeneratedColumn<String>(
    'phone_last10',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedOccurredAtMeta = const VerificationMeta(
    'updatedOccurredAt',
  );
  @override
  late final GeneratedColumn<String> updatedOccurredAt =
      GeneratedColumn<String>(
        'updated_occurred_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _updatedDeviceIdMeta = const VerificationMeta(
    'updatedDeviceId',
  );
  @override
  late final GeneratedColumn<String> updatedDeviceId = GeneratedColumn<String>(
    'updated_device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    phoneE164,
    phoneLast10,
    label,
    updatedOccurredAt,
    updatedDeviceId,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exempt_numbers';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExemptNumber> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('phone_e164')) {
      context.handle(
        _phoneE164Meta,
        phoneE164.isAcceptableOrUnknown(data['phone_e164']!, _phoneE164Meta),
      );
    } else if (isInserting) {
      context.missing(_phoneE164Meta);
    }
    if (data.containsKey('phone_last10')) {
      context.handle(
        _phoneLast10Meta,
        phoneLast10.isAcceptableOrUnknown(
          data['phone_last10']!,
          _phoneLast10Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_phoneLast10Meta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('updated_occurred_at')) {
      context.handle(
        _updatedOccurredAtMeta,
        updatedOccurredAt.isAcceptableOrUnknown(
          data['updated_occurred_at']!,
          _updatedOccurredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedOccurredAtMeta);
    }
    if (data.containsKey('updated_device_id')) {
      context.handle(
        _updatedDeviceIdMeta,
        updatedDeviceId.isAcceptableOrUnknown(
          data['updated_device_id']!,
          _updatedDeviceIdMeta,
        ),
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
  ExemptNumber map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExemptNumber(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      phoneE164: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_e164'],
      )!,
      phoneLast10: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_last10'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      updatedOccurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_occurred_at'],
      )!,
      updatedDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_device_id'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ExemptNumbersTable createAlias(String alias) {
    return $ExemptNumbersTable(attachedDatabase, alias);
  }
}

class ExemptNumber extends DataClass implements Insertable<ExemptNumber> {
  final String id;
  final String phoneE164;
  final String phoneLast10;
  final String? label;
  final String updatedOccurredAt;
  final String? updatedDeviceId;
  final String? deletedAt;
  const ExemptNumber({
    required this.id,
    required this.phoneE164,
    required this.phoneLast10,
    this.label,
    required this.updatedOccurredAt,
    this.updatedDeviceId,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['phone_e164'] = Variable<String>(phoneE164);
    map['phone_last10'] = Variable<String>(phoneLast10);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    map['updated_occurred_at'] = Variable<String>(updatedOccurredAt);
    if (!nullToAbsent || updatedDeviceId != null) {
      map['updated_device_id'] = Variable<String>(updatedDeviceId);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  ExemptNumbersCompanion toCompanion(bool nullToAbsent) {
    return ExemptNumbersCompanion(
      id: Value(id),
      phoneE164: Value(phoneE164),
      phoneLast10: Value(phoneLast10),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      updatedOccurredAt: Value(updatedOccurredAt),
      updatedDeviceId: updatedDeviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedDeviceId),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ExemptNumber.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExemptNumber(
      id: serializer.fromJson<String>(json['id']),
      phoneE164: serializer.fromJson<String>(json['phoneE164']),
      phoneLast10: serializer.fromJson<String>(json['phoneLast10']),
      label: serializer.fromJson<String?>(json['label']),
      updatedOccurredAt: serializer.fromJson<String>(json['updatedOccurredAt']),
      updatedDeviceId: serializer.fromJson<String?>(json['updatedDeviceId']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'phoneE164': serializer.toJson<String>(phoneE164),
      'phoneLast10': serializer.toJson<String>(phoneLast10),
      'label': serializer.toJson<String?>(label),
      'updatedOccurredAt': serializer.toJson<String>(updatedOccurredAt),
      'updatedDeviceId': serializer.toJson<String?>(updatedDeviceId),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  ExemptNumber copyWith({
    String? id,
    String? phoneE164,
    String? phoneLast10,
    Value<String?> label = const Value.absent(),
    String? updatedOccurredAt,
    Value<String?> updatedDeviceId = const Value.absent(),
    Value<String?> deletedAt = const Value.absent(),
  }) => ExemptNumber(
    id: id ?? this.id,
    phoneE164: phoneE164 ?? this.phoneE164,
    phoneLast10: phoneLast10 ?? this.phoneLast10,
    label: label.present ? label.value : this.label,
    updatedOccurredAt: updatedOccurredAt ?? this.updatedOccurredAt,
    updatedDeviceId: updatedDeviceId.present
        ? updatedDeviceId.value
        : this.updatedDeviceId,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  ExemptNumber copyWithCompanion(ExemptNumbersCompanion data) {
    return ExemptNumber(
      id: data.id.present ? data.id.value : this.id,
      phoneE164: data.phoneE164.present ? data.phoneE164.value : this.phoneE164,
      phoneLast10: data.phoneLast10.present
          ? data.phoneLast10.value
          : this.phoneLast10,
      label: data.label.present ? data.label.value : this.label,
      updatedOccurredAt: data.updatedOccurredAt.present
          ? data.updatedOccurredAt.value
          : this.updatedOccurredAt,
      updatedDeviceId: data.updatedDeviceId.present
          ? data.updatedDeviceId.value
          : this.updatedDeviceId,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExemptNumber(')
          ..write('id: $id, ')
          ..write('phoneE164: $phoneE164, ')
          ..write('phoneLast10: $phoneLast10, ')
          ..write('label: $label, ')
          ..write('updatedOccurredAt: $updatedOccurredAt, ')
          ..write('updatedDeviceId: $updatedDeviceId, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    phoneE164,
    phoneLast10,
    label,
    updatedOccurredAt,
    updatedDeviceId,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExemptNumber &&
          other.id == this.id &&
          other.phoneE164 == this.phoneE164 &&
          other.phoneLast10 == this.phoneLast10 &&
          other.label == this.label &&
          other.updatedOccurredAt == this.updatedOccurredAt &&
          other.updatedDeviceId == this.updatedDeviceId &&
          other.deletedAt == this.deletedAt);
}

class ExemptNumbersCompanion extends UpdateCompanion<ExemptNumber> {
  final Value<String> id;
  final Value<String> phoneE164;
  final Value<String> phoneLast10;
  final Value<String?> label;
  final Value<String> updatedOccurredAt;
  final Value<String?> updatedDeviceId;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const ExemptNumbersCompanion({
    this.id = const Value.absent(),
    this.phoneE164 = const Value.absent(),
    this.phoneLast10 = const Value.absent(),
    this.label = const Value.absent(),
    this.updatedOccurredAt = const Value.absent(),
    this.updatedDeviceId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExemptNumbersCompanion.insert({
    required String id,
    required String phoneE164,
    required String phoneLast10,
    this.label = const Value.absent(),
    required String updatedOccurredAt,
    this.updatedDeviceId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       phoneE164 = Value(phoneE164),
       phoneLast10 = Value(phoneLast10),
       updatedOccurredAt = Value(updatedOccurredAt);
  static Insertable<ExemptNumber> custom({
    Expression<String>? id,
    Expression<String>? phoneE164,
    Expression<String>? phoneLast10,
    Expression<String>? label,
    Expression<String>? updatedOccurredAt,
    Expression<String>? updatedDeviceId,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (phoneE164 != null) 'phone_e164': phoneE164,
      if (phoneLast10 != null) 'phone_last10': phoneLast10,
      if (label != null) 'label': label,
      if (updatedOccurredAt != null) 'updated_occurred_at': updatedOccurredAt,
      if (updatedDeviceId != null) 'updated_device_id': updatedDeviceId,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExemptNumbersCompanion copyWith({
    Value<String>? id,
    Value<String>? phoneE164,
    Value<String>? phoneLast10,
    Value<String?>? label,
    Value<String>? updatedOccurredAt,
    Value<String?>? updatedDeviceId,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ExemptNumbersCompanion(
      id: id ?? this.id,
      phoneE164: phoneE164 ?? this.phoneE164,
      phoneLast10: phoneLast10 ?? this.phoneLast10,
      label: label ?? this.label,
      updatedOccurredAt: updatedOccurredAt ?? this.updatedOccurredAt,
      updatedDeviceId: updatedDeviceId ?? this.updatedDeviceId,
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
    if (phoneE164.present) {
      map['phone_e164'] = Variable<String>(phoneE164.value);
    }
    if (phoneLast10.present) {
      map['phone_last10'] = Variable<String>(phoneLast10.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (updatedOccurredAt.present) {
      map['updated_occurred_at'] = Variable<String>(updatedOccurredAt.value);
    }
    if (updatedDeviceId.present) {
      map['updated_device_id'] = Variable<String>(updatedDeviceId.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExemptNumbersCompanion(')
          ..write('id: $id, ')
          ..write('phoneE164: $phoneE164, ')
          ..write('phoneLast10: $phoneLast10, ')
          ..write('label: $label, ')
          ..write('updatedOccurredAt: $updatedOccurredAt, ')
          ..write('updatedDeviceId: $updatedDeviceId, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CallLogsTable extends CallLogs with TableInfo<$CallLogsTable, CallLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CallLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneE164Meta = const VerificationMeta(
    'phoneE164',
  );
  @override
  late final GeneratedColumn<String> phoneE164 = GeneratedColumn<String>(
    'phone_e164',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneLast10Meta = const VerificationMeta(
    'phoneLast10',
  );
  @override
  late final GeneratedColumn<String> phoneLast10 = GeneratedColumn<String>(
    'phone_last10',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _relatedOrderIdMeta = const VerificationMeta(
    'relatedOrderId',
  );
  @override
  late final GeneratedColumn<String> relatedOrderId = GeneratedColumn<String>(
    'related_order_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<String> occurredAt = GeneratedColumn<String>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedOccurredAtMeta = const VerificationMeta(
    'updatedOccurredAt',
  );
  @override
  late final GeneratedColumn<String> updatedOccurredAt =
      GeneratedColumn<String>(
        'updated_occurred_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _updatedDeviceIdMeta = const VerificationMeta(
    'updatedDeviceId',
  );
  @override
  late final GeneratedColumn<String> updatedDeviceId = GeneratedColumn<String>(
    'updated_device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    customerId,
    phoneE164,
    phoneLast10,
    direction,
    outcome,
    relatedOrderId,
    userId,
    occurredAt,
    deviceId,
    updatedOccurredAt,
    updatedDeviceId,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'call_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<CallLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('phone_e164')) {
      context.handle(
        _phoneE164Meta,
        phoneE164.isAcceptableOrUnknown(data['phone_e164']!, _phoneE164Meta),
      );
    } else if (isInserting) {
      context.missing(_phoneE164Meta);
    }
    if (data.containsKey('phone_last10')) {
      context.handle(
        _phoneLast10Meta,
        phoneLast10.isAcceptableOrUnknown(
          data['phone_last10']!,
          _phoneLast10Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_phoneLast10Meta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    }
    if (data.containsKey('related_order_id')) {
      context.handle(
        _relatedOrderIdMeta,
        relatedOrderId.isAcceptableOrUnknown(
          data['related_order_id']!,
          _relatedOrderIdMeta,
        ),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    if (data.containsKey('updated_occurred_at')) {
      context.handle(
        _updatedOccurredAtMeta,
        updatedOccurredAt.isAcceptableOrUnknown(
          data['updated_occurred_at']!,
          _updatedOccurredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedOccurredAtMeta);
    }
    if (data.containsKey('updated_device_id')) {
      context.handle(
        _updatedDeviceIdMeta,
        updatedDeviceId.isAcceptableOrUnknown(
          data['updated_device_id']!,
          _updatedDeviceIdMeta,
        ),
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
  CallLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CallLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      phoneE164: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_e164'],
      )!,
      phoneLast10: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_last10'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      ),
      relatedOrderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}related_order_id'],
      ),
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      ),
      updatedOccurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_occurred_at'],
      )!,
      updatedDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_device_id'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $CallLogsTable createAlias(String alias) {
    return $CallLogsTable(attachedDatabase, alias);
  }
}

class CallLog extends DataClass implements Insertable<CallLog> {
  final String id;
  final String? customerId;
  final String phoneE164;
  final String phoneLast10;
  final String direction;
  final String? outcome;
  final String? relatedOrderId;

  /// Çağrıyı KİM karşıladı / kim yaptı (`users.id`) — kullanıcı isteği 2026-08-13.
  ///
  /// NEDEN `device_id` YETMEDİ: cihaz kimliği zaten vardı ama bir CİHAZI anlatır, kişiyi değil.
  /// Aynı telefonu iki kişi kullanabilir (patron sabah, operatör akşam) ve bir kurye telefon
  /// değiştirdiğinde geçmişi kopar. Patronun sorduğu soru "hangi TELEFONDAN arandı" değil,
  /// "kim aradı".
  ///
  /// NULLABLE ve öyle KALMALI: bu alan eklenmeden ÖNCE yazılmış kayıtlarda atıf YOKTUR ve
  /// uydurulamaz — `device_id`den kişiye geriye dönük eşleme yapmak, o cihazı o gün kimin
  /// kullandığını VARSAYMAK olurdu. Eski satırlar ekranda "bilinmiyor" der; yanlış bir isim
  /// yazmaktansa boş bırakmak dürüsttür (bu, bir kuryenin yapmadığı aramadan sorumlu
  /// tutulmasını da engeller).
  final String? userId;
  final String occurredAt;
  final String? deviceId;
  final String updatedOccurredAt;
  final String? updatedDeviceId;
  final String? deletedAt;
  const CallLog({
    required this.id,
    this.customerId,
    required this.phoneE164,
    required this.phoneLast10,
    required this.direction,
    this.outcome,
    this.relatedOrderId,
    this.userId,
    required this.occurredAt,
    this.deviceId,
    required this.updatedOccurredAt,
    this.updatedDeviceId,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    map['phone_e164'] = Variable<String>(phoneE164);
    map['phone_last10'] = Variable<String>(phoneLast10);
    map['direction'] = Variable<String>(direction);
    if (!nullToAbsent || outcome != null) {
      map['outcome'] = Variable<String>(outcome);
    }
    if (!nullToAbsent || relatedOrderId != null) {
      map['related_order_id'] = Variable<String>(relatedOrderId);
    }
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['occurred_at'] = Variable<String>(occurredAt);
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    map['updated_occurred_at'] = Variable<String>(updatedOccurredAt);
    if (!nullToAbsent || updatedDeviceId != null) {
      map['updated_device_id'] = Variable<String>(updatedDeviceId);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    return map;
  }

  CallLogsCompanion toCompanion(bool nullToAbsent) {
    return CallLogsCompanion(
      id: Value(id),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      phoneE164: Value(phoneE164),
      phoneLast10: Value(phoneLast10),
      direction: Value(direction),
      outcome: outcome == null && nullToAbsent
          ? const Value.absent()
          : Value(outcome),
      relatedOrderId: relatedOrderId == null && nullToAbsent
          ? const Value.absent()
          : Value(relatedOrderId),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      occurredAt: Value(occurredAt),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
      updatedOccurredAt: Value(updatedOccurredAt),
      updatedDeviceId: updatedDeviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedDeviceId),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory CallLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CallLog(
      id: serializer.fromJson<String>(json['id']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      phoneE164: serializer.fromJson<String>(json['phoneE164']),
      phoneLast10: serializer.fromJson<String>(json['phoneLast10']),
      direction: serializer.fromJson<String>(json['direction']),
      outcome: serializer.fromJson<String?>(json['outcome']),
      relatedOrderId: serializer.fromJson<String?>(json['relatedOrderId']),
      userId: serializer.fromJson<String?>(json['userId']),
      occurredAt: serializer.fromJson<String>(json['occurredAt']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
      updatedOccurredAt: serializer.fromJson<String>(json['updatedOccurredAt']),
      updatedDeviceId: serializer.fromJson<String?>(json['updatedDeviceId']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'customerId': serializer.toJson<String?>(customerId),
      'phoneE164': serializer.toJson<String>(phoneE164),
      'phoneLast10': serializer.toJson<String>(phoneLast10),
      'direction': serializer.toJson<String>(direction),
      'outcome': serializer.toJson<String?>(outcome),
      'relatedOrderId': serializer.toJson<String?>(relatedOrderId),
      'userId': serializer.toJson<String?>(userId),
      'occurredAt': serializer.toJson<String>(occurredAt),
      'deviceId': serializer.toJson<String?>(deviceId),
      'updatedOccurredAt': serializer.toJson<String>(updatedOccurredAt),
      'updatedDeviceId': serializer.toJson<String?>(updatedDeviceId),
      'deletedAt': serializer.toJson<String?>(deletedAt),
    };
  }

  CallLog copyWith({
    String? id,
    Value<String?> customerId = const Value.absent(),
    String? phoneE164,
    String? phoneLast10,
    String? direction,
    Value<String?> outcome = const Value.absent(),
    Value<String?> relatedOrderId = const Value.absent(),
    Value<String?> userId = const Value.absent(),
    String? occurredAt,
    Value<String?> deviceId = const Value.absent(),
    String? updatedOccurredAt,
    Value<String?> updatedDeviceId = const Value.absent(),
    Value<String?> deletedAt = const Value.absent(),
  }) => CallLog(
    id: id ?? this.id,
    customerId: customerId.present ? customerId.value : this.customerId,
    phoneE164: phoneE164 ?? this.phoneE164,
    phoneLast10: phoneLast10 ?? this.phoneLast10,
    direction: direction ?? this.direction,
    outcome: outcome.present ? outcome.value : this.outcome,
    relatedOrderId: relatedOrderId.present
        ? relatedOrderId.value
        : this.relatedOrderId,
    userId: userId.present ? userId.value : this.userId,
    occurredAt: occurredAt ?? this.occurredAt,
    deviceId: deviceId.present ? deviceId.value : this.deviceId,
    updatedOccurredAt: updatedOccurredAt ?? this.updatedOccurredAt,
    updatedDeviceId: updatedDeviceId.present
        ? updatedDeviceId.value
        : this.updatedDeviceId,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  CallLog copyWithCompanion(CallLogsCompanion data) {
    return CallLog(
      id: data.id.present ? data.id.value : this.id,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      phoneE164: data.phoneE164.present ? data.phoneE164.value : this.phoneE164,
      phoneLast10: data.phoneLast10.present
          ? data.phoneLast10.value
          : this.phoneLast10,
      direction: data.direction.present ? data.direction.value : this.direction,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      relatedOrderId: data.relatedOrderId.present
          ? data.relatedOrderId.value
          : this.relatedOrderId,
      userId: data.userId.present ? data.userId.value : this.userId,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      updatedOccurredAt: data.updatedOccurredAt.present
          ? data.updatedOccurredAt.value
          : this.updatedOccurredAt,
      updatedDeviceId: data.updatedDeviceId.present
          ? data.updatedDeviceId.value
          : this.updatedDeviceId,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CallLog(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('phoneE164: $phoneE164, ')
          ..write('phoneLast10: $phoneLast10, ')
          ..write('direction: $direction, ')
          ..write('outcome: $outcome, ')
          ..write('relatedOrderId: $relatedOrderId, ')
          ..write('userId: $userId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('updatedOccurredAt: $updatedOccurredAt, ')
          ..write('updatedDeviceId: $updatedDeviceId, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    customerId,
    phoneE164,
    phoneLast10,
    direction,
    outcome,
    relatedOrderId,
    userId,
    occurredAt,
    deviceId,
    updatedOccurredAt,
    updatedDeviceId,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CallLog &&
          other.id == this.id &&
          other.customerId == this.customerId &&
          other.phoneE164 == this.phoneE164 &&
          other.phoneLast10 == this.phoneLast10 &&
          other.direction == this.direction &&
          other.outcome == this.outcome &&
          other.relatedOrderId == this.relatedOrderId &&
          other.userId == this.userId &&
          other.occurredAt == this.occurredAt &&
          other.deviceId == this.deviceId &&
          other.updatedOccurredAt == this.updatedOccurredAt &&
          other.updatedDeviceId == this.updatedDeviceId &&
          other.deletedAt == this.deletedAt);
}

class CallLogsCompanion extends UpdateCompanion<CallLog> {
  final Value<String> id;
  final Value<String?> customerId;
  final Value<String> phoneE164;
  final Value<String> phoneLast10;
  final Value<String> direction;
  final Value<String?> outcome;
  final Value<String?> relatedOrderId;
  final Value<String?> userId;
  final Value<String> occurredAt;
  final Value<String?> deviceId;
  final Value<String> updatedOccurredAt;
  final Value<String?> updatedDeviceId;
  final Value<String?> deletedAt;
  final Value<int> rowid;
  const CallLogsCompanion({
    this.id = const Value.absent(),
    this.customerId = const Value.absent(),
    this.phoneE164 = const Value.absent(),
    this.phoneLast10 = const Value.absent(),
    this.direction = const Value.absent(),
    this.outcome = const Value.absent(),
    this.relatedOrderId = const Value.absent(),
    this.userId = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.updatedOccurredAt = const Value.absent(),
    this.updatedDeviceId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CallLogsCompanion.insert({
    required String id,
    this.customerId = const Value.absent(),
    required String phoneE164,
    required String phoneLast10,
    required String direction,
    this.outcome = const Value.absent(),
    this.relatedOrderId = const Value.absent(),
    this.userId = const Value.absent(),
    required String occurredAt,
    this.deviceId = const Value.absent(),
    required String updatedOccurredAt,
    this.updatedDeviceId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       phoneE164 = Value(phoneE164),
       phoneLast10 = Value(phoneLast10),
       direction = Value(direction),
       occurredAt = Value(occurredAt),
       updatedOccurredAt = Value(updatedOccurredAt);
  static Insertable<CallLog> custom({
    Expression<String>? id,
    Expression<String>? customerId,
    Expression<String>? phoneE164,
    Expression<String>? phoneLast10,
    Expression<String>? direction,
    Expression<String>? outcome,
    Expression<String>? relatedOrderId,
    Expression<String>? userId,
    Expression<String>? occurredAt,
    Expression<String>? deviceId,
    Expression<String>? updatedOccurredAt,
    Expression<String>? updatedDeviceId,
    Expression<String>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerId != null) 'customer_id': customerId,
      if (phoneE164 != null) 'phone_e164': phoneE164,
      if (phoneLast10 != null) 'phone_last10': phoneLast10,
      if (direction != null) 'direction': direction,
      if (outcome != null) 'outcome': outcome,
      if (relatedOrderId != null) 'related_order_id': relatedOrderId,
      if (userId != null) 'user_id': userId,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (deviceId != null) 'device_id': deviceId,
      if (updatedOccurredAt != null) 'updated_occurred_at': updatedOccurredAt,
      if (updatedDeviceId != null) 'updated_device_id': updatedDeviceId,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CallLogsCompanion copyWith({
    Value<String>? id,
    Value<String?>? customerId,
    Value<String>? phoneE164,
    Value<String>? phoneLast10,
    Value<String>? direction,
    Value<String?>? outcome,
    Value<String?>? relatedOrderId,
    Value<String?>? userId,
    Value<String>? occurredAt,
    Value<String?>? deviceId,
    Value<String>? updatedOccurredAt,
    Value<String?>? updatedDeviceId,
    Value<String?>? deletedAt,
    Value<int>? rowid,
  }) {
    return CallLogsCompanion(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      phoneE164: phoneE164 ?? this.phoneE164,
      phoneLast10: phoneLast10 ?? this.phoneLast10,
      direction: direction ?? this.direction,
      outcome: outcome ?? this.outcome,
      relatedOrderId: relatedOrderId ?? this.relatedOrderId,
      userId: userId ?? this.userId,
      occurredAt: occurredAt ?? this.occurredAt,
      deviceId: deviceId ?? this.deviceId,
      updatedOccurredAt: updatedOccurredAt ?? this.updatedOccurredAt,
      updatedDeviceId: updatedDeviceId ?? this.updatedDeviceId,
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
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (phoneE164.present) {
      map['phone_e164'] = Variable<String>(phoneE164.value);
    }
    if (phoneLast10.present) {
      map['phone_last10'] = Variable<String>(phoneLast10.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (relatedOrderId.present) {
      map['related_order_id'] = Variable<String>(relatedOrderId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<String>(occurredAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (updatedOccurredAt.present) {
      map['updated_occurred_at'] = Variable<String>(updatedOccurredAt.value);
    }
    if (updatedDeviceId.present) {
      map['updated_device_id'] = Variable<String>(updatedDeviceId.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CallLogsCompanion(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('phoneE164: $phoneE164, ')
          ..write('phoneLast10: $phoneLast10, ')
          ..write('direction: $direction, ')
          ..write('outcome: $outcome, ')
          ..write('relatedOrderId: $relatedOrderId, ')
          ..write('userId: $userId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('updatedOccurredAt: $updatedOccurredAt, ')
          ..write('updatedDeviceId: $updatedDeviceId, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DayClosingsTable extends DayClosings
    with TableInfo<$DayClosingsTable, DayClosing> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayClosingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reversesClosingIdMeta = const VerificationMeta(
    'reversesClosingId',
  );
  @override
  late final GeneratedColumn<String> reversesClosingId =
      GeneratedColumn<String>(
        'reverses_closing_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<String> periodStart = GeneratedColumn<String>(
    'period_start',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deliveryCountMeta = const VerificationMeta(
    'deliveryCount',
  );
  @override
  late final GeneratedColumn<int> deliveryCount = GeneratedColumn<int>(
    'delivery_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalCollectedKurusMeta =
      const VerificationMeta('totalCollectedKurus');
  @override
  late final GeneratedColumn<int> totalCollectedKurus = GeneratedColumn<int>(
    'total_collected_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cashNakitKurusMeta = const VerificationMeta(
    'cashNakitKurus',
  );
  @override
  late final GeneratedColumn<int> cashNakitKurus = GeneratedColumn<int>(
    'cash_nakit_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cashKartKurusMeta = const VerificationMeta(
    'cashKartKurus',
  );
  @override
  late final GeneratedColumn<int> cashKartKurus = GeneratedColumn<int>(
    'cash_kart_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cashHavaleKurusMeta = const VerificationMeta(
    'cashHavaleKurus',
  );
  @override
  late final GeneratedColumn<int> cashHavaleKurus = GeneratedColumn<int>(
    'cash_havale_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _openCreditKurusMeta = const VerificationMeta(
    'openCreditKurus',
  );
  @override
  late final GeneratedColumn<int> openCreditKurus = GeneratedColumn<int>(
    'open_credit_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _expectedCashKurusMeta = const VerificationMeta(
    'expectedCashKurus',
  );
  @override
  late final GeneratedColumn<int> expectedCashKurus = GeneratedColumn<int>(
    'expected_cash_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _countedCashKurusMeta = const VerificationMeta(
    'countedCashKurus',
  );
  @override
  late final GeneratedColumn<int> countedCashKurus = GeneratedColumn<int>(
    'counted_cash_kurus',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diffKurusMeta = const VerificationMeta(
    'diffKurus',
  );
  @override
  late final GeneratedColumn<int> diffKurus = GeneratedColumn<int>(
    'diff_kurus',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cashHandoverIdMeta = const VerificationMeta(
    'cashHandoverId',
  );
  @override
  late final GeneratedColumn<String> cashHandoverId = GeneratedColumn<String>(
    'cash_handover_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<String> occurredAt = GeneratedColumn<String>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scope,
    userId,
    reversesClosingId,
    periodStart,
    deliveryCount,
    totalCollectedKurus,
    cashNakitKurus,
    cashKartKurus,
    cashHavaleKurus,
    openCreditKurus,
    expectedCashKurus,
    countedCashKurus,
    diffKurus,
    cashHandoverId,
    note,
    occurredAt,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_closings';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayClosing> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('reverses_closing_id')) {
      context.handle(
        _reversesClosingIdMeta,
        reversesClosingId.isAcceptableOrUnknown(
          data['reverses_closing_id']!,
          _reversesClosingIdMeta,
        ),
      );
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    }
    if (data.containsKey('delivery_count')) {
      context.handle(
        _deliveryCountMeta,
        deliveryCount.isAcceptableOrUnknown(
          data['delivery_count']!,
          _deliveryCountMeta,
        ),
      );
    }
    if (data.containsKey('total_collected_kurus')) {
      context.handle(
        _totalCollectedKurusMeta,
        totalCollectedKurus.isAcceptableOrUnknown(
          data['total_collected_kurus']!,
          _totalCollectedKurusMeta,
        ),
      );
    }
    if (data.containsKey('cash_nakit_kurus')) {
      context.handle(
        _cashNakitKurusMeta,
        cashNakitKurus.isAcceptableOrUnknown(
          data['cash_nakit_kurus']!,
          _cashNakitKurusMeta,
        ),
      );
    }
    if (data.containsKey('cash_kart_kurus')) {
      context.handle(
        _cashKartKurusMeta,
        cashKartKurus.isAcceptableOrUnknown(
          data['cash_kart_kurus']!,
          _cashKartKurusMeta,
        ),
      );
    }
    if (data.containsKey('cash_havale_kurus')) {
      context.handle(
        _cashHavaleKurusMeta,
        cashHavaleKurus.isAcceptableOrUnknown(
          data['cash_havale_kurus']!,
          _cashHavaleKurusMeta,
        ),
      );
    }
    if (data.containsKey('open_credit_kurus')) {
      context.handle(
        _openCreditKurusMeta,
        openCreditKurus.isAcceptableOrUnknown(
          data['open_credit_kurus']!,
          _openCreditKurusMeta,
        ),
      );
    }
    if (data.containsKey('expected_cash_kurus')) {
      context.handle(
        _expectedCashKurusMeta,
        expectedCashKurus.isAcceptableOrUnknown(
          data['expected_cash_kurus']!,
          _expectedCashKurusMeta,
        ),
      );
    }
    if (data.containsKey('counted_cash_kurus')) {
      context.handle(
        _countedCashKurusMeta,
        countedCashKurus.isAcceptableOrUnknown(
          data['counted_cash_kurus']!,
          _countedCashKurusMeta,
        ),
      );
    }
    if (data.containsKey('diff_kurus')) {
      context.handle(
        _diffKurusMeta,
        diffKurus.isAcceptableOrUnknown(data['diff_kurus']!, _diffKurusMeta),
      );
    }
    if (data.containsKey('cash_handover_id')) {
      context.handle(
        _cashHandoverIdMeta,
        cashHandoverId.isAcceptableOrUnknown(
          data['cash_handover_id']!,
          _cashHandoverIdMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DayClosing map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayClosing(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      reversesClosingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reverses_closing_id'],
      ),
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_start'],
      ),
      deliveryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delivery_count'],
      )!,
      totalCollectedKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_collected_kurus'],
      )!,
      cashNakitKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cash_nakit_kurus'],
      )!,
      cashKartKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cash_kart_kurus'],
      )!,
      cashHavaleKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cash_havale_kurus'],
      )!,
      openCreditKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}open_credit_kurus'],
      )!,
      expectedCashKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_cash_kurus'],
      )!,
      countedCashKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}counted_cash_kurus'],
      ),
      diffKurus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diff_kurus'],
      )!,
      cashHandoverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cash_handover_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      ),
    );
  }

  @override
  $DayClosingsTable createAlias(String alias) {
    return $DayClosingsTable(attachedDatabase, alias);
  }
}

class DayClosing extends DataClass implements Insertable<DayClosing> {
  final String id;
  final String scope;
  final String? userId;

  /// GERİ ALMA KAYDI (kullanıcı kararı 2026-08-18): dolu ise bu satır bir kapanışı GERİ ALIR ve
  /// geri aldığı kapanışın id'sini taşır. `cash_handovers.reversesHandoverId` deseninin aynısı.
  ///
  /// NEDEN KOLON, NEDEN SİLME/GÜNCELLEME DEĞİL: BRIEF kırmızı çizgi #2 — para kayıtları
  /// silinmez/ezilmez. Yanlış sayılmış bir kapanış gerçekten OLMUŞ bir olaydır; satırı yok etmek
  /// defterin "ne olduğunu" değil "ne olduğunu sandığımızı" anlatır hâle getirirdi. Geri alma
  /// İKİNCİ bir satırdır: orijinal kanıt olarak yerinde durur, gün yeniden açılır.
  ///
  /// ⚠️ BU KOLON DOLU OLAN SATIR BİR KAPANIŞ DEĞİLDİR. Kapanmışlık sorgusu
  /// (`DayClosingRepository.kapaliMi`) hem geri alma satırlarını hem de geri alınmış kapanışları
  /// elemek zorundadır; elemezse gün "iki kez kapalı" görünür ve yeniden kapatma engellenir.
  final String? reversesClosingId;
  final String? periodStart;
  final int deliveryCount;
  final int totalCollectedKurus;
  final int cashNakitKurus;
  final int cashKartKurus;
  final int cashHavaleKurus;
  final int openCreditKurus;
  final int expectedCashKurus;
  final int? countedCashKurus;
  final int diffKurus;
  final String? cashHandoverId;
  final String? note;
  final String occurredAt;
  final String? deviceId;
  const DayClosing({
    required this.id,
    required this.scope,
    this.userId,
    this.reversesClosingId,
    this.periodStart,
    required this.deliveryCount,
    required this.totalCollectedKurus,
    required this.cashNakitKurus,
    required this.cashKartKurus,
    required this.cashHavaleKurus,
    required this.openCreditKurus,
    required this.expectedCashKurus,
    this.countedCashKurus,
    required this.diffKurus,
    this.cashHandoverId,
    this.note,
    required this.occurredAt,
    this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['scope'] = Variable<String>(scope);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    if (!nullToAbsent || reversesClosingId != null) {
      map['reverses_closing_id'] = Variable<String>(reversesClosingId);
    }
    if (!nullToAbsent || periodStart != null) {
      map['period_start'] = Variable<String>(periodStart);
    }
    map['delivery_count'] = Variable<int>(deliveryCount);
    map['total_collected_kurus'] = Variable<int>(totalCollectedKurus);
    map['cash_nakit_kurus'] = Variable<int>(cashNakitKurus);
    map['cash_kart_kurus'] = Variable<int>(cashKartKurus);
    map['cash_havale_kurus'] = Variable<int>(cashHavaleKurus);
    map['open_credit_kurus'] = Variable<int>(openCreditKurus);
    map['expected_cash_kurus'] = Variable<int>(expectedCashKurus);
    if (!nullToAbsent || countedCashKurus != null) {
      map['counted_cash_kurus'] = Variable<int>(countedCashKurus);
    }
    map['diff_kurus'] = Variable<int>(diffKurus);
    if (!nullToAbsent || cashHandoverId != null) {
      map['cash_handover_id'] = Variable<String>(cashHandoverId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['occurred_at'] = Variable<String>(occurredAt);
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    return map;
  }

  DayClosingsCompanion toCompanion(bool nullToAbsent) {
    return DayClosingsCompanion(
      id: Value(id),
      scope: Value(scope),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      reversesClosingId: reversesClosingId == null && nullToAbsent
          ? const Value.absent()
          : Value(reversesClosingId),
      periodStart: periodStart == null && nullToAbsent
          ? const Value.absent()
          : Value(periodStart),
      deliveryCount: Value(deliveryCount),
      totalCollectedKurus: Value(totalCollectedKurus),
      cashNakitKurus: Value(cashNakitKurus),
      cashKartKurus: Value(cashKartKurus),
      cashHavaleKurus: Value(cashHavaleKurus),
      openCreditKurus: Value(openCreditKurus),
      expectedCashKurus: Value(expectedCashKurus),
      countedCashKurus: countedCashKurus == null && nullToAbsent
          ? const Value.absent()
          : Value(countedCashKurus),
      diffKurus: Value(diffKurus),
      cashHandoverId: cashHandoverId == null && nullToAbsent
          ? const Value.absent()
          : Value(cashHandoverId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      occurredAt: Value(occurredAt),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
    );
  }

  factory DayClosing.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayClosing(
      id: serializer.fromJson<String>(json['id']),
      scope: serializer.fromJson<String>(json['scope']),
      userId: serializer.fromJson<String?>(json['userId']),
      reversesClosingId: serializer.fromJson<String?>(
        json['reversesClosingId'],
      ),
      periodStart: serializer.fromJson<String?>(json['periodStart']),
      deliveryCount: serializer.fromJson<int>(json['deliveryCount']),
      totalCollectedKurus: serializer.fromJson<int>(
        json['totalCollectedKurus'],
      ),
      cashNakitKurus: serializer.fromJson<int>(json['cashNakitKurus']),
      cashKartKurus: serializer.fromJson<int>(json['cashKartKurus']),
      cashHavaleKurus: serializer.fromJson<int>(json['cashHavaleKurus']),
      openCreditKurus: serializer.fromJson<int>(json['openCreditKurus']),
      expectedCashKurus: serializer.fromJson<int>(json['expectedCashKurus']),
      countedCashKurus: serializer.fromJson<int?>(json['countedCashKurus']),
      diffKurus: serializer.fromJson<int>(json['diffKurus']),
      cashHandoverId: serializer.fromJson<String?>(json['cashHandoverId']),
      note: serializer.fromJson<String?>(json['note']),
      occurredAt: serializer.fromJson<String>(json['occurredAt']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'scope': serializer.toJson<String>(scope),
      'userId': serializer.toJson<String?>(userId),
      'reversesClosingId': serializer.toJson<String?>(reversesClosingId),
      'periodStart': serializer.toJson<String?>(periodStart),
      'deliveryCount': serializer.toJson<int>(deliveryCount),
      'totalCollectedKurus': serializer.toJson<int>(totalCollectedKurus),
      'cashNakitKurus': serializer.toJson<int>(cashNakitKurus),
      'cashKartKurus': serializer.toJson<int>(cashKartKurus),
      'cashHavaleKurus': serializer.toJson<int>(cashHavaleKurus),
      'openCreditKurus': serializer.toJson<int>(openCreditKurus),
      'expectedCashKurus': serializer.toJson<int>(expectedCashKurus),
      'countedCashKurus': serializer.toJson<int?>(countedCashKurus),
      'diffKurus': serializer.toJson<int>(diffKurus),
      'cashHandoverId': serializer.toJson<String?>(cashHandoverId),
      'note': serializer.toJson<String?>(note),
      'occurredAt': serializer.toJson<String>(occurredAt),
      'deviceId': serializer.toJson<String?>(deviceId),
    };
  }

  DayClosing copyWith({
    String? id,
    String? scope,
    Value<String?> userId = const Value.absent(),
    Value<String?> reversesClosingId = const Value.absent(),
    Value<String?> periodStart = const Value.absent(),
    int? deliveryCount,
    int? totalCollectedKurus,
    int? cashNakitKurus,
    int? cashKartKurus,
    int? cashHavaleKurus,
    int? openCreditKurus,
    int? expectedCashKurus,
    Value<int?> countedCashKurus = const Value.absent(),
    int? diffKurus,
    Value<String?> cashHandoverId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    String? occurredAt,
    Value<String?> deviceId = const Value.absent(),
  }) => DayClosing(
    id: id ?? this.id,
    scope: scope ?? this.scope,
    userId: userId.present ? userId.value : this.userId,
    reversesClosingId: reversesClosingId.present
        ? reversesClosingId.value
        : this.reversesClosingId,
    periodStart: periodStart.present ? periodStart.value : this.periodStart,
    deliveryCount: deliveryCount ?? this.deliveryCount,
    totalCollectedKurus: totalCollectedKurus ?? this.totalCollectedKurus,
    cashNakitKurus: cashNakitKurus ?? this.cashNakitKurus,
    cashKartKurus: cashKartKurus ?? this.cashKartKurus,
    cashHavaleKurus: cashHavaleKurus ?? this.cashHavaleKurus,
    openCreditKurus: openCreditKurus ?? this.openCreditKurus,
    expectedCashKurus: expectedCashKurus ?? this.expectedCashKurus,
    countedCashKurus: countedCashKurus.present
        ? countedCashKurus.value
        : this.countedCashKurus,
    diffKurus: diffKurus ?? this.diffKurus,
    cashHandoverId: cashHandoverId.present
        ? cashHandoverId.value
        : this.cashHandoverId,
    note: note.present ? note.value : this.note,
    occurredAt: occurredAt ?? this.occurredAt,
    deviceId: deviceId.present ? deviceId.value : this.deviceId,
  );
  DayClosing copyWithCompanion(DayClosingsCompanion data) {
    return DayClosing(
      id: data.id.present ? data.id.value : this.id,
      scope: data.scope.present ? data.scope.value : this.scope,
      userId: data.userId.present ? data.userId.value : this.userId,
      reversesClosingId: data.reversesClosingId.present
          ? data.reversesClosingId.value
          : this.reversesClosingId,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      deliveryCount: data.deliveryCount.present
          ? data.deliveryCount.value
          : this.deliveryCount,
      totalCollectedKurus: data.totalCollectedKurus.present
          ? data.totalCollectedKurus.value
          : this.totalCollectedKurus,
      cashNakitKurus: data.cashNakitKurus.present
          ? data.cashNakitKurus.value
          : this.cashNakitKurus,
      cashKartKurus: data.cashKartKurus.present
          ? data.cashKartKurus.value
          : this.cashKartKurus,
      cashHavaleKurus: data.cashHavaleKurus.present
          ? data.cashHavaleKurus.value
          : this.cashHavaleKurus,
      openCreditKurus: data.openCreditKurus.present
          ? data.openCreditKurus.value
          : this.openCreditKurus,
      expectedCashKurus: data.expectedCashKurus.present
          ? data.expectedCashKurus.value
          : this.expectedCashKurus,
      countedCashKurus: data.countedCashKurus.present
          ? data.countedCashKurus.value
          : this.countedCashKurus,
      diffKurus: data.diffKurus.present ? data.diffKurus.value : this.diffKurus,
      cashHandoverId: data.cashHandoverId.present
          ? data.cashHandoverId.value
          : this.cashHandoverId,
      note: data.note.present ? data.note.value : this.note,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayClosing(')
          ..write('id: $id, ')
          ..write('scope: $scope, ')
          ..write('userId: $userId, ')
          ..write('reversesClosingId: $reversesClosingId, ')
          ..write('periodStart: $periodStart, ')
          ..write('deliveryCount: $deliveryCount, ')
          ..write('totalCollectedKurus: $totalCollectedKurus, ')
          ..write('cashNakitKurus: $cashNakitKurus, ')
          ..write('cashKartKurus: $cashKartKurus, ')
          ..write('cashHavaleKurus: $cashHavaleKurus, ')
          ..write('openCreditKurus: $openCreditKurus, ')
          ..write('expectedCashKurus: $expectedCashKurus, ')
          ..write('countedCashKurus: $countedCashKurus, ')
          ..write('diffKurus: $diffKurus, ')
          ..write('cashHandoverId: $cashHandoverId, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scope,
    userId,
    reversesClosingId,
    periodStart,
    deliveryCount,
    totalCollectedKurus,
    cashNakitKurus,
    cashKartKurus,
    cashHavaleKurus,
    openCreditKurus,
    expectedCashKurus,
    countedCashKurus,
    diffKurus,
    cashHandoverId,
    note,
    occurredAt,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayClosing &&
          other.id == this.id &&
          other.scope == this.scope &&
          other.userId == this.userId &&
          other.reversesClosingId == this.reversesClosingId &&
          other.periodStart == this.periodStart &&
          other.deliveryCount == this.deliveryCount &&
          other.totalCollectedKurus == this.totalCollectedKurus &&
          other.cashNakitKurus == this.cashNakitKurus &&
          other.cashKartKurus == this.cashKartKurus &&
          other.cashHavaleKurus == this.cashHavaleKurus &&
          other.openCreditKurus == this.openCreditKurus &&
          other.expectedCashKurus == this.expectedCashKurus &&
          other.countedCashKurus == this.countedCashKurus &&
          other.diffKurus == this.diffKurus &&
          other.cashHandoverId == this.cashHandoverId &&
          other.note == this.note &&
          other.occurredAt == this.occurredAt &&
          other.deviceId == this.deviceId);
}

class DayClosingsCompanion extends UpdateCompanion<DayClosing> {
  final Value<String> id;
  final Value<String> scope;
  final Value<String?> userId;
  final Value<String?> reversesClosingId;
  final Value<String?> periodStart;
  final Value<int> deliveryCount;
  final Value<int> totalCollectedKurus;
  final Value<int> cashNakitKurus;
  final Value<int> cashKartKurus;
  final Value<int> cashHavaleKurus;
  final Value<int> openCreditKurus;
  final Value<int> expectedCashKurus;
  final Value<int?> countedCashKurus;
  final Value<int> diffKurus;
  final Value<String?> cashHandoverId;
  final Value<String?> note;
  final Value<String> occurredAt;
  final Value<String?> deviceId;
  final Value<int> rowid;
  const DayClosingsCompanion({
    this.id = const Value.absent(),
    this.scope = const Value.absent(),
    this.userId = const Value.absent(),
    this.reversesClosingId = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.deliveryCount = const Value.absent(),
    this.totalCollectedKurus = const Value.absent(),
    this.cashNakitKurus = const Value.absent(),
    this.cashKartKurus = const Value.absent(),
    this.cashHavaleKurus = const Value.absent(),
    this.openCreditKurus = const Value.absent(),
    this.expectedCashKurus = const Value.absent(),
    this.countedCashKurus = const Value.absent(),
    this.diffKurus = const Value.absent(),
    this.cashHandoverId = const Value.absent(),
    this.note = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayClosingsCompanion.insert({
    required String id,
    required String scope,
    this.userId = const Value.absent(),
    this.reversesClosingId = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.deliveryCount = const Value.absent(),
    this.totalCollectedKurus = const Value.absent(),
    this.cashNakitKurus = const Value.absent(),
    this.cashKartKurus = const Value.absent(),
    this.cashHavaleKurus = const Value.absent(),
    this.openCreditKurus = const Value.absent(),
    this.expectedCashKurus = const Value.absent(),
    this.countedCashKurus = const Value.absent(),
    this.diffKurus = const Value.absent(),
    this.cashHandoverId = const Value.absent(),
    this.note = const Value.absent(),
    required String occurredAt,
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       scope = Value(scope),
       occurredAt = Value(occurredAt);
  static Insertable<DayClosing> custom({
    Expression<String>? id,
    Expression<String>? scope,
    Expression<String>? userId,
    Expression<String>? reversesClosingId,
    Expression<String>? periodStart,
    Expression<int>? deliveryCount,
    Expression<int>? totalCollectedKurus,
    Expression<int>? cashNakitKurus,
    Expression<int>? cashKartKurus,
    Expression<int>? cashHavaleKurus,
    Expression<int>? openCreditKurus,
    Expression<int>? expectedCashKurus,
    Expression<int>? countedCashKurus,
    Expression<int>? diffKurus,
    Expression<String>? cashHandoverId,
    Expression<String>? note,
    Expression<String>? occurredAt,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scope != null) 'scope': scope,
      if (userId != null) 'user_id': userId,
      if (reversesClosingId != null) 'reverses_closing_id': reversesClosingId,
      if (periodStart != null) 'period_start': periodStart,
      if (deliveryCount != null) 'delivery_count': deliveryCount,
      if (totalCollectedKurus != null)
        'total_collected_kurus': totalCollectedKurus,
      if (cashNakitKurus != null) 'cash_nakit_kurus': cashNakitKurus,
      if (cashKartKurus != null) 'cash_kart_kurus': cashKartKurus,
      if (cashHavaleKurus != null) 'cash_havale_kurus': cashHavaleKurus,
      if (openCreditKurus != null) 'open_credit_kurus': openCreditKurus,
      if (expectedCashKurus != null) 'expected_cash_kurus': expectedCashKurus,
      if (countedCashKurus != null) 'counted_cash_kurus': countedCashKurus,
      if (diffKurus != null) 'diff_kurus': diffKurus,
      if (cashHandoverId != null) 'cash_handover_id': cashHandoverId,
      if (note != null) 'note': note,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayClosingsCompanion copyWith({
    Value<String>? id,
    Value<String>? scope,
    Value<String?>? userId,
    Value<String?>? reversesClosingId,
    Value<String?>? periodStart,
    Value<int>? deliveryCount,
    Value<int>? totalCollectedKurus,
    Value<int>? cashNakitKurus,
    Value<int>? cashKartKurus,
    Value<int>? cashHavaleKurus,
    Value<int>? openCreditKurus,
    Value<int>? expectedCashKurus,
    Value<int?>? countedCashKurus,
    Value<int>? diffKurus,
    Value<String?>? cashHandoverId,
    Value<String?>? note,
    Value<String>? occurredAt,
    Value<String?>? deviceId,
    Value<int>? rowid,
  }) {
    return DayClosingsCompanion(
      id: id ?? this.id,
      scope: scope ?? this.scope,
      userId: userId ?? this.userId,
      reversesClosingId: reversesClosingId ?? this.reversesClosingId,
      periodStart: periodStart ?? this.periodStart,
      deliveryCount: deliveryCount ?? this.deliveryCount,
      totalCollectedKurus: totalCollectedKurus ?? this.totalCollectedKurus,
      cashNakitKurus: cashNakitKurus ?? this.cashNakitKurus,
      cashKartKurus: cashKartKurus ?? this.cashKartKurus,
      cashHavaleKurus: cashHavaleKurus ?? this.cashHavaleKurus,
      openCreditKurus: openCreditKurus ?? this.openCreditKurus,
      expectedCashKurus: expectedCashKurus ?? this.expectedCashKurus,
      countedCashKurus: countedCashKurus ?? this.countedCashKurus,
      diffKurus: diffKurus ?? this.diffKurus,
      cashHandoverId: cashHandoverId ?? this.cashHandoverId,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (reversesClosingId.present) {
      map['reverses_closing_id'] = Variable<String>(reversesClosingId.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<String>(periodStart.value);
    }
    if (deliveryCount.present) {
      map['delivery_count'] = Variable<int>(deliveryCount.value);
    }
    if (totalCollectedKurus.present) {
      map['total_collected_kurus'] = Variable<int>(totalCollectedKurus.value);
    }
    if (cashNakitKurus.present) {
      map['cash_nakit_kurus'] = Variable<int>(cashNakitKurus.value);
    }
    if (cashKartKurus.present) {
      map['cash_kart_kurus'] = Variable<int>(cashKartKurus.value);
    }
    if (cashHavaleKurus.present) {
      map['cash_havale_kurus'] = Variable<int>(cashHavaleKurus.value);
    }
    if (openCreditKurus.present) {
      map['open_credit_kurus'] = Variable<int>(openCreditKurus.value);
    }
    if (expectedCashKurus.present) {
      map['expected_cash_kurus'] = Variable<int>(expectedCashKurus.value);
    }
    if (countedCashKurus.present) {
      map['counted_cash_kurus'] = Variable<int>(countedCashKurus.value);
    }
    if (diffKurus.present) {
      map['diff_kurus'] = Variable<int>(diffKurus.value);
    }
    if (cashHandoverId.present) {
      map['cash_handover_id'] = Variable<String>(cashHandoverId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<String>(occurredAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayClosingsCompanion(')
          ..write('id: $id, ')
          ..write('scope: $scope, ')
          ..write('userId: $userId, ')
          ..write('reversesClosingId: $reversesClosingId, ')
          ..write('periodStart: $periodStart, ')
          ..write('deliveryCount: $deliveryCount, ')
          ..write('totalCollectedKurus: $totalCollectedKurus, ')
          ..write('cashNakitKurus: $cashNakitKurus, ')
          ..write('cashKartKurus: $cashKartKurus, ')
          ..write('cashHavaleKurus: $cashHavaleKurus, ')
          ..write('openCreditKurus: $openCreditKurus, ')
          ..write('expectedCashKurus: $expectedCashKurus, ')
          ..write('countedCashKurus: $countedCashKurus, ')
          ..write('diffKurus: $diffKurus, ')
          ..write('cashHandoverId: $cashHandoverId, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _clientEventIdMeta = const VerificationMeta(
    'clientEventId',
  );
  @override
  late final GeneratedColumn<String> clientEventId = GeneratedColumn<String>(
    'client_event_id',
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
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<String> occurredAt = GeneratedColumn<String>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clientEventId,
    entityType,
    op,
    entityId,
    payload,
    occurredAt,
    deviceId,
    createdAt,
    status,
    attempts,
    lastError,
    tenantId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('client_event_id')) {
      context.handle(
        _clientEventIdMeta,
        clientEventId.isAcceptableOrUnknown(
          data['client_event_id']!,
          _clientEventIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientEventIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {clientEventId},
  ];
  @override
  OutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clientEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_event_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      ),
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      ),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxData extends DataClass implements Insertable<OutboxData> {
  final int id;
  final String clientEventId;
  final String entityType;
  final String op;
  final String? entityId;
  final String payload;
  final String occurredAt;
  final String? deviceId;
  final String createdAt;
  final String status;
  final int attempts;
  final String? lastError;

  /// BAYİ DAMGASI (şema v33, 2026-12-01) — olay hangi bayinin oturumunda yazıldı.
  ///
  /// Yazım anında `sync_meta.tenant_id`den damgalanır ve push ile sunucuya gider; sunucu
  /// damga oturumla uyuşmazsa olayı UYGULAMAZ (`wrong_tenant`). Arıza: telefon başka bayiyle
  /// giriş yapınca önceki bayinin kuyruğu yeni bayiye yazılıyordu.
  ///
  /// null = v33 öncesi satır ya da bayisi henüz bilinmeyen kurulum. İlk senkron yanıtı bayiyi
  /// söyleyince bu satırlar o bayiyle damgalanır (bkz. `SyncEngine.bayiyiOgren`).
  final String? tenantId;
  const OutboxData({
    required this.id,
    required this.clientEventId,
    required this.entityType,
    required this.op,
    this.entityId,
    required this.payload,
    required this.occurredAt,
    this.deviceId,
    required this.createdAt,
    required this.status,
    required this.attempts,
    this.lastError,
    this.tenantId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['client_event_id'] = Variable<String>(clientEventId);
    map['entity_type'] = Variable<String>(entityType);
    map['op'] = Variable<String>(op);
    if (!nullToAbsent || entityId != null) {
      map['entity_id'] = Variable<String>(entityId);
    }
    map['payload'] = Variable<String>(payload);
    map['occurred_at'] = Variable<String>(occurredAt);
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['status'] = Variable<String>(status);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || tenantId != null) {
      map['tenant_id'] = Variable<String>(tenantId);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      id: Value(id),
      clientEventId: Value(clientEventId),
      entityType: Value(entityType),
      op: Value(op),
      entityId: entityId == null && nullToAbsent
          ? const Value.absent()
          : Value(entityId),
      payload: Value(payload),
      occurredAt: Value(occurredAt),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
      createdAt: Value(createdAt),
      status: Value(status),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      tenantId: tenantId == null && nullToAbsent
          ? const Value.absent()
          : Value(tenantId),
    );
  }

  factory OutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxData(
      id: serializer.fromJson<int>(json['id']),
      clientEventId: serializer.fromJson<String>(json['clientEventId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      op: serializer.fromJson<String>(json['op']),
      entityId: serializer.fromJson<String?>(json['entityId']),
      payload: serializer.fromJson<String>(json['payload']),
      occurredAt: serializer.fromJson<String>(json['occurredAt']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      status: serializer.fromJson<String>(json['status']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      tenantId: serializer.fromJson<String?>(json['tenantId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clientEventId': serializer.toJson<String>(clientEventId),
      'entityType': serializer.toJson<String>(entityType),
      'op': serializer.toJson<String>(op),
      'entityId': serializer.toJson<String?>(entityId),
      'payload': serializer.toJson<String>(payload),
      'occurredAt': serializer.toJson<String>(occurredAt),
      'deviceId': serializer.toJson<String?>(deviceId),
      'createdAt': serializer.toJson<String>(createdAt),
      'status': serializer.toJson<String>(status),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'tenantId': serializer.toJson<String?>(tenantId),
    };
  }

  OutboxData copyWith({
    int? id,
    String? clientEventId,
    String? entityType,
    String? op,
    Value<String?> entityId = const Value.absent(),
    String? payload,
    String? occurredAt,
    Value<String?> deviceId = const Value.absent(),
    String? createdAt,
    String? status,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    Value<String?> tenantId = const Value.absent(),
  }) => OutboxData(
    id: id ?? this.id,
    clientEventId: clientEventId ?? this.clientEventId,
    entityType: entityType ?? this.entityType,
    op: op ?? this.op,
    entityId: entityId.present ? entityId.value : this.entityId,
    payload: payload ?? this.payload,
    occurredAt: occurredAt ?? this.occurredAt,
    deviceId: deviceId.present ? deviceId.value : this.deviceId,
    createdAt: createdAt ?? this.createdAt,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    tenantId: tenantId.present ? tenantId.value : this.tenantId,
  );
  OutboxData copyWithCompanion(OutboxCompanion data) {
    return OutboxData(
      id: data.id.present ? data.id.value : this.id,
      clientEventId: data.clientEventId.present
          ? data.clientEventId.value
          : this.clientEventId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      op: data.op.present ? data.op.value : this.op,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      payload: data.payload.present ? data.payload.value : this.payload,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxData(')
          ..write('id: $id, ')
          ..write('clientEventId: $clientEventId, ')
          ..write('entityType: $entityType, ')
          ..write('op: $op, ')
          ..write('entityId: $entityId, ')
          ..write('payload: $payload, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('tenantId: $tenantId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    clientEventId,
    entityType,
    op,
    entityId,
    payload,
    occurredAt,
    deviceId,
    createdAt,
    status,
    attempts,
    lastError,
    tenantId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxData &&
          other.id == this.id &&
          other.clientEventId == this.clientEventId &&
          other.entityType == this.entityType &&
          other.op == this.op &&
          other.entityId == this.entityId &&
          other.payload == this.payload &&
          other.occurredAt == this.occurredAt &&
          other.deviceId == this.deviceId &&
          other.createdAt == this.createdAt &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.tenantId == this.tenantId);
}

class OutboxCompanion extends UpdateCompanion<OutboxData> {
  final Value<int> id;
  final Value<String> clientEventId;
  final Value<String> entityType;
  final Value<String> op;
  final Value<String?> entityId;
  final Value<String> payload;
  final Value<String> occurredAt;
  final Value<String?> deviceId;
  final Value<String> createdAt;
  final Value<String> status;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<String?> tenantId;
  const OutboxCompanion({
    this.id = const Value.absent(),
    this.clientEventId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.op = const Value.absent(),
    this.entityId = const Value.absent(),
    this.payload = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.tenantId = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.id = const Value.absent(),
    required String clientEventId,
    required String entityType,
    required String op,
    this.entityId = const Value.absent(),
    required String payload,
    required String occurredAt,
    this.deviceId = const Value.absent(),
    required String createdAt,
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.tenantId = const Value.absent(),
  }) : clientEventId = Value(clientEventId),
       entityType = Value(entityType),
       op = Value(op),
       payload = Value(payload),
       occurredAt = Value(occurredAt),
       createdAt = Value(createdAt);
  static Insertable<OutboxData> custom({
    Expression<int>? id,
    Expression<String>? clientEventId,
    Expression<String>? entityType,
    Expression<String>? op,
    Expression<String>? entityId,
    Expression<String>? payload,
    Expression<String>? occurredAt,
    Expression<String>? deviceId,
    Expression<String>? createdAt,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<String>? tenantId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clientEventId != null) 'client_event_id': clientEventId,
      if (entityType != null) 'entity_type': entityType,
      if (op != null) 'op': op,
      if (entityId != null) 'entity_id': entityId,
      if (payload != null) 'payload': payload,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (deviceId != null) 'device_id': deviceId,
      if (createdAt != null) 'created_at': createdAt,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (tenantId != null) 'tenant_id': tenantId,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? clientEventId,
    Value<String>? entityType,
    Value<String>? op,
    Value<String?>? entityId,
    Value<String>? payload,
    Value<String>? occurredAt,
    Value<String?>? deviceId,
    Value<String>? createdAt,
    Value<String>? status,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<String?>? tenantId,
  }) {
    return OutboxCompanion(
      id: id ?? this.id,
      clientEventId: clientEventId ?? this.clientEventId,
      entityType: entityType ?? this.entityType,
      op: op ?? this.op,
      entityId: entityId ?? this.entityId,
      payload: payload ?? this.payload,
      occurredAt: occurredAt ?? this.occurredAt,
      deviceId: deviceId ?? this.deviceId,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      tenantId: tenantId ?? this.tenantId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clientEventId.present) {
      map['client_event_id'] = Variable<String>(clientEventId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<String>(occurredAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('id: $id, ')
          ..write('clientEventId: $clientEventId, ')
          ..write('entityType: $entityType, ')
          ..write('op: $op, ')
          ..write('entityId: $entityId, ')
          ..write('payload: $payload, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('tenantId: $tenantId')
          ..write(')'))
        .toString();
  }
}

class $SyncMetaTable extends SyncMeta
    with TableInfo<$SyncMetaTable, SyncMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _lastPulledSeqMeta = const VerificationMeta(
    'lastPulledSeq',
  );
  @override
  late final GeneratedColumn<int> lastPulledSeq = GeneratedColumn<int>(
    'last_pulled_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastServerTimeIsoMeta = const VerificationMeta(
    'lastServerTimeIso',
  );
  @override
  late final GeneratedColumn<String> lastServerTimeIso =
      GeneratedColumn<String>(
        'last_server_time_iso',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _serverTimeOffsetMsMeta =
      const VerificationMeta('serverTimeOffsetMs');
  @override
  late final GeneratedColumn<int> serverTimeOffsetMs = GeneratedColumn<int>(
    'server_time_offset_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _elapsedAnchorMsMeta = const VerificationMeta(
    'elapsedAnchorMs',
  );
  @override
  late final GeneratedColumn<int> elapsedAnchorMs = GeneratedColumn<int>(
    'elapsed_anchor_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snapshotDoneMeta = const VerificationMeta(
    'snapshotDone',
  );
  @override
  late final GeneratedColumn<bool> snapshotDone = GeneratedColumn<bool>(
    'snapshot_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("snapshot_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _validUntilIsoMeta = const VerificationMeta(
    'validUntilIso',
  );
  @override
  late final GeneratedColumn<String> validUntilIso = GeneratedColumn<String>(
    'valid_until_iso',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lockedAtIsoMeta = const VerificationMeta(
    'lockedAtIso',
  );
  @override
  late final GeneratedColumn<String> lockedAtIso = GeneratedColumn<String>(
    'locked_at_iso',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subscriptionStatusMeta =
      const VerificationMeta('subscriptionStatus');
  @override
  late final GeneratedColumn<String> subscriptionStatus =
      GeneratedColumn<String>(
        'subscription_status',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _authTokenMeta = const VerificationMeta(
    'authToken',
  );
  @override
  late final GeneratedColumn<String> authToken = GeneratedColumn<String>(
    'auth_token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userNameMeta = const VerificationMeta(
    'userName',
  );
  @override
  late final GeneratedColumn<String> userName = GeneratedColumn<String>(
    'user_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userRoleMeta = const VerificationMeta(
    'userRole',
  );
  @override
  late final GeneratedColumn<String> userRole = GeneratedColumn<String>(
    'user_role',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tenantNameMeta = const VerificationMeta(
    'tenantName',
  );
  @override
  late final GeneratedColumn<String> tenantName = GeneratedColumn<String>(
    'tenant_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncEpochMeta = const VerificationMeta(
    'syncEpoch',
  );
  @override
  late final GeneratedColumn<String> syncEpoch = GeneratedColumn<String>(
    'sync_epoch',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snapshotImleciMeta = const VerificationMeta(
    'snapshotImleci',
  );
  @override
  late final GeneratedColumn<String> snapshotImleci = GeneratedColumn<String>(
    'snapshot_imleci',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snapshotSeqMeta = const VerificationMeta(
    'snapshotSeq',
  );
  @override
  late final GeneratedColumn<int> snapshotSeq = GeneratedColumn<int>(
    'snapshot_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _apiBaseUrlMeta = const VerificationMeta(
    'apiBaseUrl',
  );
  @override
  late final GeneratedColumn<String> apiBaseUrl = GeneratedColumn<String>(
    'api_base_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _apiVersionMeta = const VerificationMeta(
    'apiVersion',
  );
  @override
  late final GeneratedColumn<String> apiVersion = GeneratedColumn<String>(
    'api_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _karantinaAnahtariMeta = const VerificationMeta(
    'karantinaAnahtari',
  );
  @override
  late final GeneratedColumn<String> karantinaAnahtari =
      GeneratedColumn<String>(
        'karantina_anahtari',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _tenantCodeMeta = const VerificationMeta(
    'tenantCode',
  );
  @override
  late final GeneratedColumn<String> tenantCode = GeneratedColumn<String>(
    'tenant_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _routeCreditsMeta = const VerificationMeta(
    'routeCredits',
  );
  @override
  late final GeneratedColumn<int> routeCredits = GeneratedColumn<int>(
    'route_credits',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _routeCreditsMonthlyMeta =
      const VerificationMeta('routeCreditsMonthly');
  @override
  late final GeneratedColumn<int> routeCreditsMonthly = GeneratedColumn<int>(
    'route_credits_monthly',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _setupCompletedAtMeta = const VerificationMeta(
    'setupCompletedAt',
  );
  @override
  late final GeneratedColumn<String> setupCompletedAt = GeneratedColumn<String>(
    'setup_completed_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _savedTenantCodeMeta = const VerificationMeta(
    'savedTenantCode',
  );
  @override
  late final GeneratedColumn<String> savedTenantCode = GeneratedColumn<String>(
    'saved_tenant_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _savedUsernameMeta = const VerificationMeta(
    'savedUsername',
  );
  @override
  late final GeneratedColumn<String> savedUsername = GeneratedColumn<String>(
    'saved_username',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lastPulledSeq,
    lastServerTimeIso,
    serverTimeOffsetMs,
    elapsedAnchorMs,
    snapshotDone,
    deviceId,
    userId,
    validUntilIso,
    lockedAtIso,
    subscriptionStatus,
    authToken,
    userName,
    userRole,
    tenantName,
    tenantId,
    syncEpoch,
    snapshotImleci,
    snapshotSeq,
    apiBaseUrl,
    apiVersion,
    karantinaAnahtari,
    tenantCode,
    routeCredits,
    routeCreditsMonthly,
    setupCompletedAt,
    themeMode,
    savedTenantCode,
    savedUsername,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('last_pulled_seq')) {
      context.handle(
        _lastPulledSeqMeta,
        lastPulledSeq.isAcceptableOrUnknown(
          data['last_pulled_seq']!,
          _lastPulledSeqMeta,
        ),
      );
    }
    if (data.containsKey('last_server_time_iso')) {
      context.handle(
        _lastServerTimeIsoMeta,
        lastServerTimeIso.isAcceptableOrUnknown(
          data['last_server_time_iso']!,
          _lastServerTimeIsoMeta,
        ),
      );
    }
    if (data.containsKey('server_time_offset_ms')) {
      context.handle(
        _serverTimeOffsetMsMeta,
        serverTimeOffsetMs.isAcceptableOrUnknown(
          data['server_time_offset_ms']!,
          _serverTimeOffsetMsMeta,
        ),
      );
    }
    if (data.containsKey('elapsed_anchor_ms')) {
      context.handle(
        _elapsedAnchorMsMeta,
        elapsedAnchorMs.isAcceptableOrUnknown(
          data['elapsed_anchor_ms']!,
          _elapsedAnchorMsMeta,
        ),
      );
    }
    if (data.containsKey('snapshot_done')) {
      context.handle(
        _snapshotDoneMeta,
        snapshotDone.isAcceptableOrUnknown(
          data['snapshot_done']!,
          _snapshotDoneMeta,
        ),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('valid_until_iso')) {
      context.handle(
        _validUntilIsoMeta,
        validUntilIso.isAcceptableOrUnknown(
          data['valid_until_iso']!,
          _validUntilIsoMeta,
        ),
      );
    }
    if (data.containsKey('locked_at_iso')) {
      context.handle(
        _lockedAtIsoMeta,
        lockedAtIso.isAcceptableOrUnknown(
          data['locked_at_iso']!,
          _lockedAtIsoMeta,
        ),
      );
    }
    if (data.containsKey('subscription_status')) {
      context.handle(
        _subscriptionStatusMeta,
        subscriptionStatus.isAcceptableOrUnknown(
          data['subscription_status']!,
          _subscriptionStatusMeta,
        ),
      );
    }
    if (data.containsKey('auth_token')) {
      context.handle(
        _authTokenMeta,
        authToken.isAcceptableOrUnknown(data['auth_token']!, _authTokenMeta),
      );
    }
    if (data.containsKey('user_name')) {
      context.handle(
        _userNameMeta,
        userName.isAcceptableOrUnknown(data['user_name']!, _userNameMeta),
      );
    }
    if (data.containsKey('user_role')) {
      context.handle(
        _userRoleMeta,
        userRole.isAcceptableOrUnknown(data['user_role']!, _userRoleMeta),
      );
    }
    if (data.containsKey('tenant_name')) {
      context.handle(
        _tenantNameMeta,
        tenantName.isAcceptableOrUnknown(data['tenant_name']!, _tenantNameMeta),
      );
    }
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    }
    if (data.containsKey('sync_epoch')) {
      context.handle(
        _syncEpochMeta,
        syncEpoch.isAcceptableOrUnknown(data['sync_epoch']!, _syncEpochMeta),
      );
    }
    if (data.containsKey('snapshot_imleci')) {
      context.handle(
        _snapshotImleciMeta,
        snapshotImleci.isAcceptableOrUnknown(
          data['snapshot_imleci']!,
          _snapshotImleciMeta,
        ),
      );
    }
    if (data.containsKey('snapshot_seq')) {
      context.handle(
        _snapshotSeqMeta,
        snapshotSeq.isAcceptableOrUnknown(
          data['snapshot_seq']!,
          _snapshotSeqMeta,
        ),
      );
    }
    if (data.containsKey('api_base_url')) {
      context.handle(
        _apiBaseUrlMeta,
        apiBaseUrl.isAcceptableOrUnknown(
          data['api_base_url']!,
          _apiBaseUrlMeta,
        ),
      );
    }
    if (data.containsKey('api_version')) {
      context.handle(
        _apiVersionMeta,
        apiVersion.isAcceptableOrUnknown(data['api_version']!, _apiVersionMeta),
      );
    }
    if (data.containsKey('karantina_anahtari')) {
      context.handle(
        _karantinaAnahtariMeta,
        karantinaAnahtari.isAcceptableOrUnknown(
          data['karantina_anahtari']!,
          _karantinaAnahtariMeta,
        ),
      );
    }
    if (data.containsKey('tenant_code')) {
      context.handle(
        _tenantCodeMeta,
        tenantCode.isAcceptableOrUnknown(data['tenant_code']!, _tenantCodeMeta),
      );
    }
    if (data.containsKey('route_credits')) {
      context.handle(
        _routeCreditsMeta,
        routeCredits.isAcceptableOrUnknown(
          data['route_credits']!,
          _routeCreditsMeta,
        ),
      );
    }
    if (data.containsKey('route_credits_monthly')) {
      context.handle(
        _routeCreditsMonthlyMeta,
        routeCreditsMonthly.isAcceptableOrUnknown(
          data['route_credits_monthly']!,
          _routeCreditsMonthlyMeta,
        ),
      );
    }
    if (data.containsKey('setup_completed_at')) {
      context.handle(
        _setupCompletedAtMeta,
        setupCompletedAt.isAcceptableOrUnknown(
          data['setup_completed_at']!,
          _setupCompletedAtMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('saved_tenant_code')) {
      context.handle(
        _savedTenantCodeMeta,
        savedTenantCode.isAcceptableOrUnknown(
          data['saved_tenant_code']!,
          _savedTenantCodeMeta,
        ),
      );
    }
    if (data.containsKey('saved_username')) {
      context.handle(
        _savedUsernameMeta,
        savedUsername.isAcceptableOrUnknown(
          data['saved_username']!,
          _savedUsernameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lastPulledSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_pulled_seq'],
      )!,
      lastServerTimeIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_server_time_iso'],
      ),
      serverTimeOffsetMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_time_offset_ms'],
      )!,
      elapsedAnchorMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_anchor_ms'],
      ),
      snapshotDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}snapshot_done'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      ),
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      validUntilIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valid_until_iso'],
      ),
      lockedAtIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locked_at_iso'],
      ),
      subscriptionStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subscription_status'],
      ),
      authToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auth_token'],
      ),
      userName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_name'],
      ),
      userRole: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_role'],
      ),
      tenantName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_name'],
      ),
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      ),
      syncEpoch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_epoch'],
      ),
      snapshotImleci: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot_imleci'],
      ),
      snapshotSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snapshot_seq'],
      ),
      apiBaseUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}api_base_url'],
      ),
      apiVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}api_version'],
      ),
      karantinaAnahtari: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}karantina_anahtari'],
      ),
      tenantCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_code'],
      ),
      routeCredits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}route_credits'],
      )!,
      routeCreditsMonthly: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}route_credits_monthly'],
      )!,
      setupCompletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setup_completed_at'],
      ),
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      ),
      savedTenantCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_tenant_code'],
      ),
      savedUsername: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_username'],
      ),
    );
  }

  @override
  $SyncMetaTable createAlias(String alias) {
    return $SyncMetaTable(attachedDatabase, alias);
  }
}

class SyncMetaData extends DataClass implements Insertable<SyncMetaData> {
  final int id;
  final int lastPulledSeq;
  final String? lastServerTimeIso;
  final int serverTimeOffsetMs;
  final int? elapsedAnchorMs;
  final bool snapshotDone;
  final String? deviceId;

  /// Oturumdaki kullanıcı (FAZ 4): teslim/tahsilatta collected_by_user_id ve kasa devrinde from_user_id
  /// kaynağı. Login akışı doldurur (Faz 5); yoksa null → nakit atfı boş, kasa devri opsiyonel.
  final String? userId;

  /// Abonelik durumu ÖNBELLEĞİ (FAZ 5a — DECISIONS: tek doğru kaynak sunucu, istemci önbellekler).
  /// Sunucunun her push/pull yanıtındaki `subscription` bloğundan yazılır. İstemci ileri-sadece saatle
  /// (lastServerTimeIso + elapsedAnchorMs) kilit/grace kararını bu değerlerden verir.
  final String? validUntilIso;
  final String? lockedAtIso;
  final String? subscriptionStatus;

  /// Oturum (DİLİM 1 — Saha UI). Sanctum bearer token'ı uygulama-özel sandbox'taki bu DB'de durur;
  /// cihaz bayinindir, DB dosyasına başka uygulama erişemez (Android app-private). Token NULL = çıkış.
  /// Çıkışta yalnız token silinir — yerel iş verisi KALIR (offline-first; veri kaybettirme yok).
  final String? authToken;
  final String? userName;
  final String? userRole;
  final String? tenantName;

  /// BU DOSYANIN SAHİBİ BAYİ (şema v33, 2026-12-01). Çıkışta SİLİNMEZ: başka bayiyle giriş
  /// yapılınca dosya bu kimlikle kenara alınır (`BayiDosyalari`), aynı bayi dönünce geri gelir.
  /// Giriş yanıtı ve her senkron yanıtı yazar. null = v33 öncesi kurulum, henüz bilinmiyor.
  final String? tenantId;

  /// SON GÖRÜLEN SENKRON DÖNEMİ (şema v34, 2026-12-02). Sunucu yedekten dönünce ya da onarılınca
  /// dönem değişir; telefon farkı görünce o turda tam denetim yapar (bkz. `SyncEngine._donemiOgren`).
  /// null = henüz görülmedi; ilk görülen dönem yalnız kaydedilir, denetim tetiklemez.
  final String? syncEpoch;

  /// YARIM İLK İNDİRMENİN KALDIĞI YER (şema v35, 2026-12-02). Sunucunun sayfa imleci
  /// (`tip:son-id`) ve indirmenin BAŞLADIĞI andaki sunucu sayacı. Her sayfayla aynı işlemde yazılır;
  /// indirme bitince ikisi de silinir ve `lastPulledSeq` = [snapshotSeq] olur.
  ///
  /// ARIZA (yük testinde ölçüldü, 54.000 satırlık bayi): imleç bellekte tutuluyordu ve bir çekme
  /// turu en çok 100 sayfa çekiyordu. ~110 sayfalık indirme turda bitmiyor, sonraki tur BAŞTAN
  /// başlıyordu; telefon o bayiye hiç giremiyordu. İkinci bir gizli kusur: bitişte imleç son
  /// sayfanın sayacına yazılıyordu, ilk ve son sayfa arasındaki değişiklikler hiç inmiyordu.
  final String? snapshotImleci;
  final int? snapshotSeq;

  /// API taban adresi (varsayılan üretim; geliştirmede login ekranından değiştirilebilir).
  final String? apiBaseUrl;

  /// SUNUCUNUN SÖZLEŞME SÜRÜMÜ (`api_version`, SemVer) — son senkron turunda görülen değer.
  ///
  /// NEDEN SAKLANIYOR, anlık okunmuyor: uygulama offline-first çalışır ve bayi Ayarlar'ı çoğu
  /// zaman ağ yokken açar. Değeri saklamayan bir gösterim, tam da "sunucuya ulaşamıyorum"
  /// anında — yani sürümün en çok merak edildiği anda — boş kalırdı.
  ///
  /// null = "bu cihaz sunucuyla hiç konuşmadı ya da sunucu sürümünü henüz bildirmiyor".
  /// Eski değer YENİSİYLE EZİLİR ama YOKLUKLA EZİLMEZ (bkz. SyncEngine): sürüm bildirmeyen bir
  /// yanıt, bilinen son sürümü silmek için gerekçe değildir.
  final String? apiVersion;

  /// KARANTİNANIN SON YENİDEN DENENDİĞİ SÜRÜM ÇİFTİ: `<yapım>|<api_version>` (şema v32).
  ///
  /// Uygulama ya da sunucu değişince reddedilmiş kayıtlar bir kez daha denenir; anahtar aynı
  /// sürümde ikinci denemeyi engeller. Gerekçe `SyncItme.karantinayiYenidenDene`.
  final String? karantinaAnahtari;

  /// SUNUCU SAHİPLİ, salt-okunur önbellek (subscription bloğundan): tasarımdaki "Firma Kodu"
  /// (değiştirilemez) ve "Oto Sırala (rota) · N hak" sayacı. İstemci bunları YAZAMAZ.
  final String? tenantCode;
  final int routeCredits;

  /// Aylık oto-sıralama kotası (çekmecedeki "Aylık 50"). Kalan/kota oranı ilerleme çubuğunu
  /// çizer; kota bilinmezse çubuk çizilemez, o yüzden ayrı alan olarak saklanır.
  final int routeCreditsMonthly;

  /// CİHAZ-YEREL tercihler (senkronlanmaz): izin sihirbazının tamamlanma damgası ve tema seçimi.
  /// İzinler cihaza özgüdür — başka cihaza taşınmaları yanlış olurdu.
  final String? setupCompletedAt;
  final String? themeMode;

  /// "Beni hatırla" — giriş ekranının ÖNDOLDURDUĞU kimlik. CİHAZ-YEREL, senkronlanmaz.
  ///
  /// ⚠️ PAROLA BURADA YOK VE OLMAYACAK. Saklanan tek şey, kullanıcının zaten ekranda gördüğü
  /// iki genel bilgidir: firma kodu (İşletme Profili onu "değiştirilemez" diye yayınlıyor) ve
  /// kullanıcı adı. Parolayı da saklamak, oturum açma kapısını "cihazı eline geçiren herkes
  /// girebilir"e indirirdi — oysa çıkış yapmanın TEK anlamı budur. Kolaylık zaten büyük kısmı
  /// karşılanıyor: `authToken` çıkış yapılana kadar durur, yani bu iki alan yalnız BİLİNÇLİ
  /// çıkıştan sonraki girişte okunur.
  ///
  /// [savedTenantCode] SUNUCU SAHİPLİ [tenantCode]'dan AYRI bir alandır ve bilerek öyledir:
  /// o, senkronun yazdığı bir önbellektir (istemci yazamaz) ve oturum yokken doğruluğu
  /// garanti değildir; bu ise kullanıcının kendi yazdığı, kendi kapatabildiği bir tercihtir.
  /// Tek kolona bindirmek, "hatırlama"yı kapatan bayinin ekranında sunucudan gelen kodun
  /// yine belirmesi demek olurdu.
  ///
  /// İkisi de null = hatırlama KAPALI (varsayılan).
  final String? savedTenantCode;
  final String? savedUsername;
  const SyncMetaData({
    required this.id,
    required this.lastPulledSeq,
    this.lastServerTimeIso,
    required this.serverTimeOffsetMs,
    this.elapsedAnchorMs,
    required this.snapshotDone,
    this.deviceId,
    this.userId,
    this.validUntilIso,
    this.lockedAtIso,
    this.subscriptionStatus,
    this.authToken,
    this.userName,
    this.userRole,
    this.tenantName,
    this.tenantId,
    this.syncEpoch,
    this.snapshotImleci,
    this.snapshotSeq,
    this.apiBaseUrl,
    this.apiVersion,
    this.karantinaAnahtari,
    this.tenantCode,
    required this.routeCredits,
    required this.routeCreditsMonthly,
    this.setupCompletedAt,
    this.themeMode,
    this.savedTenantCode,
    this.savedUsername,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['last_pulled_seq'] = Variable<int>(lastPulledSeq);
    if (!nullToAbsent || lastServerTimeIso != null) {
      map['last_server_time_iso'] = Variable<String>(lastServerTimeIso);
    }
    map['server_time_offset_ms'] = Variable<int>(serverTimeOffsetMs);
    if (!nullToAbsent || elapsedAnchorMs != null) {
      map['elapsed_anchor_ms'] = Variable<int>(elapsedAnchorMs);
    }
    map['snapshot_done'] = Variable<bool>(snapshotDone);
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    if (!nullToAbsent || validUntilIso != null) {
      map['valid_until_iso'] = Variable<String>(validUntilIso);
    }
    if (!nullToAbsent || lockedAtIso != null) {
      map['locked_at_iso'] = Variable<String>(lockedAtIso);
    }
    if (!nullToAbsent || subscriptionStatus != null) {
      map['subscription_status'] = Variable<String>(subscriptionStatus);
    }
    if (!nullToAbsent || authToken != null) {
      map['auth_token'] = Variable<String>(authToken);
    }
    if (!nullToAbsent || userName != null) {
      map['user_name'] = Variable<String>(userName);
    }
    if (!nullToAbsent || userRole != null) {
      map['user_role'] = Variable<String>(userRole);
    }
    if (!nullToAbsent || tenantName != null) {
      map['tenant_name'] = Variable<String>(tenantName);
    }
    if (!nullToAbsent || tenantId != null) {
      map['tenant_id'] = Variable<String>(tenantId);
    }
    if (!nullToAbsent || syncEpoch != null) {
      map['sync_epoch'] = Variable<String>(syncEpoch);
    }
    if (!nullToAbsent || snapshotImleci != null) {
      map['snapshot_imleci'] = Variable<String>(snapshotImleci);
    }
    if (!nullToAbsent || snapshotSeq != null) {
      map['snapshot_seq'] = Variable<int>(snapshotSeq);
    }
    if (!nullToAbsent || apiBaseUrl != null) {
      map['api_base_url'] = Variable<String>(apiBaseUrl);
    }
    if (!nullToAbsent || apiVersion != null) {
      map['api_version'] = Variable<String>(apiVersion);
    }
    if (!nullToAbsent || karantinaAnahtari != null) {
      map['karantina_anahtari'] = Variable<String>(karantinaAnahtari);
    }
    if (!nullToAbsent || tenantCode != null) {
      map['tenant_code'] = Variable<String>(tenantCode);
    }
    map['route_credits'] = Variable<int>(routeCredits);
    map['route_credits_monthly'] = Variable<int>(routeCreditsMonthly);
    if (!nullToAbsent || setupCompletedAt != null) {
      map['setup_completed_at'] = Variable<String>(setupCompletedAt);
    }
    if (!nullToAbsent || themeMode != null) {
      map['theme_mode'] = Variable<String>(themeMode);
    }
    if (!nullToAbsent || savedTenantCode != null) {
      map['saved_tenant_code'] = Variable<String>(savedTenantCode);
    }
    if (!nullToAbsent || savedUsername != null) {
      map['saved_username'] = Variable<String>(savedUsername);
    }
    return map;
  }

  SyncMetaCompanion toCompanion(bool nullToAbsent) {
    return SyncMetaCompanion(
      id: Value(id),
      lastPulledSeq: Value(lastPulledSeq),
      lastServerTimeIso: lastServerTimeIso == null && nullToAbsent
          ? const Value.absent()
          : Value(lastServerTimeIso),
      serverTimeOffsetMs: Value(serverTimeOffsetMs),
      elapsedAnchorMs: elapsedAnchorMs == null && nullToAbsent
          ? const Value.absent()
          : Value(elapsedAnchorMs),
      snapshotDone: Value(snapshotDone),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      validUntilIso: validUntilIso == null && nullToAbsent
          ? const Value.absent()
          : Value(validUntilIso),
      lockedAtIso: lockedAtIso == null && nullToAbsent
          ? const Value.absent()
          : Value(lockedAtIso),
      subscriptionStatus: subscriptionStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(subscriptionStatus),
      authToken: authToken == null && nullToAbsent
          ? const Value.absent()
          : Value(authToken),
      userName: userName == null && nullToAbsent
          ? const Value.absent()
          : Value(userName),
      userRole: userRole == null && nullToAbsent
          ? const Value.absent()
          : Value(userRole),
      tenantName: tenantName == null && nullToAbsent
          ? const Value.absent()
          : Value(tenantName),
      tenantId: tenantId == null && nullToAbsent
          ? const Value.absent()
          : Value(tenantId),
      syncEpoch: syncEpoch == null && nullToAbsent
          ? const Value.absent()
          : Value(syncEpoch),
      snapshotImleci: snapshotImleci == null && nullToAbsent
          ? const Value.absent()
          : Value(snapshotImleci),
      snapshotSeq: snapshotSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(snapshotSeq),
      apiBaseUrl: apiBaseUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(apiBaseUrl),
      apiVersion: apiVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(apiVersion),
      karantinaAnahtari: karantinaAnahtari == null && nullToAbsent
          ? const Value.absent()
          : Value(karantinaAnahtari),
      tenantCode: tenantCode == null && nullToAbsent
          ? const Value.absent()
          : Value(tenantCode),
      routeCredits: Value(routeCredits),
      routeCreditsMonthly: Value(routeCreditsMonthly),
      setupCompletedAt: setupCompletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(setupCompletedAt),
      themeMode: themeMode == null && nullToAbsent
          ? const Value.absent()
          : Value(themeMode),
      savedTenantCode: savedTenantCode == null && nullToAbsent
          ? const Value.absent()
          : Value(savedTenantCode),
      savedUsername: savedUsername == null && nullToAbsent
          ? const Value.absent()
          : Value(savedUsername),
    );
  }

  factory SyncMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetaData(
      id: serializer.fromJson<int>(json['id']),
      lastPulledSeq: serializer.fromJson<int>(json['lastPulledSeq']),
      lastServerTimeIso: serializer.fromJson<String?>(
        json['lastServerTimeIso'],
      ),
      serverTimeOffsetMs: serializer.fromJson<int>(json['serverTimeOffsetMs']),
      elapsedAnchorMs: serializer.fromJson<int?>(json['elapsedAnchorMs']),
      snapshotDone: serializer.fromJson<bool>(json['snapshotDone']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
      userId: serializer.fromJson<String?>(json['userId']),
      validUntilIso: serializer.fromJson<String?>(json['validUntilIso']),
      lockedAtIso: serializer.fromJson<String?>(json['lockedAtIso']),
      subscriptionStatus: serializer.fromJson<String?>(
        json['subscriptionStatus'],
      ),
      authToken: serializer.fromJson<String?>(json['authToken']),
      userName: serializer.fromJson<String?>(json['userName']),
      userRole: serializer.fromJson<String?>(json['userRole']),
      tenantName: serializer.fromJson<String?>(json['tenantName']),
      tenantId: serializer.fromJson<String?>(json['tenantId']),
      syncEpoch: serializer.fromJson<String?>(json['syncEpoch']),
      snapshotImleci: serializer.fromJson<String?>(json['snapshotImleci']),
      snapshotSeq: serializer.fromJson<int?>(json['snapshotSeq']),
      apiBaseUrl: serializer.fromJson<String?>(json['apiBaseUrl']),
      apiVersion: serializer.fromJson<String?>(json['apiVersion']),
      karantinaAnahtari: serializer.fromJson<String?>(
        json['karantinaAnahtari'],
      ),
      tenantCode: serializer.fromJson<String?>(json['tenantCode']),
      routeCredits: serializer.fromJson<int>(json['routeCredits']),
      routeCreditsMonthly: serializer.fromJson<int>(
        json['routeCreditsMonthly'],
      ),
      setupCompletedAt: serializer.fromJson<String?>(json['setupCompletedAt']),
      themeMode: serializer.fromJson<String?>(json['themeMode']),
      savedTenantCode: serializer.fromJson<String?>(json['savedTenantCode']),
      savedUsername: serializer.fromJson<String?>(json['savedUsername']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lastPulledSeq': serializer.toJson<int>(lastPulledSeq),
      'lastServerTimeIso': serializer.toJson<String?>(lastServerTimeIso),
      'serverTimeOffsetMs': serializer.toJson<int>(serverTimeOffsetMs),
      'elapsedAnchorMs': serializer.toJson<int?>(elapsedAnchorMs),
      'snapshotDone': serializer.toJson<bool>(snapshotDone),
      'deviceId': serializer.toJson<String?>(deviceId),
      'userId': serializer.toJson<String?>(userId),
      'validUntilIso': serializer.toJson<String?>(validUntilIso),
      'lockedAtIso': serializer.toJson<String?>(lockedAtIso),
      'subscriptionStatus': serializer.toJson<String?>(subscriptionStatus),
      'authToken': serializer.toJson<String?>(authToken),
      'userName': serializer.toJson<String?>(userName),
      'userRole': serializer.toJson<String?>(userRole),
      'tenantName': serializer.toJson<String?>(tenantName),
      'tenantId': serializer.toJson<String?>(tenantId),
      'syncEpoch': serializer.toJson<String?>(syncEpoch),
      'snapshotImleci': serializer.toJson<String?>(snapshotImleci),
      'snapshotSeq': serializer.toJson<int?>(snapshotSeq),
      'apiBaseUrl': serializer.toJson<String?>(apiBaseUrl),
      'apiVersion': serializer.toJson<String?>(apiVersion),
      'karantinaAnahtari': serializer.toJson<String?>(karantinaAnahtari),
      'tenantCode': serializer.toJson<String?>(tenantCode),
      'routeCredits': serializer.toJson<int>(routeCredits),
      'routeCreditsMonthly': serializer.toJson<int>(routeCreditsMonthly),
      'setupCompletedAt': serializer.toJson<String?>(setupCompletedAt),
      'themeMode': serializer.toJson<String?>(themeMode),
      'savedTenantCode': serializer.toJson<String?>(savedTenantCode),
      'savedUsername': serializer.toJson<String?>(savedUsername),
    };
  }

  SyncMetaData copyWith({
    int? id,
    int? lastPulledSeq,
    Value<String?> lastServerTimeIso = const Value.absent(),
    int? serverTimeOffsetMs,
    Value<int?> elapsedAnchorMs = const Value.absent(),
    bool? snapshotDone,
    Value<String?> deviceId = const Value.absent(),
    Value<String?> userId = const Value.absent(),
    Value<String?> validUntilIso = const Value.absent(),
    Value<String?> lockedAtIso = const Value.absent(),
    Value<String?> subscriptionStatus = const Value.absent(),
    Value<String?> authToken = const Value.absent(),
    Value<String?> userName = const Value.absent(),
    Value<String?> userRole = const Value.absent(),
    Value<String?> tenantName = const Value.absent(),
    Value<String?> tenantId = const Value.absent(),
    Value<String?> syncEpoch = const Value.absent(),
    Value<String?> snapshotImleci = const Value.absent(),
    Value<int?> snapshotSeq = const Value.absent(),
    Value<String?> apiBaseUrl = const Value.absent(),
    Value<String?> apiVersion = const Value.absent(),
    Value<String?> karantinaAnahtari = const Value.absent(),
    Value<String?> tenantCode = const Value.absent(),
    int? routeCredits,
    int? routeCreditsMonthly,
    Value<String?> setupCompletedAt = const Value.absent(),
    Value<String?> themeMode = const Value.absent(),
    Value<String?> savedTenantCode = const Value.absent(),
    Value<String?> savedUsername = const Value.absent(),
  }) => SyncMetaData(
    id: id ?? this.id,
    lastPulledSeq: lastPulledSeq ?? this.lastPulledSeq,
    lastServerTimeIso: lastServerTimeIso.present
        ? lastServerTimeIso.value
        : this.lastServerTimeIso,
    serverTimeOffsetMs: serverTimeOffsetMs ?? this.serverTimeOffsetMs,
    elapsedAnchorMs: elapsedAnchorMs.present
        ? elapsedAnchorMs.value
        : this.elapsedAnchorMs,
    snapshotDone: snapshotDone ?? this.snapshotDone,
    deviceId: deviceId.present ? deviceId.value : this.deviceId,
    userId: userId.present ? userId.value : this.userId,
    validUntilIso: validUntilIso.present
        ? validUntilIso.value
        : this.validUntilIso,
    lockedAtIso: lockedAtIso.present ? lockedAtIso.value : this.lockedAtIso,
    subscriptionStatus: subscriptionStatus.present
        ? subscriptionStatus.value
        : this.subscriptionStatus,
    authToken: authToken.present ? authToken.value : this.authToken,
    userName: userName.present ? userName.value : this.userName,
    userRole: userRole.present ? userRole.value : this.userRole,
    tenantName: tenantName.present ? tenantName.value : this.tenantName,
    tenantId: tenantId.present ? tenantId.value : this.tenantId,
    syncEpoch: syncEpoch.present ? syncEpoch.value : this.syncEpoch,
    snapshotImleci: snapshotImleci.present
        ? snapshotImleci.value
        : this.snapshotImleci,
    snapshotSeq: snapshotSeq.present ? snapshotSeq.value : this.snapshotSeq,
    apiBaseUrl: apiBaseUrl.present ? apiBaseUrl.value : this.apiBaseUrl,
    apiVersion: apiVersion.present ? apiVersion.value : this.apiVersion,
    karantinaAnahtari: karantinaAnahtari.present
        ? karantinaAnahtari.value
        : this.karantinaAnahtari,
    tenantCode: tenantCode.present ? tenantCode.value : this.tenantCode,
    routeCredits: routeCredits ?? this.routeCredits,
    routeCreditsMonthly: routeCreditsMonthly ?? this.routeCreditsMonthly,
    setupCompletedAt: setupCompletedAt.present
        ? setupCompletedAt.value
        : this.setupCompletedAt,
    themeMode: themeMode.present ? themeMode.value : this.themeMode,
    savedTenantCode: savedTenantCode.present
        ? savedTenantCode.value
        : this.savedTenantCode,
    savedUsername: savedUsername.present
        ? savedUsername.value
        : this.savedUsername,
  );
  SyncMetaData copyWithCompanion(SyncMetaCompanion data) {
    return SyncMetaData(
      id: data.id.present ? data.id.value : this.id,
      lastPulledSeq: data.lastPulledSeq.present
          ? data.lastPulledSeq.value
          : this.lastPulledSeq,
      lastServerTimeIso: data.lastServerTimeIso.present
          ? data.lastServerTimeIso.value
          : this.lastServerTimeIso,
      serverTimeOffsetMs: data.serverTimeOffsetMs.present
          ? data.serverTimeOffsetMs.value
          : this.serverTimeOffsetMs,
      elapsedAnchorMs: data.elapsedAnchorMs.present
          ? data.elapsedAnchorMs.value
          : this.elapsedAnchorMs,
      snapshotDone: data.snapshotDone.present
          ? data.snapshotDone.value
          : this.snapshotDone,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      userId: data.userId.present ? data.userId.value : this.userId,
      validUntilIso: data.validUntilIso.present
          ? data.validUntilIso.value
          : this.validUntilIso,
      lockedAtIso: data.lockedAtIso.present
          ? data.lockedAtIso.value
          : this.lockedAtIso,
      subscriptionStatus: data.subscriptionStatus.present
          ? data.subscriptionStatus.value
          : this.subscriptionStatus,
      authToken: data.authToken.present ? data.authToken.value : this.authToken,
      userName: data.userName.present ? data.userName.value : this.userName,
      userRole: data.userRole.present ? data.userRole.value : this.userRole,
      tenantName: data.tenantName.present
          ? data.tenantName.value
          : this.tenantName,
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
      syncEpoch: data.syncEpoch.present ? data.syncEpoch.value : this.syncEpoch,
      snapshotImleci: data.snapshotImleci.present
          ? data.snapshotImleci.value
          : this.snapshotImleci,
      snapshotSeq: data.snapshotSeq.present
          ? data.snapshotSeq.value
          : this.snapshotSeq,
      apiBaseUrl: data.apiBaseUrl.present
          ? data.apiBaseUrl.value
          : this.apiBaseUrl,
      apiVersion: data.apiVersion.present
          ? data.apiVersion.value
          : this.apiVersion,
      karantinaAnahtari: data.karantinaAnahtari.present
          ? data.karantinaAnahtari.value
          : this.karantinaAnahtari,
      tenantCode: data.tenantCode.present
          ? data.tenantCode.value
          : this.tenantCode,
      routeCredits: data.routeCredits.present
          ? data.routeCredits.value
          : this.routeCredits,
      routeCreditsMonthly: data.routeCreditsMonthly.present
          ? data.routeCreditsMonthly.value
          : this.routeCreditsMonthly,
      setupCompletedAt: data.setupCompletedAt.present
          ? data.setupCompletedAt.value
          : this.setupCompletedAt,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      savedTenantCode: data.savedTenantCode.present
          ? data.savedTenantCode.value
          : this.savedTenantCode,
      savedUsername: data.savedUsername.present
          ? data.savedUsername.value
          : this.savedUsername,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetaData(')
          ..write('id: $id, ')
          ..write('lastPulledSeq: $lastPulledSeq, ')
          ..write('lastServerTimeIso: $lastServerTimeIso, ')
          ..write('serverTimeOffsetMs: $serverTimeOffsetMs, ')
          ..write('elapsedAnchorMs: $elapsedAnchorMs, ')
          ..write('snapshotDone: $snapshotDone, ')
          ..write('deviceId: $deviceId, ')
          ..write('userId: $userId, ')
          ..write('validUntilIso: $validUntilIso, ')
          ..write('lockedAtIso: $lockedAtIso, ')
          ..write('subscriptionStatus: $subscriptionStatus, ')
          ..write('authToken: $authToken, ')
          ..write('userName: $userName, ')
          ..write('userRole: $userRole, ')
          ..write('tenantName: $tenantName, ')
          ..write('tenantId: $tenantId, ')
          ..write('syncEpoch: $syncEpoch, ')
          ..write('snapshotImleci: $snapshotImleci, ')
          ..write('snapshotSeq: $snapshotSeq, ')
          ..write('apiBaseUrl: $apiBaseUrl, ')
          ..write('apiVersion: $apiVersion, ')
          ..write('karantinaAnahtari: $karantinaAnahtari, ')
          ..write('tenantCode: $tenantCode, ')
          ..write('routeCredits: $routeCredits, ')
          ..write('routeCreditsMonthly: $routeCreditsMonthly, ')
          ..write('setupCompletedAt: $setupCompletedAt, ')
          ..write('themeMode: $themeMode, ')
          ..write('savedTenantCode: $savedTenantCode, ')
          ..write('savedUsername: $savedUsername')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    lastPulledSeq,
    lastServerTimeIso,
    serverTimeOffsetMs,
    elapsedAnchorMs,
    snapshotDone,
    deviceId,
    userId,
    validUntilIso,
    lockedAtIso,
    subscriptionStatus,
    authToken,
    userName,
    userRole,
    tenantName,
    tenantId,
    syncEpoch,
    snapshotImleci,
    snapshotSeq,
    apiBaseUrl,
    apiVersion,
    karantinaAnahtari,
    tenantCode,
    routeCredits,
    routeCreditsMonthly,
    setupCompletedAt,
    themeMode,
    savedTenantCode,
    savedUsername,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetaData &&
          other.id == this.id &&
          other.lastPulledSeq == this.lastPulledSeq &&
          other.lastServerTimeIso == this.lastServerTimeIso &&
          other.serverTimeOffsetMs == this.serverTimeOffsetMs &&
          other.elapsedAnchorMs == this.elapsedAnchorMs &&
          other.snapshotDone == this.snapshotDone &&
          other.deviceId == this.deviceId &&
          other.userId == this.userId &&
          other.validUntilIso == this.validUntilIso &&
          other.lockedAtIso == this.lockedAtIso &&
          other.subscriptionStatus == this.subscriptionStatus &&
          other.authToken == this.authToken &&
          other.userName == this.userName &&
          other.userRole == this.userRole &&
          other.tenantName == this.tenantName &&
          other.tenantId == this.tenantId &&
          other.syncEpoch == this.syncEpoch &&
          other.snapshotImleci == this.snapshotImleci &&
          other.snapshotSeq == this.snapshotSeq &&
          other.apiBaseUrl == this.apiBaseUrl &&
          other.apiVersion == this.apiVersion &&
          other.karantinaAnahtari == this.karantinaAnahtari &&
          other.tenantCode == this.tenantCode &&
          other.routeCredits == this.routeCredits &&
          other.routeCreditsMonthly == this.routeCreditsMonthly &&
          other.setupCompletedAt == this.setupCompletedAt &&
          other.themeMode == this.themeMode &&
          other.savedTenantCode == this.savedTenantCode &&
          other.savedUsername == this.savedUsername);
}

class SyncMetaCompanion extends UpdateCompanion<SyncMetaData> {
  final Value<int> id;
  final Value<int> lastPulledSeq;
  final Value<String?> lastServerTimeIso;
  final Value<int> serverTimeOffsetMs;
  final Value<int?> elapsedAnchorMs;
  final Value<bool> snapshotDone;
  final Value<String?> deviceId;
  final Value<String?> userId;
  final Value<String?> validUntilIso;
  final Value<String?> lockedAtIso;
  final Value<String?> subscriptionStatus;
  final Value<String?> authToken;
  final Value<String?> userName;
  final Value<String?> userRole;
  final Value<String?> tenantName;
  final Value<String?> tenantId;
  final Value<String?> syncEpoch;
  final Value<String?> snapshotImleci;
  final Value<int?> snapshotSeq;
  final Value<String?> apiBaseUrl;
  final Value<String?> apiVersion;
  final Value<String?> karantinaAnahtari;
  final Value<String?> tenantCode;
  final Value<int> routeCredits;
  final Value<int> routeCreditsMonthly;
  final Value<String?> setupCompletedAt;
  final Value<String?> themeMode;
  final Value<String?> savedTenantCode;
  final Value<String?> savedUsername;
  const SyncMetaCompanion({
    this.id = const Value.absent(),
    this.lastPulledSeq = const Value.absent(),
    this.lastServerTimeIso = const Value.absent(),
    this.serverTimeOffsetMs = const Value.absent(),
    this.elapsedAnchorMs = const Value.absent(),
    this.snapshotDone = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.userId = const Value.absent(),
    this.validUntilIso = const Value.absent(),
    this.lockedAtIso = const Value.absent(),
    this.subscriptionStatus = const Value.absent(),
    this.authToken = const Value.absent(),
    this.userName = const Value.absent(),
    this.userRole = const Value.absent(),
    this.tenantName = const Value.absent(),
    this.tenantId = const Value.absent(),
    this.syncEpoch = const Value.absent(),
    this.snapshotImleci = const Value.absent(),
    this.snapshotSeq = const Value.absent(),
    this.apiBaseUrl = const Value.absent(),
    this.apiVersion = const Value.absent(),
    this.karantinaAnahtari = const Value.absent(),
    this.tenantCode = const Value.absent(),
    this.routeCredits = const Value.absent(),
    this.routeCreditsMonthly = const Value.absent(),
    this.setupCompletedAt = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.savedTenantCode = const Value.absent(),
    this.savedUsername = const Value.absent(),
  });
  SyncMetaCompanion.insert({
    this.id = const Value.absent(),
    this.lastPulledSeq = const Value.absent(),
    this.lastServerTimeIso = const Value.absent(),
    this.serverTimeOffsetMs = const Value.absent(),
    this.elapsedAnchorMs = const Value.absent(),
    this.snapshotDone = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.userId = const Value.absent(),
    this.validUntilIso = const Value.absent(),
    this.lockedAtIso = const Value.absent(),
    this.subscriptionStatus = const Value.absent(),
    this.authToken = const Value.absent(),
    this.userName = const Value.absent(),
    this.userRole = const Value.absent(),
    this.tenantName = const Value.absent(),
    this.tenantId = const Value.absent(),
    this.syncEpoch = const Value.absent(),
    this.snapshotImleci = const Value.absent(),
    this.snapshotSeq = const Value.absent(),
    this.apiBaseUrl = const Value.absent(),
    this.apiVersion = const Value.absent(),
    this.karantinaAnahtari = const Value.absent(),
    this.tenantCode = const Value.absent(),
    this.routeCredits = const Value.absent(),
    this.routeCreditsMonthly = const Value.absent(),
    this.setupCompletedAt = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.savedTenantCode = const Value.absent(),
    this.savedUsername = const Value.absent(),
  });
  static Insertable<SyncMetaData> custom({
    Expression<int>? id,
    Expression<int>? lastPulledSeq,
    Expression<String>? lastServerTimeIso,
    Expression<int>? serverTimeOffsetMs,
    Expression<int>? elapsedAnchorMs,
    Expression<bool>? snapshotDone,
    Expression<String>? deviceId,
    Expression<String>? userId,
    Expression<String>? validUntilIso,
    Expression<String>? lockedAtIso,
    Expression<String>? subscriptionStatus,
    Expression<String>? authToken,
    Expression<String>? userName,
    Expression<String>? userRole,
    Expression<String>? tenantName,
    Expression<String>? tenantId,
    Expression<String>? syncEpoch,
    Expression<String>? snapshotImleci,
    Expression<int>? snapshotSeq,
    Expression<String>? apiBaseUrl,
    Expression<String>? apiVersion,
    Expression<String>? karantinaAnahtari,
    Expression<String>? tenantCode,
    Expression<int>? routeCredits,
    Expression<int>? routeCreditsMonthly,
    Expression<String>? setupCompletedAt,
    Expression<String>? themeMode,
    Expression<String>? savedTenantCode,
    Expression<String>? savedUsername,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lastPulledSeq != null) 'last_pulled_seq': lastPulledSeq,
      if (lastServerTimeIso != null) 'last_server_time_iso': lastServerTimeIso,
      if (serverTimeOffsetMs != null)
        'server_time_offset_ms': serverTimeOffsetMs,
      if (elapsedAnchorMs != null) 'elapsed_anchor_ms': elapsedAnchorMs,
      if (snapshotDone != null) 'snapshot_done': snapshotDone,
      if (deviceId != null) 'device_id': deviceId,
      if (userId != null) 'user_id': userId,
      if (validUntilIso != null) 'valid_until_iso': validUntilIso,
      if (lockedAtIso != null) 'locked_at_iso': lockedAtIso,
      if (subscriptionStatus != null) 'subscription_status': subscriptionStatus,
      if (authToken != null) 'auth_token': authToken,
      if (userName != null) 'user_name': userName,
      if (userRole != null) 'user_role': userRole,
      if (tenantName != null) 'tenant_name': tenantName,
      if (tenantId != null) 'tenant_id': tenantId,
      if (syncEpoch != null) 'sync_epoch': syncEpoch,
      if (snapshotImleci != null) 'snapshot_imleci': snapshotImleci,
      if (snapshotSeq != null) 'snapshot_seq': snapshotSeq,
      if (apiBaseUrl != null) 'api_base_url': apiBaseUrl,
      if (apiVersion != null) 'api_version': apiVersion,
      if (karantinaAnahtari != null) 'karantina_anahtari': karantinaAnahtari,
      if (tenantCode != null) 'tenant_code': tenantCode,
      if (routeCredits != null) 'route_credits': routeCredits,
      if (routeCreditsMonthly != null)
        'route_credits_monthly': routeCreditsMonthly,
      if (setupCompletedAt != null) 'setup_completed_at': setupCompletedAt,
      if (themeMode != null) 'theme_mode': themeMode,
      if (savedTenantCode != null) 'saved_tenant_code': savedTenantCode,
      if (savedUsername != null) 'saved_username': savedUsername,
    });
  }

  SyncMetaCompanion copyWith({
    Value<int>? id,
    Value<int>? lastPulledSeq,
    Value<String?>? lastServerTimeIso,
    Value<int>? serverTimeOffsetMs,
    Value<int?>? elapsedAnchorMs,
    Value<bool>? snapshotDone,
    Value<String?>? deviceId,
    Value<String?>? userId,
    Value<String?>? validUntilIso,
    Value<String?>? lockedAtIso,
    Value<String?>? subscriptionStatus,
    Value<String?>? authToken,
    Value<String?>? userName,
    Value<String?>? userRole,
    Value<String?>? tenantName,
    Value<String?>? tenantId,
    Value<String?>? syncEpoch,
    Value<String?>? snapshotImleci,
    Value<int?>? snapshotSeq,
    Value<String?>? apiBaseUrl,
    Value<String?>? apiVersion,
    Value<String?>? karantinaAnahtari,
    Value<String?>? tenantCode,
    Value<int>? routeCredits,
    Value<int>? routeCreditsMonthly,
    Value<String?>? setupCompletedAt,
    Value<String?>? themeMode,
    Value<String?>? savedTenantCode,
    Value<String?>? savedUsername,
  }) {
    return SyncMetaCompanion(
      id: id ?? this.id,
      lastPulledSeq: lastPulledSeq ?? this.lastPulledSeq,
      lastServerTimeIso: lastServerTimeIso ?? this.lastServerTimeIso,
      serverTimeOffsetMs: serverTimeOffsetMs ?? this.serverTimeOffsetMs,
      elapsedAnchorMs: elapsedAnchorMs ?? this.elapsedAnchorMs,
      snapshotDone: snapshotDone ?? this.snapshotDone,
      deviceId: deviceId ?? this.deviceId,
      userId: userId ?? this.userId,
      validUntilIso: validUntilIso ?? this.validUntilIso,
      lockedAtIso: lockedAtIso ?? this.lockedAtIso,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      authToken: authToken ?? this.authToken,
      userName: userName ?? this.userName,
      userRole: userRole ?? this.userRole,
      tenantName: tenantName ?? this.tenantName,
      tenantId: tenantId ?? this.tenantId,
      syncEpoch: syncEpoch ?? this.syncEpoch,
      snapshotImleci: snapshotImleci ?? this.snapshotImleci,
      snapshotSeq: snapshotSeq ?? this.snapshotSeq,
      apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
      apiVersion: apiVersion ?? this.apiVersion,
      karantinaAnahtari: karantinaAnahtari ?? this.karantinaAnahtari,
      tenantCode: tenantCode ?? this.tenantCode,
      routeCredits: routeCredits ?? this.routeCredits,
      routeCreditsMonthly: routeCreditsMonthly ?? this.routeCreditsMonthly,
      setupCompletedAt: setupCompletedAt ?? this.setupCompletedAt,
      themeMode: themeMode ?? this.themeMode,
      savedTenantCode: savedTenantCode ?? this.savedTenantCode,
      savedUsername: savedUsername ?? this.savedUsername,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lastPulledSeq.present) {
      map['last_pulled_seq'] = Variable<int>(lastPulledSeq.value);
    }
    if (lastServerTimeIso.present) {
      map['last_server_time_iso'] = Variable<String>(lastServerTimeIso.value);
    }
    if (serverTimeOffsetMs.present) {
      map['server_time_offset_ms'] = Variable<int>(serverTimeOffsetMs.value);
    }
    if (elapsedAnchorMs.present) {
      map['elapsed_anchor_ms'] = Variable<int>(elapsedAnchorMs.value);
    }
    if (snapshotDone.present) {
      map['snapshot_done'] = Variable<bool>(snapshotDone.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (validUntilIso.present) {
      map['valid_until_iso'] = Variable<String>(validUntilIso.value);
    }
    if (lockedAtIso.present) {
      map['locked_at_iso'] = Variable<String>(lockedAtIso.value);
    }
    if (subscriptionStatus.present) {
      map['subscription_status'] = Variable<String>(subscriptionStatus.value);
    }
    if (authToken.present) {
      map['auth_token'] = Variable<String>(authToken.value);
    }
    if (userName.present) {
      map['user_name'] = Variable<String>(userName.value);
    }
    if (userRole.present) {
      map['user_role'] = Variable<String>(userRole.value);
    }
    if (tenantName.present) {
      map['tenant_name'] = Variable<String>(tenantName.value);
    }
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    if (syncEpoch.present) {
      map['sync_epoch'] = Variable<String>(syncEpoch.value);
    }
    if (snapshotImleci.present) {
      map['snapshot_imleci'] = Variable<String>(snapshotImleci.value);
    }
    if (snapshotSeq.present) {
      map['snapshot_seq'] = Variable<int>(snapshotSeq.value);
    }
    if (apiBaseUrl.present) {
      map['api_base_url'] = Variable<String>(apiBaseUrl.value);
    }
    if (apiVersion.present) {
      map['api_version'] = Variable<String>(apiVersion.value);
    }
    if (karantinaAnahtari.present) {
      map['karantina_anahtari'] = Variable<String>(karantinaAnahtari.value);
    }
    if (tenantCode.present) {
      map['tenant_code'] = Variable<String>(tenantCode.value);
    }
    if (routeCredits.present) {
      map['route_credits'] = Variable<int>(routeCredits.value);
    }
    if (routeCreditsMonthly.present) {
      map['route_credits_monthly'] = Variable<int>(routeCreditsMonthly.value);
    }
    if (setupCompletedAt.present) {
      map['setup_completed_at'] = Variable<String>(setupCompletedAt.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (savedTenantCode.present) {
      map['saved_tenant_code'] = Variable<String>(savedTenantCode.value);
    }
    if (savedUsername.present) {
      map['saved_username'] = Variable<String>(savedUsername.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetaCompanion(')
          ..write('id: $id, ')
          ..write('lastPulledSeq: $lastPulledSeq, ')
          ..write('lastServerTimeIso: $lastServerTimeIso, ')
          ..write('serverTimeOffsetMs: $serverTimeOffsetMs, ')
          ..write('elapsedAnchorMs: $elapsedAnchorMs, ')
          ..write('snapshotDone: $snapshotDone, ')
          ..write('deviceId: $deviceId, ')
          ..write('userId: $userId, ')
          ..write('validUntilIso: $validUntilIso, ')
          ..write('lockedAtIso: $lockedAtIso, ')
          ..write('subscriptionStatus: $subscriptionStatus, ')
          ..write('authToken: $authToken, ')
          ..write('userName: $userName, ')
          ..write('userRole: $userRole, ')
          ..write('tenantName: $tenantName, ')
          ..write('tenantId: $tenantId, ')
          ..write('syncEpoch: $syncEpoch, ')
          ..write('snapshotImleci: $snapshotImleci, ')
          ..write('snapshotSeq: $snapshotSeq, ')
          ..write('apiBaseUrl: $apiBaseUrl, ')
          ..write('apiVersion: $apiVersion, ')
          ..write('karantinaAnahtari: $karantinaAnahtari, ')
          ..write('tenantCode: $tenantCode, ')
          ..write('routeCredits: $routeCredits, ')
          ..write('routeCreditsMonthly: $routeCreditsMonthly, ')
          ..write('setupCompletedAt: $setupCompletedAt, ')
          ..write('themeMode: $themeMode, ')
          ..write('savedTenantCode: $savedTenantCode, ')
          ..write('savedUsername: $savedUsername')
          ..write(')'))
        .toString();
  }
}

class $BildirimlerTable extends Bildirimler
    with TableInfo<$BildirimlerTable, BildirimlerData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BildirimlerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kategoriMeta = const VerificationMeta(
    'kategori',
  );
  @override
  late final GeneratedColumn<String> kategori = GeneratedColumn<String>(
    'kategori',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baslikMeta = const VerificationMeta('baslik');
  @override
  late final GeneratedColumn<String> baslik = GeneratedColumn<String>(
    'baslik',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _govdeMeta = const VerificationMeta('govde');
  @override
  late final GeneratedColumn<String> govde = GeneratedColumn<String>(
    'govde',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detayMeta = const VerificationMeta('detay');
  @override
  late final GeneratedColumn<String> detay = GeneratedColumn<String>(
    'detay',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yolMeta = const VerificationMeta('yol');
  @override
  late final GeneratedColumn<String> yol = GeneratedColumn<String>(
    'yol',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<String> occurredAt = GeneratedColumn<String>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _okunduAtMeta = const VerificationMeta(
    'okunduAt',
  );
  @override
  late final GeneratedColumn<String> okunduAt = GeneratedColumn<String>(
    'okundu_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _temizlendiAtMeta = const VerificationMeta(
    'temizlendiAt',
  );
  @override
  late final GeneratedColumn<String> temizlendiAt = GeneratedColumn<String>(
    'temizlendi_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kategori,
    baslik,
    govde,
    detay,
    yol,
    occurredAt,
    okunduAt,
    temizlendiAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bildirimler';
  @override
  VerificationContext validateIntegrity(
    Insertable<BildirimlerData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kategori')) {
      context.handle(
        _kategoriMeta,
        kategori.isAcceptableOrUnknown(data['kategori']!, _kategoriMeta),
      );
    } else if (isInserting) {
      context.missing(_kategoriMeta);
    }
    if (data.containsKey('baslik')) {
      context.handle(
        _baslikMeta,
        baslik.isAcceptableOrUnknown(data['baslik']!, _baslikMeta),
      );
    } else if (isInserting) {
      context.missing(_baslikMeta);
    }
    if (data.containsKey('govde')) {
      context.handle(
        _govdeMeta,
        govde.isAcceptableOrUnknown(data['govde']!, _govdeMeta),
      );
    } else if (isInserting) {
      context.missing(_govdeMeta);
    }
    if (data.containsKey('detay')) {
      context.handle(
        _detayMeta,
        detay.isAcceptableOrUnknown(data['detay']!, _detayMeta),
      );
    }
    if (data.containsKey('yol')) {
      context.handle(
        _yolMeta,
        yol.isAcceptableOrUnknown(data['yol']!, _yolMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('okundu_at')) {
      context.handle(
        _okunduAtMeta,
        okunduAt.isAcceptableOrUnknown(data['okundu_at']!, _okunduAtMeta),
      );
    }
    if (data.containsKey('temizlendi_at')) {
      context.handle(
        _temizlendiAtMeta,
        temizlendiAt.isAcceptableOrUnknown(
          data['temizlendi_at']!,
          _temizlendiAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BildirimlerData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BildirimlerData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kategori: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kategori'],
      )!,
      baslik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}baslik'],
      )!,
      govde: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}govde'],
      )!,
      detay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detay'],
      ),
      yol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}yol'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at'],
      )!,
      okunduAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}okundu_at'],
      ),
      temizlendiAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}temizlendi_at'],
      ),
    );
  }

  @override
  $BildirimlerTable createAlias(String alias) {
    return $BildirimlerTable(attachedDatabase, alias);
  }
}

class BildirimlerData extends DataClass implements Insertable<BildirimlerData> {
  /// `BildirimTaslagi.kimlik` — kategori önekli tekil anahtar.
  final String id;

  /// `BildirimKategori.name`. Metin olarak saklanır: enum'a yeni değer eklenip eskisi
  /// kaldırıldığında eski satır okunamaz hâle gelmesin (liste bir ARŞİVDİR).
  final String kategori;
  final String baslik;
  final String govde;

  /// Genişletilmiş metin; yoksa null (liste satırı yalnız gövdeyi yazar).
  final String? detay;

  /// Dokununca gidilecek ekran (`gunsonu` · `siparisler` · `musteri/<id>` …); yoksa null.
  final String? yol;

  /// Bildirimin DOĞDUĞU an (UTC ISO). Sıralama bundan.
  final String occurredAt;

  /// Okunma anı (UTC ISO); null = OKUNMAMIŞ. Rozet bu alanı sayar.
  final String? okunduAt;

  /// Bayinin listeden TEMİZLEDİĞİ an (UTC ISO); null = listede görünür (v29, 2026-09-29,
  /// kullanıcı isteği: "bildirimleri temizleme özelliği gerekiyor").
  ///
  /// ⚠️ SATIR SİLİNMEZ, DAMGALANIR. Kurallar gün damgalı kimliklerle AÇILIŞTA yeniden koşar;
  /// silinen satır bir sonraki açılışta aynı kimlikle yeniden doğar ve bayi temizlediği uyarıyı
  /// dakikalar sonra okunmamış olarak geri görürdü. Damga kimliği hatırlar, tazeleme onu korur
  /// (`okundu_at` ile aynı kural). Temizlenen satırlar da 200 satırlık budamaya tabidir.
  final String? temizlendiAt;
  const BildirimlerData({
    required this.id,
    required this.kategori,
    required this.baslik,
    required this.govde,
    this.detay,
    this.yol,
    required this.occurredAt,
    this.okunduAt,
    this.temizlendiAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kategori'] = Variable<String>(kategori);
    map['baslik'] = Variable<String>(baslik);
    map['govde'] = Variable<String>(govde);
    if (!nullToAbsent || detay != null) {
      map['detay'] = Variable<String>(detay);
    }
    if (!nullToAbsent || yol != null) {
      map['yol'] = Variable<String>(yol);
    }
    map['occurred_at'] = Variable<String>(occurredAt);
    if (!nullToAbsent || okunduAt != null) {
      map['okundu_at'] = Variable<String>(okunduAt);
    }
    if (!nullToAbsent || temizlendiAt != null) {
      map['temizlendi_at'] = Variable<String>(temizlendiAt);
    }
    return map;
  }

  BildirimlerCompanion toCompanion(bool nullToAbsent) {
    return BildirimlerCompanion(
      id: Value(id),
      kategori: Value(kategori),
      baslik: Value(baslik),
      govde: Value(govde),
      detay: detay == null && nullToAbsent
          ? const Value.absent()
          : Value(detay),
      yol: yol == null && nullToAbsent ? const Value.absent() : Value(yol),
      occurredAt: Value(occurredAt),
      okunduAt: okunduAt == null && nullToAbsent
          ? const Value.absent()
          : Value(okunduAt),
      temizlendiAt: temizlendiAt == null && nullToAbsent
          ? const Value.absent()
          : Value(temizlendiAt),
    );
  }

  factory BildirimlerData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BildirimlerData(
      id: serializer.fromJson<String>(json['id']),
      kategori: serializer.fromJson<String>(json['kategori']),
      baslik: serializer.fromJson<String>(json['baslik']),
      govde: serializer.fromJson<String>(json['govde']),
      detay: serializer.fromJson<String?>(json['detay']),
      yol: serializer.fromJson<String?>(json['yol']),
      occurredAt: serializer.fromJson<String>(json['occurredAt']),
      okunduAt: serializer.fromJson<String?>(json['okunduAt']),
      temizlendiAt: serializer.fromJson<String?>(json['temizlendiAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kategori': serializer.toJson<String>(kategori),
      'baslik': serializer.toJson<String>(baslik),
      'govde': serializer.toJson<String>(govde),
      'detay': serializer.toJson<String?>(detay),
      'yol': serializer.toJson<String?>(yol),
      'occurredAt': serializer.toJson<String>(occurredAt),
      'okunduAt': serializer.toJson<String?>(okunduAt),
      'temizlendiAt': serializer.toJson<String?>(temizlendiAt),
    };
  }

  BildirimlerData copyWith({
    String? id,
    String? kategori,
    String? baslik,
    String? govde,
    Value<String?> detay = const Value.absent(),
    Value<String?> yol = const Value.absent(),
    String? occurredAt,
    Value<String?> okunduAt = const Value.absent(),
    Value<String?> temizlendiAt = const Value.absent(),
  }) => BildirimlerData(
    id: id ?? this.id,
    kategori: kategori ?? this.kategori,
    baslik: baslik ?? this.baslik,
    govde: govde ?? this.govde,
    detay: detay.present ? detay.value : this.detay,
    yol: yol.present ? yol.value : this.yol,
    occurredAt: occurredAt ?? this.occurredAt,
    okunduAt: okunduAt.present ? okunduAt.value : this.okunduAt,
    temizlendiAt: temizlendiAt.present ? temizlendiAt.value : this.temizlendiAt,
  );
  BildirimlerData copyWithCompanion(BildirimlerCompanion data) {
    return BildirimlerData(
      id: data.id.present ? data.id.value : this.id,
      kategori: data.kategori.present ? data.kategori.value : this.kategori,
      baslik: data.baslik.present ? data.baslik.value : this.baslik,
      govde: data.govde.present ? data.govde.value : this.govde,
      detay: data.detay.present ? data.detay.value : this.detay,
      yol: data.yol.present ? data.yol.value : this.yol,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      okunduAt: data.okunduAt.present ? data.okunduAt.value : this.okunduAt,
      temizlendiAt: data.temizlendiAt.present
          ? data.temizlendiAt.value
          : this.temizlendiAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BildirimlerData(')
          ..write('id: $id, ')
          ..write('kategori: $kategori, ')
          ..write('baslik: $baslik, ')
          ..write('govde: $govde, ')
          ..write('detay: $detay, ')
          ..write('yol: $yol, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('okunduAt: $okunduAt, ')
          ..write('temizlendiAt: $temizlendiAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kategori,
    baslik,
    govde,
    detay,
    yol,
    occurredAt,
    okunduAt,
    temizlendiAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BildirimlerData &&
          other.id == this.id &&
          other.kategori == this.kategori &&
          other.baslik == this.baslik &&
          other.govde == this.govde &&
          other.detay == this.detay &&
          other.yol == this.yol &&
          other.occurredAt == this.occurredAt &&
          other.okunduAt == this.okunduAt &&
          other.temizlendiAt == this.temizlendiAt);
}

class BildirimlerCompanion extends UpdateCompanion<BildirimlerData> {
  final Value<String> id;
  final Value<String> kategori;
  final Value<String> baslik;
  final Value<String> govde;
  final Value<String?> detay;
  final Value<String?> yol;
  final Value<String> occurredAt;
  final Value<String?> okunduAt;
  final Value<String?> temizlendiAt;
  final Value<int> rowid;
  const BildirimlerCompanion({
    this.id = const Value.absent(),
    this.kategori = const Value.absent(),
    this.baslik = const Value.absent(),
    this.govde = const Value.absent(),
    this.detay = const Value.absent(),
    this.yol = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.okunduAt = const Value.absent(),
    this.temizlendiAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BildirimlerCompanion.insert({
    required String id,
    required String kategori,
    required String baslik,
    required String govde,
    this.detay = const Value.absent(),
    this.yol = const Value.absent(),
    required String occurredAt,
    this.okunduAt = const Value.absent(),
    this.temizlendiAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kategori = Value(kategori),
       baslik = Value(baslik),
       govde = Value(govde),
       occurredAt = Value(occurredAt);
  static Insertable<BildirimlerData> custom({
    Expression<String>? id,
    Expression<String>? kategori,
    Expression<String>? baslik,
    Expression<String>? govde,
    Expression<String>? detay,
    Expression<String>? yol,
    Expression<String>? occurredAt,
    Expression<String>? okunduAt,
    Expression<String>? temizlendiAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kategori != null) 'kategori': kategori,
      if (baslik != null) 'baslik': baslik,
      if (govde != null) 'govde': govde,
      if (detay != null) 'detay': detay,
      if (yol != null) 'yol': yol,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (okunduAt != null) 'okundu_at': okunduAt,
      if (temizlendiAt != null) 'temizlendi_at': temizlendiAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BildirimlerCompanion copyWith({
    Value<String>? id,
    Value<String>? kategori,
    Value<String>? baslik,
    Value<String>? govde,
    Value<String?>? detay,
    Value<String?>? yol,
    Value<String>? occurredAt,
    Value<String?>? okunduAt,
    Value<String?>? temizlendiAt,
    Value<int>? rowid,
  }) {
    return BildirimlerCompanion(
      id: id ?? this.id,
      kategori: kategori ?? this.kategori,
      baslik: baslik ?? this.baslik,
      govde: govde ?? this.govde,
      detay: detay ?? this.detay,
      yol: yol ?? this.yol,
      occurredAt: occurredAt ?? this.occurredAt,
      okunduAt: okunduAt ?? this.okunduAt,
      temizlendiAt: temizlendiAt ?? this.temizlendiAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kategori.present) {
      map['kategori'] = Variable<String>(kategori.value);
    }
    if (baslik.present) {
      map['baslik'] = Variable<String>(baslik.value);
    }
    if (govde.present) {
      map['govde'] = Variable<String>(govde.value);
    }
    if (detay.present) {
      map['detay'] = Variable<String>(detay.value);
    }
    if (yol.present) {
      map['yol'] = Variable<String>(yol.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<String>(occurredAt.value);
    }
    if (okunduAt.present) {
      map['okundu_at'] = Variable<String>(okunduAt.value);
    }
    if (temizlendiAt.present) {
      map['temizlendi_at'] = Variable<String>(temizlendiAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BildirimlerCompanion(')
          ..write('id: $id, ')
          ..write('kategori: $kategori, ')
          ..write('baslik: $baslik, ')
          ..write('govde: $govde, ')
          ..write('detay: $detay, ')
          ..write('yol: $yol, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('okunduAt: $okunduAt, ')
          ..write('temizlendiAt: $temizlendiAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $CustomerPhonesTable customerPhones = $CustomerPhonesTable(this);
  late final $CustomerAddressesTable customerAddresses =
      $CustomerAddressesTable(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $OrdersTable orders = $OrdersTable(this);
  late final $OrderLinesTable orderLines = $OrderLinesTable(this);
  late final $OrderEventsTable orderEvents = $OrderEventsTable(this);
  late final $LedgerEntriesTable ledgerEntries = $LedgerEntriesTable(this);
  late final $CashHandoversTable cashHandovers = $CashHandoversTable(this);
  late final $UsersTable users = $UsersTable(this);
  late final $TenantSettingsTable tenantSettings = $TenantSettingsTable(this);
  late final $ExemptNumbersTable exemptNumbers = $ExemptNumbersTable(this);
  late final $CallLogsTable callLogs = $CallLogsTable(this);
  late final $DayClosingsTable dayClosings = $DayClosingsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SyncMetaTable syncMeta = $SyncMetaTable(this);
  late final $BildirimlerTable bildirimler = $BildirimlerTable(this);
  late final Index idxPhonesLast10 = Index(
    'idx_phones_last10',
    'CREATE INDEX idx_phones_last10 ON customer_phones (phone_last10)',
  );
  late final Index idxPhonesCustomer = Index(
    'idx_phones_customer',
    'CREATE INDEX idx_phones_customer ON customer_phones (customer_id)',
  );
  late final Index idxAddressesCustomer = Index(
    'idx_addresses_customer',
    'CREATE INDEX idx_addresses_customer ON customer_addresses (customer_id)',
  );
  late final Index idxProductsBarcode = Index(
    'idx_products_barcode',
    'CREATE INDEX idx_products_barcode ON products (barcode)',
  );
  late final Index idxOrdersCustomerOccurred = Index(
    'idx_orders_customer_occurred',
    'CREATE INDEX idx_orders_customer_occurred ON orders (customer_id, occurred_at)',
  );
  late final Index idxOrdersStatusOccurred = Index(
    'idx_orders_status_occurred',
    'CREATE INDEX idx_orders_status_occurred ON orders (status, occurred_at)',
  );
  late final Index idxOrdersOccurred = Index(
    'idx_orders_occurred',
    'CREATE INDEX idx_orders_occurred ON orders (occurred_at)',
  );
  late final Index idxOrdersAssigned = Index(
    'idx_orders_assigned',
    'CREATE INDEX idx_orders_assigned ON orders (assigned_user_id)',
  );
  late final Index idxOrderLinesOrder = Index(
    'idx_order_lines_order',
    'CREATE INDEX idx_order_lines_order ON order_lines (order_id)',
  );
  late final Index idxOrderEventsOrder = Index(
    'idx_order_events_order',
    'CREATE INDEX idx_order_events_order ON order_events (order_id)',
  );
  late final Index idxLedgerCustomerOccurred = Index(
    'idx_ledger_customer_occurred',
    'CREATE INDEX idx_ledger_customer_occurred ON ledger_entries (customer_id, occurred_at)',
  );
  late final Index idxLedgerRelatedOrder = Index(
    'idx_ledger_related_order',
    'CREATE INDEX idx_ledger_related_order ON ledger_entries (related_order_id)',
  );
  late final Index idxLedgerOccurred = Index(
    'idx_ledger_occurred',
    'CREATE INDEX idx_ledger_occurred ON ledger_entries (occurred_at)',
  );
  late final Index idxLedgerReverses = Index(
    'idx_ledger_reverses',
    'CREATE INDEX idx_ledger_reverses ON ledger_entries (reverses_entry_id)',
  );
  late final Index idxExemptLast10 = Index(
    'idx_exempt_last10',
    'CREATE INDEX idx_exempt_last10 ON exempt_numbers (phone_last10)',
  );
  late final Index idxCallLogsOccurred = Index(
    'idx_call_logs_occurred',
    'CREATE INDEX idx_call_logs_occurred ON call_logs (occurred_at)',
  );
  late final Index idxCallLogsLast10 = Index(
    'idx_call_logs_last10',
    'CREATE INDEX idx_call_logs_last10 ON call_logs (phone_last10)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    customers,
    customerPhones,
    customerAddresses,
    products,
    orders,
    orderLines,
    orderEvents,
    ledgerEntries,
    cashHandovers,
    users,
    tenantSettings,
    exemptNumbers,
    callLogs,
    dayClosings,
    outbox,
    syncMeta,
    bildirimler,
    idxPhonesLast10,
    idxPhonesCustomer,
    idxAddressesCustomer,
    idxProductsBarcode,
    idxOrdersCustomerOccurred,
    idxOrdersStatusOccurred,
    idxOrdersOccurred,
    idxOrdersAssigned,
    idxOrderLinesOrder,
    idxOrderEventsOrder,
    idxLedgerCustomerOccurred,
    idxLedgerRelatedOrder,
    idxLedgerOccurred,
    idxLedgerReverses,
    idxExemptLast10,
    idxCallLogsOccurred,
    idxCallLogsLast10,
  ];
}

typedef $$CustomersTableCreateCompanionBuilder =
    CustomersCompanion Function({
      required String id,
      required String name,
      Value<String> nameFolded,
      Value<String?> note,
      Value<int?> code,
      Value<int> balanceKurus,
      Value<String?> favoriteProductIds,
      Value<String?> productOptionsJson,
      Value<String?> productPricesJson,
      Value<String?> blacklistedAt,
      required String updatedOccurredAt,
      Value<String?> updatedDeviceId,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$CustomersTableUpdateCompanionBuilder =
    CustomersCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> nameFolded,
      Value<String?> note,
      Value<int?> code,
      Value<int> balanceKurus,
      Value<String?> favoriteProductIds,
      Value<String?> productOptionsJson,
      Value<String?> productPricesJson,
      Value<String?> blacklistedAt,
      Value<String> updatedOccurredAt,
      Value<String?> updatedDeviceId,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

class $$CustomersTableFilterComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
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

  ColumnFilters<String> get nameFolded => $composableBuilder(
    column: $table.nameFolded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balanceKurus => $composableBuilder(
    column: $table.balanceKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get favoriteProductIds => $composableBuilder(
    column: $table.favoriteProductIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productOptionsJson => $composableBuilder(
    column: $table.productOptionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productPricesJson => $composableBuilder(
    column: $table.productPricesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blacklistedAt => $composableBuilder(
    column: $table.blacklistedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomersTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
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

  ColumnOrderings<String> get nameFolded => $composableBuilder(
    column: $table.nameFolded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balanceKurus => $composableBuilder(
    column: $table.balanceKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get favoriteProductIds => $composableBuilder(
    column: $table.favoriteProductIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productOptionsJson => $composableBuilder(
    column: $table.productOptionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productPricesJson => $composableBuilder(
    column: $table.productPricesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blacklistedAt => $composableBuilder(
    column: $table.blacklistedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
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

  GeneratedColumn<String> get nameFolded => $composableBuilder(
    column: $table.nameFolded,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get balanceKurus => $composableBuilder(
    column: $table.balanceKurus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get favoriteProductIds => $composableBuilder(
    column: $table.favoriteProductIds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productOptionsJson => $composableBuilder(
    column: $table.productOptionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productPricesJson => $composableBuilder(
    column: $table.productPricesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get blacklistedAt => $composableBuilder(
    column: $table.blacklistedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$CustomersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomersTable,
          Customer,
          $$CustomersTableFilterComposer,
          $$CustomersTableOrderingComposer,
          $$CustomersTableAnnotationComposer,
          $$CustomersTableCreateCompanionBuilder,
          $$CustomersTableUpdateCompanionBuilder,
          (Customer, BaseReferences<_$AppDatabase, $CustomersTable, Customer>),
          Customer,
          PrefetchHooks Function()
        > {
  $$CustomersTableTableManager(_$AppDatabase db, $CustomersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> nameFolded = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> code = const Value.absent(),
                Value<int> balanceKurus = const Value.absent(),
                Value<String?> favoriteProductIds = const Value.absent(),
                Value<String?> productOptionsJson = const Value.absent(),
                Value<String?> productPricesJson = const Value.absent(),
                Value<String?> blacklistedAt = const Value.absent(),
                Value<String> updatedOccurredAt = const Value.absent(),
                Value<String?> updatedDeviceId = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion(
                id: id,
                name: name,
                nameFolded: nameFolded,
                note: note,
                code: code,
                balanceKurus: balanceKurus,
                favoriteProductIds: favoriteProductIds,
                productOptionsJson: productOptionsJson,
                productPricesJson: productPricesJson,
                blacklistedAt: blacklistedAt,
                updatedOccurredAt: updatedOccurredAt,
                updatedDeviceId: updatedDeviceId,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> nameFolded = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> code = const Value.absent(),
                Value<int> balanceKurus = const Value.absent(),
                Value<String?> favoriteProductIds = const Value.absent(),
                Value<String?> productOptionsJson = const Value.absent(),
                Value<String?> productPricesJson = const Value.absent(),
                Value<String?> blacklistedAt = const Value.absent(),
                required String updatedOccurredAt,
                Value<String?> updatedDeviceId = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion.insert(
                id: id,
                name: name,
                nameFolded: nameFolded,
                note: note,
                code: code,
                balanceKurus: balanceKurus,
                favoriteProductIds: favoriteProductIds,
                productOptionsJson: productOptionsJson,
                productPricesJson: productPricesJson,
                blacklistedAt: blacklistedAt,
                updatedOccurredAt: updatedOccurredAt,
                updatedDeviceId: updatedDeviceId,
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

typedef $$CustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomersTable,
      Customer,
      $$CustomersTableFilterComposer,
      $$CustomersTableOrderingComposer,
      $$CustomersTableAnnotationComposer,
      $$CustomersTableCreateCompanionBuilder,
      $$CustomersTableUpdateCompanionBuilder,
      (Customer, BaseReferences<_$AppDatabase, $CustomersTable, Customer>),
      Customer,
      PrefetchHooks Function()
    >;
typedef $$CustomerPhonesTableCreateCompanionBuilder =
    CustomerPhonesCompanion Function({
      required String id,
      required String customerId,
      required String phoneE164,
      required String phoneLast10,
      Value<String?> label,
      Value<bool> isPrimary,
      required String updatedOccurredAt,
      Value<String?> updatedDeviceId,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$CustomerPhonesTableUpdateCompanionBuilder =
    CustomerPhonesCompanion Function({
      Value<String> id,
      Value<String> customerId,
      Value<String> phoneE164,
      Value<String> phoneLast10,
      Value<String?> label,
      Value<bool> isPrimary,
      Value<String> updatedOccurredAt,
      Value<String?> updatedDeviceId,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

class $$CustomerPhonesTableFilterComposer
    extends Composer<_$AppDatabase, $CustomerPhonesTable> {
  $$CustomerPhonesTableFilterComposer({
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

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneE164 => $composableBuilder(
    column: $table.phoneE164,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneLast10 => $composableBuilder(
    column: $table.phoneLast10,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomerPhonesTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomerPhonesTable> {
  $$CustomerPhonesTableOrderingComposer({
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

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneE164 => $composableBuilder(
    column: $table.phoneE164,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneLast10 => $composableBuilder(
    column: $table.phoneLast10,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomerPhonesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomerPhonesTable> {
  $$CustomerPhonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phoneE164 =>
      $composableBuilder(column: $table.phoneE164, builder: (column) => column);

  GeneratedColumn<String> get phoneLast10 => $composableBuilder(
    column: $table.phoneLast10,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$CustomerPhonesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomerPhonesTable,
          CustomerPhone,
          $$CustomerPhonesTableFilterComposer,
          $$CustomerPhonesTableOrderingComposer,
          $$CustomerPhonesTableAnnotationComposer,
          $$CustomerPhonesTableCreateCompanionBuilder,
          $$CustomerPhonesTableUpdateCompanionBuilder,
          (
            CustomerPhone,
            BaseReferences<_$AppDatabase, $CustomerPhonesTable, CustomerPhone>,
          ),
          CustomerPhone,
          PrefetchHooks Function()
        > {
  $$CustomerPhonesTableTableManager(
    _$AppDatabase db,
    $CustomerPhonesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomerPhonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomerPhonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomerPhonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> phoneE164 = const Value.absent(),
                Value<String> phoneLast10 = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<String> updatedOccurredAt = const Value.absent(),
                Value<String?> updatedDeviceId = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerPhonesCompanion(
                id: id,
                customerId: customerId,
                phoneE164: phoneE164,
                phoneLast10: phoneLast10,
                label: label,
                isPrimary: isPrimary,
                updatedOccurredAt: updatedOccurredAt,
                updatedDeviceId: updatedDeviceId,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String customerId,
                required String phoneE164,
                required String phoneLast10,
                Value<String?> label = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                required String updatedOccurredAt,
                Value<String?> updatedDeviceId = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerPhonesCompanion.insert(
                id: id,
                customerId: customerId,
                phoneE164: phoneE164,
                phoneLast10: phoneLast10,
                label: label,
                isPrimary: isPrimary,
                updatedOccurredAt: updatedOccurredAt,
                updatedDeviceId: updatedDeviceId,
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

typedef $$CustomerPhonesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomerPhonesTable,
      CustomerPhone,
      $$CustomerPhonesTableFilterComposer,
      $$CustomerPhonesTableOrderingComposer,
      $$CustomerPhonesTableAnnotationComposer,
      $$CustomerPhonesTableCreateCompanionBuilder,
      $$CustomerPhonesTableUpdateCompanionBuilder,
      (
        CustomerPhone,
        BaseReferences<_$AppDatabase, $CustomerPhonesTable, CustomerPhone>,
      ),
      CustomerPhone,
      PrefetchHooks Function()
    >;
typedef $$CustomerAddressesTableCreateCompanionBuilder =
    CustomerAddressesCompanion Function({
      required String id,
      required String customerId,
      Value<String?> label,
      required String addressText,
      Value<String?> region,
      Value<double?> lat,
      Value<double?> lng,
      Value<bool> isPrimary,
      required String updatedOccurredAt,
      Value<String?> updatedDeviceId,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$CustomerAddressesTableUpdateCompanionBuilder =
    CustomerAddressesCompanion Function({
      Value<String> id,
      Value<String> customerId,
      Value<String?> label,
      Value<String> addressText,
      Value<String?> region,
      Value<double?> lat,
      Value<double?> lng,
      Value<bool> isPrimary,
      Value<String> updatedOccurredAt,
      Value<String?> updatedDeviceId,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

class $$CustomerAddressesTableFilterComposer
    extends Composer<_$AppDatabase, $CustomerAddressesTable> {
  $$CustomerAddressesTableFilterComposer({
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

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addressText => $composableBuilder(
    column: $table.addressText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomerAddressesTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomerAddressesTable> {
  $$CustomerAddressesTableOrderingComposer({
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

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addressText => $composableBuilder(
    column: $table.addressText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomerAddressesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomerAddressesTable> {
  $$CustomerAddressesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get addressText => $composableBuilder(
    column: $table.addressText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$CustomerAddressesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomerAddressesTable,
          CustomerAddressesData,
          $$CustomerAddressesTableFilterComposer,
          $$CustomerAddressesTableOrderingComposer,
          $$CustomerAddressesTableAnnotationComposer,
          $$CustomerAddressesTableCreateCompanionBuilder,
          $$CustomerAddressesTableUpdateCompanionBuilder,
          (
            CustomerAddressesData,
            BaseReferences<
              _$AppDatabase,
              $CustomerAddressesTable,
              CustomerAddressesData
            >,
          ),
          CustomerAddressesData,
          PrefetchHooks Function()
        > {
  $$CustomerAddressesTableTableManager(
    _$AppDatabase db,
    $CustomerAddressesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomerAddressesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomerAddressesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomerAddressesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String> addressText = const Value.absent(),
                Value<String?> region = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<String> updatedOccurredAt = const Value.absent(),
                Value<String?> updatedDeviceId = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerAddressesCompanion(
                id: id,
                customerId: customerId,
                label: label,
                addressText: addressText,
                region: region,
                lat: lat,
                lng: lng,
                isPrimary: isPrimary,
                updatedOccurredAt: updatedOccurredAt,
                updatedDeviceId: updatedDeviceId,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String customerId,
                Value<String?> label = const Value.absent(),
                required String addressText,
                Value<String?> region = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                required String updatedOccurredAt,
                Value<String?> updatedDeviceId = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomerAddressesCompanion.insert(
                id: id,
                customerId: customerId,
                label: label,
                addressText: addressText,
                region: region,
                lat: lat,
                lng: lng,
                isPrimary: isPrimary,
                updatedOccurredAt: updatedOccurredAt,
                updatedDeviceId: updatedDeviceId,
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

typedef $$CustomerAddressesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomerAddressesTable,
      CustomerAddressesData,
      $$CustomerAddressesTableFilterComposer,
      $$CustomerAddressesTableOrderingComposer,
      $$CustomerAddressesTableAnnotationComposer,
      $$CustomerAddressesTableCreateCompanionBuilder,
      $$CustomerAddressesTableUpdateCompanionBuilder,
      (
        CustomerAddressesData,
        BaseReferences<
          _$AppDatabase,
          $CustomerAddressesTable,
          CustomerAddressesData
        >,
      ),
      CustomerAddressesData,
      PrefetchHooks Function()
    >;
typedef $$ProductsTableCreateCompanionBuilder =
    ProductsCompanion Function({
      required String id,
      required String name,
      required int unitPriceKurus,
      Value<String> unit,
      Value<String?> barcode,
      Value<String?> imageUrl,
      Value<String?> imageLocalPath,
      Value<String?> optionsJson,
      Value<String?> category,
      Value<bool> isActive,
      required String updatedOccurredAt,
      Value<String?> updatedDeviceId,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$ProductsTableUpdateCompanionBuilder =
    ProductsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> unitPriceKurus,
      Value<String> unit,
      Value<String?> barcode,
      Value<String?> imageUrl,
      Value<String?> imageLocalPath,
      Value<String?> optionsJson,
      Value<String?> category,
      Value<bool> isActive,
      Value<String> updatedOccurredAt,
      Value<String?> updatedDeviceId,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

class $$ProductsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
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

  ColumnFilters<int> get unitPriceKurus => $composableBuilder(
    column: $table.unitPriceKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageLocalPath => $composableBuilder(
    column: $table.imageLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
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

  ColumnOrderings<int> get unitPriceKurus => $composableBuilder(
    column: $table.unitPriceKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageLocalPath => $composableBuilder(
    column: $table.imageLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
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

  GeneratedColumn<int> get unitPriceKurus => $composableBuilder(
    column: $table.unitPriceKurus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get imageLocalPath => $composableBuilder(
    column: $table.imageLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductsTable,
          Product,
          $$ProductsTableFilterComposer,
          $$ProductsTableOrderingComposer,
          $$ProductsTableAnnotationComposer,
          $$ProductsTableCreateCompanionBuilder,
          $$ProductsTableUpdateCompanionBuilder,
          (Product, BaseReferences<_$AppDatabase, $ProductsTable, Product>),
          Product,
          PrefetchHooks Function()
        > {
  $$ProductsTableTableManager(_$AppDatabase db, $ProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> unitPriceKurus = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> imageLocalPath = const Value.absent(),
                Value<String?> optionsJson = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String> updatedOccurredAt = const Value.absent(),
                Value<String?> updatedDeviceId = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                name: name,
                unitPriceKurus: unitPriceKurus,
                unit: unit,
                barcode: barcode,
                imageUrl: imageUrl,
                imageLocalPath: imageLocalPath,
                optionsJson: optionsJson,
                category: category,
                isActive: isActive,
                updatedOccurredAt: updatedOccurredAt,
                updatedDeviceId: updatedDeviceId,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int unitPriceKurus,
                Value<String> unit = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> imageLocalPath = const Value.absent(),
                Value<String?> optionsJson = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required String updatedOccurredAt,
                Value<String?> updatedDeviceId = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                name: name,
                unitPriceKurus: unitPriceKurus,
                unit: unit,
                barcode: barcode,
                imageUrl: imageUrl,
                imageLocalPath: imageLocalPath,
                optionsJson: optionsJson,
                category: category,
                isActive: isActive,
                updatedOccurredAt: updatedOccurredAt,
                updatedDeviceId: updatedDeviceId,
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

typedef $$ProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductsTable,
      Product,
      $$ProductsTableFilterComposer,
      $$ProductsTableOrderingComposer,
      $$ProductsTableAnnotationComposer,
      $$ProductsTableCreateCompanionBuilder,
      $$ProductsTableUpdateCompanionBuilder,
      (Product, BaseReferences<_$AppDatabase, $ProductsTable, Product>),
      Product,
      PrefetchHooks Function()
    >;
typedef $$OrdersTableCreateCompanionBuilder =
    OrdersCompanion Function({
      required String id,
      Value<String?> customerId,
      Value<int?> code,
      Value<String?> assignedUserId,
      Value<String?> deliveredByUserId,
      Value<String?> deliveredAt,
      Value<String> status,
      Value<int> totalKurus,
      Value<String?> paymentType,
      Value<String?> note,
      Value<int?> sortIndex,
      required String occurredAt,
      Value<String?> createdDeviceId,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$OrdersTableUpdateCompanionBuilder =
    OrdersCompanion Function({
      Value<String> id,
      Value<String?> customerId,
      Value<int?> code,
      Value<String?> assignedUserId,
      Value<String?> deliveredByUserId,
      Value<String?> deliveredAt,
      Value<String> status,
      Value<int> totalKurus,
      Value<String?> paymentType,
      Value<String?> note,
      Value<int?> sortIndex,
      Value<String> occurredAt,
      Value<String?> createdDeviceId,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

class $$OrdersTableFilterComposer
    extends Composer<_$AppDatabase, $OrdersTable> {
  $$OrdersTableFilterComposer({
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

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assignedUserId => $composableBuilder(
    column: $table.assignedUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveredByUserId => $composableBuilder(
    column: $table.deliveredByUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalKurus => $composableBuilder(
    column: $table.totalKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentType => $composableBuilder(
    column: $table.paymentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdDeviceId => $composableBuilder(
    column: $table.createdDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrdersTableOrderingComposer
    extends Composer<_$AppDatabase, $OrdersTable> {
  $$OrdersTableOrderingComposer({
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

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assignedUserId => $composableBuilder(
    column: $table.assignedUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveredByUserId => $composableBuilder(
    column: $table.deliveredByUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalKurus => $composableBuilder(
    column: $table.totalKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentType => $composableBuilder(
    column: $table.paymentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdDeviceId => $composableBuilder(
    column: $table.createdDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrdersTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrdersTable> {
  $$OrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get assignedUserId => $composableBuilder(
    column: $table.assignedUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deliveredByUserId => $composableBuilder(
    column: $table.deliveredByUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get totalKurus => $composableBuilder(
    column: $table.totalKurus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentType => $composableBuilder(
    column: $table.paymentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get sortIndex =>
      $composableBuilder(column: $table.sortIndex, builder: (column) => column);

  GeneratedColumn<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdDeviceId => $composableBuilder(
    column: $table.createdDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$OrdersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrdersTable,
          Order,
          $$OrdersTableFilterComposer,
          $$OrdersTableOrderingComposer,
          $$OrdersTableAnnotationComposer,
          $$OrdersTableCreateCompanionBuilder,
          $$OrdersTableUpdateCompanionBuilder,
          (Order, BaseReferences<_$AppDatabase, $OrdersTable, Order>),
          Order,
          PrefetchHooks Function()
        > {
  $$OrdersTableTableManager(_$AppDatabase db, $OrdersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<int?> code = const Value.absent(),
                Value<String?> assignedUserId = const Value.absent(),
                Value<String?> deliveredByUserId = const Value.absent(),
                Value<String?> deliveredAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> totalKurus = const Value.absent(),
                Value<String?> paymentType = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> sortIndex = const Value.absent(),
                Value<String> occurredAt = const Value.absent(),
                Value<String?> createdDeviceId = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrdersCompanion(
                id: id,
                customerId: customerId,
                code: code,
                assignedUserId: assignedUserId,
                deliveredByUserId: deliveredByUserId,
                deliveredAt: deliveredAt,
                status: status,
                totalKurus: totalKurus,
                paymentType: paymentType,
                note: note,
                sortIndex: sortIndex,
                occurredAt: occurredAt,
                createdDeviceId: createdDeviceId,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> customerId = const Value.absent(),
                Value<int?> code = const Value.absent(),
                Value<String?> assignedUserId = const Value.absent(),
                Value<String?> deliveredByUserId = const Value.absent(),
                Value<String?> deliveredAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> totalKurus = const Value.absent(),
                Value<String?> paymentType = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> sortIndex = const Value.absent(),
                required String occurredAt,
                Value<String?> createdDeviceId = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrdersCompanion.insert(
                id: id,
                customerId: customerId,
                code: code,
                assignedUserId: assignedUserId,
                deliveredByUserId: deliveredByUserId,
                deliveredAt: deliveredAt,
                status: status,
                totalKurus: totalKurus,
                paymentType: paymentType,
                note: note,
                sortIndex: sortIndex,
                occurredAt: occurredAt,
                createdDeviceId: createdDeviceId,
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

typedef $$OrdersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrdersTable,
      Order,
      $$OrdersTableFilterComposer,
      $$OrdersTableOrderingComposer,
      $$OrdersTableAnnotationComposer,
      $$OrdersTableCreateCompanionBuilder,
      $$OrdersTableUpdateCompanionBuilder,
      (Order, BaseReferences<_$AppDatabase, $OrdersTable, Order>),
      Order,
      PrefetchHooks Function()
    >;
typedef $$OrderLinesTableCreateCompanionBuilder =
    OrderLinesCompanion Function({
      required String id,
      required String orderId,
      Value<String?> productId,
      required String productName,
      required int unitPriceKurus,
      Value<String?> unit,
      Value<String?> note,
      Value<String?> optionsJson,
      Value<bool> isCustom,
      required int qty,
      Value<int> discountKurus,
      required int lineTotalKurus,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$OrderLinesTableUpdateCompanionBuilder =
    OrderLinesCompanion Function({
      Value<String> id,
      Value<String> orderId,
      Value<String?> productId,
      Value<String> productName,
      Value<int> unitPriceKurus,
      Value<String?> unit,
      Value<String?> note,
      Value<String?> optionsJson,
      Value<bool> isCustom,
      Value<int> qty,
      Value<int> discountKurus,
      Value<int> lineTotalKurus,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

class $$OrderLinesTableFilterComposer
    extends Composer<_$AppDatabase, $OrderLinesTable> {
  $$OrderLinesTableFilterComposer({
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

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitPriceKurus => $composableBuilder(
    column: $table.unitPriceKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discountKurus => $composableBuilder(
    column: $table.discountKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineTotalKurus => $composableBuilder(
    column: $table.lineTotalKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrderLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderLinesTable> {
  $$OrderLinesTableOrderingComposer({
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

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitPriceKurus => $composableBuilder(
    column: $table.unitPriceKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discountKurus => $composableBuilder(
    column: $table.discountKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineTotalKurus => $composableBuilder(
    column: $table.lineTotalKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrderLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderLinesTable> {
  $$OrderLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unitPriceKurus => $composableBuilder(
    column: $table.unitPriceKurus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  GeneratedColumn<int> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<int> get discountKurus => $composableBuilder(
    column: $table.discountKurus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lineTotalKurus => $composableBuilder(
    column: $table.lineTotalKurus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$OrderLinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderLinesTable,
          OrderLine,
          $$OrderLinesTableFilterComposer,
          $$OrderLinesTableOrderingComposer,
          $$OrderLinesTableAnnotationComposer,
          $$OrderLinesTableCreateCompanionBuilder,
          $$OrderLinesTableUpdateCompanionBuilder,
          (
            OrderLine,
            BaseReferences<_$AppDatabase, $OrderLinesTable, OrderLine>,
          ),
          OrderLine,
          PrefetchHooks Function()
        > {
  $$OrderLinesTableTableManager(_$AppDatabase db, $OrderLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<int> unitPriceKurus = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> optionsJson = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<int> qty = const Value.absent(),
                Value<int> discountKurus = const Value.absent(),
                Value<int> lineTotalKurus = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderLinesCompanion(
                id: id,
                orderId: orderId,
                productId: productId,
                productName: productName,
                unitPriceKurus: unitPriceKurus,
                unit: unit,
                note: note,
                optionsJson: optionsJson,
                isCustom: isCustom,
                qty: qty,
                discountKurus: discountKurus,
                lineTotalKurus: lineTotalKurus,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String orderId,
                Value<String?> productId = const Value.absent(),
                required String productName,
                required int unitPriceKurus,
                Value<String?> unit = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> optionsJson = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                required int qty,
                Value<int> discountKurus = const Value.absent(),
                required int lineTotalKurus,
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderLinesCompanion.insert(
                id: id,
                orderId: orderId,
                productId: productId,
                productName: productName,
                unitPriceKurus: unitPriceKurus,
                unit: unit,
                note: note,
                optionsJson: optionsJson,
                isCustom: isCustom,
                qty: qty,
                discountKurus: discountKurus,
                lineTotalKurus: lineTotalKurus,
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

typedef $$OrderLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderLinesTable,
      OrderLine,
      $$OrderLinesTableFilterComposer,
      $$OrderLinesTableOrderingComposer,
      $$OrderLinesTableAnnotationComposer,
      $$OrderLinesTableCreateCompanionBuilder,
      $$OrderLinesTableUpdateCompanionBuilder,
      (OrderLine, BaseReferences<_$AppDatabase, $OrderLinesTable, OrderLine>),
      OrderLine,
      PrefetchHooks Function()
    >;
typedef $$OrderEventsTableCreateCompanionBuilder =
    OrderEventsCompanion Function({
      required String id,
      required String orderId,
      required String eventType,
      Value<String?> payload,
      required String clientEventId,
      required String occurredAt,
      Value<String?> deviceId,
      Value<int> rowid,
    });
typedef $$OrderEventsTableUpdateCompanionBuilder =
    OrderEventsCompanion Function({
      Value<String> id,
      Value<String> orderId,
      Value<String> eventType,
      Value<String?> payload,
      Value<String> clientEventId,
      Value<String> occurredAt,
      Value<String?> deviceId,
      Value<int> rowid,
    });

class $$OrderEventsTableFilterComposer
    extends Composer<_$AppDatabase, $OrderEventsTable> {
  $$OrderEventsTableFilterComposer({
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

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientEventId => $composableBuilder(
    column: $table.clientEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrderEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderEventsTable> {
  $$OrderEventsTableOrderingComposer({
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

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientEventId => $composableBuilder(
    column: $table.clientEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrderEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderEventsTable> {
  $$OrderEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get clientEventId => $composableBuilder(
    column: $table.clientEventId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);
}

class $$OrderEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderEventsTable,
          OrderEvent,
          $$OrderEventsTableFilterComposer,
          $$OrderEventsTableOrderingComposer,
          $$OrderEventsTableAnnotationComposer,
          $$OrderEventsTableCreateCompanionBuilder,
          $$OrderEventsTableUpdateCompanionBuilder,
          (
            OrderEvent,
            BaseReferences<_$AppDatabase, $OrderEventsTable, OrderEvent>,
          ),
          OrderEvent,
          PrefetchHooks Function()
        > {
  $$OrderEventsTableTableManager(_$AppDatabase db, $OrderEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String?> payload = const Value.absent(),
                Value<String> clientEventId = const Value.absent(),
                Value<String> occurredAt = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderEventsCompanion(
                id: id,
                orderId: orderId,
                eventType: eventType,
                payload: payload,
                clientEventId: clientEventId,
                occurredAt: occurredAt,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String orderId,
                required String eventType,
                Value<String?> payload = const Value.absent(),
                required String clientEventId,
                required String occurredAt,
                Value<String?> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderEventsCompanion.insert(
                id: id,
                orderId: orderId,
                eventType: eventType,
                payload: payload,
                clientEventId: clientEventId,
                occurredAt: occurredAt,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrderEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderEventsTable,
      OrderEvent,
      $$OrderEventsTableFilterComposer,
      $$OrderEventsTableOrderingComposer,
      $$OrderEventsTableAnnotationComposer,
      $$OrderEventsTableCreateCompanionBuilder,
      $$OrderEventsTableUpdateCompanionBuilder,
      (
        OrderEvent,
        BaseReferences<_$AppDatabase, $OrderEventsTable, OrderEvent>,
      ),
      OrderEvent,
      PrefetchHooks Function()
    >;
typedef $$LedgerEntriesTableCreateCompanionBuilder =
    LedgerEntriesCompanion Function({
      required String id,
      Value<String?> customerId,
      required String entryType,
      required int amountKurus,
      Value<String?> paymentType,
      Value<String?> collectedByUserId,
      Value<String?> relatedOrderId,
      Value<String?> reversesEntryId,
      Value<String?> note,
      Value<String?> category,
      required String occurredAt,
      Value<String?> deviceId,
      required String clientEventId,
      Value<int> rowid,
    });
typedef $$LedgerEntriesTableUpdateCompanionBuilder =
    LedgerEntriesCompanion Function({
      Value<String> id,
      Value<String?> customerId,
      Value<String> entryType,
      Value<int> amountKurus,
      Value<String?> paymentType,
      Value<String?> collectedByUserId,
      Value<String?> relatedOrderId,
      Value<String?> reversesEntryId,
      Value<String?> note,
      Value<String?> category,
      Value<String> occurredAt,
      Value<String?> deviceId,
      Value<String> clientEventId,
      Value<int> rowid,
    });

class $$LedgerEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableFilterComposer({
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

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryType => $composableBuilder(
    column: $table.entryType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountKurus => $composableBuilder(
    column: $table.amountKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentType => $composableBuilder(
    column: $table.paymentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collectedByUserId => $composableBuilder(
    column: $table.collectedByUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relatedOrderId => $composableBuilder(
    column: $table.relatedOrderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reversesEntryId => $composableBuilder(
    column: $table.reversesEntryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientEventId => $composableBuilder(
    column: $table.clientEventId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LedgerEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryType => $composableBuilder(
    column: $table.entryType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountKurus => $composableBuilder(
    column: $table.amountKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentType => $composableBuilder(
    column: $table.paymentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collectedByUserId => $composableBuilder(
    column: $table.collectedByUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relatedOrderId => $composableBuilder(
    column: $table.relatedOrderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reversesEntryId => $composableBuilder(
    column: $table.reversesEntryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientEventId => $composableBuilder(
    column: $table.clientEventId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LedgerEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entryType =>
      $composableBuilder(column: $table.entryType, builder: (column) => column);

  GeneratedColumn<int> get amountKurus => $composableBuilder(
    column: $table.amountKurus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentType => $composableBuilder(
    column: $table.paymentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get collectedByUserId => $composableBuilder(
    column: $table.collectedByUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relatedOrderId => $composableBuilder(
    column: $table.relatedOrderId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reversesEntryId => $composableBuilder(
    column: $table.reversesEntryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get clientEventId => $composableBuilder(
    column: $table.clientEventId,
    builder: (column) => column,
  );
}

class $$LedgerEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LedgerEntriesTable,
          LedgerEntry,
          $$LedgerEntriesTableFilterComposer,
          $$LedgerEntriesTableOrderingComposer,
          $$LedgerEntriesTableAnnotationComposer,
          $$LedgerEntriesTableCreateCompanionBuilder,
          $$LedgerEntriesTableUpdateCompanionBuilder,
          (
            LedgerEntry,
            BaseReferences<_$AppDatabase, $LedgerEntriesTable, LedgerEntry>,
          ),
          LedgerEntry,
          PrefetchHooks Function()
        > {
  $$LedgerEntriesTableTableManager(_$AppDatabase db, $LedgerEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgerEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgerEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgerEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String> entryType = const Value.absent(),
                Value<int> amountKurus = const Value.absent(),
                Value<String?> paymentType = const Value.absent(),
                Value<String?> collectedByUserId = const Value.absent(),
                Value<String?> relatedOrderId = const Value.absent(),
                Value<String?> reversesEntryId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String> occurredAt = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String> clientEventId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerEntriesCompanion(
                id: id,
                customerId: customerId,
                entryType: entryType,
                amountKurus: amountKurus,
                paymentType: paymentType,
                collectedByUserId: collectedByUserId,
                relatedOrderId: relatedOrderId,
                reversesEntryId: reversesEntryId,
                note: note,
                category: category,
                occurredAt: occurredAt,
                deviceId: deviceId,
                clientEventId: clientEventId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> customerId = const Value.absent(),
                required String entryType,
                required int amountKurus,
                Value<String?> paymentType = const Value.absent(),
                Value<String?> collectedByUserId = const Value.absent(),
                Value<String?> relatedOrderId = const Value.absent(),
                Value<String?> reversesEntryId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> category = const Value.absent(),
                required String occurredAt,
                Value<String?> deviceId = const Value.absent(),
                required String clientEventId,
                Value<int> rowid = const Value.absent(),
              }) => LedgerEntriesCompanion.insert(
                id: id,
                customerId: customerId,
                entryType: entryType,
                amountKurus: amountKurus,
                paymentType: paymentType,
                collectedByUserId: collectedByUserId,
                relatedOrderId: relatedOrderId,
                reversesEntryId: reversesEntryId,
                note: note,
                category: category,
                occurredAt: occurredAt,
                deviceId: deviceId,
                clientEventId: clientEventId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LedgerEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LedgerEntriesTable,
      LedgerEntry,
      $$LedgerEntriesTableFilterComposer,
      $$LedgerEntriesTableOrderingComposer,
      $$LedgerEntriesTableAnnotationComposer,
      $$LedgerEntriesTableCreateCompanionBuilder,
      $$LedgerEntriesTableUpdateCompanionBuilder,
      (
        LedgerEntry,
        BaseReferences<_$AppDatabase, $LedgerEntriesTable, LedgerEntry>,
      ),
      LedgerEntry,
      PrefetchHooks Function()
    >;
typedef $$CashHandoversTableCreateCompanionBuilder =
    CashHandoversCompanion Function({
      required String id,
      required String fromUserId,
      Value<String?> toUserId,
      required int countedCashKurus,
      required int expectedCashKurus,
      required int diffKurus,
      Value<String?> periodStart,
      Value<String?> reversesHandoverId,
      required String occurredAt,
      Value<String?> deviceId,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$CashHandoversTableUpdateCompanionBuilder =
    CashHandoversCompanion Function({
      Value<String> id,
      Value<String> fromUserId,
      Value<String?> toUserId,
      Value<int> countedCashKurus,
      Value<int> expectedCashKurus,
      Value<int> diffKurus,
      Value<String?> periodStart,
      Value<String?> reversesHandoverId,
      Value<String> occurredAt,
      Value<String?> deviceId,
      Value<String?> note,
      Value<int> rowid,
    });

class $$CashHandoversTableFilterComposer
    extends Composer<_$AppDatabase, $CashHandoversTable> {
  $$CashHandoversTableFilterComposer({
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

  ColumnFilters<String> get fromUserId => $composableBuilder(
    column: $table.fromUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toUserId => $composableBuilder(
    column: $table.toUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get countedCashKurus => $composableBuilder(
    column: $table.countedCashKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedCashKurus => $composableBuilder(
    column: $table.expectedCashKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diffKurus => $composableBuilder(
    column: $table.diffKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reversesHandoverId => $composableBuilder(
    column: $table.reversesHandoverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CashHandoversTableOrderingComposer
    extends Composer<_$AppDatabase, $CashHandoversTable> {
  $$CashHandoversTableOrderingComposer({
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

  ColumnOrderings<String> get fromUserId => $composableBuilder(
    column: $table.fromUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toUserId => $composableBuilder(
    column: $table.toUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get countedCashKurus => $composableBuilder(
    column: $table.countedCashKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedCashKurus => $composableBuilder(
    column: $table.expectedCashKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diffKurus => $composableBuilder(
    column: $table.diffKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reversesHandoverId => $composableBuilder(
    column: $table.reversesHandoverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CashHandoversTableAnnotationComposer
    extends Composer<_$AppDatabase, $CashHandoversTable> {
  $$CashHandoversTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fromUserId => $composableBuilder(
    column: $table.fromUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toUserId =>
      $composableBuilder(column: $table.toUserId, builder: (column) => column);

  GeneratedColumn<int> get countedCashKurus => $composableBuilder(
    column: $table.countedCashKurus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedCashKurus => $composableBuilder(
    column: $table.expectedCashKurus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diffKurus =>
      $composableBuilder(column: $table.diffKurus, builder: (column) => column);

  GeneratedColumn<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reversesHandoverId => $composableBuilder(
    column: $table.reversesHandoverId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$CashHandoversTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CashHandoversTable,
          CashHandover,
          $$CashHandoversTableFilterComposer,
          $$CashHandoversTableOrderingComposer,
          $$CashHandoversTableAnnotationComposer,
          $$CashHandoversTableCreateCompanionBuilder,
          $$CashHandoversTableUpdateCompanionBuilder,
          (
            CashHandover,
            BaseReferences<_$AppDatabase, $CashHandoversTable, CashHandover>,
          ),
          CashHandover,
          PrefetchHooks Function()
        > {
  $$CashHandoversTableTableManager(_$AppDatabase db, $CashHandoversTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashHandoversTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashHandoversTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashHandoversTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fromUserId = const Value.absent(),
                Value<String?> toUserId = const Value.absent(),
                Value<int> countedCashKurus = const Value.absent(),
                Value<int> expectedCashKurus = const Value.absent(),
                Value<int> diffKurus = const Value.absent(),
                Value<String?> periodStart = const Value.absent(),
                Value<String?> reversesHandoverId = const Value.absent(),
                Value<String> occurredAt = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashHandoversCompanion(
                id: id,
                fromUserId: fromUserId,
                toUserId: toUserId,
                countedCashKurus: countedCashKurus,
                expectedCashKurus: expectedCashKurus,
                diffKurus: diffKurus,
                periodStart: periodStart,
                reversesHandoverId: reversesHandoverId,
                occurredAt: occurredAt,
                deviceId: deviceId,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fromUserId,
                Value<String?> toUserId = const Value.absent(),
                required int countedCashKurus,
                required int expectedCashKurus,
                required int diffKurus,
                Value<String?> periodStart = const Value.absent(),
                Value<String?> reversesHandoverId = const Value.absent(),
                required String occurredAt,
                Value<String?> deviceId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashHandoversCompanion.insert(
                id: id,
                fromUserId: fromUserId,
                toUserId: toUserId,
                countedCashKurus: countedCashKurus,
                expectedCashKurus: expectedCashKurus,
                diffKurus: diffKurus,
                periodStart: periodStart,
                reversesHandoverId: reversesHandoverId,
                occurredAt: occurredAt,
                deviceId: deviceId,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CashHandoversTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CashHandoversTable,
      CashHandover,
      $$CashHandoversTableFilterComposer,
      $$CashHandoversTableOrderingComposer,
      $$CashHandoversTableAnnotationComposer,
      $$CashHandoversTableCreateCompanionBuilder,
      $$CashHandoversTableUpdateCompanionBuilder,
      (
        CashHandover,
        BaseReferences<_$AppDatabase, $CashHandoversTable, CashHandover>,
      ),
      CashHandover,
      PrefetchHooks Function()
    >;
typedef $$UsersTableCreateCompanionBuilder =
    UsersCompanion Function({
      required String id,
      required String name,
      required String role,
      required String status,
      Value<String> username,
      Value<String?> phone,
      Value<bool?> courierCanCustomers,
      Value<bool?> courierCanOrders,
      Value<bool?> courierCanCollect,
      Value<bool?> courierCanDiscount,
      Value<bool?> courierCanDayEnd,
      Value<bool?> courierCanSeeAllOrders,
      Value<bool?> courierCanViewHistory,
      Value<bool?> courierCanExpense,
      Value<bool?> courierPhoneMask,
      Value<bool?> courierCanCustomerLedger,
      Value<bool?> courierCanDebtReminder,
      Value<bool?> courierCanToggleStock,
      Value<bool?> courierCanCallLog,
      Value<bool?> courierCanSeeAllCustomers,
      Value<int> rowid,
    });
typedef $$UsersTableUpdateCompanionBuilder =
    UsersCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> role,
      Value<String> status,
      Value<String> username,
      Value<String?> phone,
      Value<bool?> courierCanCustomers,
      Value<bool?> courierCanOrders,
      Value<bool?> courierCanCollect,
      Value<bool?> courierCanDiscount,
      Value<bool?> courierCanDayEnd,
      Value<bool?> courierCanSeeAllOrders,
      Value<bool?> courierCanViewHistory,
      Value<bool?> courierCanExpense,
      Value<bool?> courierPhoneMask,
      Value<bool?> courierCanCustomerLedger,
      Value<bool?> courierCanDebtReminder,
      Value<bool?> courierCanToggleStock,
      Value<bool?> courierCanCallLog,
      Value<bool?> courierCanSeeAllCustomers,
      Value<int> rowid,
    });

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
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

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanCustomers => $composableBuilder(
    column: $table.courierCanCustomers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanOrders => $composableBuilder(
    column: $table.courierCanOrders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanCollect => $composableBuilder(
    column: $table.courierCanCollect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanDiscount => $composableBuilder(
    column: $table.courierCanDiscount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanDayEnd => $composableBuilder(
    column: $table.courierCanDayEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanSeeAllOrders => $composableBuilder(
    column: $table.courierCanSeeAllOrders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanViewHistory => $composableBuilder(
    column: $table.courierCanViewHistory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanExpense => $composableBuilder(
    column: $table.courierCanExpense,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierPhoneMask => $composableBuilder(
    column: $table.courierPhoneMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanCustomerLedger => $composableBuilder(
    column: $table.courierCanCustomerLedger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanDebtReminder => $composableBuilder(
    column: $table.courierCanDebtReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanToggleStock => $composableBuilder(
    column: $table.courierCanToggleStock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanCallLog => $composableBuilder(
    column: $table.courierCanCallLog,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanSeeAllCustomers => $composableBuilder(
    column: $table.courierCanSeeAllCustomers,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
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

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanCustomers => $composableBuilder(
    column: $table.courierCanCustomers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanOrders => $composableBuilder(
    column: $table.courierCanOrders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanCollect => $composableBuilder(
    column: $table.courierCanCollect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanDiscount => $composableBuilder(
    column: $table.courierCanDiscount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanDayEnd => $composableBuilder(
    column: $table.courierCanDayEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanSeeAllOrders => $composableBuilder(
    column: $table.courierCanSeeAllOrders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanViewHistory => $composableBuilder(
    column: $table.courierCanViewHistory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanExpense => $composableBuilder(
    column: $table.courierCanExpense,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierPhoneMask => $composableBuilder(
    column: $table.courierPhoneMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanCustomerLedger => $composableBuilder(
    column: $table.courierCanCustomerLedger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanDebtReminder => $composableBuilder(
    column: $table.courierCanDebtReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanToggleStock => $composableBuilder(
    column: $table.courierCanToggleStock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanCallLog => $composableBuilder(
    column: $table.courierCanCallLog,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanSeeAllCustomers => $composableBuilder(
    column: $table.courierCanSeeAllCustomers,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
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

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<bool> get courierCanCustomers => $composableBuilder(
    column: $table.courierCanCustomers,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanOrders => $composableBuilder(
    column: $table.courierCanOrders,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanCollect => $composableBuilder(
    column: $table.courierCanCollect,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanDiscount => $composableBuilder(
    column: $table.courierCanDiscount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanDayEnd => $composableBuilder(
    column: $table.courierCanDayEnd,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanSeeAllOrders => $composableBuilder(
    column: $table.courierCanSeeAllOrders,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanViewHistory => $composableBuilder(
    column: $table.courierCanViewHistory,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanExpense => $composableBuilder(
    column: $table.courierCanExpense,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierPhoneMask => $composableBuilder(
    column: $table.courierPhoneMask,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanCustomerLedger => $composableBuilder(
    column: $table.courierCanCustomerLedger,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanDebtReminder => $composableBuilder(
    column: $table.courierCanDebtReminder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanToggleStock => $composableBuilder(
    column: $table.courierCanToggleStock,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanCallLog => $composableBuilder(
    column: $table.courierCanCallLog,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanSeeAllCustomers => $composableBuilder(
    column: $table.courierCanSeeAllCustomers,
    builder: (column) => column,
  );
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, BaseReferences<_$AppDatabase, $UsersTable, User>),
          User,
          PrefetchHooks Function()
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<bool?> courierCanCustomers = const Value.absent(),
                Value<bool?> courierCanOrders = const Value.absent(),
                Value<bool?> courierCanCollect = const Value.absent(),
                Value<bool?> courierCanDiscount = const Value.absent(),
                Value<bool?> courierCanDayEnd = const Value.absent(),
                Value<bool?> courierCanSeeAllOrders = const Value.absent(),
                Value<bool?> courierCanViewHistory = const Value.absent(),
                Value<bool?> courierCanExpense = const Value.absent(),
                Value<bool?> courierPhoneMask = const Value.absent(),
                Value<bool?> courierCanCustomerLedger = const Value.absent(),
                Value<bool?> courierCanDebtReminder = const Value.absent(),
                Value<bool?> courierCanToggleStock = const Value.absent(),
                Value<bool?> courierCanCallLog = const Value.absent(),
                Value<bool?> courierCanSeeAllCustomers = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                name: name,
                role: role,
                status: status,
                username: username,
                phone: phone,
                courierCanCustomers: courierCanCustomers,
                courierCanOrders: courierCanOrders,
                courierCanCollect: courierCanCollect,
                courierCanDiscount: courierCanDiscount,
                courierCanDayEnd: courierCanDayEnd,
                courierCanSeeAllOrders: courierCanSeeAllOrders,
                courierCanViewHistory: courierCanViewHistory,
                courierCanExpense: courierCanExpense,
                courierPhoneMask: courierPhoneMask,
                courierCanCustomerLedger: courierCanCustomerLedger,
                courierCanDebtReminder: courierCanDebtReminder,
                courierCanToggleStock: courierCanToggleStock,
                courierCanCallLog: courierCanCallLog,
                courierCanSeeAllCustomers: courierCanSeeAllCustomers,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String role,
                required String status,
                Value<String> username = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<bool?> courierCanCustomers = const Value.absent(),
                Value<bool?> courierCanOrders = const Value.absent(),
                Value<bool?> courierCanCollect = const Value.absent(),
                Value<bool?> courierCanDiscount = const Value.absent(),
                Value<bool?> courierCanDayEnd = const Value.absent(),
                Value<bool?> courierCanSeeAllOrders = const Value.absent(),
                Value<bool?> courierCanViewHistory = const Value.absent(),
                Value<bool?> courierCanExpense = const Value.absent(),
                Value<bool?> courierPhoneMask = const Value.absent(),
                Value<bool?> courierCanCustomerLedger = const Value.absent(),
                Value<bool?> courierCanDebtReminder = const Value.absent(),
                Value<bool?> courierCanToggleStock = const Value.absent(),
                Value<bool?> courierCanCallLog = const Value.absent(),
                Value<bool?> courierCanSeeAllCustomers = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                name: name,
                role: role,
                status: status,
                username: username,
                phone: phone,
                courierCanCustomers: courierCanCustomers,
                courierCanOrders: courierCanOrders,
                courierCanCollect: courierCanCollect,
                courierCanDiscount: courierCanDiscount,
                courierCanDayEnd: courierCanDayEnd,
                courierCanSeeAllOrders: courierCanSeeAllOrders,
                courierCanViewHistory: courierCanViewHistory,
                courierCanExpense: courierCanExpense,
                courierPhoneMask: courierPhoneMask,
                courierCanCustomerLedger: courierCanCustomerLedger,
                courierCanDebtReminder: courierCanDebtReminder,
                courierCanToggleStock: courierCanToggleStock,
                courierCanCallLog: courierCanCallLog,
                courierCanSeeAllCustomers: courierCanSeeAllCustomers,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, BaseReferences<_$AppDatabase, $UsersTable, User>),
      User,
      PrefetchHooks Function()
    >;
typedef $$TenantSettingsTableCreateCompanionBuilder =
    TenantSettingsCompanion Function({
      Value<int> id,
      Value<String?> businessName,
      Value<String?> ownerName,
      Value<String?> phone,
      Value<String?> whatsapp,
      Value<String?> addressText,
      Value<String?> taxOffice,
      Value<String?> taxNumber,
      Value<String?> opensAt,
      Value<String?> closesAt,
      Value<String?> receiptNote,
      Value<String?> iban,
      Value<String?> ibanOwnerName,
      Value<String?> reminderTemplate,
      Value<bool> courierCanCustomers,
      Value<bool> courierCanOrders,
      Value<bool> courierCanCollect,
      Value<bool> courierCanDiscount,
      Value<bool> courierCanDayEnd,
      Value<bool> courierCanSeeAllOrders,
      Value<bool> courierCanViewHistory,
      Value<bool> courierCanExpense,
      Value<bool> courierPhoneMask,
      Value<bool> courierCanCustomerLedger,
      Value<bool> courierCanDebtReminder,
      Value<bool> courierCanToggleStock,
      Value<bool> courierCanCallLog,
      Value<bool> courierCanSeeAllCustomers,
      Value<bool> preparedProducts,
      Value<bool> soloBusiness,
      Value<String?> workingDays,
      Value<double?> shopLat,
      Value<double?> shopLng,
      Value<String?> expenseCategoriesJson,
      Value<String?> messageTemplatesJson,
      Value<String?> productCategoriesJson,
      Value<String> orderCodeDisplay,
      Value<String?> updatedOccurredAt,
      Value<String?> updatedDeviceId,
    });
typedef $$TenantSettingsTableUpdateCompanionBuilder =
    TenantSettingsCompanion Function({
      Value<int> id,
      Value<String?> businessName,
      Value<String?> ownerName,
      Value<String?> phone,
      Value<String?> whatsapp,
      Value<String?> addressText,
      Value<String?> taxOffice,
      Value<String?> taxNumber,
      Value<String?> opensAt,
      Value<String?> closesAt,
      Value<String?> receiptNote,
      Value<String?> iban,
      Value<String?> ibanOwnerName,
      Value<String?> reminderTemplate,
      Value<bool> courierCanCustomers,
      Value<bool> courierCanOrders,
      Value<bool> courierCanCollect,
      Value<bool> courierCanDiscount,
      Value<bool> courierCanDayEnd,
      Value<bool> courierCanSeeAllOrders,
      Value<bool> courierCanViewHistory,
      Value<bool> courierCanExpense,
      Value<bool> courierPhoneMask,
      Value<bool> courierCanCustomerLedger,
      Value<bool> courierCanDebtReminder,
      Value<bool> courierCanToggleStock,
      Value<bool> courierCanCallLog,
      Value<bool> courierCanSeeAllCustomers,
      Value<bool> preparedProducts,
      Value<bool> soloBusiness,
      Value<String?> workingDays,
      Value<double?> shopLat,
      Value<double?> shopLng,
      Value<String?> expenseCategoriesJson,
      Value<String?> messageTemplatesJson,
      Value<String?> productCategoriesJson,
      Value<String> orderCodeDisplay,
      Value<String?> updatedOccurredAt,
      Value<String?> updatedDeviceId,
    });

class $$TenantSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $TenantSettingsTable> {
  $$TenantSettingsTableFilterComposer({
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

  ColumnFilters<String> get businessName => $composableBuilder(
    column: $table.businessName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerName => $composableBuilder(
    column: $table.ownerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get whatsapp => $composableBuilder(
    column: $table.whatsapp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addressText => $composableBuilder(
    column: $table.addressText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taxOffice => $composableBuilder(
    column: $table.taxOffice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taxNumber => $composableBuilder(
    column: $table.taxNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opensAt => $composableBuilder(
    column: $table.opensAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get closesAt => $composableBuilder(
    column: $table.closesAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptNote => $composableBuilder(
    column: $table.receiptNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iban => $composableBuilder(
    column: $table.iban,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ibanOwnerName => $composableBuilder(
    column: $table.ibanOwnerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderTemplate => $composableBuilder(
    column: $table.reminderTemplate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanCustomers => $composableBuilder(
    column: $table.courierCanCustomers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanOrders => $composableBuilder(
    column: $table.courierCanOrders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanCollect => $composableBuilder(
    column: $table.courierCanCollect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanDiscount => $composableBuilder(
    column: $table.courierCanDiscount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanDayEnd => $composableBuilder(
    column: $table.courierCanDayEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanSeeAllOrders => $composableBuilder(
    column: $table.courierCanSeeAllOrders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanViewHistory => $composableBuilder(
    column: $table.courierCanViewHistory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanExpense => $composableBuilder(
    column: $table.courierCanExpense,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierPhoneMask => $composableBuilder(
    column: $table.courierPhoneMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanCustomerLedger => $composableBuilder(
    column: $table.courierCanCustomerLedger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanDebtReminder => $composableBuilder(
    column: $table.courierCanDebtReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanToggleStock => $composableBuilder(
    column: $table.courierCanToggleStock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanCallLog => $composableBuilder(
    column: $table.courierCanCallLog,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get courierCanSeeAllCustomers => $composableBuilder(
    column: $table.courierCanSeeAllCustomers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get preparedProducts => $composableBuilder(
    column: $table.preparedProducts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get soloBusiness => $composableBuilder(
    column: $table.soloBusiness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workingDays => $composableBuilder(
    column: $table.workingDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get shopLat => $composableBuilder(
    column: $table.shopLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get shopLng => $composableBuilder(
    column: $table.shopLng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expenseCategoriesJson => $composableBuilder(
    column: $table.expenseCategoriesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get messageTemplatesJson => $composableBuilder(
    column: $table.messageTemplatesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productCategoriesJson => $composableBuilder(
    column: $table.productCategoriesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderCodeDisplay => $composableBuilder(
    column: $table.orderCodeDisplay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TenantSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $TenantSettingsTable> {
  $$TenantSettingsTableOrderingComposer({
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

  ColumnOrderings<String> get businessName => $composableBuilder(
    column: $table.businessName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerName => $composableBuilder(
    column: $table.ownerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get whatsapp => $composableBuilder(
    column: $table.whatsapp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addressText => $composableBuilder(
    column: $table.addressText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taxOffice => $composableBuilder(
    column: $table.taxOffice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taxNumber => $composableBuilder(
    column: $table.taxNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opensAt => $composableBuilder(
    column: $table.opensAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get closesAt => $composableBuilder(
    column: $table.closesAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptNote => $composableBuilder(
    column: $table.receiptNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iban => $composableBuilder(
    column: $table.iban,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ibanOwnerName => $composableBuilder(
    column: $table.ibanOwnerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderTemplate => $composableBuilder(
    column: $table.reminderTemplate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanCustomers => $composableBuilder(
    column: $table.courierCanCustomers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanOrders => $composableBuilder(
    column: $table.courierCanOrders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanCollect => $composableBuilder(
    column: $table.courierCanCollect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanDiscount => $composableBuilder(
    column: $table.courierCanDiscount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanDayEnd => $composableBuilder(
    column: $table.courierCanDayEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanSeeAllOrders => $composableBuilder(
    column: $table.courierCanSeeAllOrders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanViewHistory => $composableBuilder(
    column: $table.courierCanViewHistory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanExpense => $composableBuilder(
    column: $table.courierCanExpense,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierPhoneMask => $composableBuilder(
    column: $table.courierPhoneMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanCustomerLedger => $composableBuilder(
    column: $table.courierCanCustomerLedger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanDebtReminder => $composableBuilder(
    column: $table.courierCanDebtReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanToggleStock => $composableBuilder(
    column: $table.courierCanToggleStock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanCallLog => $composableBuilder(
    column: $table.courierCanCallLog,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get courierCanSeeAllCustomers => $composableBuilder(
    column: $table.courierCanSeeAllCustomers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get preparedProducts => $composableBuilder(
    column: $table.preparedProducts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get soloBusiness => $composableBuilder(
    column: $table.soloBusiness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workingDays => $composableBuilder(
    column: $table.workingDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get shopLat => $composableBuilder(
    column: $table.shopLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get shopLng => $composableBuilder(
    column: $table.shopLng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expenseCategoriesJson => $composableBuilder(
    column: $table.expenseCategoriesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messageTemplatesJson => $composableBuilder(
    column: $table.messageTemplatesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productCategoriesJson => $composableBuilder(
    column: $table.productCategoriesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderCodeDisplay => $composableBuilder(
    column: $table.orderCodeDisplay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TenantSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TenantSettingsTable> {
  $$TenantSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessName => $composableBuilder(
    column: $table.businessName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerName =>
      $composableBuilder(column: $table.ownerName, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get whatsapp =>
      $composableBuilder(column: $table.whatsapp, builder: (column) => column);

  GeneratedColumn<String> get addressText => $composableBuilder(
    column: $table.addressText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taxOffice =>
      $composableBuilder(column: $table.taxOffice, builder: (column) => column);

  GeneratedColumn<String> get taxNumber =>
      $composableBuilder(column: $table.taxNumber, builder: (column) => column);

  GeneratedColumn<String> get opensAt =>
      $composableBuilder(column: $table.opensAt, builder: (column) => column);

  GeneratedColumn<String> get closesAt =>
      $composableBuilder(column: $table.closesAt, builder: (column) => column);

  GeneratedColumn<String> get receiptNote => $composableBuilder(
    column: $table.receiptNote,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iban =>
      $composableBuilder(column: $table.iban, builder: (column) => column);

  GeneratedColumn<String> get ibanOwnerName => $composableBuilder(
    column: $table.ibanOwnerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reminderTemplate => $composableBuilder(
    column: $table.reminderTemplate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanCustomers => $composableBuilder(
    column: $table.courierCanCustomers,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanOrders => $composableBuilder(
    column: $table.courierCanOrders,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanCollect => $composableBuilder(
    column: $table.courierCanCollect,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanDiscount => $composableBuilder(
    column: $table.courierCanDiscount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanDayEnd => $composableBuilder(
    column: $table.courierCanDayEnd,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanSeeAllOrders => $composableBuilder(
    column: $table.courierCanSeeAllOrders,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanViewHistory => $composableBuilder(
    column: $table.courierCanViewHistory,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanExpense => $composableBuilder(
    column: $table.courierCanExpense,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierPhoneMask => $composableBuilder(
    column: $table.courierPhoneMask,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanCustomerLedger => $composableBuilder(
    column: $table.courierCanCustomerLedger,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanDebtReminder => $composableBuilder(
    column: $table.courierCanDebtReminder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanToggleStock => $composableBuilder(
    column: $table.courierCanToggleStock,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanCallLog => $composableBuilder(
    column: $table.courierCanCallLog,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get courierCanSeeAllCustomers => $composableBuilder(
    column: $table.courierCanSeeAllCustomers,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get preparedProducts => $composableBuilder(
    column: $table.preparedProducts,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get soloBusiness => $composableBuilder(
    column: $table.soloBusiness,
    builder: (column) => column,
  );

  GeneratedColumn<String> get workingDays => $composableBuilder(
    column: $table.workingDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get shopLat =>
      $composableBuilder(column: $table.shopLat, builder: (column) => column);

  GeneratedColumn<double> get shopLng =>
      $composableBuilder(column: $table.shopLng, builder: (column) => column);

  GeneratedColumn<String> get expenseCategoriesJson => $composableBuilder(
    column: $table.expenseCategoriesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get messageTemplatesJson => $composableBuilder(
    column: $table.messageTemplatesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productCategoriesJson => $composableBuilder(
    column: $table.productCategoriesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get orderCodeDisplay => $composableBuilder(
    column: $table.orderCodeDisplay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => column,
  );
}

class $$TenantSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TenantSettingsTable,
          TenantSetting,
          $$TenantSettingsTableFilterComposer,
          $$TenantSettingsTableOrderingComposer,
          $$TenantSettingsTableAnnotationComposer,
          $$TenantSettingsTableCreateCompanionBuilder,
          $$TenantSettingsTableUpdateCompanionBuilder,
          (
            TenantSetting,
            BaseReferences<_$AppDatabase, $TenantSettingsTable, TenantSetting>,
          ),
          TenantSetting,
          PrefetchHooks Function()
        > {
  $$TenantSettingsTableTableManager(
    _$AppDatabase db,
    $TenantSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TenantSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TenantSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TenantSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> businessName = const Value.absent(),
                Value<String?> ownerName = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> whatsapp = const Value.absent(),
                Value<String?> addressText = const Value.absent(),
                Value<String?> taxOffice = const Value.absent(),
                Value<String?> taxNumber = const Value.absent(),
                Value<String?> opensAt = const Value.absent(),
                Value<String?> closesAt = const Value.absent(),
                Value<String?> receiptNote = const Value.absent(),
                Value<String?> iban = const Value.absent(),
                Value<String?> ibanOwnerName = const Value.absent(),
                Value<String?> reminderTemplate = const Value.absent(),
                Value<bool> courierCanCustomers = const Value.absent(),
                Value<bool> courierCanOrders = const Value.absent(),
                Value<bool> courierCanCollect = const Value.absent(),
                Value<bool> courierCanDiscount = const Value.absent(),
                Value<bool> courierCanDayEnd = const Value.absent(),
                Value<bool> courierCanSeeAllOrders = const Value.absent(),
                Value<bool> courierCanViewHistory = const Value.absent(),
                Value<bool> courierCanExpense = const Value.absent(),
                Value<bool> courierPhoneMask = const Value.absent(),
                Value<bool> courierCanCustomerLedger = const Value.absent(),
                Value<bool> courierCanDebtReminder = const Value.absent(),
                Value<bool> courierCanToggleStock = const Value.absent(),
                Value<bool> courierCanCallLog = const Value.absent(),
                Value<bool> courierCanSeeAllCustomers = const Value.absent(),
                Value<bool> preparedProducts = const Value.absent(),
                Value<bool> soloBusiness = const Value.absent(),
                Value<String?> workingDays = const Value.absent(),
                Value<double?> shopLat = const Value.absent(),
                Value<double?> shopLng = const Value.absent(),
                Value<String?> expenseCategoriesJson = const Value.absent(),
                Value<String?> messageTemplatesJson = const Value.absent(),
                Value<String?> productCategoriesJson = const Value.absent(),
                Value<String> orderCodeDisplay = const Value.absent(),
                Value<String?> updatedOccurredAt = const Value.absent(),
                Value<String?> updatedDeviceId = const Value.absent(),
              }) => TenantSettingsCompanion(
                id: id,
                businessName: businessName,
                ownerName: ownerName,
                phone: phone,
                whatsapp: whatsapp,
                addressText: addressText,
                taxOffice: taxOffice,
                taxNumber: taxNumber,
                opensAt: opensAt,
                closesAt: closesAt,
                receiptNote: receiptNote,
                iban: iban,
                ibanOwnerName: ibanOwnerName,
                reminderTemplate: reminderTemplate,
                courierCanCustomers: courierCanCustomers,
                courierCanOrders: courierCanOrders,
                courierCanCollect: courierCanCollect,
                courierCanDiscount: courierCanDiscount,
                courierCanDayEnd: courierCanDayEnd,
                courierCanSeeAllOrders: courierCanSeeAllOrders,
                courierCanViewHistory: courierCanViewHistory,
                courierCanExpense: courierCanExpense,
                courierPhoneMask: courierPhoneMask,
                courierCanCustomerLedger: courierCanCustomerLedger,
                courierCanDebtReminder: courierCanDebtReminder,
                courierCanToggleStock: courierCanToggleStock,
                courierCanCallLog: courierCanCallLog,
                courierCanSeeAllCustomers: courierCanSeeAllCustomers,
                preparedProducts: preparedProducts,
                soloBusiness: soloBusiness,
                workingDays: workingDays,
                shopLat: shopLat,
                shopLng: shopLng,
                expenseCategoriesJson: expenseCategoriesJson,
                messageTemplatesJson: messageTemplatesJson,
                productCategoriesJson: productCategoriesJson,
                orderCodeDisplay: orderCodeDisplay,
                updatedOccurredAt: updatedOccurredAt,
                updatedDeviceId: updatedDeviceId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> businessName = const Value.absent(),
                Value<String?> ownerName = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> whatsapp = const Value.absent(),
                Value<String?> addressText = const Value.absent(),
                Value<String?> taxOffice = const Value.absent(),
                Value<String?> taxNumber = const Value.absent(),
                Value<String?> opensAt = const Value.absent(),
                Value<String?> closesAt = const Value.absent(),
                Value<String?> receiptNote = const Value.absent(),
                Value<String?> iban = const Value.absent(),
                Value<String?> ibanOwnerName = const Value.absent(),
                Value<String?> reminderTemplate = const Value.absent(),
                Value<bool> courierCanCustomers = const Value.absent(),
                Value<bool> courierCanOrders = const Value.absent(),
                Value<bool> courierCanCollect = const Value.absent(),
                Value<bool> courierCanDiscount = const Value.absent(),
                Value<bool> courierCanDayEnd = const Value.absent(),
                Value<bool> courierCanSeeAllOrders = const Value.absent(),
                Value<bool> courierCanViewHistory = const Value.absent(),
                Value<bool> courierCanExpense = const Value.absent(),
                Value<bool> courierPhoneMask = const Value.absent(),
                Value<bool> courierCanCustomerLedger = const Value.absent(),
                Value<bool> courierCanDebtReminder = const Value.absent(),
                Value<bool> courierCanToggleStock = const Value.absent(),
                Value<bool> courierCanCallLog = const Value.absent(),
                Value<bool> courierCanSeeAllCustomers = const Value.absent(),
                Value<bool> preparedProducts = const Value.absent(),
                Value<bool> soloBusiness = const Value.absent(),
                Value<String?> workingDays = const Value.absent(),
                Value<double?> shopLat = const Value.absent(),
                Value<double?> shopLng = const Value.absent(),
                Value<String?> expenseCategoriesJson = const Value.absent(),
                Value<String?> messageTemplatesJson = const Value.absent(),
                Value<String?> productCategoriesJson = const Value.absent(),
                Value<String> orderCodeDisplay = const Value.absent(),
                Value<String?> updatedOccurredAt = const Value.absent(),
                Value<String?> updatedDeviceId = const Value.absent(),
              }) => TenantSettingsCompanion.insert(
                id: id,
                businessName: businessName,
                ownerName: ownerName,
                phone: phone,
                whatsapp: whatsapp,
                addressText: addressText,
                taxOffice: taxOffice,
                taxNumber: taxNumber,
                opensAt: opensAt,
                closesAt: closesAt,
                receiptNote: receiptNote,
                iban: iban,
                ibanOwnerName: ibanOwnerName,
                reminderTemplate: reminderTemplate,
                courierCanCustomers: courierCanCustomers,
                courierCanOrders: courierCanOrders,
                courierCanCollect: courierCanCollect,
                courierCanDiscount: courierCanDiscount,
                courierCanDayEnd: courierCanDayEnd,
                courierCanSeeAllOrders: courierCanSeeAllOrders,
                courierCanViewHistory: courierCanViewHistory,
                courierCanExpense: courierCanExpense,
                courierPhoneMask: courierPhoneMask,
                courierCanCustomerLedger: courierCanCustomerLedger,
                courierCanDebtReminder: courierCanDebtReminder,
                courierCanToggleStock: courierCanToggleStock,
                courierCanCallLog: courierCanCallLog,
                courierCanSeeAllCustomers: courierCanSeeAllCustomers,
                preparedProducts: preparedProducts,
                soloBusiness: soloBusiness,
                workingDays: workingDays,
                shopLat: shopLat,
                shopLng: shopLng,
                expenseCategoriesJson: expenseCategoriesJson,
                messageTemplatesJson: messageTemplatesJson,
                productCategoriesJson: productCategoriesJson,
                orderCodeDisplay: orderCodeDisplay,
                updatedOccurredAt: updatedOccurredAt,
                updatedDeviceId: updatedDeviceId,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TenantSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TenantSettingsTable,
      TenantSetting,
      $$TenantSettingsTableFilterComposer,
      $$TenantSettingsTableOrderingComposer,
      $$TenantSettingsTableAnnotationComposer,
      $$TenantSettingsTableCreateCompanionBuilder,
      $$TenantSettingsTableUpdateCompanionBuilder,
      (
        TenantSetting,
        BaseReferences<_$AppDatabase, $TenantSettingsTable, TenantSetting>,
      ),
      TenantSetting,
      PrefetchHooks Function()
    >;
typedef $$ExemptNumbersTableCreateCompanionBuilder =
    ExemptNumbersCompanion Function({
      required String id,
      required String phoneE164,
      required String phoneLast10,
      Value<String?> label,
      required String updatedOccurredAt,
      Value<String?> updatedDeviceId,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$ExemptNumbersTableUpdateCompanionBuilder =
    ExemptNumbersCompanion Function({
      Value<String> id,
      Value<String> phoneE164,
      Value<String> phoneLast10,
      Value<String?> label,
      Value<String> updatedOccurredAt,
      Value<String?> updatedDeviceId,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

class $$ExemptNumbersTableFilterComposer
    extends Composer<_$AppDatabase, $ExemptNumbersTable> {
  $$ExemptNumbersTableFilterComposer({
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

  ColumnFilters<String> get phoneE164 => $composableBuilder(
    column: $table.phoneE164,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneLast10 => $composableBuilder(
    column: $table.phoneLast10,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExemptNumbersTableOrderingComposer
    extends Composer<_$AppDatabase, $ExemptNumbersTable> {
  $$ExemptNumbersTableOrderingComposer({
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

  ColumnOrderings<String> get phoneE164 => $composableBuilder(
    column: $table.phoneE164,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneLast10 => $composableBuilder(
    column: $table.phoneLast10,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExemptNumbersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExemptNumbersTable> {
  $$ExemptNumbersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get phoneE164 =>
      $composableBuilder(column: $table.phoneE164, builder: (column) => column);

  GeneratedColumn<String> get phoneLast10 => $composableBuilder(
    column: $table.phoneLast10,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ExemptNumbersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExemptNumbersTable,
          ExemptNumber,
          $$ExemptNumbersTableFilterComposer,
          $$ExemptNumbersTableOrderingComposer,
          $$ExemptNumbersTableAnnotationComposer,
          $$ExemptNumbersTableCreateCompanionBuilder,
          $$ExemptNumbersTableUpdateCompanionBuilder,
          (
            ExemptNumber,
            BaseReferences<_$AppDatabase, $ExemptNumbersTable, ExemptNumber>,
          ),
          ExemptNumber,
          PrefetchHooks Function()
        > {
  $$ExemptNumbersTableTableManager(_$AppDatabase db, $ExemptNumbersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExemptNumbersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExemptNumbersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExemptNumbersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> phoneE164 = const Value.absent(),
                Value<String> phoneLast10 = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String> updatedOccurredAt = const Value.absent(),
                Value<String?> updatedDeviceId = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExemptNumbersCompanion(
                id: id,
                phoneE164: phoneE164,
                phoneLast10: phoneLast10,
                label: label,
                updatedOccurredAt: updatedOccurredAt,
                updatedDeviceId: updatedDeviceId,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String phoneE164,
                required String phoneLast10,
                Value<String?> label = const Value.absent(),
                required String updatedOccurredAt,
                Value<String?> updatedDeviceId = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExemptNumbersCompanion.insert(
                id: id,
                phoneE164: phoneE164,
                phoneLast10: phoneLast10,
                label: label,
                updatedOccurredAt: updatedOccurredAt,
                updatedDeviceId: updatedDeviceId,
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

typedef $$ExemptNumbersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExemptNumbersTable,
      ExemptNumber,
      $$ExemptNumbersTableFilterComposer,
      $$ExemptNumbersTableOrderingComposer,
      $$ExemptNumbersTableAnnotationComposer,
      $$ExemptNumbersTableCreateCompanionBuilder,
      $$ExemptNumbersTableUpdateCompanionBuilder,
      (
        ExemptNumber,
        BaseReferences<_$AppDatabase, $ExemptNumbersTable, ExemptNumber>,
      ),
      ExemptNumber,
      PrefetchHooks Function()
    >;
typedef $$CallLogsTableCreateCompanionBuilder =
    CallLogsCompanion Function({
      required String id,
      Value<String?> customerId,
      required String phoneE164,
      required String phoneLast10,
      required String direction,
      Value<String?> outcome,
      Value<String?> relatedOrderId,
      Value<String?> userId,
      required String occurredAt,
      Value<String?> deviceId,
      required String updatedOccurredAt,
      Value<String?> updatedDeviceId,
      Value<String?> deletedAt,
      Value<int> rowid,
    });
typedef $$CallLogsTableUpdateCompanionBuilder =
    CallLogsCompanion Function({
      Value<String> id,
      Value<String?> customerId,
      Value<String> phoneE164,
      Value<String> phoneLast10,
      Value<String> direction,
      Value<String?> outcome,
      Value<String?> relatedOrderId,
      Value<String?> userId,
      Value<String> occurredAt,
      Value<String?> deviceId,
      Value<String> updatedOccurredAt,
      Value<String?> updatedDeviceId,
      Value<String?> deletedAt,
      Value<int> rowid,
    });

class $$CallLogsTableFilterComposer
    extends Composer<_$AppDatabase, $CallLogsTable> {
  $$CallLogsTableFilterComposer({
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

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneE164 => $composableBuilder(
    column: $table.phoneE164,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneLast10 => $composableBuilder(
    column: $table.phoneLast10,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relatedOrderId => $composableBuilder(
    column: $table.relatedOrderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CallLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $CallLogsTable> {
  $$CallLogsTableOrderingComposer({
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

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneE164 => $composableBuilder(
    column: $table.phoneE164,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneLast10 => $composableBuilder(
    column: $table.phoneLast10,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relatedOrderId => $composableBuilder(
    column: $table.relatedOrderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CallLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CallLogsTable> {
  $$CallLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phoneE164 =>
      $composableBuilder(column: $table.phoneE164, builder: (column) => column);

  GeneratedColumn<String> get phoneLast10 => $composableBuilder(
    column: $table.phoneLast10,
    builder: (column) => column,
  );

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<String> get relatedOrderId => $composableBuilder(
    column: $table.relatedOrderId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get updatedOccurredAt => $composableBuilder(
    column: $table.updatedOccurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedDeviceId => $composableBuilder(
    column: $table.updatedDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$CallLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CallLogsTable,
          CallLog,
          $$CallLogsTableFilterComposer,
          $$CallLogsTableOrderingComposer,
          $$CallLogsTableAnnotationComposer,
          $$CallLogsTableCreateCompanionBuilder,
          $$CallLogsTableUpdateCompanionBuilder,
          (CallLog, BaseReferences<_$AppDatabase, $CallLogsTable, CallLog>),
          CallLog,
          PrefetchHooks Function()
        > {
  $$CallLogsTableTableManager(_$AppDatabase db, $CallLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CallLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CallLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CallLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String> phoneE164 = const Value.absent(),
                Value<String> phoneLast10 = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                Value<String?> relatedOrderId = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> occurredAt = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String> updatedOccurredAt = const Value.absent(),
                Value<String?> updatedDeviceId = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CallLogsCompanion(
                id: id,
                customerId: customerId,
                phoneE164: phoneE164,
                phoneLast10: phoneLast10,
                direction: direction,
                outcome: outcome,
                relatedOrderId: relatedOrderId,
                userId: userId,
                occurredAt: occurredAt,
                deviceId: deviceId,
                updatedOccurredAt: updatedOccurredAt,
                updatedDeviceId: updatedDeviceId,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> customerId = const Value.absent(),
                required String phoneE164,
                required String phoneLast10,
                required String direction,
                Value<String?> outcome = const Value.absent(),
                Value<String?> relatedOrderId = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                required String occurredAt,
                Value<String?> deviceId = const Value.absent(),
                required String updatedOccurredAt,
                Value<String?> updatedDeviceId = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CallLogsCompanion.insert(
                id: id,
                customerId: customerId,
                phoneE164: phoneE164,
                phoneLast10: phoneLast10,
                direction: direction,
                outcome: outcome,
                relatedOrderId: relatedOrderId,
                userId: userId,
                occurredAt: occurredAt,
                deviceId: deviceId,
                updatedOccurredAt: updatedOccurredAt,
                updatedDeviceId: updatedDeviceId,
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

typedef $$CallLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CallLogsTable,
      CallLog,
      $$CallLogsTableFilterComposer,
      $$CallLogsTableOrderingComposer,
      $$CallLogsTableAnnotationComposer,
      $$CallLogsTableCreateCompanionBuilder,
      $$CallLogsTableUpdateCompanionBuilder,
      (CallLog, BaseReferences<_$AppDatabase, $CallLogsTable, CallLog>),
      CallLog,
      PrefetchHooks Function()
    >;
typedef $$DayClosingsTableCreateCompanionBuilder =
    DayClosingsCompanion Function({
      required String id,
      required String scope,
      Value<String?> userId,
      Value<String?> reversesClosingId,
      Value<String?> periodStart,
      Value<int> deliveryCount,
      Value<int> totalCollectedKurus,
      Value<int> cashNakitKurus,
      Value<int> cashKartKurus,
      Value<int> cashHavaleKurus,
      Value<int> openCreditKurus,
      Value<int> expectedCashKurus,
      Value<int?> countedCashKurus,
      Value<int> diffKurus,
      Value<String?> cashHandoverId,
      Value<String?> note,
      required String occurredAt,
      Value<String?> deviceId,
      Value<int> rowid,
    });
typedef $$DayClosingsTableUpdateCompanionBuilder =
    DayClosingsCompanion Function({
      Value<String> id,
      Value<String> scope,
      Value<String?> userId,
      Value<String?> reversesClosingId,
      Value<String?> periodStart,
      Value<int> deliveryCount,
      Value<int> totalCollectedKurus,
      Value<int> cashNakitKurus,
      Value<int> cashKartKurus,
      Value<int> cashHavaleKurus,
      Value<int> openCreditKurus,
      Value<int> expectedCashKurus,
      Value<int?> countedCashKurus,
      Value<int> diffKurus,
      Value<String?> cashHandoverId,
      Value<String?> note,
      Value<String> occurredAt,
      Value<String?> deviceId,
      Value<int> rowid,
    });

class $$DayClosingsTableFilterComposer
    extends Composer<_$AppDatabase, $DayClosingsTable> {
  $$DayClosingsTableFilterComposer({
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

  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reversesClosingId => $composableBuilder(
    column: $table.reversesClosingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deliveryCount => $composableBuilder(
    column: $table.deliveryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCollectedKurus => $composableBuilder(
    column: $table.totalCollectedKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cashNakitKurus => $composableBuilder(
    column: $table.cashNakitKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cashKartKurus => $composableBuilder(
    column: $table.cashKartKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cashHavaleKurus => $composableBuilder(
    column: $table.cashHavaleKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openCreditKurus => $composableBuilder(
    column: $table.openCreditKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedCashKurus => $composableBuilder(
    column: $table.expectedCashKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get countedCashKurus => $composableBuilder(
    column: $table.countedCashKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diffKurus => $composableBuilder(
    column: $table.diffKurus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cashHandoverId => $composableBuilder(
    column: $table.cashHandoverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DayClosingsTableOrderingComposer
    extends Composer<_$AppDatabase, $DayClosingsTable> {
  $$DayClosingsTableOrderingComposer({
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

  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reversesClosingId => $composableBuilder(
    column: $table.reversesClosingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deliveryCount => $composableBuilder(
    column: $table.deliveryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCollectedKurus => $composableBuilder(
    column: $table.totalCollectedKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashNakitKurus => $composableBuilder(
    column: $table.cashNakitKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashKartKurus => $composableBuilder(
    column: $table.cashKartKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashHavaleKurus => $composableBuilder(
    column: $table.cashHavaleKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openCreditKurus => $composableBuilder(
    column: $table.openCreditKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedCashKurus => $composableBuilder(
    column: $table.expectedCashKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get countedCashKurus => $composableBuilder(
    column: $table.countedCashKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diffKurus => $composableBuilder(
    column: $table.diffKurus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cashHandoverId => $composableBuilder(
    column: $table.cashHandoverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DayClosingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayClosingsTable> {
  $$DayClosingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get reversesClosingId => $composableBuilder(
    column: $table.reversesClosingId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deliveryCount => $composableBuilder(
    column: $table.deliveryCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalCollectedKurus => $composableBuilder(
    column: $table.totalCollectedKurus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cashNakitKurus => $composableBuilder(
    column: $table.cashNakitKurus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cashKartKurus => $composableBuilder(
    column: $table.cashKartKurus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cashHavaleKurus => $composableBuilder(
    column: $table.cashHavaleKurus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get openCreditKurus => $composableBuilder(
    column: $table.openCreditKurus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedCashKurus => $composableBuilder(
    column: $table.expectedCashKurus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get countedCashKurus => $composableBuilder(
    column: $table.countedCashKurus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diffKurus =>
      $composableBuilder(column: $table.diffKurus, builder: (column) => column);

  GeneratedColumn<String> get cashHandoverId => $composableBuilder(
    column: $table.cashHandoverId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);
}

class $$DayClosingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayClosingsTable,
          DayClosing,
          $$DayClosingsTableFilterComposer,
          $$DayClosingsTableOrderingComposer,
          $$DayClosingsTableAnnotationComposer,
          $$DayClosingsTableCreateCompanionBuilder,
          $$DayClosingsTableUpdateCompanionBuilder,
          (
            DayClosing,
            BaseReferences<_$AppDatabase, $DayClosingsTable, DayClosing>,
          ),
          DayClosing,
          PrefetchHooks Function()
        > {
  $$DayClosingsTableTableManager(_$AppDatabase db, $DayClosingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayClosingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayClosingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayClosingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> scope = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String?> reversesClosingId = const Value.absent(),
                Value<String?> periodStart = const Value.absent(),
                Value<int> deliveryCount = const Value.absent(),
                Value<int> totalCollectedKurus = const Value.absent(),
                Value<int> cashNakitKurus = const Value.absent(),
                Value<int> cashKartKurus = const Value.absent(),
                Value<int> cashHavaleKurus = const Value.absent(),
                Value<int> openCreditKurus = const Value.absent(),
                Value<int> expectedCashKurus = const Value.absent(),
                Value<int?> countedCashKurus = const Value.absent(),
                Value<int> diffKurus = const Value.absent(),
                Value<String?> cashHandoverId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> occurredAt = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayClosingsCompanion(
                id: id,
                scope: scope,
                userId: userId,
                reversesClosingId: reversesClosingId,
                periodStart: periodStart,
                deliveryCount: deliveryCount,
                totalCollectedKurus: totalCollectedKurus,
                cashNakitKurus: cashNakitKurus,
                cashKartKurus: cashKartKurus,
                cashHavaleKurus: cashHavaleKurus,
                openCreditKurus: openCreditKurus,
                expectedCashKurus: expectedCashKurus,
                countedCashKurus: countedCashKurus,
                diffKurus: diffKurus,
                cashHandoverId: cashHandoverId,
                note: note,
                occurredAt: occurredAt,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String scope,
                Value<String?> userId = const Value.absent(),
                Value<String?> reversesClosingId = const Value.absent(),
                Value<String?> periodStart = const Value.absent(),
                Value<int> deliveryCount = const Value.absent(),
                Value<int> totalCollectedKurus = const Value.absent(),
                Value<int> cashNakitKurus = const Value.absent(),
                Value<int> cashKartKurus = const Value.absent(),
                Value<int> cashHavaleKurus = const Value.absent(),
                Value<int> openCreditKurus = const Value.absent(),
                Value<int> expectedCashKurus = const Value.absent(),
                Value<int?> countedCashKurus = const Value.absent(),
                Value<int> diffKurus = const Value.absent(),
                Value<String?> cashHandoverId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required String occurredAt,
                Value<String?> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayClosingsCompanion.insert(
                id: id,
                scope: scope,
                userId: userId,
                reversesClosingId: reversesClosingId,
                periodStart: periodStart,
                deliveryCount: deliveryCount,
                totalCollectedKurus: totalCollectedKurus,
                cashNakitKurus: cashNakitKurus,
                cashKartKurus: cashKartKurus,
                cashHavaleKurus: cashHavaleKurus,
                openCreditKurus: openCreditKurus,
                expectedCashKurus: expectedCashKurus,
                countedCashKurus: countedCashKurus,
                diffKurus: diffKurus,
                cashHandoverId: cashHandoverId,
                note: note,
                occurredAt: occurredAt,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DayClosingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayClosingsTable,
      DayClosing,
      $$DayClosingsTableFilterComposer,
      $$DayClosingsTableOrderingComposer,
      $$DayClosingsTableAnnotationComposer,
      $$DayClosingsTableCreateCompanionBuilder,
      $$DayClosingsTableUpdateCompanionBuilder,
      (
        DayClosing,
        BaseReferences<_$AppDatabase, $DayClosingsTable, DayClosing>,
      ),
      DayClosing,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder =
    OutboxCompanion Function({
      Value<int> id,
      required String clientEventId,
      required String entityType,
      required String op,
      Value<String?> entityId,
      required String payload,
      required String occurredAt,
      Value<String?> deviceId,
      required String createdAt,
      Value<String> status,
      Value<int> attempts,
      Value<String?> lastError,
      Value<String?> tenantId,
    });
typedef $$OutboxTableUpdateCompanionBuilder =
    OutboxCompanion Function({
      Value<int> id,
      Value<String> clientEventId,
      Value<String> entityType,
      Value<String> op,
      Value<String?> entityId,
      Value<String> payload,
      Value<String> occurredAt,
      Value<String?> deviceId,
      Value<String> createdAt,
      Value<String> status,
      Value<int> attempts,
      Value<String?> lastError,
      Value<String?> tenantId,
    });

class $$OutboxTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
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

  ColumnFilters<String> get clientEventId => $composableBuilder(
    column: $table.clientEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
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

  ColumnOrderings<String> get clientEventId => $composableBuilder(
    column: $table.clientEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clientEventId => $composableBuilder(
    column: $table.clientEventId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxTable,
          OutboxData,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxData, BaseReferences<_$AppDatabase, $OutboxTable, OutboxData>),
          OutboxData,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$AppDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> clientEventId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<String?> entityId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> occurredAt = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> tenantId = const Value.absent(),
              }) => OutboxCompanion(
                id: id,
                clientEventId: clientEventId,
                entityType: entityType,
                op: op,
                entityId: entityId,
                payload: payload,
                occurredAt: occurredAt,
                deviceId: deviceId,
                createdAt: createdAt,
                status: status,
                attempts: attempts,
                lastError: lastError,
                tenantId: tenantId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String clientEventId,
                required String entityType,
                required String op,
                Value<String?> entityId = const Value.absent(),
                required String payload,
                required String occurredAt,
                Value<String?> deviceId = const Value.absent(),
                required String createdAt,
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> tenantId = const Value.absent(),
              }) => OutboxCompanion.insert(
                id: id,
                clientEventId: clientEventId,
                entityType: entityType,
                op: op,
                entityId: entityId,
                payload: payload,
                occurredAt: occurredAt,
                deviceId: deviceId,
                createdAt: createdAt,
                status: status,
                attempts: attempts,
                lastError: lastError,
                tenantId: tenantId,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxTable,
      OutboxData,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxData, BaseReferences<_$AppDatabase, $OutboxTable, OutboxData>),
      OutboxData,
      PrefetchHooks Function()
    >;
typedef $$SyncMetaTableCreateCompanionBuilder =
    SyncMetaCompanion Function({
      Value<int> id,
      Value<int> lastPulledSeq,
      Value<String?> lastServerTimeIso,
      Value<int> serverTimeOffsetMs,
      Value<int?> elapsedAnchorMs,
      Value<bool> snapshotDone,
      Value<String?> deviceId,
      Value<String?> userId,
      Value<String?> validUntilIso,
      Value<String?> lockedAtIso,
      Value<String?> subscriptionStatus,
      Value<String?> authToken,
      Value<String?> userName,
      Value<String?> userRole,
      Value<String?> tenantName,
      Value<String?> tenantId,
      Value<String?> syncEpoch,
      Value<String?> snapshotImleci,
      Value<int?> snapshotSeq,
      Value<String?> apiBaseUrl,
      Value<String?> apiVersion,
      Value<String?> karantinaAnahtari,
      Value<String?> tenantCode,
      Value<int> routeCredits,
      Value<int> routeCreditsMonthly,
      Value<String?> setupCompletedAt,
      Value<String?> themeMode,
      Value<String?> savedTenantCode,
      Value<String?> savedUsername,
    });
typedef $$SyncMetaTableUpdateCompanionBuilder =
    SyncMetaCompanion Function({
      Value<int> id,
      Value<int> lastPulledSeq,
      Value<String?> lastServerTimeIso,
      Value<int> serverTimeOffsetMs,
      Value<int?> elapsedAnchorMs,
      Value<bool> snapshotDone,
      Value<String?> deviceId,
      Value<String?> userId,
      Value<String?> validUntilIso,
      Value<String?> lockedAtIso,
      Value<String?> subscriptionStatus,
      Value<String?> authToken,
      Value<String?> userName,
      Value<String?> userRole,
      Value<String?> tenantName,
      Value<String?> tenantId,
      Value<String?> syncEpoch,
      Value<String?> snapshotImleci,
      Value<int?> snapshotSeq,
      Value<String?> apiBaseUrl,
      Value<String?> apiVersion,
      Value<String?> karantinaAnahtari,
      Value<String?> tenantCode,
      Value<int> routeCredits,
      Value<int> routeCreditsMonthly,
      Value<String?> setupCompletedAt,
      Value<String?> themeMode,
      Value<String?> savedTenantCode,
      Value<String?> savedUsername,
    });

class $$SyncMetaTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetaTable> {
  $$SyncMetaTableFilterComposer({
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

  ColumnFilters<int> get lastPulledSeq => $composableBuilder(
    column: $table.lastPulledSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastServerTimeIso => $composableBuilder(
    column: $table.lastServerTimeIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverTimeOffsetMs => $composableBuilder(
    column: $table.serverTimeOffsetMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedAnchorMs => $composableBuilder(
    column: $table.elapsedAnchorMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get snapshotDone => $composableBuilder(
    column: $table.snapshotDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get validUntilIso => $composableBuilder(
    column: $table.validUntilIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lockedAtIso => $composableBuilder(
    column: $table.lockedAtIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subscriptionStatus => $composableBuilder(
    column: $table.subscriptionStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authToken => $composableBuilder(
    column: $table.authToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userName => $composableBuilder(
    column: $table.userName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userRole => $composableBuilder(
    column: $table.userRole,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantName => $composableBuilder(
    column: $table.tenantName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncEpoch => $composableBuilder(
    column: $table.syncEpoch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshotImleci => $composableBuilder(
    column: $table.snapshotImleci,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snapshotSeq => $composableBuilder(
    column: $table.snapshotSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apiBaseUrl => $composableBuilder(
    column: $table.apiBaseUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apiVersion => $composableBuilder(
    column: $table.apiVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get karantinaAnahtari => $composableBuilder(
    column: $table.karantinaAnahtari,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantCode => $composableBuilder(
    column: $table.tenantCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get routeCredits => $composableBuilder(
    column: $table.routeCredits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get routeCreditsMonthly => $composableBuilder(
    column: $table.routeCreditsMonthly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setupCompletedAt => $composableBuilder(
    column: $table.setupCompletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savedTenantCode => $composableBuilder(
    column: $table.savedTenantCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savedUsername => $composableBuilder(
    column: $table.savedUsername,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetaTable> {
  $$SyncMetaTableOrderingComposer({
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

  ColumnOrderings<int> get lastPulledSeq => $composableBuilder(
    column: $table.lastPulledSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastServerTimeIso => $composableBuilder(
    column: $table.lastServerTimeIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverTimeOffsetMs => $composableBuilder(
    column: $table.serverTimeOffsetMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedAnchorMs => $composableBuilder(
    column: $table.elapsedAnchorMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get snapshotDone => $composableBuilder(
    column: $table.snapshotDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get validUntilIso => $composableBuilder(
    column: $table.validUntilIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lockedAtIso => $composableBuilder(
    column: $table.lockedAtIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subscriptionStatus => $composableBuilder(
    column: $table.subscriptionStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authToken => $composableBuilder(
    column: $table.authToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userName => $composableBuilder(
    column: $table.userName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userRole => $composableBuilder(
    column: $table.userRole,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantName => $composableBuilder(
    column: $table.tenantName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncEpoch => $composableBuilder(
    column: $table.syncEpoch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshotImleci => $composableBuilder(
    column: $table.snapshotImleci,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snapshotSeq => $composableBuilder(
    column: $table.snapshotSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apiBaseUrl => $composableBuilder(
    column: $table.apiBaseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apiVersion => $composableBuilder(
    column: $table.apiVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get karantinaAnahtari => $composableBuilder(
    column: $table.karantinaAnahtari,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantCode => $composableBuilder(
    column: $table.tenantCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get routeCredits => $composableBuilder(
    column: $table.routeCredits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get routeCreditsMonthly => $composableBuilder(
    column: $table.routeCreditsMonthly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setupCompletedAt => $composableBuilder(
    column: $table.setupCompletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savedTenantCode => $composableBuilder(
    column: $table.savedTenantCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savedUsername => $composableBuilder(
    column: $table.savedUsername,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetaTable> {
  $$SyncMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get lastPulledSeq => $composableBuilder(
    column: $table.lastPulledSeq,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastServerTimeIso => $composableBuilder(
    column: $table.lastServerTimeIso,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverTimeOffsetMs => $composableBuilder(
    column: $table.serverTimeOffsetMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get elapsedAnchorMs => $composableBuilder(
    column: $table.elapsedAnchorMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get snapshotDone => $composableBuilder(
    column: $table.snapshotDone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get validUntilIso => $composableBuilder(
    column: $table.validUntilIso,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lockedAtIso => $composableBuilder(
    column: $table.lockedAtIso,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subscriptionStatus => $composableBuilder(
    column: $table.subscriptionStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authToken =>
      $composableBuilder(column: $table.authToken, builder: (column) => column);

  GeneratedColumn<String> get userName =>
      $composableBuilder(column: $table.userName, builder: (column) => column);

  GeneratedColumn<String> get userRole =>
      $composableBuilder(column: $table.userRole, builder: (column) => column);

  GeneratedColumn<String> get tenantName => $composableBuilder(
    column: $table.tenantName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);

  GeneratedColumn<String> get syncEpoch =>
      $composableBuilder(column: $table.syncEpoch, builder: (column) => column);

  GeneratedColumn<String> get snapshotImleci => $composableBuilder(
    column: $table.snapshotImleci,
    builder: (column) => column,
  );

  GeneratedColumn<int> get snapshotSeq => $composableBuilder(
    column: $table.snapshotSeq,
    builder: (column) => column,
  );

  GeneratedColumn<String> get apiBaseUrl => $composableBuilder(
    column: $table.apiBaseUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get apiVersion => $composableBuilder(
    column: $table.apiVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get karantinaAnahtari => $composableBuilder(
    column: $table.karantinaAnahtari,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tenantCode => $composableBuilder(
    column: $table.tenantCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get routeCredits => $composableBuilder(
    column: $table.routeCredits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get routeCreditsMonthly => $composableBuilder(
    column: $table.routeCreditsMonthly,
    builder: (column) => column,
  );

  GeneratedColumn<String> get setupCompletedAt => $composableBuilder(
    column: $table.setupCompletedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get savedTenantCode => $composableBuilder(
    column: $table.savedTenantCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get savedUsername => $composableBuilder(
    column: $table.savedUsername,
    builder: (column) => column,
  );
}

class $$SyncMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncMetaTable,
          SyncMetaData,
          $$SyncMetaTableFilterComposer,
          $$SyncMetaTableOrderingComposer,
          $$SyncMetaTableAnnotationComposer,
          $$SyncMetaTableCreateCompanionBuilder,
          $$SyncMetaTableUpdateCompanionBuilder,
          (
            SyncMetaData,
            BaseReferences<_$AppDatabase, $SyncMetaTable, SyncMetaData>,
          ),
          SyncMetaData,
          PrefetchHooks Function()
        > {
  $$SyncMetaTableTableManager(_$AppDatabase db, $SyncMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lastPulledSeq = const Value.absent(),
                Value<String?> lastServerTimeIso = const Value.absent(),
                Value<int> serverTimeOffsetMs = const Value.absent(),
                Value<int?> elapsedAnchorMs = const Value.absent(),
                Value<bool> snapshotDone = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String?> validUntilIso = const Value.absent(),
                Value<String?> lockedAtIso = const Value.absent(),
                Value<String?> subscriptionStatus = const Value.absent(),
                Value<String?> authToken = const Value.absent(),
                Value<String?> userName = const Value.absent(),
                Value<String?> userRole = const Value.absent(),
                Value<String?> tenantName = const Value.absent(),
                Value<String?> tenantId = const Value.absent(),
                Value<String?> syncEpoch = const Value.absent(),
                Value<String?> snapshotImleci = const Value.absent(),
                Value<int?> snapshotSeq = const Value.absent(),
                Value<String?> apiBaseUrl = const Value.absent(),
                Value<String?> apiVersion = const Value.absent(),
                Value<String?> karantinaAnahtari = const Value.absent(),
                Value<String?> tenantCode = const Value.absent(),
                Value<int> routeCredits = const Value.absent(),
                Value<int> routeCreditsMonthly = const Value.absent(),
                Value<String?> setupCompletedAt = const Value.absent(),
                Value<String?> themeMode = const Value.absent(),
                Value<String?> savedTenantCode = const Value.absent(),
                Value<String?> savedUsername = const Value.absent(),
              }) => SyncMetaCompanion(
                id: id,
                lastPulledSeq: lastPulledSeq,
                lastServerTimeIso: lastServerTimeIso,
                serverTimeOffsetMs: serverTimeOffsetMs,
                elapsedAnchorMs: elapsedAnchorMs,
                snapshotDone: snapshotDone,
                deviceId: deviceId,
                userId: userId,
                validUntilIso: validUntilIso,
                lockedAtIso: lockedAtIso,
                subscriptionStatus: subscriptionStatus,
                authToken: authToken,
                userName: userName,
                userRole: userRole,
                tenantName: tenantName,
                tenantId: tenantId,
                syncEpoch: syncEpoch,
                snapshotImleci: snapshotImleci,
                snapshotSeq: snapshotSeq,
                apiBaseUrl: apiBaseUrl,
                apiVersion: apiVersion,
                karantinaAnahtari: karantinaAnahtari,
                tenantCode: tenantCode,
                routeCredits: routeCredits,
                routeCreditsMonthly: routeCreditsMonthly,
                setupCompletedAt: setupCompletedAt,
                themeMode: themeMode,
                savedTenantCode: savedTenantCode,
                savedUsername: savedUsername,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lastPulledSeq = const Value.absent(),
                Value<String?> lastServerTimeIso = const Value.absent(),
                Value<int> serverTimeOffsetMs = const Value.absent(),
                Value<int?> elapsedAnchorMs = const Value.absent(),
                Value<bool> snapshotDone = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String?> validUntilIso = const Value.absent(),
                Value<String?> lockedAtIso = const Value.absent(),
                Value<String?> subscriptionStatus = const Value.absent(),
                Value<String?> authToken = const Value.absent(),
                Value<String?> userName = const Value.absent(),
                Value<String?> userRole = const Value.absent(),
                Value<String?> tenantName = const Value.absent(),
                Value<String?> tenantId = const Value.absent(),
                Value<String?> syncEpoch = const Value.absent(),
                Value<String?> snapshotImleci = const Value.absent(),
                Value<int?> snapshotSeq = const Value.absent(),
                Value<String?> apiBaseUrl = const Value.absent(),
                Value<String?> apiVersion = const Value.absent(),
                Value<String?> karantinaAnahtari = const Value.absent(),
                Value<String?> tenantCode = const Value.absent(),
                Value<int> routeCredits = const Value.absent(),
                Value<int> routeCreditsMonthly = const Value.absent(),
                Value<String?> setupCompletedAt = const Value.absent(),
                Value<String?> themeMode = const Value.absent(),
                Value<String?> savedTenantCode = const Value.absent(),
                Value<String?> savedUsername = const Value.absent(),
              }) => SyncMetaCompanion.insert(
                id: id,
                lastPulledSeq: lastPulledSeq,
                lastServerTimeIso: lastServerTimeIso,
                serverTimeOffsetMs: serverTimeOffsetMs,
                elapsedAnchorMs: elapsedAnchorMs,
                snapshotDone: snapshotDone,
                deviceId: deviceId,
                userId: userId,
                validUntilIso: validUntilIso,
                lockedAtIso: lockedAtIso,
                subscriptionStatus: subscriptionStatus,
                authToken: authToken,
                userName: userName,
                userRole: userRole,
                tenantName: tenantName,
                tenantId: tenantId,
                syncEpoch: syncEpoch,
                snapshotImleci: snapshotImleci,
                snapshotSeq: snapshotSeq,
                apiBaseUrl: apiBaseUrl,
                apiVersion: apiVersion,
                karantinaAnahtari: karantinaAnahtari,
                tenantCode: tenantCode,
                routeCredits: routeCredits,
                routeCreditsMonthly: routeCreditsMonthly,
                setupCompletedAt: setupCompletedAt,
                themeMode: themeMode,
                savedTenantCode: savedTenantCode,
                savedUsername: savedUsername,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncMetaTable,
      SyncMetaData,
      $$SyncMetaTableFilterComposer,
      $$SyncMetaTableOrderingComposer,
      $$SyncMetaTableAnnotationComposer,
      $$SyncMetaTableCreateCompanionBuilder,
      $$SyncMetaTableUpdateCompanionBuilder,
      (
        SyncMetaData,
        BaseReferences<_$AppDatabase, $SyncMetaTable, SyncMetaData>,
      ),
      SyncMetaData,
      PrefetchHooks Function()
    >;
typedef $$BildirimlerTableCreateCompanionBuilder =
    BildirimlerCompanion Function({
      required String id,
      required String kategori,
      required String baslik,
      required String govde,
      Value<String?> detay,
      Value<String?> yol,
      required String occurredAt,
      Value<String?> okunduAt,
      Value<String?> temizlendiAt,
      Value<int> rowid,
    });
typedef $$BildirimlerTableUpdateCompanionBuilder =
    BildirimlerCompanion Function({
      Value<String> id,
      Value<String> kategori,
      Value<String> baslik,
      Value<String> govde,
      Value<String?> detay,
      Value<String?> yol,
      Value<String> occurredAt,
      Value<String?> okunduAt,
      Value<String?> temizlendiAt,
      Value<int> rowid,
    });

class $$BildirimlerTableFilterComposer
    extends Composer<_$AppDatabase, $BildirimlerTable> {
  $$BildirimlerTableFilterComposer({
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

  ColumnFilters<String> get kategori => $composableBuilder(
    column: $table.kategori,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baslik => $composableBuilder(
    column: $table.baslik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get govde => $composableBuilder(
    column: $table.govde,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detay => $composableBuilder(
    column: $table.detay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get yol => $composableBuilder(
    column: $table.yol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get okunduAt => $composableBuilder(
    column: $table.okunduAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get temizlendiAt => $composableBuilder(
    column: $table.temizlendiAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BildirimlerTableOrderingComposer
    extends Composer<_$AppDatabase, $BildirimlerTable> {
  $$BildirimlerTableOrderingComposer({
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

  ColumnOrderings<String> get kategori => $composableBuilder(
    column: $table.kategori,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baslik => $composableBuilder(
    column: $table.baslik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get govde => $composableBuilder(
    column: $table.govde,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detay => $composableBuilder(
    column: $table.detay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get yol => $composableBuilder(
    column: $table.yol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get okunduAt => $composableBuilder(
    column: $table.okunduAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get temizlendiAt => $composableBuilder(
    column: $table.temizlendiAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BildirimlerTableAnnotationComposer
    extends Composer<_$AppDatabase, $BildirimlerTable> {
  $$BildirimlerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kategori =>
      $composableBuilder(column: $table.kategori, builder: (column) => column);

  GeneratedColumn<String> get baslik =>
      $composableBuilder(column: $table.baslik, builder: (column) => column);

  GeneratedColumn<String> get govde =>
      $composableBuilder(column: $table.govde, builder: (column) => column);

  GeneratedColumn<String> get detay =>
      $composableBuilder(column: $table.detay, builder: (column) => column);

  GeneratedColumn<String> get yol =>
      $composableBuilder(column: $table.yol, builder: (column) => column);

  GeneratedColumn<String> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get okunduAt =>
      $composableBuilder(column: $table.okunduAt, builder: (column) => column);

  GeneratedColumn<String> get temizlendiAt => $composableBuilder(
    column: $table.temizlendiAt,
    builder: (column) => column,
  );
}

class $$BildirimlerTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BildirimlerTable,
          BildirimlerData,
          $$BildirimlerTableFilterComposer,
          $$BildirimlerTableOrderingComposer,
          $$BildirimlerTableAnnotationComposer,
          $$BildirimlerTableCreateCompanionBuilder,
          $$BildirimlerTableUpdateCompanionBuilder,
          (
            BildirimlerData,
            BaseReferences<_$AppDatabase, $BildirimlerTable, BildirimlerData>,
          ),
          BildirimlerData,
          PrefetchHooks Function()
        > {
  $$BildirimlerTableTableManager(_$AppDatabase db, $BildirimlerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BildirimlerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BildirimlerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BildirimlerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kategori = const Value.absent(),
                Value<String> baslik = const Value.absent(),
                Value<String> govde = const Value.absent(),
                Value<String?> detay = const Value.absent(),
                Value<String?> yol = const Value.absent(),
                Value<String> occurredAt = const Value.absent(),
                Value<String?> okunduAt = const Value.absent(),
                Value<String?> temizlendiAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BildirimlerCompanion(
                id: id,
                kategori: kategori,
                baslik: baslik,
                govde: govde,
                detay: detay,
                yol: yol,
                occurredAt: occurredAt,
                okunduAt: okunduAt,
                temizlendiAt: temizlendiAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kategori,
                required String baslik,
                required String govde,
                Value<String?> detay = const Value.absent(),
                Value<String?> yol = const Value.absent(),
                required String occurredAt,
                Value<String?> okunduAt = const Value.absent(),
                Value<String?> temizlendiAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BildirimlerCompanion.insert(
                id: id,
                kategori: kategori,
                baslik: baslik,
                govde: govde,
                detay: detay,
                yol: yol,
                occurredAt: occurredAt,
                okunduAt: okunduAt,
                temizlendiAt: temizlendiAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BildirimlerTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BildirimlerTable,
      BildirimlerData,
      $$BildirimlerTableFilterComposer,
      $$BildirimlerTableOrderingComposer,
      $$BildirimlerTableAnnotationComposer,
      $$BildirimlerTableCreateCompanionBuilder,
      $$BildirimlerTableUpdateCompanionBuilder,
      (
        BildirimlerData,
        BaseReferences<_$AppDatabase, $BildirimlerTable, BildirimlerData>,
      ),
      BildirimlerData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$CustomerPhonesTableTableManager get customerPhones =>
      $$CustomerPhonesTableTableManager(_db, _db.customerPhones);
  $$CustomerAddressesTableTableManager get customerAddresses =>
      $$CustomerAddressesTableTableManager(_db, _db.customerAddresses);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$OrdersTableTableManager get orders =>
      $$OrdersTableTableManager(_db, _db.orders);
  $$OrderLinesTableTableManager get orderLines =>
      $$OrderLinesTableTableManager(_db, _db.orderLines);
  $$OrderEventsTableTableManager get orderEvents =>
      $$OrderEventsTableTableManager(_db, _db.orderEvents);
  $$LedgerEntriesTableTableManager get ledgerEntries =>
      $$LedgerEntriesTableTableManager(_db, _db.ledgerEntries);
  $$CashHandoversTableTableManager get cashHandovers =>
      $$CashHandoversTableTableManager(_db, _db.cashHandovers);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$TenantSettingsTableTableManager get tenantSettings =>
      $$TenantSettingsTableTableManager(_db, _db.tenantSettings);
  $$ExemptNumbersTableTableManager get exemptNumbers =>
      $$ExemptNumbersTableTableManager(_db, _db.exemptNumbers);
  $$CallLogsTableTableManager get callLogs =>
      $$CallLogsTableTableManager(_db, _db.callLogs);
  $$DayClosingsTableTableManager get dayClosings =>
      $$DayClosingsTableTableManager(_db, _db.dayClosings);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$SyncMetaTableTableManager get syncMeta =>
      $$SyncMetaTableTableManager(_db, _db.syncMeta);
  $$BildirimlerTableTableManager get bildirimler =>
      $$BildirimlerTableTableManager(_db, _db.bildirimler);
}
