import 'package:flutter/material.dart';

void main() => runApp(const MooversApp());

// ---- Brand tokens ----------------------------------------------------------
const kForest = Color(0xFF14432B); // deep Welsh green
const kGreen = Color(0xFF1E9E57); // vibrant club green
const kLime = Color(0xFF7FD15A);
const kOrange = Color(0xFFF97316); // energy / CTA
const kCream = Color(0xFFFBF9F3);
const kInk = Color(0xFF16241B);
const kMuted = Color(0xFF5C6B60);

// Wrap a child in Expanded only when laid out horizontally (wide). In a vertical
// Flex inside an unbounded-height scroll, Expanded would crash, so pass through.
Widget _flexChild(bool wide, int flex, Widget child) =>
    wide ? Expanded(flex: flex, child: child) : child;

class MooversApp extends StatelessWidget {
  const MooversApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cowbridge Moovers Running Club',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: kCream,
        colorScheme: ColorScheme.fromSeed(seedColor: kGreen, primary: kForest),
        textTheme: const TextTheme().apply(bodyColor: kInk, displayColor: kInk),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scroll = ScrollController();
  final _sessions = GlobalKey();
  final _groups = GlobalKey();
  final _membership = GlobalKey();
  final _events = GlobalKey();
  final _gallery = GlobalKey();
  final _contact = GlobalKey();

  void _go(GlobalKey k) {
    final ctx = k.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 900;
    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scroll,
            child: Column(
              children: [
                const SizedBox(height: 72),
                _Hero(onJoin: () => _go(_contact), onNew: () => _go(_groups), wide: wide),
                _WelcomeBand(wide: wide),
                _Sessions(key: _sessions, wide: wide),
                _FreeBanner(onTap: () => _go(_contact)),
                _Groups(key: _groups, wide: wide),
                _Membership(key: _membership, wide: wide, onJoin: () => _go(_contact)),
                _Events(key: _events, wide: wide),
                _Gallery(key: _gallery, wide: wide),
                _Testimonials(wide: wide),
                _Contact(key: _contact, wide: wide),
                const _Footer(),
              ],
            ),
          ),
          _NavBar(
            wide: wide,
            onLogo: () => _scroll.animateTo(0, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut),
            items: {
              'Sessions': () => _go(_sessions),
              'Groups': () => _go(_groups),
              'Membership': () => _go(_membership),
              'Events': () => _go(_events),
              'Gallery': () => _go(_gallery),
            },
            onJoin: () => _go(_contact),
          ),
        ],
      ),
    );
  }
}

// ---- Nav -------------------------------------------------------------------
class _NavBar extends StatelessWidget {
  final bool wide;
  final VoidCallback onLogo;
  final Map<String, VoidCallback> items;
  final VoidCallback onJoin;
  const _NavBar({required this.wide, required this.onLogo, required this.items, required this.onJoin});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: kCream.withOpacity(0.92),
        border: const Border(bottom: BorderSide(color: Color(0x11000000))),
      ),
      padding: EdgeInsets.symmetric(horizontal: wide ? 40 : 18),
      child: Row(
        children: [
          InkWell(onTap: onLogo, child: const _Logo()),
          const Spacer(),
          if (wide)
            ...items.entries.map((e) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: TextButton(
                    onPressed: e.value,
                    style: TextButton.styleFrom(foregroundColor: kInk),
                    child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                )),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onJoin,
            style: FilledButton.styleFrom(
              backgroundColor: kOrange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
            child: const Text('Join us', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(color: kForest, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: const Icon(Icons.directions_run, color: kLime, size: 22),
      ),
      const SizedBox(width: 10),
      const Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text('COWBRIDGE MOOVERS',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 0.5, color: kForest, height: 1)),
        Text('Running Club · Vale of Glamorgan', style: TextStyle(fontSize: 10.5, color: kMuted)),
      ]),
    ]);
  }
}

