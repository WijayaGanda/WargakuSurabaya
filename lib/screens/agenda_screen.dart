import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wargakuv3/providers/agenda_provider.dart';
import 'package:wargakuv3/providers/auth_provider.dart';
import 'package:wargakuv3/screens/webview_screen.dart';
import 'package:wargakuv3/widgets/empty_widget.dart';
import 'package:wargakuv3/widgets/filtermodal.dart';
import 'package:intl/intl.dart';
import 'package:wargakuv3/widgets/loading_widget.dart';
import 'package:wargakuv3/widgets/app_header.dart';
import '../utils/app_theme.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _EventPageState();
}

class _EventPageState extends State<AgendaScreen> with WidgetsBindingObserver {
  String selectedCategoryId = '';
  Map<int, bool> expandedStates = {};
  String sortOption = 'Terbaru';
  String searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  int selectedYear = DateTime.now().year < 2025 ? 2025 : DateTime.now().year;
  int? selectedMonth;
  final ScrollController _scrollController = ScrollController();

  final int _itemsPerPage = 10;
  int _currentMax = 10;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final provider = Provider.of<AgendaProvider>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await provider.fetchEvents(isRefresh: true); // Selalu refresh data
      provider.fetchKategories();
    });

    _scrollController.addListener(() async {
      final provider = Provider.of<AgendaProvider>(context, listen: false);

      // Handle pagination loading only - no search bar hiding logic
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_isLoadingMore &&
          _currentMax < provider.events.length) {
        setState(() => _isLoadingMore = true);

        await Future.delayed(const Duration(seconds: 1));

        setState(() {
          _currentMax = (_currentMax + _itemsPerPage).clamp(
            0,
            provider.events.length,
          );
          _isLoadingMore = false;
        });
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  String formatDate(String rawDate) {
    try {
      final date = DateTime.parse(rawDate);
      return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(date);
    } catch (e) {
      return "-";
    }
  }

  void _showFilterModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return FilterModal(
          selectedCategoryId: selectedCategoryId,
          selectedMonth: selectedMonth,
          selectedYear: selectedYear,
          sortOption: sortOption,
          onApply: (kategoriId, bulan, sort) {
            setState(() {
              selectedCategoryId = kategoriId;
              selectedMonth = bulan;
              sortOption = sort;
              _currentMax = _itemsPerPage;
            });
            // Scroll to top when filter is applied
            if (_scrollController.hasClients) {
              _scrollController.animateTo(
                0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
            }
          },
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari agenda...',
                hintStyle: const TextStyle(color: AppTheme.grey),
                prefixIcon: const Icon(Icons.search, color: AppTheme.grey),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: AppTheme.grey),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            searchQuery = '';
                            // _selectedCategoryId = null;
                          });
                          // Scroll to top when search is cleared
                          if (_scrollController.hasClients) {
                            _scrollController.animateTo(
                              0,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            );
                          }
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppTheme.lightGrey,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: (value) => setState(
                () => searchQuery = value.toLowerCase(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              color: AppTheme.lightGrey,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.filter_list, color: AppTheme.white),
              onPressed: () => _showFilterModal(context),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AgendaProvider>(context);
    const int maxLength = 100;

    final filtered = provider.events.where((e) {
      final startDate = DateTime.tryParse(e.startDate);
      if (startDate == null) return false;

      return startDate.year == selectedYear &&
          (selectedMonth == null || startDate.month == selectedMonth) &&
          (selectedCategoryId.isEmpty || e.kategoriId == selectedCategoryId) &&
          (searchQuery.isEmpty || e.nama.toLowerCase().contains(searchQuery));
    }).toList();

    filtered.sort((a, b) {
      switch (sortOption) {
        case 'Terlama':
          return a.startDate.compareTo(b.startDate);
        case 'A-Z':
          return a.nama.toLowerCase().compareTo(b.nama.toLowerCase());
        case 'Z-A':
          return b.nama.toLowerCase().compareTo(a.nama.toLowerCase());
        default:
          return b.startDate.compareTo(a.startDate);
      }
    });

    final paginated = filtered.take(_currentMax).toList();

    if (provider.isLoading && provider.events.isEmpty) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primaryRed, AppTheme.primaryPink],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const AppHeader(
                  title: 'Agenda Kota',
                  subtitle: 'Pemerintah Kota Surabaya',
                  showBookmark: true,
                ),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: const Center(
                      child: LoadingWidget(message: "Memuat agenda..."),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.primaryRed, AppTheme.primaryPink],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  return AppHeader(
                    title: 'Agenda Kota',
                    subtitle: 'Pemerintah Kota Surabaya',
                    showBookmark: true,
                    isLoggedIn: authProvider.isLoggedIn,
                  );
                },
              ),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildSearchBar(), // Always show search bar
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: () async {
                            await Provider.of<AgendaProvider>(context,
                                    listen: false)
                                .fetchEvents(isRefresh: true);
                            setState(() {
                              _currentMax = _itemsPerPage;
                              expandedStates.clear();
                            });
                          },
                          child: paginated.isEmpty
                              ? EmptyWidget(
                                  message: "Tidak ada agenda ditemukan.",
                                  icon: Icons.event_busy,
                                  actionText: "Muat Ulang",
                                  onAction: () async {
                                    await Provider.of<AgendaProvider>(context,
                                            listen: false)
                                        .fetchEvents(isRefresh: true);
                                    setState(() {
                                      _currentMax = _itemsPerPage;
                                      expandedStates.clear();
                                    });
                                  },
                                )
                              : Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  child: ListView.builder(
                                    controller: _scrollController,
                                    itemCount: paginated.length +
                                        1 +
                                        (_isLoadingMore
                                            ? 1
                                            : 0), // +1 untuk jumlah agenda, +1 jika loading
                                    padding: const EdgeInsets.all(12),
                                    itemBuilder: (context, index) {
                                      if (index == 0) {
                                        // Jumlah agenda di bawah search bar
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                              bottom: 12.0, left: 4, right: 4),
                                          child: Row(
                                            children: [
                                              const Expanded(
                                                child: Text(
                                                  'Daftar Agenda',
                                                  style: TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                    color: AppTheme.darkGrey,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                '${filtered.length} agenda',
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: AppTheme.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }
                                      if (_isLoadingMore &&
                                          index == paginated.length + 1) {
                                        return const Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 16.0),
                                          child: Center(
                                              child:
                                                  CircularProgressIndicator()),
                                        );
                                      }
                                      final event = paginated[index -
                                          1]; // -1 karena header jumlah agenda

                                      final isExpanded =
                                          expandedStates[index] ?? false;
                                      final shouldTrim =
                                          (event.deskripsi ?? '').length >
                                              maxLength;
                                      final displayText = shouldTrim &&
                                              !isExpanded
                                          ? '${event.deskripsi!.substring(0, maxLength)}...'
                                          : event.deskripsi ?? '-';

                                      return GestureDetector(
                                        onTap: () async {
                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => WebViewScreen(
                                                url: event.link,
                                                title: event.nama,
                                              ),
                                            ),
                                          );
                                          // No need to reset search bar since it's always visible
                                        },
                                        child: Card(
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          elevation: 5,
                                          margin:
                                              const EdgeInsets.only(bottom: 16),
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
                                                  height: 140,
                                                  width: double.infinity,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) {
                                                    return Image.asset(
                                                      'assets/images/nopict.jpg',
                                                      height: 140,
                                                      width: double.infinity,
                                                      fit: BoxFit.cover,
                                                    );
                                                  },
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(12.0),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      event.nama,
                                                      style: const TextStyle(
                                                        fontSize: 18,
                                                        fontWeight:
                                                            FontWeight.bold,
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
                                                        const SizedBox(
                                                            width: 4),
                                                        Expanded(
                                                          child: Text(
                                                            event.address,
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 13,
                                                              color:
                                                                  Colors.grey,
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
                                                        const SizedBox(
                                                            width: 4),
                                                        Text(
                                                          formatDate(
                                                              event.startDate),
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 13,
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 10),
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
                                                            expandedStates[
                                                                    index] =
                                                                !isExpanded;
                                                          });
                                                        },
                                                        child: Text(
                                                          isExpanded
                                                              ? "Read Less"
                                                              : "Read More",
                                                        ),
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
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
