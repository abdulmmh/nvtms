import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';

class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  List<Map<String, dynamic>> _notices   = [];
  bool                        _isLoading = true;
  String?                     _error;

  @override
  void initState() {
    super.initState();
    _loadNotices();
  }

  Future<void> _loadNotices() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final dio      = ref.read(dioClientProvider);
      final response = await dio.get(ApiEndpoints.noticesMy);
      final data     = response.data;

      setState(() {
        if (data is List) {
          _notices = data.cast<Map<String, dynamic>>();
        } else if (data is Map && data['content'] is List) {
          _notices = (data['content'] as List).cast<Map<String, dynamic>>();
        } else {
          _notices = [];
        }
        _isLoading = false;
      });
    } catch (_) {
      // Angular mock fallback pattern — show empty list offline
      setState(() { _notices = []; _isLoading = false; });
    }
  }

  Future<void> _markRead(int id) async {
    try {
      final dio = ref.read(dioClientProvider);
      await dio.patch(ApiEndpoints.noticesMarkRead(id));
      setState(() {
        final idx = _notices.indexWhere((n) => n['id'] == id);
        if (idx != -1) _notices[idx] = {..._notices[idx], 'isRead': true};
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Text('My Notices'),
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF006B5E)),
            )
          : RefreshIndicator(
              color: const Color(0xFF006B5E),
              onRefresh: _loadNotices,
              child: _notices.isEmpty
                  ? _EmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _notices.length,
                      itemBuilder: (_, i) => _NoticeCard(
                        notice:   _notices[i],
                        onTap: () => _markRead(
                          (_notices[i]['id'] as num).toInt(),
                        ),
                      ),
                    ),
            ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  final Map<String, dynamic> notice;
  final VoidCallback         onTap;

  const _NoticeCard({required this.notice, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isRead      = notice['isRead'] as bool? ?? false;
    final subject     = notice['subject']    as String? ?? 'Notice';
    final noticeType  = notice['noticeType'] as String? ?? '';
    final issuedDate  = notice['issuedDate'] as String? ?? '';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isRead
                ? const Color(0xFFE8ECEF)
                : const Color(0xFF006B5E).withValues(alpha: 0.5),
            width: isRead ? 0.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 38,
              height: 38,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isRead
                    ? Colors.grey.shade100
                    : const Color(0xFF006B5E).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.notifications,
                color: isRead
                    ? Colors.grey.shade400
                    : const Color(0xFF006B5E),
                size: 20,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subject,
                    style: TextStyle(
                      fontWeight: isRead ? FontWeight.w400 : FontWeight.w600,
                      fontSize: 14,
                      color: const Color(0xFF1A2E3B),
                    ),
                  ),
                  if (noticeType.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      noticeType,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (issuedDate.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      issuedDate.split('T').first, // trim time portion
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!isRead)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 4),
                decoration: const BoxDecoration(
                  color: Color(0xFF006B5E),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'No notices yet',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Notices from the tax office will appear here',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
