# NEON TANK 3D

Браузерная 3D-игра на Three.js: танковый выживач с волнами врагов, боссами, магазином и апгрейдами.

**Играть:** https://r1aven15.github.io/neon-tank-3d/
**Android APK:** [скачать](https://github.com/r1aven15/neon-tank-3d/releases/download/v1.1/neon-tank-3d.apk) · [все релизы](https://github.com/r1aven15/neon-tank-3d/releases)

| Игра | APK |
|---|---|
| ![QR игра](qr-game.png) | ![QR APK](qr-apk.png) |

## v1.1 — графика и музыка
- Синтвейв-небо на шейдере (градиент, полосатое солнце, звёзды) под каждую локацию
- ACES-тонмаппинг, неоновая сетка на земле с emissive-картой, glow-спрайты у пуль/бонусов
- Взрывы: огненный шар, искры и динамический свет; пыль из-под гусениц; виньетка и сканлайны
- Авто-деградация качества при FPS < 42
- Новый музыкальный движок: Am–F–C–G, реверб + дилей, сайдчейн, вступление/грув/сбивка, 112–140 BPM, слои под босса и низкое HP

## Что внутри
- Процедурная музыка (синтвейв, 110–140 BPM) и звуки на Web Audio API — ни одного внешнего файла
- 4 локации: Green Valley, Desert, Snow (лёд), Lava City (обжигающие зоны)
- Типы врагов grunt / scout / brute, волны каждые 30 с, босс с двумя фазами каждые ~70 с
- Магазин: 6 апгрейдов + 4 оружия + 3 брони, всё в localStorage
- Комбо-множитель до ×5, баффы щита и скорострельности

## Управление
- Телефон: левый джойстик — движение, правый — башня, круглая кнопка — огонь, слева от неё — бомба
- ПК: WASD/стрелки, мышь — прицел, ЛКМ — огонь, Пробел — бомба

## APK
- Android 6+, ~230 КБ, работает офлайн (Three.js зашит в ассеты)
- WebView-обёртка: `android/src/dev/r1aven15/neontank/MainActivity.java`
- Сборка без Gradle: `cd android && ANDROID_HOME=/opt/android-sdk ./build_apk.sh`
- Keystore: `android/neontank.keystore` (пароль `neontank`) — обновления ставятся поверх

## Обновить сайт
```bash
cp super3dtank.html index.html && cp super3dtank.html game.html
git add -A && git commit -m "update" && git push
```
