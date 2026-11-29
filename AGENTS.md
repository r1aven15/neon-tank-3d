# NEON TANK 3D — заметки для агентов

Одностраничная 3D-игра (Three.js r128) с русским UI. Всё в `super3dtank.html`.

## Файлы
- `super3dtank.html` — игра (HTML + CSS + JS в одном файле, ~2800 строк)
- `three.min.js` — локальная копия Three.js (страница грузит её первой, CDN — фоллбэк)
- `android/` — WebView-обёртка и сборка APK без Gradle (`build_apk.sh`)
- `dist/` — собранные `neon-tank-3d.apk`, zip сайта, QR-коды
- `publish_pages.sh` — создать репозиторий, запушить сайт, включить GitHub Pages (нужен `TOKEN` со scope `repo`)

## Проверка после правок
```bash
python3 - <<'PY'
s=open('super3dtank.html',encoding='utf-8').read()
i=s.index('<script>\n// ========== ЗВУК'); j=s.index('</script>', i)
open('/tmp/p.js','w').write(s[i+9:j])
PY
node --check /tmp/p.js
```
Плюс smoke-тест в headless Chromium (`/usr/bin/chromium --enable-unsafe-swiftshader`) на 412×860 и 860×412:
джойстики не должны пересекаться с HP-баром и друг другом.

## Сборка APK
```bash
cd android && ANDROID_HOME=/opt/android-sdk ./build_apk.sh
```
Android SDK ставится так: `sdkmanager "platforms;android-34" "build-tools;35.0.0"`.
build-tools 34 ломается (d8 8.2: NPE на JDK 21) — используем 35.0.0.
Подпись: `android/neontank.keystore`, пароль `neontank` (обновления должны быть с тем же ключом).

## Публикация
Пуш в `r1aven15/neon-tank-3d`, ветка `main`, Pages из корня:
- игра: https://r1aven15.github.io/neon-tank-3d/
- APK: релиз `v1.0` + `/neon-tank-3d.apk` в корне

## v1.2 — что добавилось (важно при правках)
- **Bloom** — собственный пост-процесс, без examples-модулей: `brightMat` (порог 0.62) → `blurMat` (2 прохода, 9 тапов, половинное разрешение) → `compositeMat` (strength 0.8).
  RT: `rtScene` (MSAA 4x через `WebGLMultisampleRenderTarget` в WebGL2, иначе обычный), `rtBloomA/B`.
  Рендер идёт через `renderBloom()` в `animate()`; при `lowQuality` (FPS < 42) bloom сам выключается, клавиша `B` — ручной тумблер.
  При смене `setPixelRatio`/resize размер RT подхватывается в цикле по `renderer.getDrawingBufferSize`.
- **Скины** — `SKINS_DATA` (7 шт.), состояние `game.skin` + `game.ownedSkins` (localStorage), перекраска материалов `applySkin()` (hullMat/turretMat/turretSensorMat/trackMat/wheelMat/barrelMat). Магазин: вкладка `data-tab="skins"`.
- **Трассеры** — общие `tracerGeo`/`tracerMat` и `rocketTracerGeo`/`rocketTracerMat`, крепятся дочерним мешем через `attachTracer()` (меш ориентируется `setFromUnitVectors((0,0,-1), dir)`).
- **Хит-маркер** — `#hitMarker` + `showHitMarker()` на CSS-анимации `hitPop` (0.24 с).
- **HP-бар** — внутри `#hud` (колонка): панели в `.hudRow`, под ними `#hpBar` 200×18 с текстом `HP x / y`. НЕ возвращать `position:fixed; left:50%` — он закрывал центр экрана.
- Версии: APK v1.2 (`versionCode 4`), релиз `v1.2`, Pages-копия APK = всегда последняя.

## v1.3 — что добавилось (важно при правках)
- **Bloom по слоям** (`BLOOM_LAYER = 1`): `renderBloom()` рендерит сцену дважды — `camera.layers.set(0)` в `rtScene`, затем `camera.layers.set(1)` в `rtBloomRaw` (половинное разрешение, `scene.background` временно `null`), дальше blur H/V и композит. Bright-pass убран.
  Светящимся объектам нужен `enableGlow(obj)` (traverse + `layers.enable`) — иначе они не попадут в bloom. Помечены: пули/ракеты/вражеские пули, взрывы, пыль, флеши, бонусы, кольцо арены, обелиски, дроны, кристаллы, сенсоры врагов, элитные шипы.
