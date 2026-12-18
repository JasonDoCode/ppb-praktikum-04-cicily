import 'package:material_ui/material_ui.dart';

class InstallmentApplicationPage extends StatefulWidget {
  const InstallmentApplicationPage({super.key});

  @override
  State<InstallmentApplicationPage> createState() =>
      _InstallmentApplicationPageState();
}

class _InstallmentApplicationPageState
    extends State<InstallmentApplicationPage> {
  final _formKey = GlobalKey<FormState>();

  final _nik = TextEditingController();
  final _wa = TextEditingController();
  final _harga = TextEditingController();
  final _dp = TextEditingController();

  final _fokusNik = FocusNode();
  final _fokusWa = FocusNode();
  final _fokusHarga = FocusNode();
  final _fokusDp = FocusNode();

  static const _hargaMinimal = 1000000;
  int _tenor = 6;

  @override
  void dispose() {
    _nik.dispose();
    _wa.dispose();
    _harga.dispose();
    _dp.dispose();
    _fokusNik.dispose();
    _fokusWa.dispose();
    _fokusHarga.dispose();
    _fokusDp.dispose();
    super.dispose();
  }

  String? _validasiNik(String? teks) {
    if (teks == null || teks.isEmpty) return 'NIK wajib diisi';
    if (!RegExp(r'^[0-9]{16}$').hasMatch(teks)) {
      return 'NIK harus terdiri dari 16 digit';
    }
    return null;
  }

  String? _validasiWa(String? teks) {
    if (teks == null || teks.isEmpty) return 'Nomor WhatsApp wajib diisi';
    if (!RegExp(r'^(\+62|0)8[1-9][0-9]{7,10}$').hasMatch(teks)) {
      return 'Gunakan format 081234567890 atau +6281234567890';
    }
    return null;
  }

  int? _nominal(String teks) {
    if (!RegExp(r'^[0-9]+$').hasMatch(teks)) return null;
    return int.tryParse(teks);
  }

  String? _validasiHarga(String? teks) {
    if (teks == null || teks.isEmpty) return 'Harga barang wajib diisi';
    final harga = _nominal(teks);
    if (harga == null) return 'Masukkan angka tanpa pemisah';
    if (harga < _hargaMinimal) return 'Harga barang minimal Rp1.000.000';
    return null;
  }

  // DP minimal 20% dibulatkan ke atas sampai rupiah penuh.
  int _dpMinimal(int harga) => (harga - 1) ~/ 5 + 1;

  String? _validasiDp(String? teks) {
    if (teks == null || teks.isEmpty) return 'Uang muka wajib diisi';
    final dp = _nominal(teks);
    if (dp == null) return 'Masukkan angka tanpa pemisah';

    final harga = _nominal(_harga.text);
    if (harga == null || harga < _hargaMinimal) return null;
    return _cekBatasDp(harga, dp);
  }

  String? _cekBatasDp(int harga, int dp) {
    final minimal = _dpMinimal(harga);
    if (dp < minimal) return 'DP minimal ${_rupiah(minimal)}';
    if (dp >= harga) return 'DP harus lebih kecil dari harga barang';
    return null;
  }

  void _ajukan() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      if (_validasiNik(_nik.text) != null) {
        _fokusNik.requestFocus();
      } else if (_validasiWa(_wa.text) != null) {
        _fokusWa.requestFocus();
      } else if (_validasiHarga(_harga.text) != null) {
        _fokusHarga.requestFocus();
      } else {
        _fokusDp.requestFocus();
      }
      return;
    }

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Simulasi pengajuan berhasil'),
        scrollable: true,
        content: _ringkasan(),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  String _rupiah(num? nilai) {
    if (nilai == null) return '—';
    final angka = nilai.round().toString();
    final hasil = angka.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (match) => '${match[1]}.',
    );
    return 'Rp$hasil';
  }

  Widget _baris(String label, String nilai, {TextStyle? style}) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        Text(label),
        Text(nilai, style: style),
      ],
    );
  }

  Widget _ringkasan() {
    int? pokok;
    double? bunga;
    double? cicilan;

    final harga = _nominal(_harga.text);
    final dp = _nominal(_dp.text);
    if (harga != null &&
        harga >= _hargaMinimal &&
        dp != null &&
        _cekBatasDp(harga, dp) == null) {
      pokok = harga - dp;
      bunga = pokok * 0.015 * _tenor;
      cicilan = (pokok + bunga) / _tenor;
    }

    final tema = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        _baris('Pokok pinjaman', _rupiah(pokok)),
        _baris('Total bunga', _rupiah(bunga)),
        _baris('Tenor', '$_tenor bulan'),
        const Divider(height: 8),
        _baris(
          'Cicilan per bulan',
          _rupiah(cicilan),
          style: tema.textTheme.titleLarge?.copyWith(
            color: tema.colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Pengajuan Cicilan')),
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Form(key: _formKey, child: _isiForm()),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _isiForm() {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final harga = _nominal(_harga.text);
    final petunjukDp = harga != null && harga >= _hargaMinimal
        ? 'Minimal 20% dari harga barang (${_rupiah(_dpMinimal(harga))})'
        : 'Minimal 20% dari harga barang';

    const validasi = AutovalidateMode.onUserInteraction;
    const jarakKeyboard = EdgeInsets.fromLTRB(16, 36, 16, 112);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(
          'Isi formulir untuk menghitung cicilan barang elektronik.',
          style: TextStyle(color: warna.onSurfaceVariant),
        ),
        Text('Data Pemohon', style: tema.textTheme.titleMedium),
        TextFormField(
          controller: _nik,
          focusNode: _fokusNik,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => _fokusWa.requestFocus(),
          scrollPadding: jarakKeyboard,
          autovalidateMode: validasi,
          validator: _validasiNik,
          decoration: const InputDecoration(
            labelText: 'NIK',
            hintText: '16 digit NIK',
          ),
        ),
        TextFormField(
          controller: _wa,
          focusNode: _fokusWa,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => _fokusHarga.requestFocus(),
          scrollPadding: jarakKeyboard,
          autovalidateMode: validasi,
          validator: _validasiWa,
          decoration: const InputDecoration(
            labelText: 'Nomor WhatsApp',
            hintText: 'Contoh 081234567890',
          ),
        ),
        Text('Informasi Cicilan', style: tema.textTheme.titleMedium),
        TextFormField(
          controller: _harga,
          focusNode: _fokusHarga,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => _fokusDp.requestFocus(),
          scrollPadding: jarakKeyboard,
          autovalidateMode: validasi,
          validator: _validasiHarga,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Harga Barang',
            prefixText: 'Rp ',
            helperText: 'Minimal Rp1.000.000. Ketik tanpa titik.',
          ),
        ),
        TextFormField(
          controller: _dp,
          focusNode: _fokusDp,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _fokusDp.unfocus(),
          scrollPadding: jarakKeyboard,
          autovalidateMode: validasi,
          validator: _validasiDp,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'Uang Muka (DP)',
            prefixText: 'Rp ',
            helperText: petunjukDp,
          ),
        ),
        Text('Tenor Cicilan', style: tema.textTheme.titleSmall),
        Wrap(
          spacing: 8,
          children: [
            for (final bulan in [3, 6, 12])
              ChoiceChip(
                label: Text('$bulan bulan'),
                selected: bulan == _tenor,
                selectedColor: warna.primaryContainer,
                onSelected: (_) {
                  FocusScope.of(context).unfocus();
                  setState(() => _tenor = bulan);
                },
              ),
          ],
        ),
        Text('Bunga flat 1,5% per bulan', style: tema.textTheme.bodySmall),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: warna.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text('Ringkasan Cicilan', style: tema.textTheme.titleMedium),
              _ringkasan(),
            ],
          ),
        ),
        FilledButton(
          onPressed: _ajukan,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Ajukan Cicilan'),
        ),
      ],
    );
  }
}
