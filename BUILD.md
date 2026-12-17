# BUILD

- **Stage & goal** — Stage 3 (Vertical Slice / Три визуальных прототипа): реализовать все три самодостаточных HTML-прототипа (`variant-a-archive.html`, `variant-b-switchboard.html`, `variant-c-swiss.html`) с общим блоком из 6 рубильников и 4 тематическими группами явлений (4×6), провести живую проверку в браузере (desktop + 390px mobile), независимое двухпоточное ревью (`code-review` + `gemini-frontend-design`) и показать пользователю итоговые визуалы.
- **Scope & constraints** — Создать `DESIGN.md`, `prototypes/variant-a-archive.html`, `prototypes/variant-b-switchboard.html`, `prototypes/variant-c-swiss.html`, обновить `./verify.sh`. Не менять `original/price_of_civilization.html` и не переписывать `index.html` до выбора пользователем одного из трёх вариантов.
- **Frozen interfaces / ownership** — `original/price_of_civilization.html` заморожен; 6 ID недостатков (`caries`, `fomo`, `slavery`, `zoonosis`, `work`, `monoculture`) и 24 ID явлений (`1`..`24`) с оригинальными текстами сохраняются полностью.
- **Deliverable** — `DESIGN.md`, три отревьюенных и исправленных самодостаточных прототипа в `prototypes/`, визуальная витрина-сравнение и зелёный `./verify.sh`.
- **Done when** — `./verify.sh` проходит с кодом `0`, все три прототипа проверены в браузере на десктопе и `390×844` без ошибок консоли и горизонтального скролла, все замечания двухпоточного ревью устранены и зафиксированы.
- **Verification** — `./verify.sh` + браузерная проверка всех 3 прототипов + инспекция финальных скриншотов.
- **Stop if** — Любой из прототипов не проходит проверку синтаксиса/данных после двух попыток исправления либо возникают системные проблемы с рендером в браузере.
