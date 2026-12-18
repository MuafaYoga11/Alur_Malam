import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:uts/model/film.dart';
import 'package:uts/pages/home_page.dart';
import 'package:uts/pages/login_page.dart';
import 'package:uts/pages/settings_page.dart';
import 'package:uts/service/profile_store.dart';

const film = Film(
  id: 1,
  title: 'Serial Contoh',
  genre: 'Drama',
  premiered: '2020-01-01',
  countryCode: 'US',
  countryName: 'United States',
  rating: 8.5,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('alur_malam/profile'),
          (call) async => null,
        );
  });
  Future<void> screen(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Inter'),
        home: page,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Login memvalidasi isian dan menerima submit keyboard', (
    tester,
  ) async {
    final profile = ProfileStore();
    await screen(tester, LoginPage(profile: profile));
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Username wajib diisi'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'ADMIN');
    await tester.enterText(find.byType(TextFormField).at(1), 'contoh');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(profile.loggedIn, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Katalog membuka detail dan mengubah pilihan', (tester) async {
    final profile = ProfileStore();
    await screen(
      tester,
      HomePage(profile: profile, loadShows: () async => [film]),
    );
    expect(find.text('WELCOME ADMIN'), findsOneWidget);
    await tester.tap(find.byTooltip('Pilih serial'));
    await tester.pumpAndSettle();
    expect(profile.selected, contains(1));
    await tester.tap(find.text('Serial Contoh'));
    await tester.pumpAndSettle();
    expect(find.text('Premier : 2020-01-01'), findsOneWidget);
    expect(find.text('8.5'), findsOneWidget);
    expect(find.text('COUNTRY'), findsOneWidget);
    await tester.tap(find.byTooltip('Batalkan pilihan'));
    await tester.pumpAndSettle();
    expect(profile.selected, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Panel katalog dapat diperluas', (tester) async {
    await screen(
      tester,
      HomePage(
        profile: ProfileStore(),
        loadShows: () async => List.generate(
          5,
          (id) => Film(id: id, title: 'Serial $id', genre: 'Drama'),
        ),
      ),
    );
    final initial = tester.getTopLeft(find.text('SERIAL TV')).dy;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('SERIAL TV')).dy, lessThan(initial));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pengaturan dapat dibuka dari ikon di atas panel', (
    tester,
  ) async {
    final profile = ProfileStore();
    await screen(
      tester,
      HomePage(profile: profile, loadShows: () async => [film]),
    );
    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    expect(find.text('Photo Profil'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Yoga');
    await tester.tap(find.byTooltip('Simpan nama'));
    await tester.pumpAndSettle();
    expect(profile.name, 'Yoga');
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('WELCOME YOGA'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Error API dapat dicoba ulang', (tester) async {
    var calls = 0;
    await screen(
      tester,
      HomePage(
        profile: ProfileStore(),
        loadShows: () async {
          if (calls++ == 0) throw Exception('offline');
          return [film];
        },
      ),
    );
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Serial Contoh'), findsOneWidget);
  });

  testWidgets('Logout mengakhiri sesi', (tester) async {
    final profile = ProfileStore();
    await profile.login('ADMIN');
    await screen(tester, SettingsPage(profile: profile));
    await tester.ensureVisible(find.text('Logout'));
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(profile.loggedIn, isFalse);
  });
}