- **Фон** — `buildBackdrop(loc)` (вызывается из `buildLocation`, чистит старые объекты) + `updateBackdrop(t)` в `animate()`: кольцо (Torus 38.4), 14 обелисков, 7 дронов (`drones[]`), 10 кристаллов (`crystals[]`). В `lowQuality` дроны и кристаллы скрываются.
- **Враги** — модель из корпуса/гусениц/катков/отдельной башни (`en.turret`) и `en.muzzle`. ИИ: `keep`-дистанция по типу, strafe у scout/элиты, корпус поворачивается по движению, башня отдельно наводится (`turret.rotation.y`), выстрел только при `|diffT| < 0.22` из музла. Урон 3/5/8, скорость пули 19–22.
- **Пули врагов** используют `segDist` (свип) — на низком FPS иначе пролетали сквозь танк.
- **Миссии** — `MISSION_POOL`, `newMission()/renderMission()/missionProgress()/completeMission()/missionBreak()`. Типы: kills/coins/trees/survive/drift/boss. Счётчики: `enemyKilled`, пикап монеты, разрушение дерева, убийство босса; survive сбрасывается `missionBreak()` при уроне. Панель `#missionPanel` внутри `#hud`, `#locPanel` опущен на 122px, чтобы не перекрывать.
- **Скины** — у каждого `pattern`, текстуры рисует `makeSkinTexture()` в canvas 128×128 (noise/stripes/camo/hex/weave/circuit/digital/plain), кэш `skinTexCache`. В `applySkin` материал получает `map`, а `color` = белый.
- **Оружие** — `laser` (pierce 3, `hitSet`, скорость 95) и `storm` (3 ракеты веером из 3 музлов, `target: null`). Стрельба в `fireBullet()` до общей ветки, темп в `updateGame` (`baseFireDelay`).

## v1.4 — что добавилось
- **Мини-боссы** — `miniBosses[]`, `MINI_TYPES` (hunter: hp 34/speed 3.8/22 монеты; warden: hp 54/1.5/30). Спавн: `if (game.wave % 2 === 0) spawnMiniBoss()` в блоке волн + вручную. Апдейт `updateMiniBosses(dt, t)` вызывается перед блоком босса. HP-бар — два спрайта (`makeMiniBar`), позиционируются вручную в мировых координатах, `renderOrder` 10/11, `depthTest: false` — иначе перекрываются сценой.
- **Модификаторы** — `MODS_DATA` (split/pierce/blast/frost), состояние `game.mods` + `game.ownedMods`, персист в `saveProgress/loadProgress`. Применение — `applyMods(blt)` после `bullets.push` в ветках cannon/double/shotgun/laser (для split клонируется mesh, `rotateY(0.12)`, флаг `noSplit`, чтобы не плодилось бесконечно). Эффекты: frost → `en.slow = 2` (множитель скорости 0.35 в ИИ), blast → `blastDamage(pos, r, dmg, skip)` (пропускает прямую цель, чтобы не сломать индексы).
- **Критично**: `enemyKilled`/`miniBossKilled` теперь удаляют из массива через `indexOf`, а не по переданному индексу — при AoE-убийствах индексы устаревают, было бы удаление не того врага.
- **Фон только за ареной**: радиусы 44–64. `towers[]` (26 башен, окна `fog:false`), `traffic[]` (12 капсул на круге), дроны 44–62, кристаллы 44–56, дорога-торус r=44.5, кольцо r=38.4. Материалы свечения с `fog:false`, иначе FogExp2 съедает их на 60+ юнитах.
- **Птицы** — `birds[]`, `spawnFlock()` (6 штук, r=62, y≈14, летят через арену), `updateBirds(t, dt)` в `animate()`; респавн стаи через `birdTimer` 16–28 с.
- **Панель локации** — top-right, `opacity` гасится через 4.5 с (`locPanelTimer`), CSS без `translateX(-50%)`.
- **Камера** — `y → 17.5`, `z → tank.z + 21.5` (было 20 / +18), чтобы был виден горизонт и город.
- **Деградация качества** — при FPS < 42 сначала снижается pixelRatio, затем только `bloomEnabled = false`; небо и фон НЕ удаляются; при FPS > 52 два окна подряд — возврат bloom (`fpsGoodWindows`).
- **HUD модов** — `#modsRow` под панелью миссий, чипы по `game.ownedMods`, заполняется в `startGame`.

