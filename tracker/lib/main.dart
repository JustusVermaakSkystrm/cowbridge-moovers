import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:ui';
import 'package:flutter/material.dart';

void main() => runApp(const TrackerApp());

const _bg = Color(0xFF0E1116);
const _card = Color(0xFF171B22);
const _accent = Color(0xFF16C784); // energetic green
const _accent2 = Color(0xFF3B82F6);
const _muted = Color(0xFF8A93A2);

class TrackerApp extends StatelessWidget {
  const TrackerApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cowbridge Moovers — Build Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _bg,
        colorScheme: const ColorScheme.dark(primary: _accent, surface: _card),
      ),
      home: const Dashboard(),
    );
  }
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  Map<String, dynamic>? _data;
  String? _error;
  Timer? _timer;
  DateTime _lastFetch = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fetch();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _fetch());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetch() async {
    try {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final txt = await html.HttpRequest.getString('progress.json?t=$ts');
      setState(() {
        _data = json.decode(txt) as Map<String, dynamic>;
        _error = null;
        _lastFetch = DateTime.now();
      });
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: d == null
              ? _loading()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 40, 20, 60),
                  children: [
                    _header(d),
                    const SizedBox(height: 24),
                    _overall(d),
                    const SizedBox(height: 24),
                    _phases(d),
                    const SizedBox(height: 24),
                    _images(d),
                    const SizedBox(height: 24),
                    _logFeed(d),
                    const SizedBox(height: 24),
                    _footer(),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _loading() => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: _accent),
          const SizedBox(height: 16),
          Text(_error == null ? 'Connecting to build…' : 'Waiting for progress.json…',
              style: const TextStyle(color: _muted)),
        ],
      );

  Widget _header(Map<String, dynamic> d) {
    final live = DateTime.now().difference(_lastFetch).inSeconds < 6;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('BUILD TRACKER',
                  style: TextStyle(color: _accent, fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('${d['project']}',
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, height: 1.1)),
              const SizedBox(height: 6),
              Text('${d['etaNote'] ?? ''}', style: const TextStyle(color: _muted, fontSize: 14)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: (live ? _accent : _muted).withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: live ? _accent : _muted, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(live ? 'LIVE' : 'stale', style: TextStyle(color: live ? _accent : _muted, fontSize: 12, fontWeight: FontWeight.w700)),
          ]),
        ),
      ],
    );
  }

  Widget _overall(Map<String, dynamic> d) {
    final pct = (d['overallPct'] ?? 0).toDouble();
    return _panel(Row(
      children: [
        SizedBox(
          width: 96,
          height: 96,
          child: Stack(alignment: Alignment.center, children: [
            SizedBox(
              width: 96,
              height: 96,
              child: CircularProgressIndicator(
                value: pct / 100,
                strokeWidth: 9,
                backgroundColor: Colors.white10,
                valueColor: const AlwaysStoppedAnimation(_accent),
              ),
            ),
            Text('${pct.toInt()}%', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
          ]),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Overall progress', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('Status: ${d['status'] ?? '—'}', style: const TextStyle(color: _muted)),
              Text('Updated: ${d['updatedAt'] ?? '—'}', style: const TextStyle(color: _muted, fontSize: 12)),
            ],
          ),
        ),
      ],
    ));
  }

  Widget _phases(Map<String, dynamic> d) {
    final phases = (d['phases'] as List?) ?? [];
    return _panel(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Phases', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        ...phases.map((p) {
          final pct = (p['pct'] ?? 0).toDouble();
          final status = p['status'] ?? 'todo';
          final c = status == 'done' ? _accent : (status == 'in_progress' ? _accent2 : _muted);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              Icon(status == 'done' ? Icons.check_circle : (status == 'in_progress' ? Icons.autorenew : Icons.circle_outlined),
                  color: c, size: 18),
              const SizedBox(width: 10),
              SizedBox(width: 180, child: Text('${p['name']}', style: const TextStyle(color: Colors.white70))),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: pct / 100, minHeight: 8, backgroundColor: Colors.white10,
                    valueColor: AlwaysStoppedAnimation(c),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(width: 38, child: Text('${pct.toInt()}%', textAlign: TextAlign.right, style: const TextStyle(color: _muted, fontSize: 12))),
            ]),
          );
        }),
      ],
    ));
  }

  Widget _images(Map<String, dynamic> d) {
    final imgs = (d['images'] as List?) ?? [];
    if (imgs.isEmpty) return const SizedBox.shrink();
    return _panel(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Higgsfield imagery', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        Wrap(spacing: 12, runSpacing: 12, children: imgs.map((im) {
          final url = (im['url'] ?? '').toString();
          return Container(
            width: 200,
            decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(10)),
            clipBehavior: Clip.antiAlias,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: url.isEmpty
                    ? const Center(child: Icon(Icons.hourglass_top, color: _muted))
                    : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, color: _muted))),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text('${im['label']}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ),
            ]),
          );
        }).toList()),
      ],
    ));
  }

  Widget _logFeed(Map<String, dynamic> d) {
    final log = ((d['log'] as List?) ?? []).reversed.toList();
    return _panel(Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Activity', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        ...log.take(14).map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${e['t']}', style: const TextStyle(color: _accent, fontSize: 12, fontFeatures: [FontFeature.tabularFigures()])),
                const SizedBox(width: 12),
                Expanded(child: Text('${e['msg']}', style: const TextStyle(color: Colors.white70, fontSize: 13))),
              ]),
            )),
      ],
    ));
  }

  Widget _footer() => const Center(
        child: Text('Auto-refreshes every 3s · Cowbridge Moovers build monitor',
            style: TextStyle(color: _muted, fontSize: 11)),
      );

  Widget _panel(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: child,
      );
}
