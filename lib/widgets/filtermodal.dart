import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '/providers/agenda_provider.dart';
import '../utils/app_theme.dart';

class FilterModal extends StatefulWidget {
  final String selectedCategoryId;
  final int? selectedMonth;
  final int selectedYear;
  final String sortOption;
  final Function(String, int?, String) onApply;

  const FilterModal({
    super.key,
    required this.selectedCategoryId,
    required this.selectedMonth,
    required this.selectedYear,
    required this.sortOption,
    required this.onApply,
  });

  @override
  State<FilterModal> createState() => _FilterModalState();
}

class _FilterModalState extends State<FilterModal> {
  late String tempKategoriId;
  int? tempBulan;
  late String tempSort;

  @override
  void initState() {
    super.initState();
    tempKategoriId = widget.selectedCategoryId;
    tempBulan = widget.selectedMonth;
    tempSort = widget.sortOption;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AgendaProvider>(context);

    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.filter_alt_rounded, color: Colors.white),
                  const SizedBox(width: 8),
                  const Text(
                    "Filter Agenda",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Kategori
                    _buildSectionTitle("Kategori"),
                    _buildCategoryChips(provider),
                    const SizedBox(height: 16),

                    // Bulan dan Tahun
                    _buildSectionTitle("Periode"),
                    Row(
                      children: [
                        Expanded(
                          child: _buildMonthDropdown(),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildYearField(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Urutan
                    _buildSectionTitle("Urutan"),
                    _buildSortChips(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // Action Buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    offset: Offset(0, -2),
                    blurRadius: 10,
                    color: Colors.black12,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _resetFilter,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: AppTheme.primaryRed),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Reset',
                        style: TextStyle(
                          color: AppTheme.primaryRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _applyFilter,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: AppTheme.primaryRed,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Terapkan Filter',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
          color: AppTheme.darkGrey,
        ),
      ),
    );
  }

  Widget _buildCategoryChips(AgendaProvider provider) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilterChip(
          label: const Text("Semua"),
          selected: tempKategoriId.isEmpty,
          onSelected: (_) => setState(() => tempKategoriId = ''),
          selectedColor: AppTheme.primaryRed.withValues(alpha: 0.2),
          checkmarkColor: AppTheme.primaryRed,
        ),
        ...provider.kategories.map(
          (k) => FilterChip(
            label: Text(k.nama),
            selected: tempKategoriId == k.id,
            onSelected: (_) => setState(() => tempKategoriId = k.id),
            selectedColor: AppTheme.primaryRed.withValues(alpha: 0.2),
            checkmarkColor: AppTheme.primaryRed,
          ),
        ),
      ],
    );
  }

  Widget _buildMonthDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightGrey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonFormField<int>(
        value: tempBulan,
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: InputBorder.none,
        ),
        items: [
          const DropdownMenuItem<int>(
            value: null,
            child: Text("Semua Bulan"),
          ),
          ...List.generate(12, (index) {
            final month = index + 1;
            final name = DateFormat.MMMM('id').format(DateTime(0, month));
            return DropdownMenuItem(
              value: month,
              child: Text(name),
            );
          }),
        ],
        onChanged: (value) => setState(() => tempBulan = value),
        isExpanded: true,
      ),
    );
  }

  Widget _buildYearField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_today, color: AppTheme.grey, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.selectedYear.toString(),
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.darkGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortChips() {
    final sortOptions = [
      {'value': 'Terbaru', 'label': 'Terbaru'},
      {'value': 'Terlama', 'label': 'Terlama'},
      {'value': 'A-Z', 'label': 'A-Z'},
      {'value': 'Z-A', 'label': 'Z-A'},
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: sortOptions.map((option) {
        return ChoiceChip(
          label: Text(option['label']!),
          selected: tempSort == option['value'],
          onSelected: (_) => setState(() => tempSort = option['value']!),
          selectedColor: AppTheme.primaryRed.withValues(alpha: 0.2),
          labelStyle: TextStyle(
            color: tempSort == option['value']
                ? AppTheme.primaryRed
                : AppTheme.darkGrey,
            fontWeight: tempSort == option['value']
                ? FontWeight.w600
                : FontWeight.normal,
          ),
        );
      }).toList(),
    );
  }

  void _resetFilter() {
    setState(() {
      tempKategoriId = '';
      tempBulan = null;
      tempSort = 'Terbaru';
    });
    // Langsung terapkan reset dan tutup modal
    widget.onApply(tempKategoriId, tempBulan, tempSort);
    Navigator.pop(context);
  }

  void _applyFilter() {
    widget.onApply(tempKategoriId, tempBulan, tempSort);
    Navigator.pop(context);
  }
}
