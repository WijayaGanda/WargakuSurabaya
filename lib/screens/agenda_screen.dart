import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../providers/agenda_provider.dart';
import '../models/event_model.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import '../widgets/empty_widget.dart';
import 'agenda_detail_screen.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  String _searchQuery = '';
  int? _selectedKategoriId;
  final TextEditingController _searchController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final agendaProvider = context.read<AgendaProvider>();
    await agendaProvider.fetchKategoriEvents();
    await agendaProvider.fetchEvents();
  }

  Future<void> _onRefresh() async {
    await _loadData();
  }

  void _onKategoriChanged(int? kategoriId) {
    setState(() {
      _selectedKategoriId = kategoriId;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(),
              
              // Content
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Search Bar
                      _buildSearchBar(),
                      
                      // Content Area
                      Expanded(
                        child: Consumer<AgendaProvider>(
                          builder: (context, provider, child) {
                            if (provider.isLoading) {
                              return const LoadingWidget(
                                message: 'Memuat agenda...',
                              );
                            }

                            if (provider.errorMessage != null) {
                              return CustomErrorWidget(
                                message: provider.errorMessage!,
                                onRetry: _loadData,
                              );
                            }

                            final kategoriList = provider.kategoriEventsList;
                            final eventsList = provider.eventsList;

                            if (kategoriList.isEmpty && eventsList.isEmpty) {
                              return const EmptyWidget(
                                message: 'Belum ada agenda tersedia',
                                icon: Icons.event_busy,
                              );
                            }

                            return RefreshIndicator(
                              onRefresh: _onRefresh,
                              child: _buildContent(kategoriList, eventsList),
                            );
                          },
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Agenda Kota',
                      style: TextStyle(
                        color: AppTheme.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Kegiatan Pemerintah Surabaya',
                      style: TextStyle(
                        color: AppTheme.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.event_note_rounded,
                  color: AppTheme.white,
                  size: 24,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value.toLowerCase();
            // Reset kategori yang dipilih ketika melakukan pencarian
            if (_searchQuery.isNotEmpty) {
              _selectedKategoriId = null;
            }
          });
        },
        decoration: InputDecoration(
          hintText: 'Cari agenda...',
          hintStyle: const TextStyle(color: AppTheme.grey),
          prefixIcon: const Icon(Icons.search, color: AppTheme.grey),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: AppTheme.grey),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                      _selectedKategoriId = null;
                    });
                  },
                )
              : null,
          filled: true,
          fillColor: AppTheme.lightGrey,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildContent(kategoriList, eventsList) {
    // Filter berdasarkan kategori yang dipilih atau search query
    List<EventModel> filteredEvents = eventsList.where((event) {
      // Jika ada kategori yang dipilih, filter berdasarkan kategori
      if (_selectedKategoriId != null) {
        return event.kategoriId == _selectedKategoriId;
      }
      
      // Jika tidak ada kategori dipilih, filter berdasarkan search query
      return _searchQuery.isEmpty ||
          event.judul.toLowerCase().contains(_searchQuery) ||
          event.deskripsiSingkat?.toLowerCase().contains(_searchQuery) == true;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kategori Agenda horizontal scroll
          if (kategoriList.isNotEmpty) ...[
            const Text(
              'Kategori Agenda',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGrey,
              ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  // Chip "Semua Agenda"
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: _selectedKategoriId == null,
                      onSelected: (bool selected) {
                        if (selected) {
                          setState(() {
                            _selectedKategoriId = null;
                            _searchQuery = '';
                            _searchController.clear();
                          });
                        }
                      },
                      backgroundColor: _selectedKategoriId == null
                          ? AppTheme.primaryRed.withValues(alpha: 26)
                          : AppTheme.white,
                      selectedColor: AppTheme.primaryRed.withValues(alpha: 26),
                      label: const Text('Semua Agenda'),
                      labelStyle: TextStyle(
                        color: _selectedKategoriId == null
                            ? AppTheme.primaryRed
                            : AppTheme.darkGrey,
                        fontWeight: _selectedKategoriId == null
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                      side: BorderSide(
                        color: _selectedKategoriId == null
                            ? AppTheme.primaryRed
                            : AppTheme.lightGrey,
                      ),
                    ),
                  ),
                  // Kategori Chips
                  ...kategoriList.map((kategori) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: _selectedKategoriId == kategori.id,
                        onSelected: (bool selected) {
                          setState(() {
                            _selectedKategoriId = selected ? kategori.id : null;
                            _searchQuery = '';
                            _searchController.clear();
                          });
                        },
                        backgroundColor: _selectedKategoriId == kategori.id
                            ? AppTheme.primaryRed.withValues(alpha: 26)
                            : AppTheme.white,
                        selectedColor: AppTheme.primaryRed.withValues(alpha: 26),
                        label: Text(kategori.nama),
                        labelStyle: TextStyle(
                          color: _selectedKategoriId == kategori.id
                              ? AppTheme.primaryRed
                              : AppTheme.darkGrey,
                          fontWeight: _selectedKategoriId == kategori.id
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                        side: BorderSide(
                          color: _selectedKategoriId == kategori.id
                              ? AppTheme.primaryRed
                              : AppTheme.lightGrey,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],

          // Agenda List
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Semua Agenda',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
              ),
              Text(
                '${filteredEvents.length} agenda',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (filteredEvents.isEmpty && _searchQuery.isNotEmpty)
            const EmptyWidget(
              message: 'Tidak ada agenda yang ditemukan',
              icon: Icons.search_off,
            )
          else
            _buildEventsList(filteredEvents),

          const SizedBox(height: 100), // Space for bottom navigation
        ],
      ),
    );
  }

  Widget _buildEventsList(List<EventModel> events) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: events.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final event = events[index];
        return _buildEventCard(event);
      },
    );
  }

  Widget _buildEventCard(EventModel event) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AgendaDetailScreen(event: event),
          ),
        );
      },
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: AppTheme.lightGrey,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: event.eventThumbnail != null
                  ? Image.network(
                      event.eventThumbnail!,
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 120,
                        color: AppTheme.lightGrey,
                        child: const Icon(Icons.image_not_supported, color: AppTheme.grey),
                      ),
                    )
                  : Container(
                      height: 120,
                      color: AppTheme.lightGrey,
                      child: const Icon(Icons.image_not_supported, color: AppTheme.grey),
                    ),
            ),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.judul,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.darkGrey,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (event.deskripsiSingkat != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        event.deskripsiSingkat!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.grey,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 14,
                          color: AppTheme.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _getEventTimeText(event),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.grey,
                          ),
                        ),
                        const Spacer(),
                        if (event.kategori.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryRed.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              event.kategori.first.nama,
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.primaryRed,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getEventTimeText(EventModel event) {
    if (event.tanggalMulai == null) return 'Waktu belum ditentukan';
    
    final time = '${event.tanggalMulai!.hour.toString().padLeft(2, '0')}:${event.tanggalMulai!.minute.toString().padLeft(2, '0')}';
    
    if (event.tanggalSelesai != null) {
      final isSameDay = event.tanggalMulai!.year == event.tanggalSelesai!.year &&
                       event.tanggalMulai!.month == event.tanggalSelesai!.month &&
                       event.tanggalMulai!.day == event.tanggalSelesai!.day;
      
      if (!isSameDay) {
        return '$time - ${event.tanggalSelesai!.day}/${event.tanggalSelesai!.month}';
      }
    }
    
    return time;
  }
}