## v1.5 — пауза, слоты оружия, рельса, фон по локациям
- `pauseGame()` / `resumeGame()` / `bankCoins()`; `resumeGame` принимает и `paused`, и `shop` (иначе магазин из паузы не закрывается — был баг)
- Два слота: `game.weapon` / `game.weapon2`, `swapWeapon()`, кнопки `1|2` в карточках магазина (`.slotBtn[data-slot]`), `Q`/тап по `#weaponTag`
- Секретное оружие: `WEAPONS_DATA` → `{ key:'rail', cost:2500, secret:5 }`, `secretUnlocked(w)` = `game.missionsDone >= w.secret`; закрытая карточка рендерится в `renderShop()`; хитскан в `fireBullet()` (`segDist` + `distToSegment`), 4 урона, пробивает
- Фон по локациям: `buildThemeExtras(loc, accent)` → `buildCitySkyline` / `buildDesert` / `buildSnow` / `buildLava`; анимация в `updateThemeProps(t, dt)` через массив `themeProps` (`rise` / `drift` / `flicker` / `aurora`); `themeProps.length = 0` при перестройке
- Туман: green 0.013 / desert 0.015 / snow 0.011 / lava 0.018 — иначе дальний фон растворялся
- **Урон по мини-боссам**: пули проверяют `miniBosses` с `hitY`/`hitR` (WARDEN висит на y=3.1, обычная пуля на y≈1.5 — раньше промахивалась всегда), ракеты тоже бьют мини-боссов; хитбокс босса 3.8×4.2 и `y < 8`
- `#weaponTag`/`#weapon2Tag` получили `pointer-events: auto` (родитель `#statusBar` — `pointer-events: none`)
- Иконка паузы — два CSS-бара, а не символ ⏸ (не во всех шрифтах)

## v1.6 — ориентация врагов, мини-боссы по локациям, звуки
- **Фронт всех танков — локальная -Z**. Правильный разворот на цель: `Math.atan2(dx, dz) + Math.PI`. Враги/босс/мини-босс раньше использовали `atan2(dx, dz)` и ехали задом (`bodyTarget`, `aimWorld`, `boss.mesh.rotation.y`, hunter `bodyAim`)
- `MINI_TYPES` расширены: поле `model` ('hunter'/'warden'), `loc`, `shots`, `spread`/`radial`, `dmg`, `bullet`, `cd:[min,max]`, `shell` (цвет корпуса), `explode`. `miniTypesForLoc(loc)` выбирает пул, `spawnMiniBoss()` без аргумента берёт тип по `game.currentLoc`
- Новые: RAIDER (desert), GLACIER (snow), MOLTEN (lava, взрыв при смерти через `blastDamage`)
- `miniBossKilled()` теперь: флаг `mb.dead` → удаление из `miniBosses` и сцены → **потом** взрыв (иначе `blastDamage` → `miniBossKilled` → рекурсия)
- Звуки: `AudioEngine.rail()` (свист 140→1500 + шум/саб), `AudioEngine.pauseSfx(up)` — вызываются в rail-ветке `fireBullet()` и в `pauseGame()`/`resumeGame()`
- WARDEN-модель: второй корпус (`bellyW`), `group.scale = 1.12`, ядро emissive 2.1 (3.4 засвечивало корпус в белый шар)

