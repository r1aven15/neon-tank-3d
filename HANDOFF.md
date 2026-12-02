# HANDOFF — NEON TANK 3D (полный контекст для нового чата)

> Этот файл — «сохранёнка» проекта. Открой новый чат, прикрепи/процитируй его (или дай агенту путь/ссылку),
> и работа продолжится с того же места без потери контекста.

**Актуально на:** 2026-11-30 · **Версия:** v6.2 · **versionCode:** 37

---

## 0. v4.0 — что добавлено (свежее)

### v6.2 — разрушаемость и погода
`destructibles[]` + `buildDestructibles(loc)`: неон-вывески (city, hp 8, `destroyDestructible` →
падение через `updateDestructibles`), бочки (lava, hp 4 → взрыв, урон врагам r=11 через `skinHit`,
цепная реакция r=8). Пули проверяют их в цикле `bullets` перед домами.
`weather` + `buildWeather(loc)`: `THREE.Points` (760 капель / 560 снежинок / 430 пылинок) с
процедурными текстурами (`makeStreakTex`, `makeSoftDotTex`), `updateWeather(dt)` двигает точки и
крутит голограммы (`makeHoloTex`, аддитивные плоскости между башнями). Кислотная молния — `#weatherFlash`
оверлей + `AudioEngine.thunder()`.

### v6.1 — уникальный горизонт у каждой локации
`buildPanorama` рисует свою картинку на локацию: `paintCity()` (3 слоя скайлайна с окнами, неон, антенны),
`paintToxic()` (мёртвый лес, трубы, баки, ядовитые лужи), `paintLava()` (сопки, дым, трубы, зарево),
`paintDesert()` (пирамиды, дюны, кактусы), snow/green — `ridge()` + кромка леса.
Скай-градиент панорамы теперь 0/0.55/0.86/1 (раньше 0/0.45/0.78/1): нижняя яркая полоса дымки больше не
заливала полнеба (это был баг «яркой полосы» в лаве).
3D-горизонт: `buildHorizon(loc)` → `buildCityHorizon` (34 бокса с `makeWinTex`, неоновые полосы на крышах),
`buildToxicHorizon` (баки, трубы, мёртвые деревья, светящиеся лужи), `buildLavaHorizon` (2 вулкана-конуса
с кратерным свечением и трубы), `buildDesertHorizon` (пирамиды, дюны, камни). Объекты в `horizonObjs`,
чистятся в `clearHorizon()`. Для city/toxic/desert/space гор больше нет.
`buildHouse(x, z, loc)` — в городе башня 8 м с плоской крышей и сеткой окон.
`buildGrass` tints: добавлены toxic/city/space.

### v6.0 — локации, экономика, живой фон
**Локации:** `LOCATIONS.toxic` (TOXIC MARSH) и `LOCATIONS.city` (NEON CITY) + записи в `SKY`.
`LOC_UNLOCK` — правила открытия (`days` серия / `dia` цена). `game.unlockedLocs/daysStreak/lastDay/eliteNext`
в save/load. `isLocUnlocked()`, `locReqText()`, `renderLocCards()`, `unlockLoc()`, `tryUnlockLoc()`, `checkDaily()`
(вызывается при инициализации UI). Карточки локаций: `.locCard.locked` + бейдж `.locLock`.
**Экономика:** `x3RunCoins()` + кнопка `#x3CoinsBtn` (волна 5+), `AD.x3Run`; элитная волна каждые 5 (`elite`,
×2 спавн, ×3 бонус, +1 💎), +2 💎 за каждую 10-ю волну, алмазы в ТИР 60 (2000/4000 очков).
`adShow()` теперь сначала пробует `window.NTAds.showRewarded` (реальный SDK), иначе демо-оверлей.
Вкладка магазина `locs` (кнопка 🗺) — покупка/выбор локации.
**Панорамы:** новые типы `themeProps`: `spin` (вращение), `shoot` (падающие звёзды, `addShooter()`).
Космос: второй слой крупных звёзд (обратное вращение), 3 метеора, туманности, планета в кадре (orbit
через `drift`, phase 4.5). `buildToxic()`, `buildCity()`, `buildGreenLife()` в `buildThemeExtras()`.
`buildHouse(x, z, loc)` — окрас домов по локации. Дальний хребет гор (`farGeos`, 14 силуэтов) в `buildLocation`.
Панорама-цилиндр медленно вращается (`spin`).
**Тест:** 7 локаций строятся без ошибок, покупка SNOW за 4 💎 (60→56), кнопка ×3 появляется при wave≥5,
магазин-вкладка 🗺 = 7 карточек, амбиентные ауры создаются (`ambRef()` = 7 спрайтов), 0 ошибок в консоли.