// ---- Hero ------------------------------------------------------------------
class _Hero extends StatelessWidget {
  final VoidCallback onJoin, onNew;
  final bool wide;
  const _Hero({required this.onJoin, required this.onNew, required this.wide});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: wide ? 620 : 560,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/hero.png', fit: BoxFit.cover),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xE60B2417), Color(0x66102A1B), Color(0x22000000)],
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 640),
              padding: EdgeInsets.symmetric(horizontal: wide ? 48 : 22),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _pill('WELSH ATHLETICS AFFILIATED · EST. 2014'),
                  const SizedBox(height: 18),
                  Text('Run the Vale.\nTogether.',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: wide ? 58 : 40,
                          height: 1.02,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1)),
                  const SizedBox(height: 18),
                  const Text(
                    'Cowbridge’s friendliest running club. From your very first jog to your fastest marathon — '
                    'coached sessions, glorious countryside routes, and a community that runs with you.',
                    style: TextStyle(color: Colors.white70, fontSize: 17, height: 1.5),
                  ),
                  const SizedBox(height: 28),
                  Wrap(spacing: 14, runSpacing: 12, children: [
                    FilledButton(
                      onPressed: onJoin,
                      style: FilledButton.styleFrom(
                        backgroundColor: kOrange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                      ),
                      child: const Text('Join a session  →', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    ),
                    OutlinedButton(
                      onPressed: onNew,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                      ),
                      child: const Text('New to running?', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                  ]),
                  const SizedBox(height: 30),
                  Wrap(spacing: 26, runSpacing: 12, children: const [
                    _Stat('180+', 'members'),
                    _Stat('3', 'sessions / week'),
                    _Stat('All', 'paces welcome'),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.16), borderRadius: BorderRadius.circular(20)),
        child: Text(t, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
      );
}

class _Stat extends StatelessWidget {
  final String big, small;
  const _Stat(this.big, this.small);
  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(big, style: const TextStyle(color: kLime, fontSize: 26, fontWeight: FontWeight.w900)),
      Text(small, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
    ]);
  }
}

// ---- Section scaffold ------------------------------------------------------
class _Section extends StatelessWidget {
  final String? eyebrow, title, intro;
  final Widget child;
  final Color bg;
  final bool wide;
  const _Section({this.eyebrow, this.title, this.intro, required this.child, this.bg = kCream, required this.wide, super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: bg,
      padding: EdgeInsets.symmetric(horizontal: wide ? 48 : 22, vertical: wide ? 84 : 56),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (eyebrow != null)
              Text(eyebrow!.toUpperCase(),
                  style: const TextStyle(color: kGreen, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 12.5)),
            if (title != null) ...[
              const SizedBox(height: 10),
              Text(title!, style: TextStyle(fontSize: wide ? 40 : 30, fontWeight: FontWeight.w900, height: 1.05, letterSpacing: -0.5)),
            ],
            if (intro != null) ...[
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Text(intro!, style: const TextStyle(fontSize: 17, color: kMuted, height: 1.55)),
              ),
            ],
            SizedBox(height: title != null ? 40 : 0),
            child,
          ]),
        ),
      ),
    );
  }
}

