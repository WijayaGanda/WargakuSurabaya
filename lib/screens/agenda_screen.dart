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
  int? _selectedKategoriId;
  String _selectedUrutan = 'terbaru';
  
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
    await agendaProvider.fetchEvents(
      urutan: _selectedUrutan,
      kategori: _selectedKategoriId?.toString(),
    );
  }

  Future<void> _onRefresh() async {
    await _loadData();
  }

  void _onUrutanChanged(String urutan) {
    setState(() {
      _selectedUrutan = urutan;
    });
    
    final agendaProvider = context.read<AgendaProvider>();
    agendaProvider.setUrutan(urutan);
    agendaProvider.fetchEvents(
      urutan: urutan,
      kategori: _selectedKategoriId?.toString(),
    );
  }

  void _onKategoriChanged(int? kategoriId) {
    setState(() {
      _selectedKategoriId = kategoriId;
    });
    
    final agendaProvider = context.read<AgendaProvider>();
    agendaProvider.fetchEvents(
      urutan: _selectedUrutan,
      kategori: kategoriId?.toString(),
    );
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
                      // Category Filter
                      _buildCategoryFilter(),
                      
                      // Sort Filter
                      _buildSortFilter(),
                      
                      // Events List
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

                            final events = _getFilteredEvents(provider.eventsList);

                            if (events.isEmpty) {
                              return EmptyWidget(
                                message: _selectedKategoriId != null 
                                    ? 'Tidak ada agenda di kategori ini'
                                    : 'Tidak ada agenda tersedia',
                                icon: Icons.event_busy,
                                actionText: _selectedKategoriId != null ? 'Lihat Semua' : null,
                                onAction: _selectedKategoriId != null ? () {
                                  setState(() {
                                    _selectedKategoriId = null;
                                  });
                                  _onKategoriChanged(null);
                                } : null,
                              );
                            }

                            return RefreshIndicator(
                              onRefresh: _onRefresh,
                              child: _buildEventsList(events),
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

  Widget _buildCategoryFilter() {
    return Consumer<AgendaProvider>(
      builder: (context, provider, child) {
        if (provider.kategoriEventsList.isEmpty) {
          return const SizedBox.shrink();
        }

        return Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: provider.kategoriEventsList.length + 1,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildCategoryChip(
                  'Semua',
                  _selectedKategoriId == null,
                  () => _onKategoriChanged(null),
                );
              }

              final kategori = provider.kategoriEventsList[index - 1];
              return _buildCategoryChip(
                kategori.nama,
                _selectedKategoriId == kategori.id,
                () => _onKategoriChanged(kategori.id),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryRed : AppTheme.lightGrey,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isSelected ? AppTheme.white : AppTheme.darkGrey,
          ),
        ),
      ),
    );
  }

  Widget _buildSortFilter() {
    const sortOptions = [
      {'value': 'terbaru', 'label': 'Terbaru'},
      {'value': 'terlama', 'label': 'Terlama'},
      {'value': 'a-z', 'label': 'A-Z'},
      {'value': 'z-a', 'label': 'Z-A'},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          const Text(
            'Urutkan:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.darkGrey,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.lightGrey,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.lightGrey),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedUrutan,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down, color: AppTheme.grey),
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.darkGrey,
                  ),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      _onUrutanChanged(newValue);
                    }
                  },
                  items: sortOptions.map<DropdownMenuItem<String>>((option) {
                    return DropdownMenuItem<String>(
                      value: option['value'],
                      child: Text(option['label']!),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventsList(List<EventModel> events) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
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

  // Helper methods
  List<EventModel> _getFilteredEvents(List<EventModel> events) {
    var filteredEvents = events.where((event) {
      // Filter by category only (remove date filtering)
      if (_selectedKategoriId != null && event.kategoriId != _selectedKategoriId) {
        return false;
      }
      
      return true;
    }).toList();

    // Sort based on selected urutan
    switch (_selectedUrutan) {
      case 'terbaru':
        filteredEvents.sort((a, b) {
          if (a.tanggalMulai == null && b.tanggalMulai == null) return 0;
          if (a.tanggalMulai == null) return 1;
          if (b.tanggalMulai == null) return -1;
          return b.tanggalMulai!.compareTo(a.tanggalMulai!); // Newest first
        });
        break;
      case 'terlama':
        filteredEvents.sort((a, b) {
          if (a.tanggalMulai == null && b.tanggalMulai == null) return 0;
          if (a.tanggalMulai == null) return 1;
          if (b.tanggalMulai == null) return -1;
          return a.tanggalMulai!.compareTo(b.tanggalMulai!); // Oldest first
        });
        break;
      case 'a-z':
        filteredEvents.sort((a, b) => a.judul.compareTo(b.judul)); // A to Z
        break;
      case 'z-a':
        filteredEvents.sort((a, b) => b.judul.compareTo(a.judul)); // Z to A
        break;
    }

    return filteredEvents;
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
