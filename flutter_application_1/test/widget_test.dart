import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/screens/admin_dashboard_screen.dart';
import 'package:flutter_application_1/widgets/product_card.dart';

void main() {
  testWidgets('Role admin dapat membuka dashboard admin', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HijriahGoldHouseApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profil saya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk sebagai admin'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profil saya'));
    await tester.pumpAndSettle();
    expect(find.text('Admin Hijriah'), findsOneWidget);
    await tester.tap(find.text('Dashboard admin'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard admin'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));
    await tester.tap(find.text('Produk'));
    await tester.pumpAndSettle();
    expect(find.text('Stok: 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Tambah stok Cincin Aurora'));
    await tester.pumpAndSettle();
    expect(find.text('Stok: 3'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Daftar pesanan'), findsOneWidget);
    expect(find.text('Belum ada pesanan masuk.'), findsOneWidget);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Pesanan terbaru'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('Pesanan terbaru'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Belum ada pesanan masuk.'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum ada pesanan masuk.'), findsOneWidget);
  });

  testWidgets('Beranda menampilkan toko, harga emas, dan navigasi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HijriahGoldHouseApp());
    await tester.pump();

    expect(find.text('HIJRIAH'), findsOneWidget);
    expect(find.text('GOLD HOUSE'), findsOneWidget);
    expect(find.text('Rp1.285.000 / gram'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Contact'), findsOneWidget);
  });

  testWidgets('Beli produk membuka checkout dengan validasi data', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HijriahGoldHouseApp());
    await tester.pump();

    final homeScroll = find.descendant(
      of: find.byType(CustomScrollView).first,
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Cincin Aurora'),
      300,
      scrollable: homeScroll.first,
    );

    final productCard = find.ancestor(
      of: find.text('Cincin Aurora'),
      matching: find.byType(ProductCard),
    );
    final buyButton = find.descendant(
      of: productCard,
      matching: find.text('Beli'),
    );
    await tester.ensureVisible(buyButton);
    await tester.pumpAndSettle();
    await tester.tap(buyButton);
    await tester.pumpAndSettle();

    expect(find.text('Checkout'), findsOneWidget);
    await tester.ensureVisible(find.text('Konfirmasi pesanan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Konfirmasi pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Nama lengkap wajib diisi'), findsOneWidget);
  });

  testWidgets('Pesanan terkonfirmasi tampil di halaman Pesanan saya', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HijriahGoldHouseApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profil saya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pesanan saya'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada pesanan'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    final homeScroll = find.descendant(
      of: find.byType(CustomScrollView).first,
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Cincin Aurora'),
      300,
      scrollable: homeScroll.first,
    );

    final productCard = find.ancestor(
      of: find.text('Cincin Aurora'),
      matching: find.byType(ProductCard),
    );
    final buyButton = find.descendant(
      of: productCard,
      matching: find.text('Beli'),
    );
    await tester.ensureVisible(buyButton);
    await tester.pumpAndSettle();
    await tester.tap(buyButton);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Pelanggan');
    await tester.enterText(find.byType(TextFormField).at(1), '08123456789');
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'Jl. Contoh No. 1',
    );
    await tester.ensureVisible(find.text('Konfirmasi pesanan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Konfirmasi pesanan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();

    expect(find.text('Pesanan Anda telah dicatat'), findsOneWidget);
    expect(find.text('Transfer bank'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Lihat riwayat pemesanan'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Lihat riwayat pemesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Pesanan #001'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kembali ke toko'));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, 1000),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profil saya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pesanan saya'));
    await tester.pumpAndSettle();
    expect(find.text('Pesanan #001'), findsOneWidget);
    expect(find.text('Cincin Aurora × 1'), findsOneWidget);
    expect(find.text('Sudah diproses'), findsOneWidget);
    expect(find.textContaining('Transfer bank'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk sebagai admin'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profil saya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dashboard admin'));
    await tester.pumpAndSettle();
    final dashboardScroll = find.descendant(
      of: find.byType(AdminDashboardScreen),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Pembayaran:'),
      300,
      scrollable: dashboardScroll.first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Pembayaran:'), findsOneWidget);
    expect(find.text('Transfer bank'), findsOneWidget);
    await tester.ensureVisible(find.text('Produk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Produk'));
    await tester.pumpAndSettle();
    expect(find.text('Stok: 1'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
  });
}
