## Environment & Template Import
- Documents use Typst (not LaTeX). Never output LaTeX syntax.
- The BSUIR СТП 01-2024 template is installed as a local Typst package named `bsuir_gost`.
- Every standalone document MUST start with:
  ```typst
  #import "@local/bsuir_gost:0.1.0" as stp2024
  #show: stp2024.template
  ```
- Compile and check with:
  - `typst compile main.typ`
  - `python /home/sovok/Documents/Education/bsuir_typst/linter/linter.py main.typ`

## Title Page & Front Matter (СТП 1.2.6 – 1.2.11, 2.2.8)
- Wrap front-matter pages that must NOT display page numbers (title page, Реферат, Задание) in `#stp2024.unnumbered[ ... ]` (page 1 is already unnumbered by default).
- Wrap custom-aligned title page blocks in `#stp2024.no_indent_block[ ... ]` so the global `12.5mm` indent and justification do not distort them.
- For the title page role/name pairs (`Студент`, `Руководитель`, etc., per Приложение В), ALWAYS use `#stp2024.title_signatures(...)`:
  ```typst
  #stp2024.title_signatures(
    ([Студент], [В.Д. Иванов]),
    ([Руководитель], [Е.Д. Петров]),
  )
  ```
- Use `#stp2024.full_outline()` for `СОДЕРЖАНИЕ` (so appendices appear automatically).
- Use `#stp2024.heading_unnumbered([Введение])` / `[Заключение]` for unnumbered sections.

## Headings & Punctuation (СТП 2.2.5 + `linter.py`)
- Never manually number headings (`1`, `1.1`, `1.1.1`). Use `=`, `==`, `===`, `====`.
- **Level 1 (`=`) & Level 2 (`==`)**: Do NOT end with a period or other punctuation.
  - Level 1 is automatically uppercased and starts on a new page.
  - Level 2 must be sentence-case (`== Анализ требований`, not ALL CAPS).
- **Level 3 (`===`)**: Пункты (run-in format). MUST end with a period (`.`), e.g.:
  ```typst
  === Основные характеристики системы.
  Текст пункта начинается прямо после заголовка.
  ```
- NEVER escape decimal commas with LaTeX braces like `11{,}55`. In Typst math mode, write `$11,55$` directly.
## Lists (СТП 2.3.5, 2.3.7, 2.3.8 + `linter.py`)
- **Bullet lists (`-`)**: Every item MUST start with a lowercase letter. All items except the last MUST end with `;`; the last item MUST end with `.`.
- **Numbered lists (`+`)**: Complex multi-sentence items; start with a capital letter and end with `.`.
- **Lettered lists**: Use `#stp2024.abclist([первый элемент;], [второй элемент.])` instead of manual `а)`, `б)`.

## Tables (СТП 2.6.2 – 2.6.9)
- Wrap every table in `#figure(kind: table, caption: [...], table(...)) <tab_label>`.
- **Caption rules**: No trailing punctuation (no `.` at the end of `caption`). Keep captions concise in sentence case.
- **Header styling**: NEVER bold (`*...*`) table column headers. The template centers headers horizontally and vertically automatically.
- **Multi-page tables**: Standard `table(...)` inside `#figure(kind: table, ...)` automatically gets `"Продолжение таблицы X.Y"` on continued pages. Always wrap the repeating header row(s) in `table.header(...)` (e.g., `table.header([Наименование], [Значение])`, or include the `1`, `2`, `3` column-number row inside `table.header(...)` if using СТП Рисунок 2.3 style).
- Do NOT leave empty cells in tables; put `–` (en-dash, `--`) for missing data (СТП 2.6.9).

## Figures & Cross-References (СТП 2.5.5 – 2.5.6 + `linter.py`)
- Every `#figure` MUST have a `<label>` and MUST be referenced in the text with `@label`.
- Figure captions MUST NOT end with `.` or other punctuation.
- The template sets `ref(supplement: none)` so `@fig1` outputs `2.1` (not `Рисунок 2.1`). Always write the Russian word manually in the right grammatical case: `на рисунке @fig1`, `в таблице @tab1`, `по формуле @eq1`.

## Equations & Math Mode (СТП 2.3.14 – 2.4.7)
- Multi-letter words and Cyrillic subscripts/text inside `$ ... $` MUST be quoted in double quotes, e.g. `$x_"вых"$`, `$U_"вх"$`, `$K_"о.с"$`, so XITS Math renders them upright and properly.
- Separate displayed equations from surrounding text; do not put `[кг·м²]` in brackets inside symbolic equations (put units in the text before the formula, or after the numeric result).
- Explain unintroduced symbols immediately after the equation using:
  ```typst
  #stp2024.explanation(
    [$x_"вых"$ --], [выходное напряжение, В;],
    [$y$ --], [входной параметр.],
  )
  ```

## Appendices & Bibliography (СТП 2.7 – 2.8)
- Use `#stp2024.appendix(title: [...], type: [обязательное], label: <app_a>)[ ... ]` (types: `обязательное`, `рекомендуемое`, `справочное`).
- Use `--` for en-dashes (`–`) in text, ranges, and explanations.
- For strict ГОСТ 7.1-2003 compliance, format the reference list using `#stp2024.heading_unnumbered([Список использованных источников])` and a scoped `{ set enum(numbering: "[1]") ... }` block, separating `: ; -- /` with spaces on both sides and ordering entries by first appearance in text.
