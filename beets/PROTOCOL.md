# Music Library Management Protocol

> Library: `~/Music/Music_Library` (mostly FLAC; ALAC/m4a possible)
> Tools: **Meta** (manual tagging) + **beets** (ReplayGain, file layout, catalogue)
> Last updated: December 2026

---

## 1. Architecture: who does what

| Task | Tool | Reason |
|---|---|---|
| Tag editing (genre, titles, artwork) | **Meta** | Single source of truth. Manual control, genres picked from Rate Your Music. |
| ReplayGain (track + album) | **beets** (`replaygain` plugin, `ffmpeg` backend, targetlevel 89) | Computed automatically on import, or on demand. |
| File layout (`albumartist/Album (Year)/NN title.flac`) | **beets move** and import | The `paths:` template in the config is the canonical structure. |
| Catalogue / queries | **beets** (database `~/Music/beets.db`) | Queries, duplicates, audits. |

**Golden rule**: the files carry the truth (Meta tags + beets RG). The beets
database only follows them (`beet update`). beets never rewrites tags
(`import: write: no` in the config).

Config: `~/.config/beets/config.yaml` (annotated reference version lives in
the "beets-config" canvas).

---

## 2. New album

1. Put the album folder in the staging area (outside `Music_Library`).
2. **Tag in Meta**: titles, album artist, year, artwork, genre
   (picked by hand from https://rateyourmusic.com, one genre per album,
   short palette of roughly 20-30 genres for the whole library).
3. Import:
   ```bash
   beet import -A ~/Music/Music_Library
   ```
   `-A` = as-is: Meta tags are respected, no MusicBrainz lookup.
   The import copies files into the library at their canonical path,
   computes ReplayGain (track + album) and records them in the database.
   → No need to run `beet move` afterwards: the import already shelves everything.
4. If beets says "already in the library": answer **[S]kip new**.

**Incoming formats**: FLAC = canonical format. ALAC/m4a accepted as-is
(the ffmpeg backend handles it). DSD: no ReplayGain possible (see §4).
Variable bitrate between tracks of an album: **normal**, FLAC is VBR by
nature, no action.

---

## 3. Editing an album already in the database

1. **Edit in Meta** (genre, title, etc.).
2. Sync the database:
   ```bash
   beet update
   ```
3. If a tag used in the file path changed (artist, album, year, track/title),
   re-shelve the files:
   ```bash
   beet move -p    # dry run; run again without -p to apply
   ```
   For a simple genre change, `beet update` is enough.

---

## 4. ReplayGain: the rules

- **Backend: `ffmpeg`, `targetlevel: 89`, `overwrite: no`.** Final choice,
  empirically verified in December 2026: this backend produces the SAME
  values as rsgain (ReplayGain 2.0, -18 LUFS target) and as the historical
  metaflac loop, within 0.03 dB. The whole library is therefore already in
  this reference; existing albums must NOT be recalculated.
- **`overwrite: no`**: albums that already carry RG tags are never
  recomputed. RG is only computed on import (new albums) or via the
  `beet replaygain` command. `beet update` never computes anything.
- **The album gain must be identical across all tracks of an album.**
  If it varies from track to track, the album was processed file by file:
  recompute it.
- **Compute / recompute**:
  ```bash
  beet replaygain -f -w album:"Name"     # force one specific album
  beet replaygain                        # everything missing
  ```
- **Verify** (FLAC) — let beets give the path (glob-proof):
  ```bash
  p=$(beet ls -f '$path' album:"Name" | head -1)
  metaflac --show-tag=REPLAYGAIN_ALBUM_GAIN --show-tag=REPLAYGAIN_TRACK_GAIN "$p"
  ```
  Expected: constant album gain, varied track gains, all negative on this
  library (no clipping risk; PEAK tags are written).
- **DSD (dsf/dff)**: no ReplayGain possible (the computation assumes PCM).
  These albums stay without RG; if a PCM hi-res version exists, prefer it
  for everyday listening.
- **Reference history** (to understand the old values in the database):
  1. Old Picard RG plugin: different target, values around -6 dB in the
     historical database (anomaly, since overwritten in the files).
  2. `metaflac --add-replay-gain` loop: 89 dB reference, swept the whole
     library (around -8 dB).
  3. Since December 2026: beets ffmpeg backend targetlevel 89 = same values
     as rsgain RG 2.0. Convergence confirmed on the test album
     (АИГЕЛ "1190": -8.03 dB everywhere).
  The truth lives in the files; `beet update` aligns the database onto them.
- **rsgain as a fallback**: `rsgain easy ~/Music/Music_Library`
  (brew install rsgain) produces values interchangeable with the beets
  backend; only use it if beets is unavailable. It also handles albums with
  mixed sample rates.

---

## 5. Known pitfalls (2026 lessons)

