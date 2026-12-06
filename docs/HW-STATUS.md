# Статус железа A13 (T8030) под Linux

Сводка по состоянию на сегодня. Свежие данные:
https://github.com/yhavry/Hoolock-Docs-A13/blob/master/features/A13.md

| Компонент | Статус | Примечание |
|---|---|---|
| BootROM exploit | ✅ | usbliter8, tethered, RP2350-донгл |
| USB | ✅ | network gadget работает |
| Backlight | ✅ | |
| CPUFreq | ⚠️ | частично, без turbo |
| SMC | ✅ | |
| NVMe (встроенная память) | ❌ WIP | без него всё в RAM |
| GPU (AGX) | ❌ | нет драйвера |
| Touch | ❌ | |
| Wi-Fi / BT | ❌ | нет прошивок |
| Кнопки / зарядка | ❌ / частично | |
| Дисплей (framebuffer) | ⚠️ | подсветка есть, вывод сырой |

## Что это значит для Android

Android-порту блокируют те же пункты, что и полноценному Linux:
**NVMe** (некуда ставить систему), **GPU** (SurfaceFlinger без GPU
нереалистичен), **touch** (телефон без тача не управляется).
Пока это не закрыто в Linux-ядре, Android на A13 невозможен.
