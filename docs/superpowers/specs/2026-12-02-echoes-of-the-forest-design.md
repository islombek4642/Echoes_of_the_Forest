# Echoes of the Forest — dizayn

Sana: 2026-12-02  
Holat: ko‘rib chiqish uchun  
Manba: `12_ta_2d_oyin_loyihasi_toliq_texnik_topshiriq.docx`, 11-loyiha

## Maqsad

Bitta o‘yinchi uchun to‘liq o‘ynaladigan 2D metroidvania. Qahramon o‘zaro bog‘langan o‘rmon xonalarini aylanadi, to‘rtta qobiliyat oladi, yopiq yo‘llarni ochadi, sakkiz turdagi dushman va to‘rtta boss bilan jang qiladi, o‘nta questni tugatadi va ikkita yakundan biriga yetadi.

Muvaffaqiyat: ability gate o‘z tartibida ochiladi, xarita progressni ko‘rsatadi, har bir boss jangi tugaydi, asosiy yo‘lda softlock yo‘q, saqlangan o‘yin Title dan davom etadi.

## Cheklovlar

- Dvijok: Godot 4.x, GDScript. Loyiha papkasi `game/`.
- Platforma: Windows (ishlab chiqish va asosiy sinov). Eksport preseti Linux uchun ham yoziladi.
- O‘yinchi matnlari o‘zbekcha.
- Grafika va tovush loyiha ichida, original, piksel uslub. Tashqi pullik asset yo‘q.
- Multiplayer, mobil boshqaruv va konsol eksporti bu loyiha hajmiga kirmaydi.
- `AGENTS.md`: mantiq modullarga bo‘linadi, bitta skriptga butun o‘yin yig‘ilmaydi, maxfiy ma’lumot yo‘q.

## Yondashuv

Xonalar alohida sahna. Eshiklar qobiliyat yoki boss shartiga ega. Dushman, quest, dialog va xarita ma’lumoti `Resource` fayllarida. Harakat, jang, saqlash va o‘yin holati kontentdan ajralgan tizimlar.

## Arxitektura

Godot loyihasi `game/`. Repo ildizida hujjatlar va topshiriq qoladi.

```text
game/
  project.godot
  scenes/
    main/            title, pause, settings, ending
    rooms/           25 ta xona
    player/
    enemies/         8 arxetip + 4 boss
    objects/         eshik, save point, ziyoratgoh, lore, shard
    ui/              HUD, xarita, quest, dialog
  scripts/
    managers/        game state, audio, save, scene
    systems/         input, combat, abilities
    gameplay/        player, door, shrine, save point
    ai/              dushman va boss holatlari
    data/            resource skriptlari
  assets/
    sprites/
    audio/music/
    audio/sfx/
  data/
    rooms/
    enemies/
    quests/
    dialogue/
  docs/              GDD qisqasi loyiha ichida, asosiy spec repo docs/ da
```

Autoload:

| Nom | Vazifa |
|---|---|
| `GameState` | menyu, o‘yin, pauza, dialog, yakun |
| `SaveManager` | `user://settings.cfg` va `user://save.json` |
| `AudioManager` | musiqa va SFX bus, ovoz nol bo‘lsa jim |
| `QuestManager` | 10 quest holati va bitta faol maqsad |
| `WorldMap` | ochilgan xonalar va joriy xona |

Pauza `get_tree().paused` orqali fizika, dushman va taymerni to‘xtatadi. Pauza menyusi `PROCESS_MODE_WHEN_PAUSED`.

Ko‘rinish: bazaviy oyna 480×270, piksel-perfect masshtab, dastlabki oyna 1280×720. Kamera xona chegarasidan chiqmaydi.

## Qobiliyatlar

Tartib qat’iy. Keyingisi oldingisi olinmasdan ochilmaydi.

| Id | Nomi | Olinadigan xona | Ochadigan narsa |
|---|---|---|---|
| `double_jump` | Ikki marta sakrash | `g04` | `g05` yuqori shard va keyingi vertikal yo‘llar |
| `dash` | Dash | `c03` | `c04` dagi uzilish |
| `wall_climb` | Devorga tirmanish | `n02` | `n03` shaftasi |
| `special_attack` | Maxsus hujum | `h02` | qalqonli dushman va oxirgi bossning ochiq fazasi |

Ochilmagan qobiliyat tugmasi bosilsa, HUD da qisqa “hali ochilmagan” matni chiqadi. Ziyoratgoh bir marta ishlaydi va holat saqlanadi.

## Dunyo: 25 xona

