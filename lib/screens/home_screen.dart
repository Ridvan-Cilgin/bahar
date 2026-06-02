import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../models/storage_service.dart';
import '../models/timestamp_entry.dart';
import 'charts_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  List<TimestampEntry> _entries = [];
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _loadEntries();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadEntries() async {
    final entries = await StorageService.loadEntries();
    setState(() => _entries = entries);
  }

  Future<void> _addEntry() async {
    HapticFeedback.heavyImpact();
    final newEntry = TimestampEntry(
      id: _entries.isEmpty ? 1 : _entries.last.id + 1,
      timestamp: DateTime.now(),
    );
    setState(() {
      _entries.add(newEntry);
    });
    await StorageService.saveEntries(_entries);
  }

  Future<void> _deleteEntry(int index) async {
    HapticFeedback.mediumImpact();
    setState(() {
      _entries.removeAt(index);
      // Re-number IDs
      for (int i = 0; i < _entries.length; i++) {
        _entries[i] = TimestampEntry(
          id: i + 1,
          timestamp: _entries[i].timestamp,
        );
      }
    });
    await StorageService.saveEntries(_entries);
  }

  Future<void> _clearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFAF7F2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Tümünü Sil',
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
        content: const Text('Tüm kayıtlar silinecek. Emin misiniz?',
            style: TextStyle(color: Color(0xFF555577))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                const Text('İptal', style: TextStyle(color: Color(0xFF888899))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil',
                style: TextStyle(
                    color: Color(0xFFE63946), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      setState(() => _entries.clear());
      await StorageService.clearEntries();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildButtonSection(),
            _buildListSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'baharmatik',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1A1A2E),
                  letterSpacing: -1.5,
                  height: 1,
                ),
              ),
              Text(
                '${_entries.length} kayıt',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF888899),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          Row(
            children: [
              _HeaderBtn(
                icon: Icons.bar_chart_rounded,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChartsScreen(entries: _entries),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (_entries.isNotEmpty)
                _HeaderBtn(
                  icon: Icons.delete_sweep_rounded,
                  onTap: _clearAll,
                  color: const Color(0xFFE63946),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildButtonSection() {
    return Container(
      height: 220,
      alignment: Alignment.center,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          _addEntry();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            final scale = _isPressed ? 0.92 : _pulseAnimation.value;
            return Transform.scale(
              scale: scale,
              child: child,
            );
          },
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE63946),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE63946).withOpacity(0.4),
                  blurRadius: 30,
                  spreadRadius: 8,
                ),
                BoxShadow(
                  color: const Color(0xFFE63946).withOpacity(0.15),
                  blurRadius: 60,
                  spreadRadius: 20,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add_rounded, color: Colors.white, size: 36),
                const SizedBox(height: 4),
                Text(
                  _entries.isEmpty ? 'BAŞLAT' : '#${_entries.length + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListSection() {
    if (_entries.isEmpty) {
      return Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: const Color(0xFFE63946).withOpacity(0.06),
                borderRadius: BorderRadius.circular(44),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.touch_app_rounded,
                  size: 40, color: Color(0xFFE63946)),
            ),
            const SizedBox(height: 16),
            const Text(
              'Butona bas, anı kaydet',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF888899),
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      );
    }

    final reversedEntries = _entries.reversed.toList();

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 16,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE63946),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'KAYITLAR',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A2E),
                    letterSpacing: 2.5,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              itemCount: reversedEntries.length,
              itemBuilder: (ctx, i) {
                final entry = reversedEntries[i];
                final originalIndex = _entries.indexOf(entry);
                return _EntryTile(
                  entry: entry,
                  onDelete: () => _deleteEntry(originalIndex),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const _HeaderBtn({
    required this.icon,
    required this.onTap,
    this.color = const Color(0xFF1A1A2E),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  final TimestampEntry entry;
  final VoidCallback onDelete;

  const _EntryTile({required this.entry, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd MMM yyyy', 'tr_TR').format(entry.timestamp);
    final timeStr = DateFormat('HH:mm:ss').format(entry.timestamp);

    return Dismissible(
      key: Key('entry_${entry.id}_${entry.timestamp.millisecondsSinceEpoch}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFE63946),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A1A2E).withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFE63946).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                '${entry.id}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFE63946),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    timeStr,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    dateStr,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF888899),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded,
                color: Color(0xFFCCCCDD), size: 20),
          ],
        ),
      ),
    );
  }
}