## v1.7 — мины, фазы мини-боссов
- **Мины**: `mines[]`, `placeMine()` (ставит в 1.8 ед. ПОЗАДИ танка: `x - sin(rot)*1.8`), `updateMines(dt,t)` (детонация: враг 1.48 / мини-босс 2.6 / босс 3.6), `explodeMine()` → `blastDamage(pos,6,9)` + деревья; игрока не ранит
- UI: `#mineBtn` (◉ + бейдж `#mineCount`), `bindClick`, `.disabled` при нуле; видимость — в `startGame` (flex) и в `pauseToMenu`/`playerDied` (none)
- Экономика: `MINE_PACK_COST = 70`, карточка в вкладке Upgrades, `game.mineStock` в localStorage; бонус-пикап `'mine'` даёт +2
- `game.freezeTimer` → множитель `spdMul *= 0.45` в движении; виньетка `#freezeFx.on`
- Фазы: RAIDER (`dashCd/dashState 0..3`: телеграф 0.6с, рывок 26 ед/с, 14 урона, кулдаун 4-6с), GLACIER (`frostCd`, `freezePulse()` 9с)
- `frostRings[]` — кольца заморозки (RingGeometry, растут, `updateFrostRings`)
- `hurtPlayer(amount)` — единая точка урона (щит/вспышка/shake/`playerDied`), используется пулями и рывком
- `AudioEngine.impact(t)` теперь сам подставляет `ctx.currentTime` и проверяет `live()`

## v1.8 — детский апдейт
- **Звёзды**: `playerDied()` считает `stars` (800→2, 2500→3), CSS-звёзды `#starsRow span` (clip-path, `.on`), `game.bestStars` в save
- **Второй шанс**: `revivePlayer()` — 60 `totalCoins`, `hp = maxHp*0.65`, `shieldTime=3`, `game.reviveUsed` (раз за забег); кнопка `#reviveBtn` на экране смерти
- **Дрон**: `pet` + `buildPet()/removePet()/updatePet()`; следит за танком, стреляет по ближайшему врагу (`bullets.push`, damage 1, cd 1.15); покупка `game.petOwned` 600 в Upgrades
- **Сундук**: пикап `'chest'` каждую 3-ю волну (`game.wave % 3`), рандом: 60 монет / 3 мины / 2 бомбы / 45 HP
- **Гонка**: `game.mode='race'` (чипы `#modeSurv`/`#modeRace`), `raceTime/raceCoins/raceDone`, HUD `#raceBar` (top 112px), 20 монет → +150 🪙
- **Покраска**: `game.paint` (0 = нет), `paintTank()`, применяется в конце `applySkin()` через `hullMat/turretMat.color`; палитра в Skins
- **Слабое место босса**: `boss.weak` (жёлтая сфера на (0,2.35,-3.25)), попадание ближе 1.8 → x2.5 урона
- **Главы**: за убийство босса `game.chapter++` (до 3) + 100 🪙
- **Похвалы**: `comboPraise()` на combo 5/10/20

## v1.9 (текущая) — рулетка сундука + дрон 3 уровня
- **Сундук = рулетка**: `openChest()` ставит `game.state='chest'`, показывает 3 случайных приза из `CHEST_PRIZES` (coins/mines/bombs/heal/shield/rapid); `applyChestPrize()` выдаёт награду и возвращает `playing`. Оверлей `#chestScreen`/`.chestCard` (z-index 120), pause-кнопка скрывается на время
- **Дроны**: `pets[]` вместо `pet`; `makeDrone(side)`, `buildPets()` (1 дрон, с ур.3 — 2), `removePets()`, `updatePets()`, `nearestEnemy()`
  - ур.1: cd 1.15, dmg 1; ур.2: cd 0.62, dmg 2; ур.3: второй дрон + ракеты (`rockets.push`, dmg 3, cd 3.4)
- **Магазин**: карточка дрона по уровню, цены `DRONE_COSTS = [600, 500, 900]`, сохраняется `game.droneLevel`
- **Тест-нюанс**: в headless FPS ~7 и `dt` клампится, поэтому кулдауны (rocketCd) идут медленно — в тестах ставить `pets()[0].rocketCd = 0.02` вручную

## Окружение (важно)
Контейнер иногда сбрасывается и теряет `/opt/android-sdk`, JDK и `playwright`. Восстановление:
```
sudo apt-get update -qq && sudo apt-get install -y -qq default-jdk-headless zip
curl -sL -o bt.zip https://dl.google.com/android/repository/build-tools_r35_linux.zip
curl -sL -o pf.zip https://dl.google.com/android/repository/platform-35_r01.zip
# распаковать python-ом: bt.zip -> android-15 -> /opt/android-sdk/build-tools/35.0.0
#                        pf.zip -> android-35 -> /opt/android-sdk/platforms/android-34
pip install playwright   # браузер не нужен, используется /usr/bin/chromium
```
