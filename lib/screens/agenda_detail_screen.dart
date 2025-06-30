import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/app_theme.dart';
import '../models/event_model.dart';

class AgendaDetailScreen extends StatelessWidget {
  final EventModel event;

  const AgendaDetailScreen({
    super.key,
    required this.event,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with Image
          _buildSliverAppBar(context),
          
          // Content
          SliverToBoxAdapter(
            child: _buildContent(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      leading: IconButton(
        onPressed: () => Navigator.of(context).pop(),
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.arrow_back,
            color: AppTheme.white,
            size: 20,
          ),
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => _shareEvent(context),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.share,
              color: AppTheme.white,
              size: 20,
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
          child: const Center(
            child: Icon(
              Icons.event,
              size: 80,
              color: AppTheme.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Title
            Text(
              event.judul, // Using event.judul
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGrey,
              ),
            ),
            const SizedBox(height: 20),

            // Event Info Cards
            _buildInfoCard(
              icon: Icons.access_time,
              title: 'Waktu',
              content: _getEventTimeText(),
            ),
            const SizedBox(height: 16),

            if (event.lokasi != null) ...[
              _buildInfoCard(
                icon: Icons.location_on,
                title: 'Lokasi',
                content: event.lokasi!,
                isClickable: true,
                onTap: () => _openMaps(context),
              ),
              const SizedBox(height: 16),
            ],

            if (event.namaKategori != null) ...[
              _buildInfoCard(
                icon: Icons.business,
                title: 'Kategori',
                content: event.namaKategori!,
              ),
              const SizedBox(height: 16),
            ],

            if (event.urlWebsite != null) ...[
              _buildInfoCard(
                icon: Icons.link,
                title: 'Website',
                content: event.urlWebsite!,
                isClickable: true,
                onTap: () => _openWebsite(context),
              ),
              const SizedBox(height: 16),
            ],

            // Description
            if (event.deskripsiLengkap != null) ...[
              const Text(
                'Deskripsi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkGrey,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.lightGrey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  event.deskripsiLengkap!, // Using event.deskripsiLengkap
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppTheme.darkGrey,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ] else if (event.deskripsiSingkat != null) ...[
              const Text(
                'Deskripsi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkGrey,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.lightGrey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  event.deskripsiSingkat!, // Using event.deskripsiSingkat
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppTheme.darkGrey,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Action Buttons
            _buildActionButtons(context),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
    bool isClickable = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.lightGrey,
          borderRadius: BorderRadius.circular(12),
          border: isClickable ? Border.all(
            color: AppTheme.primaryRed.withValues(alpha: 0.3),
            width: 1,
          ) : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryRed.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: AppTheme.primaryRed,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    content,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.darkGrey,
                    ),
                  ),
                ],
              ),
            ),
            if (isClickable)
              const Icon(
                Icons.arrow_forward_ios,
                color: AppTheme.grey,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _addToCalendar(context),
            icon: const Icon(Icons.calendar_today),
            label: const Text('Tambah ke Kalender'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primaryRed,
              side: const BorderSide(color: AppTheme.primaryRed),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _shareEvent(context),
            icon: const Icon(Icons.share),
            label: const Text('Bagikan'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryRed,
              foregroundColor: AppTheme.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Helper methods
  String _getEventTimeText() {
    if (event.tanggalMulai == null) return 'Waktu belum ditentukan';
    
    final startDate = event.tanggalMulai!;
    final timeFormat = '${startDate.hour.toString().padLeft(2, '0')}:${startDate.minute.toString().padLeft(2, '0')}';
    final dateFormat = '${startDate.day}/${startDate.month}/${startDate.year}';
    
    if (event.tanggalSelesai != null) {
      final endDate = event.tanggalSelesai!;
      final endTimeFormat = '${endDate.hour.toString().padLeft(2, '0')}:${endDate.minute.toString().padLeft(2, '0')}';
      
      if (_isSameDay(startDate, endDate)) {
        return '$dateFormat, $timeFormat - $endTimeFormat';
      } else {
        final endDateFormat = '${endDate.day}/${endDate.month}/${endDate.year}';
        return '$dateFormat $timeFormat - $endDateFormat $endTimeFormat';
      }
    }
    
    return '$dateFormat, $timeFormat';
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }

  void _shareEvent(BuildContext context) {
    final text = '''
${event.judul}

Waktu: ${_getEventTimeText()}
${event.lokasi != null ? 'Lokasi: ${event.lokasi}' : ''}
${event.namaKategori != null ? 'Kategori: ${event.namaKategori}' : ''}
${event.urlWebsite != null ? 'Website: ${event.urlWebsite}' : ''}

${event.deskripsiLengkap ?? event.deskripsiSingkat ?? ''}

Shared from WarGaku Surabaya
    '''.trim();

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Detail event disalin ke clipboard'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _addToCalendar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur tambah ke kalender akan segera hadir'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _openMaps(BuildContext context) {
    if (event.lokasi == null) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Membuka peta untuk: ${event.lokasi}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openWebsite(BuildContext context) {
    if (event.urlWebsite == null) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Membuka website: ${event.urlWebsite}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}