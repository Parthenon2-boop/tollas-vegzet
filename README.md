# Tollas Végzet

Csirkés kártyacsata 2–4 játékosnak a kocsmaasztalnál (Godot 4.7.2, GDScript, GL Compatibility).
Gép ellen, egy gépen vagy online. Játszható a böngészőben és a ParthLauncherből.

- `scripts/szabaly.gd` – a szabályok és a gépi játékos
- `scripts/main.gd` – a felület, az asztal és a játszma menete
- `scripts/halo.gd` – online szobák (Supabase Realtime, privát `tv-<kód>` csatornák)
- `scripts/fiok.gd` – a fiók tokenje (launcher: `fiok.json`, böngésző: a honlap belépése)
- `server/schema_tollas_vegzet_szoba.sql` – a szobák szabálya (Supabase SQL Editorban kell lefuttatni)

Kiadás: `git tag vX.Y && git push origin vX.Y` – a GitHub Actions elkészíti a Windows-, macOS- és webes csomagot.

A forrás 2026-11-29-én a közzétett 1.0-s játékcsomagból lett visszaállítva (a megjegyzések nagy része akkor elveszett).