Asosiy yo‘l chapdan o‘ngga. Har bir xonadan oldingisiga qaytish eshigi bor. Pastga tushish xona boshidagi maydonchaga qaytaradi, o‘lim emas. Asosiy eshik hech qachon o‘yinchi hali ololmaydigan qobiliyatni talab qilmaydi.

### Poyonsira o‘rmon

| Id | Nomi | Eshik | Ichidagi narsa |
|---|---|---|---|
| `g01` | Boshlanish | sharq `g02` | save, boshqaruv matni |
| `g02` | Yo‘lak | g‘arb `g01`, sharq `g03` | qovoq, ixtiyoriy shard |
| `g03` | O‘rmon cheti | g‘arb `g02`, sharq `g04` | kirish `q01` ni tugatadi |
| `g04` | Birinchi ziyoratgoh | g‘arb `g03`, sharq `g05` | double jump, save, `q02` |
| `g05` | Balandlik | g‘arb `g04`, sharq `g06` | pastki yo‘l ochiq; yuqori shard uchun double jump; lore 1, qovoq, ninachi |
| `g06` | Ildiz qo‘riqchisi | sharq `g07` faqat boss o‘lgach | boss |
| `g07` | Qo‘riqchi zali | g‘arb `g06`, sharq `c01` | save |

### Ildiz g‘orlari

| Id | Nomi | Eshik | Ichidagi narsa |
|---|---|---|---|
| `c01` | G‘or og‘zi | g‘arb `g07`, sharq `c02` | spor |
| `c02` | Tor yo‘lak | g‘arb `c01`, sharq `c03` | ildiz tish |
| `c03` | Dash ziyoratgohi | g‘arb `c02`, sharq `c04` | dash, save |
| `c04` | Uzilish | g‘arb `c03`, sharq `c05` | dash shart; tushsa xona boshiga; shard |
| `c05` | Spor xonasi | g‘arb `c04`, sharq `c06` | lore 2, shard, spor, ildiz tish |
| `c06` | Aks-sado | sharq `c07` faqat boss o‘lgach | boss |
| `c07` | G‘or chiqishi | g‘arb `c06`, sharq `n01` | save |

### Soyabon

| Id | Nomi | Eshik | Ichidagi narsa |
|---|---|---|---|
| `n01` | Soyabon etagi | g‘arb `c07`, sharq `n02` | shoxchi |
| `n02` | Tirmanish ziyoratgohi | g‘arb `n01`, sharq `n03` | wall climb, save |
| `n03` | Shaxta | g‘arb `n02`, sharq `n04` | wall climb shart; pastki yo‘l shafta boshiga qaytaradi; shard, barg |
| `n04` | Barglar | g‘arb `n03`, sharq `n05` | lore 3, shard, shoxchi, barg |
| `n05` | Shox qirol | sharq `n06` faqat boss o‘lgach | boss |
| `n06` | Soyabon chiqishi | g‘arb `n05`, sharq `h01` | save |

### Yurak

| Id | Nomi | Eshik | Ichidagi narsa |
|---|---|---|---|
| `h01` | Yurak yo‘lagi | g‘arb `n06`, sharq `h02` | qalqonli qo‘riqchi va aks-soya asosiy yo‘lni to‘sib qo‘ymaydi; shard |
| `h02` | Hujum ziyoratgohi | g‘arb `h01`, sharq `h03` | special attack, save |
| `h03` | To‘rtinchi yozuv | g‘arb `h02`, sharq `h04` | lore 4; 4 lore yig‘ilsa quest 9 tugaydi va sharq eshik ochiladi; aks-soya, shard |
| `h04` | Tanlov | g‘arb `h03`, sharq `h05` | dialog: muhrlash yoki qo‘yib yuborish |
| `h05` | O‘rmon yuragi | g‘arb `h04` | oxirgi boss, keyin yakun ekrani |

`h04` ga `h03` dagi to‘rtinchi lore olinguncha kirilmaydi. Lore 1–3 shu paytgacha asosiy yo‘lda yotadi, shuning uchun yetishib bo‘lmaydigan talab yo‘q.

Sakkizta shard ixtiyoriy: `g02`, `g05` yuqori, `c04`, `c05`, `n03`, `n04`, `h01`, `h03`. Xaritada ko‘rinadi. Yakun ularga bog‘liq emas.

## Boshqaruv

| Amal | Standart tugma |
|---|---|
| Yurish | WASD yoki strelkalar |
| Sakrash | Space |
| Hujum | J |
| Dash | K |
| Muloqot / eshik | E |
| Maxsus hujum | Q |
| Xarita | M |
| Questlar | Tab |
| Pauza | Esc |