### NFC/NFD: invisible renames
macOS writes filenames in decomposed Unicode (NFD), tags in composed form (NFC).
`beet move -p` may propose renames that look identical to the eye
(accents, Korean, Japanese). **This is normal and harmless: confirm.**
Afterwards all names are NFC, the portable form.

### Meta renames = ghost entries
Renaming a file in Meta moves the file, but beets keeps the old path in the
database. Symptom: `file not found ... skipping`, or `deleted` lines in
`beet update`. Cleanup:
```bash
beet ls -f '$id $path' | grep Music_Library   # list ghosts
beet remove 'path::Music_Library'             # drop dead paths
beet import -A ~/Music/Music_Library          # re-register the real files
```

### Duplicates on import
Always **[S]kip new** if the files are identical; **never Keep all**.

### Duplicate files outside the database (December 2026 lesson)
`beet duplicates` only compares **database entries**: files present on disk but
never registered are invisible to it. Symptom encountered: in the same album
folder, two "twin" files with different spellings (`06 22,23,24.flac` /
`06 222324.flac`, `Déjà` / `Deja`, stripped featuring punctuation), leftovers
from old moves run under different naming rules. Cleaned up on 2026-12-30:
12 sure duplicates quarantined then deleted (Laylow ×9, 이상은 ×2, MEZERG ×1).

**Prevention (final rules)**:
1. **One naming authority: beets.** No file is ever renamed or moved outside
   `beet import` / `beet move` (no renaming in Meta on library files, no
   Finder F2).
2. **One entry path: beets import.** Albums enter via `beet import -A` and
   nothing else (no drag-and-drop into Music_Library).
3. **Never interrupt an import/move mid-write**; when in doubt,
   `beet move -p` first.

**Reusable audit** (run after every import session, or once a month): the
`~/Music/audit_doublons` script crosses the database and the disk in NFC,
lists sure duplicates (outside the DB + byte-identical to a registered file)
and files to examine (covers, .lrc, PDF — never touched).
```bash
~/Music/audit_doublons                # audit only, changes nothing
~/Music/audit_doublons --quarantine   # moves sure duplicates to quarantine
```

### Old RG values in the database
RG values imported before December 2026 in the database (around -6 dB) differ
by ~2 dB from the files' values (around -8 dB): different old Picard target.
Do NOT "fix" the files to match the database: a `beet update` aligns the
database onto the files, which are correct.

---

## 6. Command cheat sheet

```bash
# Queries
beet ls 'genre:Experimental Hip Hop'
beet ls -f '$albumartist | $album | $genre' year:2020..
beet ls -a 'format:FLAC 24'        # hi-res albums

# Library health
beet duplicates                     # duplicates (DB entries only!)
~/Music/audit_doublons              # on-disk duplicates vs DB (audit only)
beet update -p                      # dry-run file/database drift

# Genres (all entered by hand via Meta, never automatically)
#   Palette: 20-30 genres max across the library, one genre per album,
#   source: https://rateyourmusic.com ("Primary Genre" field)
#   Specific > generic ("Noise Rock" rather than "Rock")
#   Consistency per artist (albums by the same artist share the genre)

# Albums covered by genre decisions (keep consistent):
#   Dis Fig "Purge"            -> Experimental Electronic
#   Laylow (3 albums)          -> Experimental Hip Hop
#   이상은 "공무도하가"           -> Art Pop (alternative: Folk Rock)
#   MEZERG "Chez Mezerg"        -> (mixed rates 44.1/48/96 kHz, per-track RG)
```

---

## 7. For an AI resuming this work

- File tags are the truth; the beets database is a cache to be resynced
  (`beet update`), never the other way around. Do not run `beet write`
  without being asked.
- Do not re-enable `import: write: yes`, `fetchart auto`, `embedart auto`.
  Every rollback overwrites manual decisions.
- **ReplayGain: `ffmpeg` backend, `targetlevel: 89`, `overwrite: no`, final
  choice, verified by a rsgain/beets/metaflac cross-test (convergence within
  0.03 dB).** Do not recompute the RG of existing albums; do not set
  `backend: bs1770` again (this backend no longer exists in recent beets) nor
  `metaflac` as backend (FLAC-only, fails on mixed-rate albums).
- The genre is never filled automatically (no `lastgenre`): the user picks it
  on RYM and enters it in Meta.
- All beets commands run against `~/.config/beets/config.yaml`
  (an annotated reference version exists in the "beets-config" canvas).
- Canonical path structure: `albumartist/Album (Year)/NN title.flac`,
  compilations in `Compilations/`, artwork `cover.jpg/png` at the album root.
- Variable bitrate between tracks: normal (FLAC VBR), do not "fix".
- Never rename/move a library file outside beets (anti-duplicate rule, see §5).
  When in doubt about on-disk duplicates: run `~/Music/audit_doublons` instead
  of cleaning by hand (NFD/NFC names defeat manual comparisons).