### v5.9 — визуал способностей скинов
Раньше `skinBolt()` рисовал 6 точек взрыва — молнию не было видно; у `aura` (magma) визуала не было вообще.
**Добавлено:** `skinFxColor()`, `auraColor()`, `auraRadius()`, `novaRadius()`, `spawnRingFx()`, `spawnAuraEmber()`,
`ensureAuraFx()`, `clearAuraFx()`; `skinBolt()` переписан на `TubeGeometry` по `CatmullRomCurve3` (внешняя трубка
+ белое ядро, мерцание, `quiet`-режим без взрыва для пассивных искр Tesla).
**Новые типы эффектов:** `bolt`, `ring`, `ember` (обработка в цикле эффектов + dispose `mats`/`geos`).
**Аура:** постоянное кольцо с разрывом (видно вращение), `NormalBlending` для читаемого красного, пульсация,
угольки (пропускаются в `lowQuality`).
**Нова:** два расширяющихся кольца (`novaR`).
**Чистка:** `clearAuraFx()` в `startGame` и в `playerDied`.
**Тест:** 3 болта на каст, кольцо r=7, эмберы 4+, 2 кольца новы, 0 ошибок в консоли.

### v5.8 — режим «ТИР 60» (mini-game)
`game.mode = 'range'` (третий режим рядом с survival/race). Модуль: `targets[]`, `RANGE{time,score,hits,combo,maxCombo,comboT,spawnT,active,best}`.
**Спавн:** `spawnTarget()` — кольцо (TorusGeometry 1.15×0.17) + ядро (сфера 0.7) + луч от земли (Cylinder, opacity .22);
дистанция 7–16 от танка, высота 2.1–3.2, жизнь 5 с, макс. 6 одновременно, интервал 0.85→0.35 с.
**Типы:** normal 12%→bomb, 12%→gold, остальное normal. Очки: 100 / 300 (gold, +3 с) / −5 с и сброс комбо (bomb).
**Комбо:** +1 за попадание (кап 12 в множителе), множитель `1 + min(combo,12)*0.25`, сброс через 4 с без попаданий.
**Финиш:** `rangeFinish()` → экран `#rangeScreen`, монеты `floor(score/4)`, рекорд в `localStorage['nt3d_rangeBest']`.
**Интеграция:** проверка попадания пули вставлена в цикл пуль ДО блока врагов; спавн врагов/волны/боссы отключены при
`game.mode === 'range'`; задания (`newMission`) в тире не запускаются.
**Тест:** попадание +125 при комбо 1, золото +525, бомба −5 с, финиш 835 очков → +208 🪙, рекорд сохраняется, «ЕЩЁ РАЗ» рестартит.

### v5.7 — устойчивость офлайн-коопа
**Баг пользователя:** `Failed to set remote answer sdp: Called in wrong state: stable`. Причина: хозяин вставил
свой же offer → `offGuestAnswer()` создавал гостевой PC (stable) и убивал хост-сессию, потом ответ сына
применялся к stable-PC.
**Фиксы:** `offApply()` выбирает ветку по типу кода (offer/answer) + проверяет роль (`OFF.stage`);
`offGuestAnswer()` отказывает, если `OFF.stage` начинается с 'host'; `offHostTakeAnswer()` проверяет
`signalingState` (`have-local-offer` иначе подсказка) и `OFF.busy`; `offErrText()` переводит ошибки WebRTC.
**Новое:** `offPaste()` (clipboard.readText с фолбэком), `offReset()`, `offWatchPc()` (`connectionState`
→ подсказки), таймеры тишины 20/25 с, подписи полей «ТВОЙ КОД» / «КОД ДРУГА», `offGather` таймаут 10 с
+ предупреждение при 0 кандидатов.
**Тест:** хост вставляет свой код → предупреждение, `signalingState` остаётся `have-local-offer`; двойной
клик «ПОДКЛЮЧИТЬ» → «Ответ уже принят»; нормальный флоу → оба `connected`, 0 ошибок.

### v5.6 — фикс обрезанной панели КООП
**Причина бага:** `#coopPanel` — `position:fixed` без `overflow`, `.coopBox` без `max-height` →
на экранах ниже ~700px нижние кнопки (и поля офлайн-кода) были недоступны, скролла не было.
**Фикс:** `#coopPanel { align-items:flex-start; overflow-y:auto }`, `.coopBox { margin:auto;
max-height:calc(100vh-20px); overflow-y:auto; touch-action:pan-y }` (100dvh вторым объявлением).
**Вкладки:** `.coopTab[data-mode]` → `#coopOnline` / `#coopOffline`, обе секции влезают в 360×640 (516px).
**Мелкие фиксы:** `#coopOnline.hidden` не было в CSS (обе секции показывались одновременно);
`#offBody textarea` переименован в `#coopOffline textarea` (поле кода было белым).
**Сборка:** JDK 17 теперь в `/workspace/tools/jdk-17.0.21.1+2`, шим zip — `/workspace/tools/zip`,
playwright — `/workspace/.pylib` (`PYTHONPATH=/workspace/.pylib`). Окружение чистит `/tmp` между сессиями.