Sozlamalar tugmani qayta biriktiradi, `InputMap` va `settings.cfg` yangilanadi. Bir tugma ikkita jang amaliga biriktirilmaydi.

Platformer: tezlanish, coyote time 0.1 s, jump buffer 0.12 s. Boshlang‘ich yurish tezligi 120 px/s. Dash 0.15 s, masofa taxminan 180 px, cooldown 0.6 s, dash davomida daxlsizlik. Aniq fizika `PlayerStats` resursida, sinovda shu qiymatlardan sozlanadi.

## Jang

O‘yinchi: 5 jon. Oddiy zarba 1 zarar, cooldown 0.35 s. Maxsus hujum 2 zarar, cooldown 0.8 s, qalqonni sindiradi. Zarar olinganda 0.7 s daxlsizlik va qisqa surilish. Jon 0 bo‘lsa oxirgi save point, jon to‘liq tiklanadi. Qobiliyat, quest, xarita va lore saqlanib qoladi.

Dushman holatlari: patrul, ko‘rdi, hujum, og‘riq, o‘lim. Hujumdan oldin qisqa telegraph.

| Id | Xulq | Qayerda |
|---|---|---|
| `qovoq` | yuradi, teginish zarari | `g02`, `g05` |
| `ninachi` | uchadi, pastga tashlanadi | `g05` |
| `ildiz_tish` | yerdan chiqadi | `c02`, `c05` |
| `spor` | masofadan tupuk | `c01`, `c05` |
| `shoxchi` | patrul, keyin siltanish | `n01`, `n04` |
| `barg` | to‘lqin bo‘ylab uchadi | `n03`, `n04` |
| `qoriqchi` | qalqon, faqat maxsus hujum | `h01` |
| `aks_soya` | g‘oyib bo‘lib uradi | `h01`, `h03` |

Bosslar 8 turning ichiga kirmaydi. Har biri ikki faza: ikkinchi faza sog‘liq 50% dan pastga tushganda, naqsh tezroq.

| Boss | Xona | 1-faza | 2-faza | O‘lim natijasi |
|---|---|---|---|---|
| Ildiz qo‘riqchisi | `g06` | zarb va ildiz to‘lqini | tezroq to‘lqin | `g07` ochiladi, quest 3 |
| Aks-sado | `c06` | bitta nusxa dash | ikki nusxa | `c07` ochiladi, quest 5 |
| Shox qirol | `n05` | devordan devorga yugurish | tushayotgan shox | `n06` ochiladi, quest 7 |
| O‘rmon yuragi | `h05` | qalqon, ochiq oynada maxsus hujum | tez puls, oyna qisqaroq | tanlovga qarab yakun |

Oddiy zarba yurak qalqoniga zarar bermaydi. Oyna yopiq paytda maxsus hujum ham qalqondan qaytadi.

## Questlar

Bitta faol quest. Tugaganlari jurnaldan o‘qiladi. Holat: `locked`, `active`, `done`.

| Id | Matn | Faollashadi | Tugaydi |
|---|---|---|---|
| `q01` | O‘rmon chetiga yet | yangi o‘yin | `g03` ga kirish |
| `q02` | Ikki marta sakrashni ol | `q01` done | `g04` dagi `double_jump` |
| `q03` | Ildiz qo‘riqchisini yeng | `q02` done | `g06` boss o‘limi |
| `q04` | Dashni ol | `q03` done | `dash` |
| `q05` | Aks-sadoni yeng | `q04` done | `c06` boss o‘limi |
| `q06` | Devorga tirmanishni ol | `q05` done | `wall_climb` |
| `q07` | Shox qirolni yeng | `q06` done | `n05` boss o‘limi |
| `q08` | Maxsus hujumni ol | `q07` done | `special_attack` |
| `q09` | To‘rtta yozuvni yig‘ | `q08` done | lore 1–4 inventarda |
| `q10` | Yurak oldida tanlov | `q09` done | `h04` dialogida tanlov |

Yangi o‘yinda faqat `q01` active. Qolganlari oldingisi tugagach o‘zi ochiladi. Lore oldinroq olingan bo‘lsa, `q09` ochilganda inventardagi yozuvlar hisobga olinadi. Qobiliyat oldinroq olingan bo‘lsa, tegishli quest ochilishi bilan `done` bo‘ladi.

## Yakunlar

`h04` dialogi `ending` ni `seal` yoki `release` qiladi. Tanlov saqlanadi va o‘zgartirilmaydi. `h05` boss yengilgach:

