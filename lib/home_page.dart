import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class ParsedEvent {
  final String title;
  final DateTime start;
  final DateTime end;
  final String? location;
  final String? notes;
  ParsedEvent({
    required this.title,
    required this.start,
    required this.end,
    this.location,
    this.notes,
  });
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final TextEditingController _ctrl = TextEditingController();
  ParsedEvent? _preview;
  bool _parsing = false;

  final DateFormat _fmt = DateFormat('EEE, d MMM • HH:mm', 'en_US');

  final List<String> _examples = [
    'Meeting tomorrow 10:00 with marketing',
    'Gym session the day after tomorrow 18:30 for 1 hour',
    'Interview today 14:00 at HQ',
  ];

  ParsedEvent _simpleParse(String text) {
    final now = DateTime.now();
    final timeRe = RegExp(r'\b([01]?\d|2[0-3]):[0-5]\d\b');
    final match = timeRe.firstMatch(text);
    int hour = 9, minute = 0;
    if (match != null) {
      final parts = match.group(0)!.split(':');
      hour = int.tryParse(parts[0]) ?? 9;
      minute = int.tryParse(parts[1]) ?? 0;
    }

    DateTime date = now;
    final l = text.toLowerCase();
    if (l.contains('the day after tomorrow') ||
        l.contains('day after tomorrow') ||
        l.contains('day after tmw')) {
      date = date.add(const Duration(days: 2));
    } else if (l.contains('tomorrow')) {
      date = date.add(const Duration(days: 1));
    } else if (l.contains('today') || l.contains('now')) {
      date = date;
    } else {
      if (now.hour >= 18) date = date.add(const Duration(days: 1));
    }

    final start = DateTime(date.year, date.month, date.day, hour, minute);
    final end = start.add(const Duration(hours: 1));
    String title = text.trim();
    if (title.length > 70) title = '${title.substring(0, 68)}...';

    String? loc;
    final locRe = RegExp(
      r'\bat\s+([A-Za-z0-9_ ,\-]{2,40})',
      caseSensitive: false,
    );
    final lm = locRe.firstMatch(text);
    if (lm != null) loc = lm.group(1)?.trim();
    if (loc == null) {
      if (l.contains('online') || l.contains('zoom') || l.contains('meet')) {
        loc = 'Online';
      }
    }

    return ParsedEvent(
      title: title,
      start: start,
      end: end,
      location: loc,
      notes: text,
    );
  }

  Future<void> _onParsePressed() async {
    FocusScope.of(context).unfocus();
    final txt = _ctrl.text.trim();
    if (txt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Paste or type the message containing the event.'),
        ),
      );
      return;
    }

    setState(() => _parsing = true);
    await Future.delayed(const Duration(milliseconds: 420));
    try {
      final p = _simpleParse(txt);
      setState(() => _preview = p);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preview ready — check details below.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to parse: $e')));
    } finally {
      setState(() => _parsing = false);
    }
  }

  Future<void> _onAddCalendar() async {
    if (_preview == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Adding event to calendar...')),
    );
    await Future.delayed(const Duration(milliseconds: 700));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Event added successfully.')));
    setState(() => _preview = null);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 6.0, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add events from messages',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.18,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Paste text from WhatsApp, Email, or Chat and convert it to calendar events automatically.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassInput() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _ctrl,
                minLines: 3,
                maxLines: 7,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Example: Tomorrow 10:00 project sync on Zoom',
                  hintStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.62),
                  ),
                  border: InputBorder.none,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _examples.map((e) {
                  return ActionChip(
                    label: Text(
                      e,
                      style: const TextStyle(fontSize: 13, color: Colors.black),
                    ),
                    backgroundColor: Colors.white.withValues(alpha: 0.14),
                    labelStyle: const TextStyle(color: Colors.white),
                    onPressed: () => setState(() => _ctrl.text = e),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4BA3F8), Color(0xFF1E88E5)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 10,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _parsing ? null : _onParsePressed,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _parsing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Parse & Preview',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: IconButton(
                      onPressed: () => setState(() => _ctrl.clear()),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                      ),
                      tooltip: 'Clear',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewCard(ParsedEvent p) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      child: Container(
        key: ValueKey(p.start.toIso8601String()),
        margin: const EdgeInsets.only(top: 18),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E88E5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.event_available, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    p.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _preview = null),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: Colors.black54,
                ),
                const SizedBox(width: 8),
                Text(
                  '${_fmt.format(p.start)} — ${DateFormat('HH:mm').format(p.end)}',
                  style: const TextStyle(color: Colors.black87),
                ),
                const Spacer(),
                if (p.location != null)
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: Colors.black54,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        p.location!,
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ],
                  ),
              ],
            ),
            if (p.notes != null) ...[
              const SizedBox(height: 12),
              Text(
                p.notes!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.black54),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _onAddCalendar,
                    icon: const Icon(
                      Icons.calendar_month_outlined,
                      color: Colors.white,
                    ),
                    label: const Text('Add to Calendar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E88E5),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: () => setState(() => _preview = null),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black87,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Skip'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Calendar AI',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-0.9, -0.6),
            end: Alignment(0.8, 0.9),
            colors: [Color(0xFF1E88E5), Color(0xFF64B5F6)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 12),
                  _buildGlassInput(),
                  if (_preview != null) _buildPreviewCard(_preview!),
                  const SizedBox(height: 18),
                  // Recent header card
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.history, color: Colors.white70),
                              const SizedBox(width: 10),
                              Text(
                                'Recent',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.95),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                onPressed: () {
                                  /* clear action */
                                },
                                icon: Icon(Icons.clear, color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Column(
                    children: List.generate(2, (i) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: const Color(0xFF1E88E5),
                              child: const Icon(
                                Icons.event,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Demo event #${i + 1}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {},
                              child: const Text('Open'),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Scan Messages (Android) / Share (iOS) — coming soon',
            ),
          ),
        ),
        icon: const Icon(Icons.sms_outlined, color: Color(0xFF1E88E5)),
        label: const Text(
          'Scan Messages',
          style: TextStyle(color: Color(0xFF1E88E5)),
        ),
        backgroundColor: Colors.white,
        elevation: 8,
      ),
    );
  }
}