class _WelcomeBand extends StatelessWidget {
  final bool wide;
  const _WelcomeBand({required this.wide});
  @override
  Widget build(BuildContext context) {
    return _Section(
      wide: wide,
      bg: kForest,
      child: Flex(
        direction: wide ? Axis.horizontal : Axis.vertical,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _flexChild(wide, 3, const Text(
            'We’re a club, not a clique.',
            style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900, height: 1.1),
          )),
          SizedBox(width: wide ? 40 : 0, height: wide ? 0 : 18),
          _flexChild(wide, 4, const Text(
              'Cowbridge Moovers started with a handful of friends meeting at the Town Hall on a Tuesday night. '
              'A decade on we’re 180-strong — sofa-starters, parkrun regulars, trail addicts and marathon chasers, '
              'all sharing the same lanes, the same coffee stop, and the same welcome. Whatever your pace, '
              'there’s a group here already looking forward to running with you.',
              style: TextStyle(color: Colors.white70, fontSize: 16.5, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}

// ---- Sessions --------------------------------------------------------------
class _Sessions extends StatelessWidget {
  final bool wide;
  const _Sessions({super.key, required this.wide});
  @override
  Widget build(BuildContext context) {
    final data = [
      ['Tuesday', 'Track & Intervals', '6:30pm', 'Cowbridge Rec', 'Structured speedwork in pace groups — the fun kind of hard. Great for building sharpness.', Icons.timer_outlined],
      ['Thursday', 'Road & Tempo', '7:00pm', 'Town Hall steps', '5–8 miles on the Vale’s quiet lanes, split into pace-led groups so no one runs alone.', Icons.route_outlined],
      ['Sunday', 'Trails & Long Run', '9:00am', 'Rotating trailheads', 'Sociable long run on coast paths and green lanes, finished with a well-earned coffee.', Icons.terrain_outlined],
    ];
    return _Section(
      wide: wide,
      eyebrow: 'Weekly sessions',
      title: 'Three runs a week,\nevery week',
      intro: 'Turn up to any of them — no need to book. Groups are always split by pace, and there’s a leader at the back as well as the front.',
      child: Wrap(
        spacing: 22,
        runSpacing: 22,
        children: data
            .map((d) => _card(d, wide, MediaQuery.of(context).size.width - 44))
            .toList(),
      ),
    );
  }

  Widget _card(List d, bool wide, double full) {
    return Container(
      width: wide ? 340 : full,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x11000000)),
        boxShadow: const [BoxShadow(color: Color(0x0F14432B), blurRadius: 24, offset: Offset(0, 12))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: kGreen.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(d[5] as IconData, color: kGreen),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: kForest, borderRadius: BorderRadius.circular(20)),
            child: Text(d[2] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
          ),
        ]),
        const SizedBox(height: 18),
        Text((d[0] as String).toUpperCase(), style: const TextStyle(color: kOrange, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 12)),
        const SizedBox(height: 4),
        Text(d[1] as String, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        Row(children: [
          const Icon(Icons.place_outlined, size: 16, color: kMuted),
          const SizedBox(width: 6),
          Text(d[3] as String, style: const TextStyle(color: kMuted, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 14),
        Text(d[4] as String, style: const TextStyle(color: kMuted, height: 1.5, fontSize: 14.5)),
      ]),
    );
  }
}

class _FreeBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _FreeBanner({required this.onTap});
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 900;
    return Container(
      color: kCream,
      padding: EdgeInsets.symmetric(horizontal: wide ? 48 : 22, vertical: 8),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [kGreen, kForest]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Flex(
              direction: wide ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _flexChild(wide, 1, const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Your first session is on us.',
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                  SizedBox(height: 6),
                  Text('Come along, try a run, meet the club. No kit, no commitment, no pressure.',
                      style: TextStyle(color: Colors.white70, fontSize: 15)),
                ])),
                SizedBox(width: wide ? 20 : 0, height: wide ? 0 : 16),
                FilledButton(
                  onPressed: onTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: kOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text('Come and try  →', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---- Groups ----------------------------------------------------------------
class _Groups extends StatelessWidget {
  final bool wide;
  const _Groups({super.key, required this.wide});
  @override
  Widget build(BuildContext context) {
    final data = [
      ['Couch to 5K', 'Never run before? Perfect.', 'Our 8-week beginners’ programme walks-and-jogs you all the way to a full 5K, with a qualified leader every step.', 'assets/images/beginners.png', kLime],
      ['Improvers · 5K–10K', 'Build your first 10K', 'Ready for more? Grow your distance and confidence with structured, friendly sessions built around you.', null, kGreen],
      ['Distance & Trail', 'Half, marathon & off-road', 'Long-run crews, coast-path adventures and race build-ups for those chasing the bigger stuff.', 'assets/images/trail.png', kForest],
      ['Speed Squad', 'Race the leagues', 'Competitive track and road training for members racing Welsh leagues and club championships.', null, kOrange],
    ];
    return _Section(
      wide: wide,
      bg: const Color(0xFFF2F0E8),
      eyebrow: 'Find your group',
      title: 'A group for every\nkind of runner',
      intro: 'You’re never locked in — move between groups as you grow, or dip into whichever suits your week.',
      child: Wrap(
        spacing: 22,
        runSpacing: 22,
        children: data.map((d) => _groupCard(d, wide, MediaQuery.of(context).size.width - 44)).toList(),
      ),
    );
  }

  Widget _groupCard(List d, bool wide, double full) {
    final img = d[3] as String?;
    return Container(
      width: wide ? 540 : full,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0x0F14432B), blurRadius: 24, offset: Offset(0, 12))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          width: 8,
          color: d[4] as Color,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(d[0] as String, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(d[1] as String, style: TextStyle(color: d[4] as Color, fontWeight: FontWeight.w800, fontSize: 13.5)),
              const SizedBox(height: 12),
              Text(d[2] as String, style: const TextStyle(color: kMuted, height: 1.5, fontSize: 14.5)),
            ]),
          ),
        ),
        if (img != null && wide)
          ClipRRect(
            child: Image.asset(img, width: 150, height: 170, fit: BoxFit.cover),
          ),
      ]),
    );
  }
}