- `seal` — yurak muhrlanadi, o‘rmon saqlanadi, qahramon qo‘riqchi bo‘lib qoladi.
- `release` — aks-sado chiqadi, o‘rmon jonlanadi, qahramon ichkarida qolmaydi.

Yakun ekranidan Title ga qaytiladi. Davom ettirish shu yakunni yana ko‘rsatadi, jang qaytadan boshlanmaydi.

## Ekranlar

- Title: Yangi o‘yin, Davom ettirish, Sozlamalar, Chiqish. Davom ettirish faqat yaroqli `save.json` bo‘lsa faol. Yangi o‘yin mavjud saqlashni almashtirishdan oldin tasdiq so‘raydi.
- Sozlamalar: musiqa, effekt, to‘liq ekran, tugma biriktirish. Title va pauzadan ochiladi.
- HUD: jon, olingan qobiliyatlar, boss jangida boss sog‘lig‘i.
- Xarita (M): 25 xonaning sxemasi. Kirilgan xona ochiladi, joriy xona belgilangan.
- Quest (Tab): faol maqsad va tugaganlar.
- Dialog (E): ziyoratgoh, lore, tanlov. Dialog ochiq paytda o‘yinchi yurmaydi.
- Pauza (Esc): Davom etish, Save point ga qaytish, Sozlamalar, Title.
- Birinchi xona: WASD, Space, J, E, Esc matni, bir marta, yopiladi.
- Yakun: qaysi yakun va Title tugmasi.

Bo‘sh va xato holatlar: save yo‘q — Davom ettirish o‘chiq. Eshik yopiq — qaysi qobiliyat, boss yoki lore yetishmaydi. Audio fayl yo‘q — o‘yin jim davom etadi. Buzuq save — Title da xabar, yangi o‘yin taklif qilinadi, buzuq fayl o‘chirilmaydi (`.bak` ga ko‘chiriladi).

## Saqlash

`user://settings.cfg`: ovoz, ekran, tugmalar. O‘yin progressidan mustaqil.

`user://save.json` versiya 1:

```json
{
  "version": 1,
  "room_id": "g01",
  "health": 5,
  "abilities": [],
  "bosses_defeated": [],
  "lore": [],
  "shards": [],
  "map_rooms": ["g01"],
  "quests": {"q01": "active"},
  "ending": null,
  "save_point": "g01"
}
```

Save point lar: `g01`, `g04`, `g07`, `c03`, `c07`, `n02`, `n06`, `h02`. Ular jonni to‘ldiradi va faylni yozadi. O‘lim va pauzadagi “Save point ga qaytish” oxirgi yozilgan faylni yuklaydi, joriy xona holatini ustidan yozmaydi. Boss o‘lmagan bo‘lsa jang qaytadan. Versiya mos kelmasa yoki JSON buzuq bo‘lsa yuklash rad etiladi.

Sozlamalar va save klavishlari o‘yin kodiga yozilmaydi.

## Xato bilan ishlash

Eshik sharti `Door` da: qobiliyat, boss yoki lore to‘plami. Shart yo‘q bo‘lsa o‘tish bo‘lmaydi va HUD sababni ko‘rsatadi. Xona sahnasida spawn marker bo‘lmasa, o‘yinchi xona markazida paydo bo‘ladi va xato logga yoziladi. Noma’lum quest id e’tiborsiz qoldiriladi.

## Sinov

Sahnasiz unit testlar (GUT yoki Godot `--headless` sinov sahna):

- save yozish/o‘qish, versiya rad etish, buzuq JSON
- eshik sharti: qobiliyat, boss, to‘rt lore
- quest zanjiri `q01` dan `q10` gacha noto‘g‘ri tartibda ochilmasligi
- shard yakunni ochmasligi
- `seal` va `release` faqat `h04` tanlovidan keyin yozilishi

Qo‘lda: Title dan o‘yin, pauza, davom, save/load, har bir boss, ikkala yakun, 1280×720 va bitta boshqa oyna o‘lchami, ovozsiz rejim. Har bir mintaqa qo‘shilgach shu mintaqa yo‘li yurib chiqiladi.

## Qabul

Topshiriq mezonlari: kamida 25 xona, 4 qobiliyat, 8 dushman turi, 4 boss, 10 quest, 2 yakun. Ability gate tartibda ochiladi. Xarita ochilgan xonalarni ko‘rsatadi. Boss jangi tugaydi. Asosiy yo‘lda softlock yo‘q.