### v5.5 — офлайн-кооп (локальный Wi-Fi, без сервера)
**`OFF`** = {pc, dc, stage, cands}. Поток: хост `offHostStart()` → offer-код; гость `offGuestAnswer(code)`
→ answer-код; хост `offHostTakeAnswer(code)` → соединение.
**Кодек:** `offPack()` берёт ufrag/pwd/fingerprint/setup из SDP + до 6 кандидатов (обрезка до 8 токенов),
JSON → base64 без паддинга ≈ 375 символов. `offUnpack()` + `offBuildSdp()` собирают SDP обратно
(datachannel-only шаблон, `a=setup` сохраняется как есть).
**ICE:** `iceServers: []` — только host-кандидаты, интернет не нужен. `offGather()` ждёт
`iceGatheringState === 'complete'` максимум 6 с.
**Транспорт:** `offWireDc()` подменяет `NET.conn` адаптером с геттером `open` и `send()` (JSON),
`onmessage` → `netOnData(JSON.parse(...))`. Хост после `onopen` шлёт `{t:'hello'}` и `startGame()`.
**Ограничение:** нужен один Wi-Fi без изоляции клиентов (AP isolation должен быть выключен).

### v5.4 — диагностика коопа
**`netCheckServer()`** — WebSocket-проба `wss://<сервер>/peerjs?key=...` с таймаутом 7 с; пишет результат в `#coopDiag`.
**`netErrText(e)`** — расшифровка `e.type` (network/server-error/unavailable-id/peer-unavailable/browser-incompatible/ssl-unavailable).
**Ретраи:** хост при `unavailable-id` генерит новый код (до 4 попыток), при `network` — до 3 попыток с паузой 2.5 с;
таймаут 20 с на `open` с подсказкой про VPN; `peer.on('disconnected') → reconnect()` у обеих сторон.
**Свой сервер:** `#coopSrv` (host/port/path) → localStorage `nt3d_peer_srv`, читается в `peerOpts()`.
**Сборка:** окружение потеряло JDK/zip — JDK 17 лежит в `/tmp/jdk-17.0.21.1+2`, шим `zip` в `/tmp/bin/zip`
(`ANDROID_HOME=/workspace/android-sdk`, `JAVA_HOME=/tmp/jdk-17.0.21.1+2`, `PATH=/tmp/bin:...`).

### v5.3 — компактный магазин, сеты, прокачка
**Списки скинов:** `#skinFilters` (ВСЕ/ЭПИК/РЕДКИЕ/ОБЫЧНЫЕ, счётчики) + `#skinList` — CSS grid 2 колонки,
карточки `.skinCard` (42px свотч, имя, редкость, цена) — все 5 эпиков влезают на экран 412×915.
Превью-канвас уменьшен до 118px.
**Сет-бонус:** `SET_BONUS` (tesla+heavy, magma+heavy, infinity+medium, mythic+medium, rainbow+light),
`setActive()` возвращает бонус если `game.armor === sb.armor`; параметры (chainN/chainR/auraR/auraMul/
shieldDur/rockets/novaR/novaDmg) читаются внутри перков.
**Прокачка:** `game.skinLv[key]` 1..3, `skinLvCost` 800/2500 монет, `skinLvMul()` → cd×(1−0.2·(lv−1)),
dmg×(1+0.25·(lv−1)). Кнопка в панели превью, сохраняется в localStorage (`skinLv`).

### v5.2 — редкость скинов + 3D-превью
**SKIN_META** (рядом с SKINS_DATA): `{ rarity, perk, cd, dur, text }` для 12 скинов.
Эпические: tesla/chain, magma/aura, infinity/shield, mythic/rockets, rainbow/nova.
Редкие: neon/rate, carbon/dmg, void/speed, hextech/magnet, matrix/coins, crystal/shield, hologram/dodge.
**`updateSkinPerk(dt)`** вызывается из updateGame: аура тикает раз в 0.5 с, остальные — по кулдауну.
**`skinMul()`** даёт множители dmg/rate/speed/magnet/coins, вшиты в `dmgTotal`, `baseFireDelay`,
`moveSpd`, `magnetR`, подбор монет. Уклонение — в ветке попадания вражеской пули.
**3D-превью:** `initPreview(canvas)` строит отдельную мини-сцену (свой renderer, 4 источника света),
`pvApply(sk)` переиспользует `skinTone`/`makeSkinTexture`/glow-логику, `pvRender(dt)` крутит танк
и вызывается из главного цикла только когда `pv.running` (магазин открыт на вкладке SKINS).

