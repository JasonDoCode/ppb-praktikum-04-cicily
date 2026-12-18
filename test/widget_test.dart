import 'package:cicily/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder field(int index) => find.byType(TextFormField).at(index);

Future<void> fill(WidgetTester tester, int index, String text) async {
  await tester.enterText(field(index), text);
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

bool focused(WidgetTester tester, int index) => tester
    .widget<EditableText>(find.byType(EditableText).at(index))
    .focusNode
    .hasFocus;

void main() {
  testWidgets('Form awal bersih, pengajuan kosong mengarah ke NIK', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    expect(find.textContaining('wajib diisi'), findsNothing);
    expect(find.text('—'), findsNWidgets(3));
    await tapVisible(tester, find.text('Ajukan Cicilan'));
    expect(find.textContaining('wajib diisi'), findsNWidgets(4));
    expect(focused(tester, 0), isTrue);
    expect(field(0).hitTestable(), findsOneWidget);

    await fill(tester, 0, '0123456789012345');
    await tapVisible(tester, find.text('Ajukan Cicilan'));
    expect(focused(tester, 1), isTrue);
  });

  testWidgets('Validasi langsung NIK dan WhatsApp', (tester) async {
    await tester.pumpWidget(const MyApp());
    final nikError = find.text('NIK harus terdiri dari 16 digit');
    await fill(tester, 0, '012345678901234');
    expect(nikError, findsOneWidget);
    expect(find.textContaining('wajib diisi'), findsNothing);
    await fill(tester, 0, '0123456789012345');
    expect(nikError, findsNothing);
    await fill(tester, 0, '012345678901234');
    expect(nikError, findsOneWidget);
    await fill(tester, 0, '012345678901234a');
    expect(nikError, findsOneWidget);

    final phoneError = find.textContaining('Gunakan format');
    await fill(tester, 1, '080123456789');
    expect(phoneError, findsOneWidget);
    for (final phone in ['081234567890', '+6281234567890']) {
      await fill(tester, 1, phone);
      expect(phoneError, findsNothing);
    }
  });

  testWidgets('Harga minimum dan batas DP hingga satu rupiah', (tester) async {
    await tester.pumpWidget(const MyApp());
    await fill(tester, 2, '999999');
    expect(find.text('Harga barang minimal Rp1.000.000'), findsOneWidget);
    await fill(tester, 2, '1000000');
    expect(find.text('Harga barang minimal Rp1.000.000'), findsNothing);
    expect(find.textContaining('wajib diisi'), findsNothing);
    await fill(tester, 3, '199999');
    expect(find.text('DP minimal Rp200.000'), findsOneWidget);
    await fill(tester, 3, '200000');
    expect(find.text('Rp800.000'), findsOneWidget);
    await fill(tester, 3, '999999');
    expect(find.text('Rp1'), findsOneWidget);
    await fill(tester, 3, '1000000');
    expect(find.text('DP harus lebih kecil dari harga barang'), findsOneWidget);
    await fill(tester, 2, '1000001');
    await fill(tester, 3, '200000');
    expect(find.text('DP minimal Rp200.001'), findsOneWidget);
    await fill(tester, 3, '200001');
    expect(find.text('Rp800.000'), findsOneWidget);
  });

  testWidgets('Ringkasan mengikuti tenor, perubahan harga dan nominal kosong', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await fill(tester, 2, '5000000');
    await fill(tester, 3, '1000000');
    expect(find.text('Rp4.000.000'), findsOneWidget);
    expect(find.text('Rp360.000'), findsOneWidget);
    expect(find.text('Rp726.667'), findsOneWidget);
    await tapVisible(tester, find.widgetWithText(ChoiceChip, '3 bulan'));
    expect(find.text('Rp1.393.333'), findsOneWidget);
    await tapVisible(tester, find.widgetWithText(ChoiceChip, '12 bulan'));
    expect(find.text('Rp393.333'), findsOneWidget);

    await fill(tester, 2, '6000000');
    expect(find.text('DP minimal Rp1.200.000'), findsOneWidget);
    expect(find.text('Rp393.333'), findsNothing);
    expect(find.text('—'), findsNWidgets(3));
    await fill(tester, 2, '5000000');
    expect(find.text('Rp393.333'), findsOneWidget);
    for (final index in [2, 3]) {
      await fill(tester, index, '');
      expect(find.text('—'), findsNWidgets(3));
      await fill(tester, index, index == 2 ? '5000000' : '1000000');
      expect(find.text('Rp393.333'), findsOneWidget);
    }
  });

  testWidgets('Next, Done, ketuk di luar kolom, dan dialog simulasi', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tapVisible(tester, field(0));
    await tapVisible(tester, find.text('Data Pemohon'));
    expect(tester.testTextInput.isVisible, isFalse);
    final values = ['0123456789012345', '+6281234567890', '5000000', '1000000'];
    for (var i = 0; i < values.length; i++) {
      await fill(tester, i, values[i]);
      if (i < 3) {
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pumpAndSettle();
        expect(focused(tester, i + 1), isTrue);
      }
    }
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    await tapVisible(tester, find.text('Ajukan Cicilan'));
    expect(find.text('Simulasi pengajuan berhasil'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Rp726.667'),
      ),
      findsOneWidget,
    );
    await tapVisible(tester, find.text('Tutup'));
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Layar sempit, teks besar dan keyboard tetap bisa digulir', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const MyApp());
    await fill(tester, 2, '5000000');
    await fill(tester, 3, '1000000');
    expect(tester.takeException(), isNull);
    await tapVisible(tester, find.text('Ajukan Cicilan'));
    expect(find.text('NIK wajib diisi'), findsOneWidget);
    expect(field(0).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
