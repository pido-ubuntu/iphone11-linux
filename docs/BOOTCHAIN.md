# Загрузочная цепочка iPhone 11 (T8030)

Как на текущий момент грузится стороннее ядро на iPhone 11 (A13).
Всё tethered и в RAM — NVMe-хранилище ещё не поддержано.

## Требования

- iPhone 11 (любой ревизии, CPID 0x8030)
- Комп с macOS или Linux, кабель Lightning/USB-C
- Донгл на **RP2350** для usbliter8 (RP2040 на A13 не работает)
- Python 3, CMake, arm64 cross-toolchain (aarch64-none-elf, aarch64-linux-gnu)

## Шаг 1. usbliter8 → PWND DFU

Эксплойт Paradigm Shift для BootROM A12/A13.

```bash
git clone https://github.com/prdgmshift/usbliter8.git
cd usbliter8
cmake -S . && make
```

Ввод устройства в DFU, запуск эксплойта (порядок зависит от setup:
донгл RP2350 → PWND DFU → переподключение кабеля к компу).
Успех видно в выводе DFU: `PWND:[usbliter8]`.

## Шаг 2. Патченный iBoot

iBoot на A12/A13 лочит CTRR, поэтому грузится патченная версия
(снятие проверки подписей image4, разблокировка CTRR, boot-args):

```bash
git clone https://github.com/Trussh/usbliter8.git   # universal iBoot/iBSS/iBEC patchfinder
```

Фirmware-файлы (iBSS/iBEC) извлекаются из IPSW с ipsw.me для своей
версии iOS, патчатся patchfinder'ом и отправляются через usbliter8 handler.

## Шаг 3. m1n1 с фиксами A13

m1n1 (загрузчик из Asahi) адаптирован на A12/A13. Для iPhone 11
(N104AP, T8030) нужны три фикса:

- CTRR: чтение M4-only регистра `CTRR_M4_LWR_EL2` на A13 → ESR 0x2000000,
  нужен обход для `features_unknown`
- UART: включить приёмник RX (polled), иначе proxyclient не получает ответ
- USB: ADT iPhone 11 содержит безымянный узел `usb-drd` / `atc-phy` (AUSB USB2 phy),
  нужны fallback на порт 0 и включение phy как `phy-apple-ausb`

См. https://github.com/OrchardLinux/m1n1/pull/4

## Шаг 4. Ядро Linux + DTB

```bash
git clone -b t8030 https://github.com/yhavry/Hoolock-linux.git
```

Конфиг и сборка — по документации HoolockLinux:
https://github.com/HoolockLinux/docs/blob/master/tutorials/SETUP.md

Device tree: `arch/arm64/boot/dts/apple/` — N104AP (t8030), ветка t8030.

## Шаг 5. Сборка образа и загрузка

`m1n1-linux.bin = m1n1 + dtb + kernel Image` (склейка конкатенацией),
либо по-порядку через proxyclient. Автоматизирует
[build-bootchain.sh](../scripts/build-bootchain.sh).

Загрузка патченного iBSS через usbliter8 handler:

```
usbliter8ctl boot ibss_patched.raw   # iBSS несёт в себе m1n1-linux.bin
```

## Что работает после загрузки Linux (на текущий момент)

USB (network через gadget), подсветка, CPUFreq (частично, без turbo),
SMC и часть прочих устройств. Полный и свежий список:
https://github.com/yhavry/Hoolock-Docs-A13/blob/master/features/A13.md