### v5.1 — видимость скинов + вёрстка
**Проблема:** тёмные скины (VOID, CARBON, MATRIX, RAINBOW и др.) выглядели чёрными, прозрачные —
как белое пятно, пузыри не читались.
**Решение в `applySkin`:** `skinTone(hex, targetLum)` масштабирует цвет к целевой яркости без потери
насыщенности (тёмные → 0.36/0.46); `hullMat.emissiveMap = tex` — светится сам узор, база остаётся
тёмной; `glow`/`glowK` задаются пер-скин или считаются автоматически (`dark = lum < 0.22`).
Анимации `pulse`/`holo` теперь умножают на `a.k` (glowK), а не задирают яркость до 1.8.
**Новое:** узор `prism` + анимация `rainbow` (цикл `emissive.setHSL`), переработан `bubbles`
(тёмная обводка + белый блик). У прозрачных скинов основа затемнена, чтобы пузыри/точки читались.
**Вёрстка:** `#startScreen { justify-content: safe center }` + `@media (max-height:760px)` и
`(max-width:540px)` — экран старта скроллится и не режет верхние карточки локаций.

### v5.0 — сложность, боссы, иконка
**Сложность.** `DIFFICULTY` (easy/normal/hard) + `game.diff` (сохраняется). Хелперы:
`D()` — текущий конфиг, `surgeK()` — ступенчатый множитель врагов (растёт каждые `surge` волн,
кап ×4), `dmgK()` — множитель урона врагов от номера волны. Применяется в `spawnEnemy`
(hp/speed), `fireEnemyBullet` (урон), `fireBossSpread`, длине волны, интервале спавна,
бонусе за волну, частоте боссов и его HP (`D().bossHp`). Кривая HP обычного врага:
easy 8→36, normal 9→122, hard 10→301 (волны 1→30).

**Боссы.** `BOSS_SKINS` (5 палитр) + `buildBossMesh(lvl)` — отдельная сборка модели:
траки с катками, корпус/палуба/скошенный нос, башня с куполом, 1-2-3 ствола (уровни 1-2 / 3-4 / 5+),
ядро с кольцом, жёлтое слабое место, шипы (4+lvl, макс 10), 2 энергокольца (вращаются в animate),
маяк. Скин выбирается `BOSS_SKINS[(lvl-1) % 5]`, имя пишется в HUD: `BOSS LVL 3 · TOXIC`.

**Иконка.** `icon_gen.py` рисует танк (PIL, полигоны + bloom + виньетка), `make_icons.py`
раскладывает по mipmap-mdpi..xxxhdpi: `ic_launcher`, `ic_launcher_round`, `ic_launcher_bg` +
`ic_launcher_fore` (adaptive 108dp), пишет `mipmap-anydpi-v26/ic_launcher.xml`.
В манифесте `android:roundIcon`. Пересобрать: `python3 make_icons.py`.

### v4.1 — промокоды
`PROMO_CODES` в начале модуля (ищется по `// ===== ПРОМОКОДЫ =====`). Ввод — экран настроек
(строка «🔑 Промокод») или кнопка **ПРОМОКОД** в главном меню (открывает настройки и фокусит поле).
`normCode()` игнорирует регистр, пробелы, дефисы и подчёркивания, поэтому `nt3d-overlord-7x9k`,
`NT3D OVERLORD 7X9K` и `NT3DOVERLORD7X9K` — один и тот же код.

Типы: `admin` (безлимит: 999999 🪙 и 💎 + все скины, стволы, оружие, броня, моды, флаг
`game.adminMode` → бейдж в меню, сохраняется), `diamonds`, `coins`, `skin`. Флаг `once: true`
пишет код в `game.redeemedCodes` — повторно не сработает.

**Админский код выдаётся владельцу отдельно и в публичные доки не пишется.** Он всё равно
лежит в исходнике игры (клиентский JS), так что это защита «от случайных», а не от чтения кода.

**Реклама (демо-режим, AD.DEMO = true).** Единая точка показа: `adShow(title, onReward)` —
оверлей `#adOverlay` с таймером 3 с и прогресс-баром, потом вызывает `onReward(true)`.
Чтобы подключить настоящий SDK, заменить тело `adShow` на вызов нативного моста
(`window.AndroidAds.showRewarded(kind)` → `onReward(true/false)`), остальная логика не меняется.

| Где | Что | Файл/функция |
|---|---|---|
| Экран смерти | ▶ Оживление за рекламу (бесплатно, 1 раз/забег) | `reviveForAd()` |
| Экран смерти | 💎 2 · Продолжить | `reviveForDiamonds()` |
| Экран смерти | ▶ ×2 монеты за забег | `x2RunCoins()` |
| Магазин → БУСТЫ | +2 💎 за рекламу, 3/день, кулдаун 10 мин | `adForDiamonds()`, `AD_DIA_MAX`, `AD_DIA_CD` |
| Главное меню | Бонус дня: +1 💎 или ▶ ×2 | `claimDaily(withAd)`, `updateDailyCard()` |

Состояние рекламы хранится в `localStorage['nt3d_ads']` (день, счётчик алмазов за день, время
последнего, флаг бонуса дня, число просмотров).

