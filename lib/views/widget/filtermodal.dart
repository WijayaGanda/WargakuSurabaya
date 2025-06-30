import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '/provider/event_provider.dart';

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
    final provider = Provider.of<EventProvider>(context);

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.filter_alt_rounded),
                const SizedBox(width: 8),
                const Text(
                  "Filter Agenda",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Kategori : ",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                FilterChip(
                  label: const Text("Semua"),
                  selected: tempKategoriId.isEmpty,
                  onSelected: (_) => setState(() => tempKategoriId = ''),
                ),
                ...provider.kategories.map(
                  (k) => FilterChip(
                    label: Text(k.nama),
                    selected: tempKategoriId == k.id,
                    onSelected: (_) => setState(() => tempKategoriId = k.id),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Bulan : ",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: tempBulan,
                    decoration: const InputDecoration(
                      labelText: "Bulan",
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<int>(
                        value: null,
                        child: Text("Semua"),
                      ),
                      ...List.generate(12, (index) {
                        final month = index + 1;
                        final name = DateFormat.MMMM(
                          'id',
                        ).format(DateTime(0, month));
                        return DropdownMenuItem(
                          value: month,
                          child: Text(name),
                        );
                      }),
                    ],
                    onChanged: (value) => setState(() => tempBulan = value),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    enabled: false,
                    initialValue: widget.selectedYear.toString(),
                    decoration: const InputDecoration(
                      labelText: "Tahun",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Urutkan : ",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: [
                ChoiceChip(
                  label: const Text("Terbaru"),
                  selected: tempSort == "Terbaru",
                  onSelected: (_) => setState(() => tempSort = "Terbaru"),
                ),
                ChoiceChip(
                  label: const Text("Terlama"),
                  selected: tempSort == "Terlama",
                  onSelected: (_) => setState(() => tempSort = "Terlama"),
                ),
                ChoiceChip(
                  label: const Text("A-Z"),
                  selected: tempSort == "A-Z",
                  onSelected: (_) => setState(() => tempSort = "A-Z"),
                ),
                ChoiceChip(
                  label: const Text("Z-A"),
                  selected: tempSort == "Z-A",
                  onSelected: (_) => setState(() => tempSort = "Z-A"),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        () => setState(() {
                          tempKategoriId = '';
                          tempBulan = null;
                          tempSort = 'Terbaru';
                        }),
                    icon: const Icon(Icons.refresh),
                    label: const Text("Reset"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      widget.onApply(tempKategoriId, tempBulan, tempSort);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xffb31536),
                    ),
                    icon: const Icon(Icons.check, color: Colors.white),
                    label: const Text(
                      "Terapkan",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
