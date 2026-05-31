import 'package:flutter/material.dart';
import 'package:expiro_project/theme/app_colors.dart';
import 'package:expiro_project/theme/app_strings.dart';
import 'package:expiro_project/models/items.dart';
import 'barcode_scanner_screen.dart';
import 'package:expiro_project/service/barcode_lookup_service.dart';

class AddItemSheet extends StatefulWidget {
  final void Function(String, ProductType, DateTime, int) onAdd;
  const AddItemSheet({super.key, required this.onAdd});
  @override
  State<AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<AddItemSheet> with SingleTickerProviderStateMixin {
  ProductType _selectedType = ProductType.food;
  final _nameCtrl  = TextEditingController();
  DateTime? _selectedDate;
  int _quantity = 1;
  final _formKey = GlobalKey<FormState>();
  late AnimationController _sheetCtrl;
  late Animation<double> _sheetFade;
  late Animation<Offset>  _sheetSlide;

  @override
  void initState() {
    super.initState();
    _sheetCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _sheetFade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _sheetCtrl, curve: Curves.easeOut));
    _sheetSlide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(CurvedAnimation(parent: _sheetCtrl, curve: Curves.easeOutCubic));
    _sheetCtrl.forward();
  }

  @override
  void dispose() { _nameCtrl.dispose(); _sheetCtrl.dispose(); super.dispose(); }

  Future<void> _openScanner() async {
    final result = await Navigator.push<BarcodeLookupResult>(
      context,
      MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()),
    );
    if (result != null) {
      setState(() {
        _nameCtrl.text = result.name;
        _selectedType = result.type;
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime(2000), lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: ColorScheme.fromSeed(seedColor: AppColors.purple)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _submit() {
    final s = AppStrings.of(context);
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.errSelectDate)));
      return;
    }
    widget.onAdd(_nameCtrl.text.trim(), _selectedType, _selectedDate!, _quantity);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c          = AppColors.of(context);
    final s          = AppStrings.of(context);
    final isDark     = c.isDark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final sheetBg    = isDark ? const Color(0xFF020202) : const Color(0xFFE4FCFD);
    final typeCardBg = isDark ? const Color(0xFF291A2F) : const Color(0xFFE2E1EC);

    return FadeTransition(
      opacity: _sheetFade,
      child: SlideTransition(
        position: _sheetSlide,
        child: Container(
          decoration: BoxDecoration(
            color: sheetBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: AppColors.teal.withOpacity(0.4)),
          ),
          padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 40, height: 4,
                      decoration: BoxDecoration(
                          color: isDark ? Colors.white38 : c.divider,
                          borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s.addNewItem,
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: c.textPrimary)),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(width: 30, height: 30,
                            decoration: BoxDecoration(
                                color: isDark ? Colors.white12 : c.cardAlt,
                                shape: BoxShape.circle),
                            child: Icon(Icons.close, size: 16, color: c.textSecondary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Product type grid
                  Text(s.productType,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.textPrimary)),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 4, shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.88,
                    children: ProductType.values.map((type) {
                      final selected = _selectedType == type;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedType = type),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          decoration: BoxDecoration(
                            color: selected
                                ? (isDark ? const Color(0xFF294C54) : AppColors.purple.withOpacity(0.12))
                                : typeCardBg,
                            border: Border.all(
                                color: selected
                                    ? AppColors.teal
                                    : (isDark ? AppColors.teal.withOpacity(0.3) : c.border),
                                width: selected ? 1.5 : 1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Stack(children: [
                            if (selected)
                              Positioned(top: 5, right: 5,
                                  child: Icon(Icons.check, size: 11, color: AppColors.teal)),
                            Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Icon(type.icon, size: 24,
                                  color: selected ? AppColors.teal : c.textSecondary),
                              const SizedBox(height: 5),
                              Text(s.typeLabelFromType(type), textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: selected ? AppColors.teal : c.textSecondary)),
                            ])),
                          ]),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),

                  // Item name
                  Text(s.itemName,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.textPrimary)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameCtrl,
                    style: TextStyle(color: c.textPrimary),
                    decoration: InputDecoration(
                      hintText: s.itemNameHint,
                      hintStyle: TextStyle(color: c.textHint, fontSize: 14),
                      filled: true,
                      fillColor: isDark ? const Color(0xFF2D2E2B) : c.inputBg,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.teal.withOpacity(0.4))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.teal.withOpacity(0.4))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.teal, width: 1.5)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.qr_code_scanner, color: AppColors.teal),
                        tooltip: s.scanBarcode,
                        onPressed: _openScanner,
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? s.errItemName : null,
                  ),
                  const SizedBox(height: 14),

                  // Quantity
                  Text(s.quantity,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.textPrimary)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2D2E2B) : c.inputBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.teal.withOpacity(0.4))),
                    child: Row(children: [
                      GestureDetector(
                        onTap: () { if (_quantity > 1) setState(() => _quantity--); },
                        child: Container(width: 32, height: 32,
                            decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF2E1D30) : c.card,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.teal.withOpacity(0.3))),
                            child: Icon(Icons.remove, size: 16, color: c.textPrimary)),
                      ),
                      Expanded(child: Center(child: Text('$_quantity',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.textPrimary)))),
                      GestureDetector(
                        onTap: () => setState(() => _quantity++),
                        child: Container(width: 32, height: 32,
                            decoration: BoxDecoration(
                                color: const Color(0xFF2E1D30), borderRadius: BorderRadius.circular(8)),
                            child: const Icon(Icons.add, size: 16, color: Colors.white)),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 14),

                  // Expiry date
                  Text(s.expirationDate,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.textPrimary)),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2D2E2B) : c.inputBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.teal.withOpacity(0.4))),
                      child: Row(children: [
                        Expanded(child: Text(
                          _selectedDate == null ? s.dateHint
                              : '${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.year}',
                          style: TextStyle(
                              fontSize: 14,
                              color: _selectedDate == null ? c.textHint : c.textPrimary),
                        )),
                        Icon(Icons.calendar_today_outlined, color: c.textSecondary, size: 18),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Submit
                  SizedBox(
                    width: double.infinity, height: 52,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0),
                      child: Ink(
                        decoration: BoxDecoration(
                            gradient: const LinearGradient(
                                colors: [Color(0xFF2D0B6B), Color(0xFF8B2FC9)],
                                begin: Alignment.centerLeft, end: Alignment.centerRight),
                            borderRadius: BorderRadius.circular(14)),
                        child: Container(alignment: Alignment.center,
                            child: Text(s.addItem,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600))),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
