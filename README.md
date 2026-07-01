# Cowbridge Moovers Running Club

A demo marketing website for a fictional running club in the Vale of Glamorgan, Wales.
Built autonomously with Flutter (web) + Higgsfield-generated imagery.

## Structure
- `site/`    — the club website (Flutter web). Content, design & copy decided by the build agent.
- `tracker/` — a live build-progress dashboard (Flutter web) that polls `progress.json`.
- `progress.json` — shared progress state the tracker renders.
- `update_progress.sh` — syncs progress.json into the tracker's served dir.

## Run locally
```bash
export PATH="$HOME/flutter/bin:$PATH"
# Club site
cd site && flutter build web --release
python3 -m http.server 8898 --directory build/web    # → http://localhost:8898
# Progress tracker
cd ../tracker && flutter build web --release
python3 -m http.server 8899 --directory build/web    # → http://localhost:8899
```

## Design system
- Palette: deep Welsh forest green `#14432B`, club green `#1E9E57`, lime `#7FD15A`, energy orange `#F97316`, cream `#FBF9F3`.
- Voice: warm, inclusive, community-first ("we’re a club, not a clique").
- Responsive: desktop / mobile via a 900px breakpoint.

## Imagery
Three hero/section images generated with Higgsfield (nano-banana), downloaded to `site/assets/images/`.

## Sections
Hero · Welcome · Weekly sessions · First-session-free banner · Ability groups ·
Membership · 2026 events · Gallery · Testimonials · Contact/join · Footer.

_Fictional club; placeholder contact details. Made as a skills demo._
