import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/transaction_controller.dart';
import '../models/transaction_model.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import 'widgets/custom_text.dart';

class TransactionFormView extends StatefulWidget {
  const TransactionFormView({super.key});

  @override
  State<TransactionFormView> createState() => _TransactionFormViewState();
}

class _TransactionFormViewState extends State<TransactionFormView> {
  final _formKey = GlobalKey<FormState>();
  final _txController = Get.find<TransactionController>();

  final _titleC = TextEditingController();
  final _amountC = TextEditingController();
  final _noteC = TextEditingController();

  TransactionModel? _editingTx;
  String _type = 'expense';
  String _category = AppFormatters.expenseCategories.first;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (Get.arguments is TransactionModel) {
      _editingTx = Get.arguments as TransactionModel;
      _titleC.text = _editingTx!.title;
      _amountC.text = _editingTx!.amount.toInt().toString();
      _noteC.text = _editingTx!.note;
      _type = _editingTx!.type;
      _category = _editingTx!.category;
      _selectedDate = _editingTx!.date;
    }
  }

  @override
  void dispose() {
    _titleC.dispose();
    _amountC.dispose();
    _noteC.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final tx = TransactionModel(
      id: _editingTx?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      userId: uid,
      title: _titleC.text.trim(),
      amount: double.parse(_amountC.text.trim()),
      type: _type,
      category: _category,
      date: _selectedDate,
      note: _noteC.text.trim(),
    );

    _txController.saveTransaction(tx);
  }

  void _confirmDelete() {
    final tx = _editingTx;
    if (tx == null) return;

    Get.defaultDialog(
      title: 'Hapus Catatan?',
      titleStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      middleText: 'Yakin ingin menghapus "${tx.title}"?',
      textConfirm: 'Hapus',
      textCancel: 'Batal',
      confirmTextColor: Colors.white,
      buttonColor: AppTheme.expense,
      cancelTextColor: Colors.grey.shade700,
      onConfirm: () {
        final txId = tx.id;
        Get.back(); // Tutup dialog konfirmasi
        Get.back(); // Tutup halaman edit
        _txController.deleteTransaction(txId);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = _type == 'expense'
        ? AppFormatters.expenseCategories
        : AppFormatters.incomeCategories;

    if (!categories.contains(_category)) {
      _category = categories.first;
    }

    return Scaffold(
      appBar: AppBar(
        title: CustomText(
          _editingTx == null ? 'Catat Transaksi' : 'Edit Transaksi',
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        actions: [
          if (_editingTx != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Hapus Catatan',
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'expense',
                  label: CustomText('Pengeluaran', fontWeight: FontWeight.w500),
                  icon: Icon(Icons.shopping_cart),
                ),
                ButtonSegment(
                  value: 'income',
                  label: CustomText('Pemasukan', fontWeight: FontWeight.w500),
                  icon: Icon(Icons.wallet),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (val) => setState(() {
                _type = val.first;
                _category = (_type == 'expense'
                        ? AppFormatters.expenseCategories
                        : AppFormatters.incomeCategories)
                    .first;
              }),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleC,
              decoration: const InputDecoration(
                labelText: 'Nama Transaksi (misal: Belanja Sayur)',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Minimal 3 karakter'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nominal (Rp)',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final numVal = double.tryParse(v ?? '');
                if (numVal == null || numVal <= 0) {
                  return 'Masukkan nominal lebih dari 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: categories
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Row(
                        children: [
                          Icon(
                            AppFormatters.categoryIcon(c),
                            size: 20,
                            color: AppFormatters.categoryColor(c),
                          ),
                          const SizedBox(width: 10),
                          CustomText(c),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const CustomText('Tanggal Transaksi'),
              subtitle: CustomText(AppFormatters.tanggal(_selectedDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2023),
                  lastDate: DateTime(2030),
                );
                if (picked != null) setState(() => _selectedDate = picked);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteC,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan Tambahan (Opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.save),
              label: CustomText(
                _editingTx == null ? 'Simpan Catatan' : 'Perbarui Catatan',
                fontWeight: FontWeight.w600,
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}