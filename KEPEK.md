# Állati Balhé – képlista a ChatGPT-hez

> **1.6:** a hátterek helyett 10 kocsma (`art/kocsma/`, üres zászlóval) és 4 címer (`art/cimer/`) van; a lenti zászló-/háttér-részek már nem érvényesek.

> **1.4: elkészült** – a 3 állat (mosómedve, macska, kutya) 5-5 képe, a csirke `halott` képe és a figuránkénti hátterek (`art/hatter/kard|varazs|pajzs|vedo.webp`, a saját italoddal az előtérben). Az italikonok kikerültek a játékból, a `bar.webp` zászlaja már egyfejű csirke.

A játék ezeket a képeket automatikusan használja, ha a megadott néven bekerülnek a mappába
(a projekt `art` mappájába). Amíg egy kép nincs meg, a csirkés kép vagy egy
egyszerű rajz látszik helyette. Egy állat akkor választható a beállításokban, ha mind a négy
figurája (kard, varazs, pajzs, vedo) megvan.

**Hogyan:** a ChatGPT-ben töltsd fel stílusmintának az `art/kard.webp` képet (vagy egy képernyőképet a
játékból), és írd elé: *„Ebben a stílusban készíts…”*. Minden kép **PNG, átlátszó háttérrel,
négyzetes (1024×1024)**, a figura teljes alakos, középen.

Közös stílusmondat (minden prompt végére):
> Cute cartoon fantasy style, thick clean outlines, vibrant colors, soft shading, full body, centered,
> transparent background, no text, matching the attached reference image.

## Állatok (mindháromhoz 5 kép)

Mappa: `art/mosomedve/`, `art/macska/`, `art/kutya/`. Fájlnevek mindegyikben ugyanazok:

| Fájl | Szerep | Prompt (ÁLLAT helyére: raccoon / cat / dog) |
|---|---|---|
| `kard.png` | kardos (piros) | A brave ÁLLAT knight in silver armor with a red cape, raising a sword, determined angry face. |
| `varazs.png` | varázsló (kék) | A ÁLLAT wizard in a blue starry robe and pointed hat, holding a glowing staff, blue magic sparkles. |
| `pajzs.png` | pajzsos (sárga) | A sturdy ÁLLAT guard in golden-yellow armor holding a big wooden shield with a feather emblem. |
| `vedo.png` | varázsvédő (zöld) | A ÁLLAT druid in a green leaf cloak inside a glowing green protective magic bubble, swirling leaves. |
| `halott.png` | kiesés | The head of the same ÁLLAT knocked out, X-shaped eyes, tongue out, little stars and a bump on the head, funny not gory. |

## Csirke kiesés

| Fájl | Prompt |
|---|---|
| `art/halott.png` | The head of the cartoon chicken knight from the reference knocked out, X-shaped eyes, tongue out, little stars around, funny not gory. |

## Italok (a figurák mellett a portrén)

Mappa: `art/italok/`. Kicsiben látszanak, ezért legyen egyszerű, jól felismerhető.

| Fájl | Kié | Prompt |
|---|---|---|
| `bor.png` | kardos (piros) | A glass of red wine on a short stem, tavern style. |
| `palinka.png` | varázsló (kék) | A small shot glass of golden Hungarian pálinka (fruit brandy). |
| `sor.png` | pajzsos (sárga) | A wooden-handled glass mug of beer with thick white foam. |
| `abszint.png` | védő (zöld) | A glass of bright green absinthe with a slotted silver spoon and a sugar cube on top. |

## Háttér (zászló javítása)

Töltsd fel az `art/bar.webp` képet, és kérd: *„Edit this image: on the red banner on the wall, replace
the two-headed chicken with a single chicken with one head, same style and colors. Change nothing else.
Keep exactly 1600×900.”* Mentsd `art/bar.png` néven, és szólj: átállítom rá a játékot.

Ha kész vagy, szólj, és kiadom a játékot az új képekkel.
