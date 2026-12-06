# Android на iPhone 11 (A13 / T8030) — исследовательский проект

**Статус: ПРЕДВАРИТЕЛЬНАЯ СТАДИЯ. Рабочих сборок Android на iPhone 11 не существует.**
Этот репозиторий — отправная точка для порта: загрузочная цепочка, статус железа,
дорожная карта. Никто в мире не запускал Android на A13.

## Почему Android не работает «по щелчку»

- **checkm8 не покрывает A13.** Project Sandcastle (Android 10 на iPhone) работает
  только на iPhone 7 / 7+ / iPod touch 7 (A10).
- **usbliter8** (июнь 2026, Paradigm Shift) — первый BootROM-эксплойт для A12/A13.
  Именно через него стало возможным грузить что-либо на iPhone 11.
- На A13 уже загружен **Linux** ([Hoolock-linux, ветка t8030](https://github.com/yhavry/Hoolock-linux/tree/t8030)).
  Linux — это ядро Android, поэтому этот путь и есть фундамент порта.

## Цепочка загрузки на сегодня

```
usbliter8 (BootROM, нужен донгл RP2350 + замена кабеля)
  → патченный iBSS/iBEC (patchfinder)
  → m1n1 (форк с фиксами A13)
  → ядро Linux (Hoolock, t8030) + DTB N104AP
  → (цель) AOSP userspace вместо обычного Linux
```

Подробно: [docs/BOOTCHAIN.md](docs/BOOTCHAIN.md)

## Что важно знать

- Всё **tethered**: после каждого выключения нужен комп и повторный запуск эксплойта.
- Система грузится **в RAM**: встроенная память (NVMe) ещё не работает.
- Скрипты здесь собраны из закреплённых апстримов и **не проверены на реальном
  устройстве** в этом репозитории. Использовать на свой риск.

## Структура

- [docs/BOOTCHAIN.md](docs/BOOTCHAIN.md) — как собрать и загрузить цепочку
- [docs/HW-STATUS.md](docs/HW-STATUS.md) — матрица статуса железа A13
- [docs/ANDROID-ROADMAP.md](docs/ANDROID-ROADMAP.md) — что нужно для Android
- [scripts/build-bootchain.sh](scripts/build-bootchain.sh) — сборка ядра+m1n1+DTB
- [scripts/usbliter8-prepare.md](scripts/usbliter8-prepare.md) — подготовка эксплойта

## Источники

- usbliter8 PoC: https://github.com/prdgmshift/usbliter8
- Linux на iPhone 11: https://github.com/yhavry/Hoolock-linux/tree/t8030
- Документация A13: https://github.com/yhavry/Hoolock-Docs-A13
- Фиксы m1n1 для A13: https://github.com/OrchardLinux/m1n1/pull/4
- Project Sandcastle (референс Android-порта на A10): https://github.com/corellium/projectsandcastle
