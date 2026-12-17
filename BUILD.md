# BUILD

- **Stage & goal** — Stage 4B-2 (финальный) завершён: сгенерированы и интегрированы все 30 объёмных 3D-иллюстраций эмалевых значков в `assets/tiles/` и `index.html` для единой 30-гексовой карты (`3–4–5–6–5–4–3` на desktop, `3–2–3–2…` на mobile) в Стиле 3.
- **Scope & constraints** — `assets/tiles/*.webp` (30 файлов), `index.html`, `verify.sh`, `BUILD.md`, `HANDOFF.md`. `original/price_of_civilization.html` неприкосновенен.
- **Frozen interfaces / ownership** — `original/price_of_civilization.html` неприкосновенен; дословная идентичность текстов `FLAWS` (6 объектов: `id`, `title`, `root`) и `PHENOMENA` (24 объекта: `id`, `title`, `deps`, `desc`); URL-параметр `?off=...`; инвариант отсутствия спойлеров при `hover`; слоты `[data-asset-slot="flaw-<id>|phen-<id>"]` и `#hoverArtFace` отображают прозрачные WebP-значки из `assets/tiles/`.
- **Deliverable** — Финальный `index.html` с 30 прозрачными 3D-эмалевыми значками в `assets/tiles/`, обновлённый `verify.sh` (проверяющий все 30 ассетов) и пройденный Chrome CDP QA (`1440×900` + `390×844` со скриншотами).
- **Next stage** — Проект завершён (опционально: публикация на статическом хостинге по запросу пользователя).
- **Done when** — `./verify.sh` проходит с кодом `0`, Chrome QA (`1440×900` и `390×844`) подтверждает `0` ошибок консоли, `30/30` загруженных изображений, `0` переполнения, рабочий `#hoverCard`, сохранение фокуса и возврат фокуса из `<dialog>`.
- **Verification** — `./verify.sh` + headless Chrome CDP QA (`1440×900` и `390×844`).
- **Stop if** — Нарушена дословность данных или изменён `original/price_of_civilization.html`.
