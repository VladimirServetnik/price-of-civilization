# BUILD

- **Stage & goal** — Stage 2 (Discovery & Design Lock): завершить аудит UX/фронтенда и ИИ-паттернов (`docs/UX_AUDIT.md`), согласовать с пользователем открытые решения по дизайну/компоновке/формату и зафиксировать `DESIGN.md` до изменения `index.html`.
- **Scope & constraints** — Только анализ `original/price_of_civilization.html`, документация в `docs/UX_AUDIT.md` и согласование `DESIGN.md`. Non-goal: не менять игровой HTML/CSS/JS в `index.html` до утверждения направления.
- **Frozen interfaces / ownership** — `original/price_of_civilization.html` заморожен навсегда; стабильны 6 ID недостатков (`caries`, `fomo`, `slavery`, `zoonosis`, `work`, `monoculture`) и 24 ID явлений (`1`..`24`).
- **Deliverable** — Готовый документ `docs/UX_AUDIT.md`, ответы пользователя на 3 вопроса и зафиксированный файл `DESIGN.md`.
- **Done when** — Пользователь подтвердил визуальное направление, компоновку и формат вывода, а `DESIGN.md` записан и закоммичен перед стартом Stage 3 (Vertical Slice).
- **Verification** — `./verify.sh` проходит успешно (exit code `0`).
- **Stop if** — Пользователь изменит базовый скоуп игры (например, запросит другой стек/бэкенд или изменение набора из 6 недостатков и 24 явлений).