**Скины — 28 всего, 20 новых.** Анимация живёт в текстуре: `applySkin()` пишет
`game.skinAnim = {type, speed, op}`, а `updateSkinAnim(dt)` в `animate()` крутит `map.offset.y`
(scroll/scan), `emissiveIntensity` (pulse) или `opacity` (holo). Новые тайловые паттерны в
`makeSkinTexture`: `band`, `scan`, `dots`, `stars`, `bubbles`, `diag`. Прозрачные мощные:
HOLOGRAM, CRYSTAL, BUBBLE, GHOST FIRE. За рекламу: PRISM (5 просмотров), INFINITY (10) —
прогресс в `game.adSkins[key]`.

**Магазин.** Новая вкладка `boosts` (`BOOSTERS`): ×3 урон 90 с, ×2 скорострел 90 с, +75 HP,
лазер на забег — покупка за 💎 или за рекламу, копится в `game.pendingBoosts` и применяется в
`startGame()`. Скины оружия `WEAPON_SKINS` (GOLD, CRIMSON, PLASMA, TOXIC, PRISM) меняют
`barrelMat` через `applyWeaponSkin()`. Урон считается через `dmgTotal(b)` = (damage + бонус) ×
`dmgMulK()` (×3 при активном бусте). Скорострел — `baseFireDelay / 2` при `rateBoostTime > 0`.

**Экраны.** `showScreen(id)` переключает `mainMenu / startScreen / shop / settingsScreen /
deathScreen / pauseScreen`. Главное меню: ИГРАТЬ · МАГАЗИН · КООП · НАСТРОЙКИ · бонус дня.
`shopFromMenu` — из меню магазин возвращается в меню, из паузы — в бой. Настройки
(`SETTINGS`, `localStorage['nt3d_settings']`): музыка, громкость музыки (`MusicPlayer.setVolume`),
громкость звуков (`AudioEngine.setSfxVolume`), тени, качество (pixelRatio), сброс прогресса.

**HUD-правки:** `#locPanel` опущен до 104px, `#rightPanel` до 142px — чтобы не наезжать на
кнопки MUSIC/РАДИО.

**Важный баг, который поймали:** массовая замена `(b.damage||1)+dmgBonus()` → `dmgTotal(b)`
задела тело самой `dmgTotal` → бесконечная рекурсия. После любых массовых замен проверять
тело новой функции.

**Тесты v4.0 (headless chromium, mobile UA):** меню→игра, магазин из меню и возврат, вкладки
(11 карточек бустов/стволов, 36 карточек скинов), анимация скина (offset −0.084 за 1.2 с),
реклама (+2 💎 40→42), смерть → оживление за рекламу (hp 65), ×2 монеты (40→80), бонус дня
(10→11), бусты в бою (dmg 1→3, лазер → возврат на cannon после смерти), 18 с геймплея без ошибок.

---

## 1. Быстрый старт для нового чата

Скопируй в первое сообщение нового чата:

```
Продолжаем NEON TANK 3D (single-file Three.js танк-выживалка, мобилки+ПК, RU UI).
Прочитай HANDOFF.md в корне репозитория r1aven15/neon-tank-3d (и AGENTS.md, если есть локально).
Локально файл игры: /workspace/project/super3dtank.html (6197 строк).
Деплой-копия: /workspace/.pages-repo (это git-клон r1aven15/neon-tank-3d, ветка main = GitHub Pages).
Текущая версия v2.4. Дальше делаем: <что нужно>.
Правила: правки через python-heredoc rep(old,new), после каждой — node --check по <script>,
тест в headless chromium через window.__t, APK собирать android/build_apk.sh, потом Pages + Release.
```

Если локальной папки нет (другой компьютер / чистая песочница) — дай агенту ссылку:
`https://raw.githubusercontent.com/r1aven15/neon-tank-3d/main/HANDOFF.md`

**Восстановление с нуля в чистой песочнице:**
```bash
git clone https://github.com/r1aven15/neon-tank-3d.git && cd neon-tank-3d
cp index.html super3dtank.html        # index.html = полный исходник игры
mkdir -p dist && cp neon-tank-3d.apk dist/
# android/, three.min.js, HANDOFF.md, AGENTS.md уже в репозитории
# НЕ ХВАТАЕТ только neontank.keystore (ключ подписи) — он не публикуется
```

---

## 2. Ссылки

| Что | Адрес |
|---|---|
| Игра (GitHub Pages) | https://r1aven15.github.io/neon-tank-3d/ |
| Игра (альтернативный путь) | https://r1aven15.github.io/neon-tank-3d/game.html |
| APK (прямая ссылка) | https://r1aven15.github.io/neon-tank-3d/neon-tank-3d.apk |
| Репозиторий | https://github.com/r1aven15/neon-tank-3d |
| Releases | https://github.com/r1aven15/neon-tank-3d/releases (последний — v2.4) |
| Three.js | r128, подключён локально (`three.min.js` рядом) + CDN fallback |

---

## 3. Файловая карта (локально)