// ---- Membership ------------------------------------------------------------
class _Membership extends StatelessWidget {
  final bool wide;
  final VoidCallback onJoin;
  const _Membership({super.key, required this.wide, required this.onJoin});
  @override
  Widget build(BuildContext context) {
    final perks = [
      'Welsh Athletics competition licence included',
      'All coached sessions, every week',
      'Discounted race entries & club championship',
      'Members-only socials, awards night & trips',
      'Optional club vest & kit',
      'A friendly leader on every run',
    ];
    return _Section(
      wide: wide,
      eyebrow: 'Membership',
      title: 'Everything in,\none simple price',
      child: Flex(
        direction: wide ? Axis.horizontal : Axis.vertical,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _flexChild(wide, 5, Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: perks
                  .map((p) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Icon(Icons.check_circle, color: kGreen, size: 22),
                          const SizedBox(width: 12),
                          Expanded(child: Text(p, style: const TextStyle(fontSize: 16, height: 1.4))),
                        ]),
                      ))
                  .toList(),
            ),
          ),
          SizedBox(width: wide ? 40 : 0, height: wide ? 0 : 28),
          _flexChild(wide, 4, Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [kForest, Color(0xFF0C2C1B)]),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('ANNUAL MEMBERSHIP', style: TextStyle(color: kLime, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 12)),
                const SizedBox(height: 14),
                Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: const [
                  Text('£25', style: TextStyle(color: Colors.white, fontSize: 52, fontWeight: FontWeight.w900, height: 1)),
                  SizedBox(width: 8),
                  Text('/ year', style: TextStyle(color: Colors.white70, fontSize: 16)),
                ]),
                const SizedBox(height: 8),
                const Text('Less than 50p a week. First session always free.',
                    style: TextStyle(color: Colors.white70, fontSize: 14.5, height: 1.5)),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onJoin,
                    style: FilledButton.styleFrom(
                      backgroundColor: kOrange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: const Text('Become a Moover', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ---- Events ----------------------------------------------------------------
class _Events extends StatelessWidget {
  final bool wide;
  const _Events({super.key, required this.wide});
  @override
  Widget build(BuildContext context) {
    final data = [
      ['JUL', 'Vale Trail Series', 'Summer evenings · off-road', 'Our own midweek trail races across the Vale — all abilities, medals and mud guaranteed.'],
      ['SEP', 'Cowbridge 10K', 'Town centre · road race', 'The club’s flagship day. We marshal it, run it, and cheer every finisher down the High Street.'],
      ['OCT', 'Cardiff Half Marathon', 'Club team & coach', 'A big Moovers turnout every year — train together, travel together, celebrate together.'],
      ['DEC', 'Championship & Awards', 'Social · celebration', 'End-of-year presentation night: club champions crowned, PBs toasted, everyone invited.'],
    ];
    return _Section(
      wide: wide,
      bg: const Color(0xFFF2F0E8),
      eyebrow: 'What’s on',
      title: 'The 2026 season',
      intro: 'A year of racing, adventures and the occasional cake. Members get first dibs and discounts on everything.',
      child: Column(
        children: data
            .map((d) => Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0x11000000)),
                  ),
                  child: Flex(
                    direction: wide ? Axis.horizontal : Axis.vertical,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: kForest, borderRadius: BorderRadius.circular(14)),
                        child: Text(d[0] as String, style: const TextStyle(color: kLime, fontWeight: FontWeight.w900, fontSize: 18)),
                      ),
                      SizedBox(width: wide ? 22 : 0, height: wide ? 0 : 14),
                      _flexChild(wide, 1, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(d[1] as String, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 3),
                          Text(d[2] as String, style: const TextStyle(color: kOrange, fontWeight: FontWeight.w700, fontSize: 13)),
                          const SizedBox(height: 8),
                          Text(d[3] as String, style: const TextStyle(color: kMuted, height: 1.5, fontSize: 14.5)),
                        ]),
                      ),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }
}

// ---- Gallery ---------------------------------------------------------------
class _Gallery extends StatelessWidget {
  final bool wide;
  const _Gallery({super.key, required this.wide});
  @override
  Widget build(BuildContext context) {
    final imgs = ['assets/images/hero.png', 'assets/images/beginners.png', 'assets/images/trail.png'];
    return _Section(
      wide: wide,
      eyebrow: 'Life at the club',
      title: 'Faces of the Moovers',
      child: Wrap(
        spacing: 18,
        runSpacing: 18,
        children: imgs
            .map((p) => ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(p, width: wide ? 360 : MediaQuery.of(context).size.width - 44, height: 240, fit: BoxFit.cover),
                ))
            .toList(),
      ),
    );
  }
}

