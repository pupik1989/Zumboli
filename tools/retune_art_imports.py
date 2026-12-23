"""Retunes the art import settings for phone memory and app size (see docs/09-roadmap.md,
Phase 6): full-screen pictures are GPU-compressed (VRAM), at full size or at the size in
FULL_SCREEN_CAP, the Adventure path's painted pages are WebP at PAGE_QUALITY, sprites drawn small get a
size cap and are stored as lossy WebP (quality LOSSY_QUALITY: about 4x smaller in the app than
lossless, same memory once loaded), and mipmaps are off everywhere (no node uses a mipmap filter).
The app icons (app/) stay lossless.
Run after adding art, then reimport:  python3 tools/retune_art_imports.py .
Safe to run again: it never loosens or tightens a sprite's size cap that is already set."""
import glob, os, re, struct, sys

ROOT = sys.argv[1]
FULL_SCREEN = [  # GPU-compressed (VRAM)
    r"backgrounds/(B-01|B-02|R-0\d)", r"menu/C-07", r"path/D-0[1-5]_", r"path/D-06",
    r"sorting/G-01", r"space/E-01", r"stopgo/F-01", r"stories/.*/S[FSV]-(\d\d|H)_",
]
FULL_SCREEN_CAP = [  # (pattern, max side) for full-screen pictures that need less than their full size
    (r"stories/", 1600),
    # Only ever shown as a small blurred copy (SoftArt).
    (r"(B-02w?_|G-01w?_|E-01w?_|F-01w?_)", 1024),
    # Wide pictures: the app is held upright, so only a wide window on a computer shows these.
    (r"backgrounds/R-0\dw_", 1024),
]
PAGES = r"path/(D-1[0-3]\d_page|S-)"  # the path's pages and the joins between them: full size
PAGE_QUALITY = "0.75"
CAP = [  # (pattern, max side) for pictures that had no small cap yet
    (r"app/", None),  # app icons and splash: used by the icon builder, leave alone
    (r"(B-03_menu_cloud|C-62_map_train|C-70_map_cloud|D-93_shooting_star|L-42_rail|L-23_hedge|I-08_progress_bar|H-10_dots)", 768),
    (r"(I-10_summary_panel|L-22_maze_ground|L-30_tower_base|L-50_mirror_line)", 1024),
    (r".", 512),
]  # a new full-screen picture belongs in FULL_SCREEN; a sprite drawn big needs its own CAP line
LOSSY_QUALITY = "0.85"
changed = {"vram": 0, "cap": 0, "mip": 0, "lossy": 0, "page": 0}
for png in glob.glob(os.path.join(ROOT, "assets/art/**/*.png"), recursive=True):
    rel = os.path.relpath(png, os.path.join(ROOT, "assets/art"))
    imp = png + ".import"
    if rel.startswith("_") or not os.path.exists(imp):
        continue
    text = open(imp).read()
    before = text
    if "mipmaps/generate=true" in text:
        text = text.replace("mipmaps/generate=true", "mipmaps/generate=false"); changed["mip"] += 1
    if any(re.search(p, rel) for p in FULL_SCREEN):
        if "compress/mode=2" not in text:
            text = re.sub(r"compress/mode=\d", "compress/mode=2", text); changed["vram"] += 1
        for pattern, cap in FULL_SCREEN_CAP:
            if re.search(pattern, rel):
                if f"process/size_limit={cap}\n" not in text:
                    text = re.sub(r"process/size_limit=\d+", f"process/size_limit={cap}", text); changed["cap"] += 1
                break
    elif re.search(PAGES, rel):
        text = re.sub(r"compress/mode=\d", "compress/mode=1", text)
        text = re.sub(r"compress/lossy_quality=[0-9.]+", "compress/lossy_quality=" + PAGE_QUALITY, text); changed["page"] += 1
    else:
        w, h = struct.unpack(">II", open(png, "rb").read(24)[16:24])
        limit = int(re.search(r"process/size_limit=(\d+)", text).group(1))
        for pattern, cap in CAP:
            if re.search(pattern, rel):
                if cap and max(w, h) > cap and limit == 0:
                    text = re.sub(r"process/size_limit=\d+", f"process/size_limit={cap}", text); changed["cap"] += 1
                break
        if not rel.startswith("app/") and "compress/mode=1" not in text:
            text = re.sub(r"compress/mode=\d", "compress/mode=1", text); changed["lossy"] += 1
        text = re.sub(r"compress/lossy_quality=[0-9.]+", "compress/lossy_quality=" + LOSSY_QUALITY, text)
    if text != before:
        open(imp, "w").write(text)
# The monsters' animation sheets (MonsterClips) are WebP already: lossy in the app too, at full size.
for webp in glob.glob(os.path.join(ROOT, "assets/art/guide/anim/*.webp")):
    imp = webp + ".import"
    if not os.path.exists(imp):
        continue
    before = open(imp).read()
    text = re.sub(r"compress/mode=\d", "compress/mode=1", before)
    text = re.sub(r"compress/lossy_quality=[0-9.]+", "compress/lossy_quality=" + LOSSY_QUALITY, text)
    if text != before:
        open(imp, "w").write(text); changed["lossy"] += 1
print(changed)