```
/workspace/project/
  super3dtank.html      # ИГРА — весь код в одном файле (HTML+CSS+JS), ~250 КБ, 6197 строк
  three.min.js          # Three.js r128 для оффлайн-сборки APK
  AGENTS.md             # история версий + заметки по окружению (обновлять!)
  android/              # нативный проект-обёртка (WebView)
    AndroidManifest.xml # versionCode/versionName — бампать при релизе
    build_apk.sh        # сборка без Gradle: aapt2 + javac + d8 + zipalign + apksigner
    neontank.keystore   # КЛЮЧ ПОДПИСИ — не публиковать, не терять!
    src/, res/
  dist/neon-tank-3d.apk # собранный APK
/workspace/.pages-repo/ # git-клон r1aven15/neon-tank-3d (main) = содержимое сайта
  index.html, game.html, neon-tank-3d.apk, README.md, HANDOFF.md, AGENTS.md
  three.min.js, android/{src,res,AndroidManifest.xml,build_apk.sh}, .gitignore
```

Деплой = скопировать `super3dtank.html` → `index.html` и `game.html`, APK → корень, закоммитить и запушить.

---

## 4. Архитектура игры (ключевые функции, номера строк ≈)

| Функция | Строка | Назначение |
|---|---|---|
| `buildLocation(name)` | 1930 | сборка локации (GROUND/WATER/ICE/SAND + декор, деревья с hp) |
| `applySkin()` | 2602 | цвет корпуса/башни по скину + `game.paint` |
| `buildWeapon(type)` | 2632 | оружие: cannon/dual/rocket/shotgun/storm, `updateMuzzles()` |
| `spawnEnemy(x,z,kind)` | 2997 | враги: grunt/hunter/brute/… |
| `spawnMiniBoss()` | 3174 | мини-боссы (RAIDER рывок, GLACIER заморозка) |
| `spawnBoss(lvl)` | 3476 | босс: `boss.core` (декор) + `boss.weak` (жёлтое ядро, x2.5 урона) |
| `spawnPickupAt(pos,type)` | 3623 | пикапы: coin/hp/mine/chest |
| `saveProgress()` / `loadProgress()` | 3838 / — | localStorage (`neonTank3D`), все owned/уровни |
| `renderShop()` | 4157 | магазин: вкладки Upgrades / Tank / Skins |
| `setMode(m)` | 4505 | режимы: `survival` / `race` |
| `openChest()` / `applyChestPrize()` | 4522 / 4544 | рулетка сундука (3 приза, пауза `state='chest'`) |
| `comboPraise()` / `showToast()` | 4561 / 4567 | похвалы за комбо / всплывашки |
| `hurtPlayer(amount)` | 4710 | урон с учётом щита |
| `placeMine()` | 4783 | мины: ставит за кормой, `updateMines()`, `explodeMine()` |
| `buildPets()` / `updatePets(dt,t)` | 4914 / 4937 | дроны: `pets[]`, уровни 1–3, ракеты на ур.3 |
| `startGame()` | 4991 | сброс забега, сборка локации/танка/дронов |
| `playerDied()` | 5210 | итоги, звёзды, второй шанс |
| `revivePlayer()` | 5258 | revive за 60 монет: 65% HP, щит 3 с |
| `showShop()` | 5286 | экран магазина после смерти |
| `updateGame(dt,t)` | 5518 | главный апдейт: пули, ракеты, враги, босс, пикапы, гонка |

### Объект `game` (state) — важные поля
`hp, maxHp, score, coins, totalCoins, wave, kills, combo, bestCombo, level, xp,`
`damage, speed, fireRate, bomb, magnet` (апгрейды), `bombs, mineStock,`
`weapon, ownedWeapons[], armor, ownedArmor[], skin, paint,`
`mode ('survival'|'race'), raceTime, raceCoins, raceDone,`
`reviveUsed, stars, bestStars, droneLevel, petOwned, chapter, freezeTimer, shieldTime, rapidFire, state`

`state`: `menu` / `playing` / `paused` / `shop` / `dead` / `chest`

---

## 5. Фичи по версиям (кратко)

- **v1.7** — мины (постановка, взрыв, покупка), фазы мини-боссов (рывок/заморозка), фикс звука `impact()`.
- **v1.8** — звёзды за забег (800/2500), второй шанс (60 монет), дрон-помощник, сундук каждую 3-ю волну, режим «Гонка за монетами» (20 монет на время, +150), покраска корпуса (6 цветов), слабое место босса (x2.5), главы 1–3, похвалы за комбо.
- **v1.9** — рулетка сундука (3 приза на выбор, игра на паузе), дрон 3 уровня (600/500/900): скорострельность → второй дрон + самонаводящиеся ракеты.
- **v2.0** — 6 домиков на карте (разбил → 60% сундук, иначе 4 монеты), баланс врагов (hp = base*(1+distance/80+wave*0.12), элита x3 и 14%, босс 90+70*lvl, мини-боссы +50%), звуки рулетки (`chestOpen`/`chestPick`), дрон красится в `game.paint`.

---

## 6. Как тестировать

