# NEON TANK 3D — AGENTS.md

> **Точка входа для любого чата.** Скажи агенту: «прочитай /workspace/project/AGENTS.md и продолжай
> проект NEON TANK 3D» — он подхватит пути, сборку, деплой и текущее состояние.

## Что это
Одностраничная 3D-игра на Three.js (r128): танк-выживалка, русский UI, мобильный + ПК.
Вся игра в одном файле `super3dtank.html` (HTML + CSS + JS, ~11k строк).

## Ключевые пути
| Что | Путь |
|---|---|
| Игра (единственный исходник) | `/workspace/project/super3dtank.html` |
| Three.js локально / CDN-фоллбэк | `/workspace/project/three.min.js` |
| Android-проект (WebView-обёртка) | `/workspace/project/android` |
| Сборка APK без Gradle | `/workspace/project/android/build_apk.sh` |
| Готовый APK | `/workspace/project/dist/neon-tank-3d.apk` |
| Клон GitHub Pages | `/workspace/.pages-repo` (`game.html`, `index.html`, `neon-tank-3d.apk`, `README.md`, `HANDOFF.md`) |
| GitHub-токен | `/workspace/.github_token` |
| Playwright для тестов | `PYTHONPATH=/workspace/.pylib`, chromium `/usr/bin/chromium` |
| Патч-скрипты | `/workspace/patches/*.py` |
| Скриншоты проверок | `/workspace/*.png` |

## Ссылки
- Сайт: https://r1aven15.github.io/neon-tank-3d/
- Репозиторий: https://github.com/r1aven15/neon-tank-3d
- APK: `https://github.com/r1aven15/neon-tank-3d/releases/download/vX.Y/neon-tank-3d-vX.Y.apk`
- Package: `dev.r1aven15.neontank`

## Проверка после правок (обязательно)
```bash
python3 - <<'PY'
s=open('/workspace/project/super3dtank.html',encoding='utf-8').read()
i=s.index('<script>\n// ========== ЗВУК'); j=s.index('</script>', i)
open('/tmp/p.js','w',encoding='utf-8').write(s[i+9:j])
PY
node --check /tmp/p.js
```
Затем прогон в headless Chromium (`/usr/bin/chromium --enable-unsafe-swiftshader`) на 412×915:
меню → START → скриншот локации. Отладочный хук вставлять **только в копию `_t.html`**:
```js
window.__t = { game, THREE, scene, camera, tank, enemies, effects, applySkin,
  buildLocation, themeProps, backdrop, destructibles, weather, destroyDestructible };
```
Вставляется сразу после `applySkin(game.skin);\n  buildLocation(game.currentLoc);`.

## Сборка APK
```bash
cd /workspace/project
sed -i 's/android:versionCode="37"/android:versionCode="38"/; s/android:versionName="6.2"/android:versionName="6.3"/' android/AndroidManifest.xml
sed -i 's/NEON TANK 3D · v6.2/NEON TANK 3D · v6.3/' super3dtank.html
cd android && export JAVA_HOME=/workspace/tools/jdk-17.0.21.1+2 \
  PATH=/workspace/tools:/workspace/tools/jdk-17.0.21.1+2/bin:$PATH \
  ANDROID_HOME=/workspace/android-sdk && ./build_apk.sh
/workspace/android-sdk/build-tools/35.0.0/aapt2 dump badging ../dist/neon-tank-3d.apk | head -1
```
build-tools 34 ломается (d8 NPE на JDK 21) — используем 35.0.0.
Подпись: `android/neontank.keystore`, пароль `neontank` (обновления только с тем же ключом).

## Публикация
```bash
cd /workspace/.pages-repo
cp /workspace/project/super3dtank.html game.html && cp game.html index.html
cp /workspace/project/dist/neon-tank-3d.apk neon-tank-3d.apk
# обновить README.md (секция версии) и HANDOFF.md
git add -A && git commit -m "vX.Y: ..." && git push origin main
```
Релиз: REST API `POST /repos/r1aven15/neon-tank-3d/releases` с токеном из `/workspace/.github_token`,
затем `POST upload_url?name=neon-tank-3d-vX.Y.apk` и заголовком
`Content-Type: application/vnd.android.package-archive`.

