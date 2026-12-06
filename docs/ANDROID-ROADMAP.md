# Дорожная карта: Android на iPhone 11 (A13)

Референс — [Project Sandcastle](https://github.com/corellium/projectsandcastle)
(Corellium): Android 10 на iPhone 7 (A10) через checkm8 + pongoOS.
Архитектура там: pongoOS → loader (kernel + device tree) → Linux-ядро
→ AOSP userspace (ramdisk/system поверх ядра Android).

Для A13 путь тот же по схеме, но с другими этапами:

## Этап 0 — загрузочная база (есть сейчас) ✅

usbliter8 → патченный iBoot → m1n1 → Linux (Hoolock t8030).
См. [BOOTCHAIN.md](BOOTCHAIN.md).

## Этап 1 — стабильное Linux-ядро с хранилищем ❌

Блокеры (по порядку):

1. **NVMe** — доступ к встроенной памяти. Без него систему не на что ставить.
   Сейчас в работе у порта Hoolock (t8030). Это самый критичный пункт.
2. **Framebuffer/DRM** — нормальный вывод дисплея.
3. **Touch** — контроллер тача (у Sandcastle был демон hx-touchd).
4. **Кнопки, зарядка, USB-стабильность**.

## Этап 2 — ядро с Android-фичами ❌

- Android common patches: binder, ashmem/memfd, ion/dma-buf heaps, low-memory killer
- Конфиг `android-base` / `android-recommended` из upstream Android
- Проверка: запускается ли простой Android userspace в chroot/ramdisk
  (например, сборка Android Go с минимальным halium-подходом)

## Этап 3 — GPU ❌

Apple AGX GPU: открытый драйвер существует только на уровне Mesa/Asahi
(и то для M1/M2). Для A13 рендер-драйвера нет. Варианты:

- software rendering (SwiftShader / llvmpipe) — медленно, но для старта достаточно
- Форвард-порт AGX-драйвера на A13 — большой исследовательский труд

Без GPU: SurfaceFlinger/Gralloc на llvmpipe. Реально для теста, не для жизни.

## Этап 4 — userspace ❌

- Сборка AOSP (arm64), ramdisk + system в RAM (пока нет NVMe)
- Галу-прослойка: libhybris-подобный подход поверх Hoolock-ядро
- Halium-подход (как у портов Ubuntu Touch) — реалистичный путь:
  использовать штатное ядро устройства + Android HAL поверх

## Этап 5 — untethered ❌

Даже теоретически: usbliter8 — tethered BootROM-эксплойт.
Untether возможен только через подписание собственного образа
(недоступно) или новые эксплойты в iBoot/XNU. Долгосрочно.

## Реалистичная оценка

| Этап | Сложность | Состояние |
|---|---|---|
| 0. Загрузка Linux | — | сделано сообществом |
| 1. NVMe + периферия | высокая | WIP в Hoolock |
| 2. Android-патчи ядра | средняя | зависит от этапа 1 |
| 3. GPU | очень высокая | нет драйвера |
| 4. Userspace | высокая | зависит от 2–3 |
| 5. Untether | неизвестно | нет |

Минимальный проверяемый веха: **загрузить Android-ramdisk (Этап 2)
в RAM на iPhone 11** — как только NVMe или стабильный USB-storage
позволит поднять хотя бы tmpfs-AOSP shell.