```bash
# 1) поднять сервер
python3 -m http.server 8170 --directory /workspace/project &
# 2) вставить тест-хук (в конец init, после applySkin/buildLocation):
#    window.__t = { game, startGame, tank, spawnEnemy, spawnBoss, boss:()=>boss,
#                   pets:()=>pets, rockets:()=>rockets, bullets:()=>bullets,
#                   enemies:()=>enemies, setMode, spawnPickupAt, openChest, renderShop, hurtPlayer };
# 3) playwright (использовать /usr/bin/chromium, НЕ качать браузеры)
```

```python
b = p.chromium.launch(executable_path="/usr/bin/chromium",
    args=["--enable-unsafe-swiftshader","--use-gl=angle","--use-angle=swiftshader","--no-sandbox"])
ctx = b.new_context(viewport={"width":412,"height":860}, has_touch=True, is_mobile=True)
```
Мобильный прогон: `page.tap("#startBtn")`, `page.tap("#modeRace")`.
Всегда собирать `page.on("pageerror")` и `console` с `type=="error"` — должно быть пусто.

**Важный нюанс:** в headless FPS ~7 и `dt` клампится → кулдауны идут медленно.
Чтобы проверить ракеты дрона, ставь `pets()[0].rocketCd = 0.02` вручную.

---

## 7. Сборка APK и деплой

```bash
# APK (нужны JDK + Android SDK, см. п.8)
cd /workspace/project/android
sed -i 's/android:versionCode="11"/android:versionCode="12"/; s/android:versionName="1.9"/android:versionName="2.0"/' AndroidManifest.xml
export ANDROID_HOME=/opt/android-sdk && ./build_apk.sh

# Pages
cd /workspace/.pages-repo
cp ../project/super3dtank.html index.html
cp ../project/super3dtank.html game.html
cp ../project/dist/neon-tank-3d.apk neon-tank-3d.apk
git add -A && git commit -m "v2.0: ..." && git push origin main
```

Release через GitHub API (токен: `/workspace/.github_token`, репо `r1aven15/neon-tank-3d`):
`POST /repos/{repo}/releases` → `tag_name`, `name`, `body`; затем загрузка ассета на
`https://uploads.github.com/repos/{repo}/releases/{id}/assets?name=neon-tank-3d.apk`.
Pages обновляется ~40–70 сек, проверять `curl -s -o /dev/null -w '%{http_code} %{size_download}'`.

---

## 8. Восстановление окружения (контейнер иногда сбрасывается)

```bash
sudo apt-get update -qq && sudo apt-get install -y -qq default-jdk-headless zip
curl -sL -o /tmp/bt.zip https://dl.google.com/android/repository/build-tools_r35_linux.zip
curl -sL -o /tmp/pf.zip https://dl.google.com/android/repository/platform-35_r01.zip
# распаковать python-ом: bt.zip -> android-15 -> /opt/android-sdk/build-tools/35.0.0
#                        pf.zip -> android-35 -> /opt/android-sdk/platforms/android-34
pip install playwright          # браузер не нужен, берём /usr/bin/chromium
```
`platform-34_r*.zip` на dl.google.com отдаёт 404 — брать `platform-35_r01.zip` и переименовывать папку.

---

## 9. Правила правок (проверено на практике)

1. Правки — python-heredoc с `rep(old, new)` и `assert s.count(old) == 1`.
2. После каждого патча: вырезать `<script>` в `/workspace/.chk.js` и `node --check`.
3. Не переписывать файл целиком — только точечные замены (файл 6200 строк).
4. Частые опечатки при генерации блока: лишние `s#`, `trep(`, ` global s` — проверять синтаксис.
5. HTML в ответ пользователю целиком НЕ выводить (250 КБ) — только диффы и ссылки.
6. Тесты — пачкой на релиз, а не на каждую мелочь.

---

## 10. QA-чеклист (перед выдачей)

- [ ] `file://` открывается без сервера
- [ ] Android Chrome: тач, джойстики не залипают
- [ ] START работает и тапом, и мышью
- [ ] Магазин открывается после смерти, вкладки переключаются
- [ ] Прогресс сохраняется (перезагрузка страницы)
- [ ] Музыка стартует с первого тапа
- [ ] ПК: WASD + мышь + ЛКМ + Пробел
- [ ] Консоль без ошибок (headless-прогон)
- [ ] FPS 60 на среднем телефоне, память не растёт
- [ ] Новые фичи: отдельный прогон через `window.__t`

---

- **v2.1** — гонка из 3 этапов (15/30/50 монет, бонусы 80/150/300, финиш 200+бонус за время, без боссов, врагов меньше, монет больше), цены апгрейдов ×3–4 (DAMAGE 100 … MAGNET 180), оружие/броня/мины/дрон дороже, баланс оружия: дробовик теряет урон с дистанцией (`falloff`, минимум 25%), пушка 3 урона, дуал 2, ракеты 4, шторм 2, враги ×4 живучее (hp = base×4×(1+distance/100+wave×0.15)), босс 150+120/уровень.

