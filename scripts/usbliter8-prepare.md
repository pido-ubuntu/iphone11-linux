# Подготовка usbliter8 для iPhone 11

Эксплойт: https://github.com/prdgmshift/usbliter8 (PoC от Paradigm Shift).
Tethered: после каждого полного выключения — повтор.

## Ключевое для A13

- **RP2040-донгл не работает на A13** — нужен **RP2350** (см.
  [Leeksov/usbliter8ra1n](https://github.com/Leeksov/usbliter8ra1n)):
  схема «RP2350 → PWND DFU → переподключение кабеля к компу».
- Определение успеха в выводе DFU: `PWND:[usbliter8]`, `SRTG:[iBoot-4479.0.0.100.4]`.

## Сборка

```bash
git clone https://github.com/prdgmshift/usbliter8.git
cd usbliter8
cmake -S . && make
```

## Порядок (кратко)

1. Ввести iPhone 11 в DFU.
2. Прогнать usbliter8 через RP2350-донгл → устройство в PWND DFU.
3. Переподключить кабель к компу с клиентом.
4. Патченный iBSS (из IPSW своей iOS, патчится patchfinder'ом
   типа [Trussh/usbliter8](https://github.com/Trussh/usbliter8))
   загружается в PWND DFU и несёт дальше m1n1 / ядро.

Полная цепочка: [docs/BOOTCHAIN.md](../docs/BOOTCHAIN.md).
