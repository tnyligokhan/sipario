// SEKMELER CANLI KALIR (2026-12-10) — kabukta sekme değişince açılmış ekran ağaçtan DÜŞMEZ,
// gizlenir. Telefonda ölçüldü: 10 bin müşterili bayide her sekme dönüşü sorguları sıfırdan
// koşturuyor, Müşteriler sekmesi her seferinde saniyelerce boş kalıyordu.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipario/auth/session.dart';
import 'package:sipario/data/app_database.dart';
import 'package:sipario/repo/customer_repository.dart';
import 'package:sipario/screens/customers/customer_list_screen.dart';
import 'package:sipario/screens/shell/home_shell.dart';
import 'package:sipario/screens/orders/order_list_screen.dart';
import 'package:sipario/sync/sync_service.dart';

import '../support/kabuk_yardimcilari.dart';

/// Kabuğu kuran ve sekmeler arasında gezen fikstür.
class _KabukOrtami {
  _KabukOrtami(this.tester) : db = AppDatabase(NativeDatabase.memory());

  final WidgetTester tester;
  final AppDatabase db;

  Future<void> musteri(String ad) =>
      tester.runAsync(() => CustomerRepository(db).create(name: ad, phones: const []));

  Future<void> kur() => ekranaKoy(
        tester,
        HomeShell(db: db, session: Session(db), sync: SyncService(db), onLoggedOut: () {}),
      );

  Future<void> sekme(String etiket) async {
    await tester.tap(semantikDugme(etiket));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
  }

  /// Ağaçtaki (gizli olanlar dahil) ekran örneği.
  T? ekran<T extends Widget>() {
    final f = find.byType(T, skipOffstage: false);
    return f.evaluate().isEmpty ? null : tester.widget<T>(f);
  }

  State durum<T extends Widget>() =>
      tester.state(find.byType(T, skipOffstage: false));
}

void main() {
  testWidgets('açılmış sekmenin ekranı geri dönüşte AYNI örnektir (yeniden kurulmaz)',
      (tester) async {
    final o = _KabukOrtami(tester);
    await o.musteri('Ayşe Yılmaz');
    await o.kur();

    expect(o.ekran<CustomerListScreen>(), isNull, reason: 'hiç açılmamış sekme kurulmaz');

    await o.sekme('Müşteri');
    final ilk = o.durum<CustomerListScreen>();
    await tester.enterText(find.byType(TextField), 'Ayşe');
    await tester.pump();

    await o.sekme('Sipariş');
    expect(find.byType(CustomerListScreen), findsNothing, reason: 'gizli sekme görünmez');
    expect(o.ekran<CustomerListScreen>(), isNotNull, reason: 'ama ağaçta kalır');

    await o.sekme('Müşteri');
    expect(identical(o.durum<CustomerListScreen>(), ilk), isTrue,
        reason: 'durum korunur — sorgular sıfırdan koşmaz');
    expect(find.text('Ayşe'), findsOneWidget, reason: 'arama metni yerinde durur');
    expect(o.ekran<OrderListScreen>(), isNotNull);

    await kapat(tester);
  });
}
