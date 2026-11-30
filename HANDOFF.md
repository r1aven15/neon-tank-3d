# HANDOFF — NEON TANK 3D (полный контекст для нового чата)

> Этот файл — «сохранёнка» проекта. Открой новый чат, прикрепи/процитируй его (или дай агенту путь/ссылку),
> и работа продолжится с того же места без потери контекста.

**Актуально на:** 2026-11-29 · **Версия:** v2.6 · **versionCode:** 18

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