- **v2.2** — карта 170×170 (было 80), туман ×0.55, 11 гор с укрытием (`mountains[]`, пули гаснут, игрок выталкивается), алмазы (`game.diamonds`, только из домов, 50% сундук / 32% алмазы / 18% монеты), 16 скинов (валюта `currency: 'diamonds'`, `chest: true`, прозрачность через `opacity`), сундук может выдать скин (35%), воры в гонке (`ENEMY_TYPES.thief`, крадут 3 монеты), HUD: `#raceBar` внутри `#hud` — без наложений.

- **v2.3** — панорама-цилиндр (`buildPanorama`, canvas 2048×512, радиус 100), убраны обелиски (`pylons`) и высотки green (`buildCitySkyline` не вызывается), силуэты desert/snow/lava отодвинуты на 92+, задание вынесено в `#rightPanel` справа, алмазный магазин (`DIA_UPGRADES`, `DIA_BOOSTS`, `game.diaUp`, `game.boosts`, `dmgBonus()`), звук: `tick()` не догоняет пачкой + бюджет голосов в `live()`.

- **v2.4** — панорама: `renderOrder = 1` (небо-купол рисуется раньше с depthWrite:false и затирал её), радиус 170 / высота 130, земля `groundSize = 340` (grid 170 делений, repeat 16), внешний лес 22+14 объектов с emissive, камера 12/30 (pitch ~19.7°, горизонт в кадре), убраны `buildSnow` горы и `buildDesert` руины.

- **v2.5** — `makeGroundTexture` переписан: многооктавные пятна + трава/снег/песок/лава, glow-карта = base*0.34 (мягкий ambient) + светящиеся трещины у лавы; сетка 0.05; `makeMountainGeo` (смещение шумом + vertexColors); горы 96–126 м; `buildClouds` (8 спрайтов, тип `drift`).

- **v2.5b** — `bumpMap` (третья canvas-карта высот, bumpScale 0.55), `buildGrass` (InstancedMesh 520 шт., `mergeCrossPlanes`, MeshBasicMaterial + instanceColor), облака `buildClouds`.
- Сборка APK: `ANDROID_HOME=/workspace/android-sdk JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64 ./build_apk.sh` (SDK ставится через `cmdline-tools` + `sdkmanager "platforms;android-34" "build-tools;35.0.0"`, нужен пакет `zip`).

- **v2.6** — `updateTracks`/`resetTracks` (InstancedMesh 180, MultiplyBlending, instanceColor-затухание, интерполяция шагов), `grassUniform` + `onBeforeCompile` (приминание травы), `hurtBoss()` (щит босса), `boss.shield/shieldGrid/shieldTime/freezeCd`, `fireEnemyBullet(..., freeze)`, `AudioEngine.setTempo`.
- Экономика: `ENEMY_TYPES.coins` 5/4/10, элита ×1.6, волна: `waveLen = max(16, 26 - wave*0.6)`, бонус `15 + wave*8`, босс каждые 5 волн, HP врагов `* (1 + dist/100 + wave*0.3)`.

## 11. Что дальше (бэклог v2.7)

1. Медали за гонку: бронза/серебро/золото по времени + локальная таблица лучших времён.
2. Второй тип дома: «склад» с 2 сундуками и минами-ловушками внутри.
3. Ежедневный бонус за вход (30 монет) — возвращаемость.
4. Монетизация (см. отдельный документ MONETIZATION.md): реклама + IAP.
5. Идеи на потом: «босс-раш» режим, кооп на одном экране, скины дрона, достижения.

---

## 12. Про сам чат

- История текущего чата хранится в OpenHands (Cloud/локально) и его можно переоткрыть — там весь диалог.
- Но **новый чат старый не читает**. Поэтому мост — этот файл: он лежит в репозитории и всегда доступен по raw-ссылке.
- Обновляй HANDOFF.md в конце каждой большой итерации (раздел 5 «фичи по версиям» + раздел 11 «что дальше»).

---

## 13. Бренд и название (проверить перед запуском)

Онлайн-поиск в этой сессии был недоступен (лимит), поэтому проверь сам — это 5 минут:

1. **Реестр товарных знаков ФИПС**: https://fips.ru → «Открытые реестры» → поиск «NEON TANK».
   Смотреть классы **9** (ПО/игры) и **41** (развлечения).
2. **Google Play**: поиск `neon tank` — если есть игры с похожим названием и иконкой, лучше переименовать.
3. **Яндекс Игры**: поиск `neon tank`.
4. **App Store**: поиск `neon tank`.

Название игры само по себе регистрировать не обязательно, но если планируется бренд/мерч — проверь классы 9 и 41.
Безопасная стратегия: добавить отличительное слово, например
`NEON TANK: ДОЛИНА СУНДУКОВ`, `NEON TANK ARENA`, `NEONTANK: RUST & GOLD`.
Смена названия в игре — это `<title>`, `h1`, `manifest` (label), README и иконка: ~10 минут работы.

Монетизация и публикация: см. `MONETIZATION.md`.
