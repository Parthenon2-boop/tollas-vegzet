# Állati Balhé – fejlesztés és kiadás (folytatáshoz másik gépen)

Godot 4.7.2 (GDScript, GL Compatibility). A buildek a GitHub Actionsön készülnek, helyben nem kell Godot.

## Gyors indulás másik gépen

```
git clone https://github.com/Parthenon2-boop/tollas-vegzet.git
git clone https://github.com/Parthenon2-boop/birodalom.git      # a honlap (docs/) és a ParthLauncher
```

A Claude Code-nak elég annyit mondani: „folytasd az Állati Balhét”, és ezt a fájlt olvassa el először.

## Belső nevek (szándékosan maradtak a régiek)

A játék neve mindenhol **Állati Balhé**, de a belső azonosítók a régiek, mert a launcher,
a mentések és a telepített példányok ezekre épülnek:

- tároló: `Parthenon2-boop/tollas-vegzet`, launcher-kulcs: `tollas_vegzet`
- adatmappa (1.5.2-től): `project.godot` → `config/custom_user_dir_name="Godot/app_userdata/Állati Balhé"`
  (ide írja a launcher a `fiok.json`-t). A régi „Tollas Végzet” mappát az `Adat` autoload induláskor átveszi
  és törli; a launcher (60-tól) amíg a régi mappa létezik, oda is írja a `fiok.json`-t.
- Windows-exe (1.5.2-től): `AllatiBalhe.exe`; a launcher telepítési mappája `AllatiBalhe` (a régi `TollasVegzet`
  mappát átnevezi, az asztali parancsikont átállítja)
- Android-csomag: `com.parthenon2.tollasvegzet` – NEM változtatható: más azonosítóval a telefon új appnak látná,
  a régit nem frissítené (a kijelzett név már „Állati Balhé”)

## Kiadás

1. Verzió növelése: `project.godot` (`config/version`) és `scripts/main.gd` (`VERZIO`).
2. Commit, push, majd címke: `git tag vX.Y.Z && git push origin vX.Y.Z`.
3. Az Actions (`.github/workflows/kiadas.yml`) elkészíti: `allati_balhe-windows.zip`, `-macos.zip`,
   `-web.zip`, `-android.apk` → GitHub-kiadás. Van füstpróba (szkripthiba esetén megáll).
4. **Webes változat a honlapra:** a `allati_balhe-web.zip` tartalmát a `birodalom` tároló
   `docs/jatek/allati-balhe/` mappájába kell másolni, commit + push (GitHub Pages).
5. Az APK-t a honlap a `releases/latest/download/allati_balhe-android.apk` címről tölti le.

Online játék: ha a pakli vagy az üzenetek változnak, `scripts/halo.gd` `PROTOKOLL` értékét növelni kell
(a régi és új változat nem keveredhet).

## Android aláírás

Az APK-t a tároló titkai írják alá: `ANDROID_KEYSTORE_B64`, `ANDROID_KEYSTORE_PASS`
(Settings → Secrets and variables → Actions). A kulcs eredetije az első gépen:
`C:\Users\parth\.tollas-vegzet-kulcs\` – **mentsd el biztos helyre** (nem a tárolóba!).
Ugyanaz a kulcs kell minden kiadáshoz, különben a telefonok nem frissítik a telepített játékot.
Ha a titkok megvannak a GitHubon, másik gépen nincs vele teendő.

## Honlap

- A játék oldala: `birodalom/docs/allati-balhe.html` (hu/en/de, `data-i18n` kulcsok az oldal alján).
- A régi címek (`tollas-vegzet.html`, `jatek/tollas-vegzet/`) átirányítanak az újakra.
- A főoldali kártya: `birodalom/docs/index.html`, `id="jatek-allati"`.

## Launcher

A ParthLauncher a `birodalom/launcher/` mappában van. Megjelenített név: `launcher.gd` GAMES listája.
Launcher-kiadásnál a `launcher/VERSION.txt` és a `LAUNCHER_BUILD` növelése ugyanabba a commitba kerüljön,
mint a `birodalom` címke (`vX.YY`).

## Buktatók

- A webes beépített betűből hiányzik a `→` (helyette `»`).
- A GitHub API névtelenül óránként 60 kérést enged: a build állapotát a kiadási fájl URL-jével érdemes
  figyelni (HTTP 302 = kész).
- Képek: `art/<állat>/kard|varazs|pajzs|vedo|halott.webp`.
- Hátterek (1.6-tól): 10 kocsma `art/kocsma/<ital>.webp` (1600×900, a zászló ÜRES), meccsenként véletlenül más
  (`a["kocsma"]`, az állapottal megy a vendégeknek). A zászlóra a játék rajzolja az állat címerét
  (`art/cimer/<állat>.webp`); a zászló helye kocsmánként a `scripts/hatter.gd` `KOCSMAK` listájában.
- Állathangok: `audio/<állat>_kot1-3.wav` és `_kukorek.wav` (programból szintetizálva), a `Hang` a `Rajz.allat` szerint választ.
- A dobált tárgyak (tojás, konzerv, halszálka, csont) rajza: `Rajz.targy` / `Rajz.loccs`.

## Online hitelesítés (PROTOKOLL 4-től)

A szoba üzenetei a Supabase-továbbítón át mindenkihez eljutnak, ezért a játékos-azonosító nem lehet titok.
Minden gépnek saját RSA-kulcspárja van (`user://jatekos_kulcs.key`, első online belépéskor készül);
az azonosító a nyilvános kulcs lenyomata (`scripts/alairas.gd`). A vendég a belépéskor a nyilvános kulcsot küldi,
a lépéseit, figuraváltását és életjelét aláírja (szobakód + azonosító + növekvő sorszám + tartalom),
a gazda a beültetéskor eltett kulccsal ellenőrzi. Újracsatlakozás és a mentett online játék folytatása így is megy
(a kulcs a gazda mentésében is benne van). A gazda üzeneteit (állapot, lobbi) a vendégek nem ellenőrzik.

## Próbák

```
godot --headless --audio-driver Dummy --path . -s res://tests/teszt.gd
```
Aláírás/hamis lépés, gazda-üzenetkezelő, biztonságos mentés (.tmp → átnevezés, .bak), sérült mentés, címek.
Valódi szobán át: `godot --headless --audio-driver Dummy --path . -- --proba-gazda=KOD` és ugyanez `--proba-vendeg=KOD`
(belépett fiók kell). Utána a módosult `*.import` fájlokat vissza kell állítani.
