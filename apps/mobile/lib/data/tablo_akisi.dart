// TABLO AKIŞI — birden çok tabloya bağlı, Dart'ta hesaplanan ekran verisini akışa çevirir.
//
// `watchBugunOzeti` içinde elle kurulan kalıbın sınıf hâli (dilim 8, kurye sayfaları): ilgili
// tablolardan biri değişince veri yeniden hesaplanır. Hesap sürerken gelen değişiklikler TEK
// tura katlanır; art arda on yazım on hesap başlatmaz, son durumu bir kez daha okur.
//
// Akış tek abonelidir ve ekranda bir kez kurulur (CLAUDE.md hız kuralı 6): `build` içinde yeni
// bir [TabloAkisi] yaratmak, her karede sorguları baştan koşturur.

import 'dart:async';

import 'package:drift/drift.dart';

import 'app_database.dart';

class TabloAkisi<T> {
  TabloAkisi(this._db, this._tablolar, this._hesapla);

  final AppDatabase _db;
  final List<ResultSetImplementation<dynamic, dynamic>> _tablolar;
  final Future<T> Function() _hesapla;

  late final StreamController<T> _kanal =
      StreamController<T>(onListen: _basla, onCancel: _bitir);
  StreamSubscription<Set<TableUpdate>>? _abone;
  bool _hesaplaniyor = false;
  bool _tekrar = false;

  Stream<T> get akis => _kanal.stream;

  void _basla() {
    unawaited(_tur());
    _abone = _db
        .tableUpdates(TableUpdateQuery.onAllTables(_tablolar))
        .listen((_) => unawaited(_tur()));
  }

  Future<void> _bitir() async {
    await _abone?.cancel();
    _abone = null;
  }

  Future<void> _tur() async {
    if (_hesaplaniyor) {
      _tekrar = true;
      return;
    }
    _hesaplaniyor = true;
    try {
      do {
        _tekrar = false;
        final deger = await _hesapla();
        if (!_kanal.isClosed) _kanal.add(deger);
      } while (_tekrar);
    } catch (e, s) {
      if (!_kanal.isClosed) _kanal.addError(e, s);
    } finally {
      _hesaplaniyor = false;
    }
  }
}