// ---- Testimonials ----------------------------------------------------------
class _Testimonials extends StatelessWidget {
  final bool wide;
  const _Testimonials({required this.wide});
  @override
  Widget build(BuildContext context) {
    final data = [
      ['“I joined not knowing a soul. These are now my closest friends — and I’ve run two marathons I never thought possible.”', 'Sarah W.', 'Member since 2021'],
      ['“The Couch-to-5K group got me off the sofa and across my first 10K finish line. Life-changing, honestly.”', 'Dai R.', 'Improvers group'],
      ['“Coached Tuesdays took four minutes off my parkrun PB in a season. Brilliant club, brilliant people.”', 'Priya K.', 'Speed Squad'],
    ];
    return _Section(
      wide: wide,
      bg: kForest,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('WHY MOOVERS', style: TextStyle(color: kLime, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 12.5)),
        const SizedBox(height: 10),
        Text('In their own words', style: TextStyle(color: Colors.white, fontSize: wide ? 40 : 30, fontWeight: FontWeight.w900)),
        const SizedBox(height: 40),
        Wrap(
          spacing: 22,
          runSpacing: 22,
          children: data
              .map((d) => Container(
                    width: wide ? 350 : MediaQuery.of(context).size.width - 44,
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(18)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.format_quote, color: kLime, size: 30),
                      const SizedBox(height: 12),
                      Text(d[0] as String, style: const TextStyle(color: Colors.white, fontSize: 15.5, height: 1.6)),
                      const SizedBox(height: 18),
                      Text(d[1] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                      Text(d[2] as String, style: const TextStyle(color: Colors.white54, fontSize: 12.5)),
                    ]),
                  ))
              .toList(),
        ),
      ]),
    );
  }
}

// ---- Contact ---------------------------------------------------------------
class _Contact extends StatelessWidget {
  final bool wide;
  const _Contact({super.key, required this.wide});
  @override
  Widget build(BuildContext context) {
    return _Section(
      wide: wide,
      eyebrow: 'Come and run',
      title: 'Your first run is\nwaiting',
      intro: 'Just turn up to any session, or drop us a line and we’ll meet you there. We’ll be the ones in green.',
      child: Flex(
        direction: wide ? Axis.horizontal : Axis.vertical,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _flexChild(wide, 5, Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
              _ContactRow(Icons.place_outlined, 'Where we meet', 'Cowbridge Town Hall & Rec, High Street, Cowbridge CF71'),
              _ContactRow(Icons.mail_outline, 'Email', 'hello@cowbridgemoovers.club'),
              _ContactRow(Icons.directions_run, 'Bring', 'Trainers and a smile — that’s it for your first run'),
              _ContactRow(Icons.favorite_outline, 'Find us on', 'Strava · Instagram · Facebook — @cowbridgemoovers'),
            ]),
          ),
          SizedBox(width: wide ? 40 : 0, height: wide ? 0 : 28),
          _flexChild(wide, 4, Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0x11000000)),
                boxShadow: const [BoxShadow(color: Color(0x0F14432B), blurRadius: 24, offset: Offset(0, 12))],
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Say hello', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                const Text('We reply within a day and match you to the right group.', style: TextStyle(color: kMuted, fontSize: 14)),
                const SizedBox(height: 18),
                const _Field('Your name'),
                const SizedBox(height: 12),
                const _Field('Email'),
                const SizedBox(height: 12),
                const _Field('Roughly, how far can you run today?'),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                      backgroundColor: kForest,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: const Text('Send & get running', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String title, body;
  const _ContactRow(this.icon, this.title, this.body);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(color: kGreen.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: kGreen, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 3),
            Text(body, style: const TextStyle(color: kMuted, height: 1.4, fontSize: 14.5)),
          ]),
        ),
      ]),
    );
  }
}

class _Field extends StatelessWidget {
  final String hint;
  const _Field(this.hint);
  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF4F2EC),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      ),
    );
  }
}

// ---- Footer ----------------------------------------------------------------
class _Footer extends StatelessWidget {
  const _Footer();
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 900;
    return Container(
      width: double.infinity,
      color: const Color(0xFF0B1D12),
      padding: EdgeInsets.symmetric(horizontal: wide ? 48 : 22, vertical: 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 34, height: 34,
                decoration: const BoxDecoration(color: kGreen, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const Icon(Icons.directions_run, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              const Text('Cowbridge Moovers Running Club',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
            ]),
            const SizedBox(height: 14),
            const Text('Welsh Athletics affiliated · Vale of Glamorgan · Est. 2014',
                style: TextStyle(color: Colors.white54, fontSize: 13)),
            const SizedBox(height: 6),
            const Text('© 2026 Cowbridge Moovers. Made with cwtch and a lot of coffee.',
                style: TextStyle(color: Colors.white38, fontSize: 12)),
          ]),
        ),
      ),
    );
  }
}
