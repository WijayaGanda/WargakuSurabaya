import 'package:flutter/material.dart';
import 'package:wargaku/views/pages/webview.dart';
import 'package:wargaku/views/widget/appbar.dart';
import 'package:provider/provider.dart';
import '/provider/event_provider.dart';
import 'package:intl/intl.dart';

class EventPage extends StatefulWidget {
  const EventPage({super.key});

  @override
  State<EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> {
  String selectedCategoryId = '';
  Map<int, bool> expandedStates = {};
  String sortOption = 'Terbaru';
  String searchQuery = '';
  int selectedYear = DateTime.now().year < 2025 ? 2025 : DateTime.now().year;
  int? selectedMonth;
  final GlobalKey _sortKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<EventProvider>(context, listen: false);
      provider.fetchEvents();
      provider.fetchKategories();
    });
  }

  String formatDate(String rawDate) {
    try {
      final date = DateTime.parse(rawDate);
      return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(date);
    } catch (e) {
      return "-";
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EventProvider>(context);
    const int maxLength = 100;

    final filtered =
        provider.events.where((e) {
          final startDate = DateTime.tryParse(e.startDate);
          if (startDate == null) return false;

          final matchYear = startDate.year == selectedYear;
          final matchMonth =
              selectedMonth == null || startDate.month == selectedMonth;
          final matchCategory =
              selectedCategoryId.isEmpty || e.kategoriId == selectedCategoryId;
          final matchSearch =
              searchQuery.isEmpty || e.nama.toLowerCase().contains(searchQuery);

          return matchYear && matchMonth && matchCategory && matchSearch;
        }).toList();
    filtered.sort((a, b) {
      switch (sortOption) {
        case 'Terbaru':
          return b.startDate.compareTo(a.startDate);
        case 'Terlama':
          return a.startDate.compareTo(b.startDate);
        case 'A-Z':
          return a.nama.toLowerCase().compareTo(b.nama.toLowerCase());
        case 'Z-A':
          return b.nama.toLowerCase().compareTo(a.nama.toLowerCase());
        default:
          return 0;
      }
    });

    return Scaffold(
      appBar: CustomAppBar(
        false,
        "Agenda Kota",
        const Color(0xffb31536),
        const Color.fromARGB(255, 255, 104, 154),
      ),
      body:
          provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        TextField(
                          decoration: InputDecoration(
                            hintText: "Search",
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              searchQuery = value.toLowerCase();
                            });
                          },
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              FilterChip(
                                label: const Text("Semua"),
                                selected: selectedCategoryId.isEmpty,
                                onSelected: (_) {
                                  setState(() => selectedCategoryId = '');
                                },
                              ),
                              ...provider.kategories.map(
                                (k) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: FilterChip(
                                    label: Text(k.nama),
                                    selected: selectedCategoryId == k.id,
                                    onSelected: (_) {
                                      setState(() => selectedCategoryId = k.id);
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        // Icon filter popup
                        IconButton(
                          key: _sortKey,
                          icon: const Icon(Icons.sort),
                          onPressed: () async {
                            final RenderBox renderBox =
                                _sortKey.currentContext!.findRenderObject()
                                    as RenderBox;
                            final Offset offset = renderBox.localToGlobal(
                              Offset.zero,
                            );
                            final Size size = renderBox.size;

                            final result = await showMenu<String>(
                              context: context,
                              position: RelativeRect.fromLTRB(
                                offset.dx,
                                offset.dy + size.height,
                                offset.dx + size.width,
                                offset.dy,
                              ),
                              items: const [
                                PopupMenuItem(
                                  value: 'Terbaru',
                                  child: Text('Terbaru'),
                                ),
                                PopupMenuItem(
                                  value: 'Terlama',
                                  child: Text('Terlama'),
                                ),
                                PopupMenuItem(value: 'A-Z', child: Text('A-Z')),
                                PopupMenuItem(value: 'Z-A', child: Text('Z-A')),
                              ],
                            );

                            if (result != null) {
                              setState(() {
                                sortOption = result;
                              });
                            }
                          },
                          tooltip: 'Urutkan',
                        ),

                        const SizedBox(width: 8),

                        // Dropdown bulan
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: selectedMonth,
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
                            onChanged: (value) {
                              setState(() => selectedMonth = value);
                            },
                          ),
                        ),

                        const SizedBox(width: 10),

                        // Tahun (readonly)
                        Expanded(
                          child: TextFormField(
                            enabled: false,
                            initialValue: selectedYear.toString(),
                            decoration: const InputDecoration(
                              labelText: "Tahun",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  Expanded(
                    child:
                        filtered.isEmpty
                            ? const Center(child: Text("Tidak ada event."))
                            : ListView.builder(
                              itemCount: filtered.length,
                              padding: const EdgeInsets.all(12),
                              itemBuilder: (context, index) {
                                final event = filtered[index];
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (_) => EventWebViewPage(
                                              url: event.link,
                                            ),
                                      ),
                                    );
                                  },
                                  child: Card(
                                    elevation: 4,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    margin: const EdgeInsets.only(bottom: 16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(16),
                                              ),
                                          child: Image.network(
                                            event.thumbnail,
                                            height: 180,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder: (
                                              context,
                                              error,
                                              stackTrace,
                                            ) {
                                              return Image.asset(
                                                'assets/images/nopict.jpg',
                                                height: 180,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                              );
                                            },
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(12.0),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                event.nama,
                                                style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.location_on,
                                                    size: 16,
                                                    color: Colors.grey,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Expanded(
                                                    child: Text(
                                                      event.address,
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  const Icon(
                                                    Icons.calendar_today,
                                                    size: 16,
                                                    color: Colors.grey,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    formatDate(event.startDate),
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 10),
                                              Builder(
                                                builder: (_) {
                                                  final fullText =
                                                      event.deskripsi ?? '-';
                                                  final isExpanded =
                                                      expandedStates[index] ??
                                                      false;
                                                  final shouldTrim =
                                                      fullText.length >
                                                      maxLength;

                                                  String displayText =
                                                      shouldTrim && !isExpanded
                                                          ? '${fullText.substring(0, maxLength)}...'
                                                          : fullText;

                                                  return Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        displayText,
                                                        style: const TextStyle(
                                                          fontSize: 14,
                                                        ),
                                                      ),
                                                      if (shouldTrim)
                                                        TextButton(
                                                          onPressed: () {
                                                            setState(() {
                                                              expandedStates[index] =
                                                                  !isExpanded;
                                                            });
                                                          },
                                                          child: Text(
                                                            isExpanded
                                                                ? 'Read Less'
                                                                : 'Read More',
                                                          ),
                                                        ),
                                                    ],
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                  ),
                ],
              ),
    );
  }
}