## Структура кода (ориентиры)
- `LOCATIONS` — конфиг локаций: `bg, fog, fogDensity, groundColor, gridColor, treeLeafColor, hemiSky, sunColor, ambient`.
- `buildLocation(loc)` — земля → деревья → дома → `buildHorizon(loc)` → `buildDestructibles(loc)` → `buildWeather(loc)`.
- `buildPanorama(loc)` + `paintCity/paintToxic/paintLava/paintDesert/paintGreen/paintSnow` —
  цилиндр-панорама 2048×512 (r=170, h=130), у каждой локации своя картинка горизонта.
  Скай-градиент: стопы 0 / 0.55 / 0.86 / 1 (нижняя яркая дымка занимает только низ).
- `buildHorizon(loc)` → `buildCityHorizon` (34 башни с окнами, неон), `buildToxicHorizon` (баки,
  трубы, мёртвые деревья, лужи), `buildLavaHorizon` (2 вулкана-конуса, трубы), `buildDesertHorizon`
  (пирамиды, дюны). Объекты в `horizonObjs`, чистятся в `clearHorizon()`.
- `buildDestructibles(loc)` — неон-вывески (city, hp 8) и бочки (lava, hp 4) в `destructibles[]`;
  попадание пули → `destroyDestructible()`: вывеска гаснет и падает, бочка взрывается
  (урон врагам в r=11, цепная реакция в r=8). Апдейт — `updateDestructibles(dt)`.
- `buildWeather(loc)` — `weather`: кислотный дождь + вспышки и гром (toxic), снег (snow),
  пыль (desert), голограммы-реклама между башнями (city). Апдейт — `updateWeather(dt)`.
- `AudioEngine` — процедурный звук: `fire, explosion, wood, pickup, hurt, enemyDeath, rocket,
  bossRoar, chestOpen, chestPick, wave, combo, burn, impact, thunder`.
- Магазин: `SHOP_TABS`, `ownedWeapons`, `ownedArmor`, `WEAPONS_DATA`, `ARMOR_DATA`, `costMul`.
- Прогресс: `saveProgress()` / `loadProgress()` (localStorage).

## Фичи в игре
7 локаций (green, desert, snow, lava, toxic, space, city) · 4 оружия (cannon/dual/rocket/shotgun) ·
3 брони · ~19 скинов (4 VFX + ауры) · магазин с вкладками и EQUIP · боссы с фазами · мини-босс ·
волны и элита · разрушаемые деревья/дома/вывески/бочки · погода по локациям · экономика (алмазы,
daily streak, ×3 за рекламу, локации за дни/алмазы) · кооп PeerJS · панорамы и 3D-горизонты.

## Админ-код
`NT3D-OVERLORD-7X9K` — открывает всё.

## Правила работы
- Правим только `super3dtank.html`; изменения — точечные замены с `assert s.count(old)==1`.
- Не удалять существующее без просьбы, не ломать баланс, держать стиль и управление.
- Космос (`space`) — эталон, не трогать.
- Перед выдачей: `node --check` + Playwright-прогон + скриншоты + сборка APK.
- Версии: фичи → minor (6.2, 6.3…), versionCode +1.

## Бэкапы (проект не потеряется)
| Что | Где |
|---|---|
| Исходник в GitHub Pages | `game.html` / `index.html` в https://github.com/r1aven15/neon-tank-3d |
| Полный архив (игра + android + dist + docs) | https://github.com/r1aven15/neon-tank-3d/releases/download/v6.2/neon-tank-3d-v6.2-src.zip |
| Локальная копия архива | `/workspace/backups/neon-tank-3d-v6.2-src.zip` |
| Локальный git проекта | `/workspace/project/.git` (ветка `master`, коммиты по версиям) |
| Клон Pages | `/workspace/.pages-repo` (ветка `main`, синхронизирован с GitHub) |

Контроль целостности: `md5sum super3dtank.html` должен совпадать с `.pages-repo/game.html`
(на v6.2 — `c0f1888751175c48ab3d2fa30a2222b5`).

## Текущая версия
**v6.2** · versionCode **37** — разрушаемые вывески/бочки + погода по локациям (см. HANDOFF.md).
