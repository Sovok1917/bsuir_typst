// -------------------------------------------
// Набор функций для оформления по СТП 01-2024
// -------------------------------------------

#let code_kind = "code"

// Состояние для скрытия номера страницы на титульном листе, реферате, задании (п. 2.2.8)
#let _hide_page_num = state("stp2024-hide-page-num", false)

// Внутренняя обёртка для многостраничных таблиц с надписью "Продолжение таблицы X" (п. 2.6.4)
#let _table_multi_page(continue-header-label: [], continue-footer-label: [], body) = context {
  let label-has-content = value => (
    (value.has("children") and value.children.len() > 0) or value.has("text")
  )

  let table-counter = counter("stp2024-table-uid")
  table-counter.step()
  let table-part-counter = counter("stp2024-table-part-" + str(table-counter.get().first()))

  show <table-footer>: footer => {
    table-part-counter.step()
    context if table-part-counter.get() != table-part-counter.final() and label-has-content(continue-footer-label) {
      footer
    }
  }

  show <table-header>: header => {
    table-part-counter.step()
    set par(first-line-indent: 0em, justify: false)
    context if table-part-counter.get().first() != 1 and label-has-content(continue-header-label) {
      header
      v(0.4em)
    }
  }

  grid(
    columns: (1fr,),
    inset: 0mm,
    grid.header(grid.cell(align(left + bottom)[#continue-header-label<table-header>])),
    body,
    grid.footer(grid.cell(align(right + top)[#continue-footer-label<table-footer>]))
  )
}


// -----------------------------------------------
// Шаблон для документа, оформленного по СТП 01-2024.
// -----------------------------------------------
#let template(first_page_number: false, italicize_latin: false, doc) = {

  set text(
    lang: "ru",
    // п. 2.1.1 : Шрифт
    font: "Times New Roman",
    fallback: false,
    style: "normal",
    size: 14pt,
    overhang: false,
    // п. 2.1.1 : Соответствие межстрочному интервалу MS Word (baseline-to-baseline)
    top-edge: "baseline",
    // п. 2.1.1 : Переносы разрешены везде, кроме заголовков, таблиц и рисунков
    hyphenate: true,
  )

  set page(
    // п. 2.1.1 : Формат A4 и поля
    paper: "a4",
    margin: (left: 30mm, right: 15mm, top: 20mm + 1.15em - 2mm, bottom: 20mm),

    // п. 2.2.8 : Нумерация страниц в правом нижнем углу;
    //            титульник, реферат и задание не нумеруются, но учитываются
    footer: context {
      set align(right)
      set text(14pt)
      if not _hide_page_num.get() and (first_page_number or counter(page).get().at(0) != 1) {
        counter(page).display("1")
      }
    },

    // Приложение Л : 10 мм от нижнего края листа
    footer-descent: 10mm,
  )

  set par(
    // п. 2.1.1 : Абзацный отступ 1,25 см, интервал 1,0, выравнивание по ширине
    first-line-indent: (amount: 12.5mm, all: true),
    leading: 1.15em,
    spacing: 1.15em,
    justify: true,
  )

  show par: p => {
    if italicize_latin {
      show regex("[^\u200B]\b[a-zA-Z]+\b"): it => emph(it)
      p
    } else {
      p
    }
  }

  // п. 2.2.3 : Рубрикация
  set heading(numbering: "1.1.1.1")

  let _heading_with_indent(numbering, title) = {
    set text(
      size: 14pt,
      weight: "bold",
      hyphenate: false,
    )
    set par(
      first-line-indent: 0em,
      justify: false,
    )

    let counter_str = if numbering != none {
      counter(heading).display(numbering)
    } else {
      ""
    }
    let number_width = if counter_str != "" {
      measure(counter_str).width + 0.35em
    } else {
      0em
    }

    // п. 2.1.1, 2.2.5, Приложение Л : sticky: true предотвращает отрыв заголовка от текста
    block(
      spacing: 2.3em,
      sticky: true,
      grid(
        columns: (12.5mm + number_width, 1fr),
        rows: auto,
        h(12.5mm) + counter_str,
        title,
      ),
    )
  }

  // Уровень 1 (раздел)
  show heading.where(level: 1): body => {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: code_kind)).update(0)
    counter(math.equation).update(0)

    pagebreak(weak: true)
    _heading_with_indent(body.numbering, upper(body.body))
  }

  // Уровень 2 (подраздел)
  show heading.where(level: 2): body => {
    _heading_with_indent(body.numbering, body.body)
  }

  // Уровень 3 (пункт): Приложение Л — с новой строки, отступ 12,5 мм, полужирный номер,
  // затем обычный текст (переносимый) и пробел перед основным текстом
  show heading.where(level: 3): body => {
    set text(size: 14pt, weight: "regular")
    let counter_str = if body.numbering != none {
      counter(heading).display(body.numbering)
    } else {
      ""
    }

    parbreak()
    v(2.3em, weak: true)
    text(weight: "bold", counter_str)
    if body.body != [] {
      [ ]
      body.body
      [ ]
    } else {
      [ ]
    }
  }

  // Уровень 4 (подпункт): Приложение Л — с новой строки, без доп. пустой строки, обычный шрифт номера
  show heading.where(level: 4): body => {
    set text(size: 14pt, weight: "regular")
    let counter_str = if body.numbering != none {
      counter(heading).display(body.numbering)
    } else {
      ""
    }

    parbreak()
    counter_str
    if body.body != [] {
      [ ]
      body.body
      [ ]
    } else {
      [ ]
    }
  }

  // п. 2.3.7 : Сложные перечисления
  set enum(numbering: "1")
  show enum.where(numbering: "1"): a => {
    let items = a.children.enumerate().map(
      ((index, item)) =>
        numbering(a.numbering, index + 1) + h(0.5em) + item.body + parbreak()
    )
    parbreak() + items.join()
  }

  // п. 2.8.1 - 2.8.6 : Список использованных источников при ручной нумерации "[1]"
  show enum.where(numbering: "[1]"): a => {
    let items = a.children.enumerate().map(
      ((index, item)) =>
        "[" + str(index + 1) + "]" + h(0.4em) + item.body + parbreak()
    )
    parbreak() + items.join()
  }

  // п. 2.3.5 : Простые перечисления
  set list(
    indent: 12.5mm,
    marker: "–",
  )
  show list: a => {
    let items = a.children.map(
      item => a.marker + h(0.5em) + item.body + parbreak()
    )
    parbreak() + items.join()
  }

  // Блоки кода / конфигураций (в т.ч. в приложениях): без абзацного отступа и выравнивания по ширине
  show raw.where(block: true): set text(font: "Courier New", size: 10pt)
  show raw.where(block: true): set par(first-line-indent: 0em, justify: false)

  // п. 2.5.5, п. 2.6.2 : Разделитель и нумерация рисунков/таблиц
  set figure.caption(separator: " – ")
  set figure(numbering: n => {
    let heading_counter = str(counter(heading).get().at(0))
    heading_counter + "." + str(n)
  })

  // п. 2.5.5 : Оформление рисунков
  show figure.where(kind: image): set figure(supplement: "Рисунок")
  show figure.where(kind: image): fig => {
    set text(hyphenate: false)
    set par(first-line-indent: 0em, justify: false)

    block(
      breakable: false,
      above: 1.65em,
      below: 2.3em,
    )[
      #block(below: 2.3em, fig.body)
      #block(above: 2.3em, fig.caption)
    ]
  }

  // Листинг кода (экспериментальный)
  show figure.where(kind: code_kind): set figure.caption(position: top)
  show figure.where(kind: code_kind): it => context {
    show raw: set text(font: "Courier New", size: 10pt)
    set align(left)
    set block(breakable: true)

    show figure.caption: b => context {
      set text(hyphenate: false)
      set par(first-line-indent: 0em, justify: false)
      let num_str = if b.numbering != none { b.counter.display(b.numbering) } else { "" }
      let prefix = [#b.supplement #num_str#b.separator]

      grid(
        columns: (measure(prefix).width + 0.1em, 1fr),
        prefix,
        b.body,
      )
    }

    block(above: 2.3em, below: 1em, it.caption) + block(above: 0em, below: 2.3em, it.body)
  }

// Таблицы: сбрасываем baseline top-edge, абзацный отступ и пересчитываем leading под cap-height/descender
  show table: set text(top-edge: "cap-height", bottom-edge: "descender")
  show table: set par(first-line-indent: 0em, justify: false, leading: 0.35em, spacing: 0.35em)
  set table(inset: (x: 5pt, y: 5pt))
  show table.cell: set align(horizon)

  // п. 2.6.5, Приложение Л : Все строки заголовка таблицы (table.header или y == 0)
  // принудительно выравниваются по центру (гор. + верт.), без жирного и переносов
  show table.cell.where(y: 0): set text(weight: "regular", hyphenate: false)
  show table: it => {
    if it.has("label") and it.label == <stp2024-table-done> {
      return it
    }

    let fields = it.fields()
    let children = fields.remove("children")
    let orig_align = fields.at("align", default: auto)
    let _ = fields.remove("align", default: none)

    let cols = fields.at("columns", default: 1)
    let col_count = if type(cols) == int {
      cols
    } else if type(cols) == array {
      calc.max(1, cols.len())
    } else {
      1
    }

    let hdr = children.find(c => type(c) == content and c.func() == table.header)
    let header_rows = if hdr != none {
      let hdr_children = hdr.fields().at("children", default: ())
      let slots = hdr_children
        .filter(c => type(c) == content and c.func() != table.hline and c.func() != table.vline)
        .map(c => {
          let cf = c.fields()
          cf.at("colspan", default: 1) * cf.at("rowspan", default: 1)
        })
        .sum(default: 0)
      calc.max(1, calc.ceil(slots / col_count))
    } else {
      1
    }

    let header_align = (x, y) => {
      if y < header_rows {
        center + horizon
      } else if type(orig_align) == function {
        orig_align(x, y)
      } else if type(orig_align) == array {
        orig_align.at(calc.rem(x, orig_align.len()))
      } else {
        orig_align
      }
    }

    [#table(..fields, align: header_align, ..children)<stp2024-table-done>]
  }

  // п. 2.6.2, п. 2.6.4 : Оформление таблиц (автоматический перенос с "Продолжение таблицы X.Y")
  show figure.where(kind: table): set figure(supplement: "Таблица")
  show figure.where(kind: table): it => context {
    set align(left)
    set block(breakable: true)
    show table.cell: set block(breakable: false)

    show figure.caption: b => context {
      set text(hyphenate: false)
      set par(first-line-indent: 0em, justify: false)
      let num_str = if b.numbering != none { b.counter.display(b.numbering) } else { "" }
      let prefix = [#b.supplement #num_str#b.separator]

      grid(
        columns: (measure(prefix).width + 0.1em, 1fr),
        prefix,
        b.body,
      )
    }

    let fig_num = if it.numbering != none { it.counter.display(it.numbering) } else { "" }
    let table_body = if it.body.func() != image {
      _table_multi_page(
        continue-header-label: [Продолжение таблицы #fig_num],
        it.body,
      )
    } else {
      it.body
    }

    block(above: 2.3em, below: 0.45em, it.caption) + block(above: 0em, below: 2.3em, table_body)
  }

  // п. 2.4.6 : Формулы
  set math.equation(block: true, numbering: (.., num) => {
    set text(font: "Times New Roman", style: "normal")
    "(" + str(counter(heading).get().at(0)) + "." + str(num) + ")"
  })
  show math.equation: set block(above: 1.55em, below: 2.3em)
  show math.equation: set text(
    font: ("TeX Gyre Termes Math", "XITS Math"),
    fallback: true,
    style: "italic",
  )

  // п. 2.9.1, п. 2.9.2 : Сноски
  show footnote.entry: it => {
    set text(size: 14pt)
    set par(leading: 1.15em)
    it
  }
  set footnote(numbering: "1)")
  set footnote.entry(
    indent: 12.5mm,
    separator: line(length: 30% + 0pt, stroke: 1pt),
    clearance: 0em,
    gap: 1.15em,
  )

  set ref(supplement: none)

  // п. 2.2.7 : Содержание
  show outline: it => {
    show heading: body => {
      set text(size: 14pt, hyphenate: false, weight: "bold")
      set par(first-line-indent: 0em, justify: false)
      set align(center)
      pagebreak(weak: true)
      block(upper(body.body), spacing: 2.3em)
    }

    show outline.entry: it => {
      set par(first-line-indent: 0em, justify: false)
      link(
        it.element.location(),
        grid(
          columns: (auto, 1fr, auto),
          align: (auto, auto, right + bottom),
          it.indented(
            it.prefix(),
            none,
          ),
          {
            it.body()
            sym.space
            box(width: 1fr, it.fill)
          },
          {
            sym.space
            it.page()
          },
        ),
      )
    }

    set text(hyphenate: false)
    it
  }

  set outline(depth: 2)

  // п. 2.8.1 : Список использованных источников
  set bibliography(
    title: [Список использованных источников],
    style: "gost-r-7-0-5-2008-VAK9.csl",
    full: true,
  )

  show bibliography: it => {
    show heading: h => {
      set text(size: 14pt, weight: "bold", hyphenate: false)
      set par(first-line-indent: 0em, justify: false)
      set align(center)
      pagebreak(weak: true)
      block(upper(it.at("title")))
      v(1.15em)
    }

    show block: it => {
      show "] ": "]" + h(0.4em)
      par(it.body, first-line-indent: (amount: 12.5mm, all: true))
    }

    it
  }

  doc
}


#let ru_alph = "абвгдежзиклмнпрстуфхцшщэюя".clusters()


// п. 2.3.8 : Буквенное перечисление
#let abclist(..a) = {
  set enum(indent: 25mm, body-indent: 0.5em, numbering: "1)")

  let items = a.pos().enumerate().map(
    ((idx, item)) => ru_alph.at(idx) + ")" + h(0.5em) + item + parbreak()
  )
  parbreak() + items.join()
}


// п. 2.4.7, Приложение Л : Расшифровка символов формулы (выравнивание по левому краю символов)
#let explanation(..args) = context {
  set par(first-line-indent: 0em, justify: false)
  let gde_width = measure([где]).width

  grid(
    columns: (gde_width + 0.5em, 1fr),
    [где],
    grid(
      columns: (auto, 1fr),
      align: (left, left),
      rows: auto,
      column-gutter: 0.5em,
      row-gutter: 1.15em,
      ..args
    ),
  )
}


#let longtable(..table-args) = table(..table-args)


#let no_indent_block(justify: false, body) = block({
  set par(first-line-indent: 0em, justify: justify)
  body
})


// Приложение В : Подписи на титульном листе
#let title_signatures(right_align: right, row_gutter: 2.3em, ..rows) = no_indent_block({
  grid(
    columns: (1fr, auto),
    align: (left, right_align),
    column-gutter: 1em,
    row-gutter: row_gutter,
    ..rows.pos().flatten(),
  )
})


// п. 2.2.8 : Страницы без вывода номера, но с учётом в общей нумерации
#let unnumbered(body) = {
  _hide_page_num.update(true)
  body
  pagebreak(weak: true)
  _hide_page_num.update(false)
}


// Ненумеруемый заголовок раздела (Реферат, Введение, Заключение, Список использованных источников)
#let heading_unnumbered(body) = {
  show heading: it => {
    set align(center)
    set text(size: 14pt, weight: "bold", hyphenate: false)
    set par(first-line-indent: 0em, justify: false)
    pagebreak(weak: true)
    block(upper(it.body), spacing: 2.3em)
  }
  heading(body, numbering: none)
}


// п. 2.7.1 - 2.7.3 : Приложение
#let appendix(..args, body) = context {
  counter(figure.where(kind: image)).update(0)
  counter(figure.where(kind: table)).update(0)
  counter(figure.where(kind: code_kind)).update(0)
  counter(math.equation).update(0)

  let cnt = counter("appendix")
  let cnt_disp = upper(ru_alph.at(cnt.get().at(0)))
  let atype = args.at("type")
  let aname = args.at("title")
  let alabel = args.at("label", default: none)
  if alabel != none and type(alabel) != label {
    panic("`label` argument of `appendix` functions expects type `label`")
  }

  let heading_counter = upper(ru_alph.at(counter("appendix").get().at(0)))

  set figure(numbering: n => heading_counter + "." + str(n))
  set math.equation(numbering: n => {
    set text(font: "Times New Roman", style: "normal")
    "(" + heading_counter + "." + str(n) + ")"
  })

  // Локальная область видимости show heading, чтобы не ломать заголовки внутри body
  {
    show heading: it => {
      set text(size: 14pt, weight: "bold", hyphenate: false)
      set par(first-line-indent: 0em, justify: false)
      set align(center)
      pagebreak(weak: true)
      block([ПРИЛОЖЕНИЕ #cnt_disp \ (#atype) \ #aname], below: 2.3em)
    }
    heading(outlined: false, [])
  }

  {
    show figure: none
    set figure.caption(separator: " ")
    [
      #figure(
        kind: "hidden_appendix",
        supplement: [Приложение],
        numbering: (..) => cnt_disp,
        caption: [(#atype) #aname],
      )[]
      #if alabel != none {
        alabel
      }
    ]
  }

  body
  counter("appendix").step()
}


#let full_outline() = {
  outline()
  outline(title: none, target: figure.where(kind: "hidden_appendix"))
  pagebreak(weak: true)
}


#let listing(caption, body) = figure(
  body,
  caption: caption,
  kind: code_kind,
  supplement: "Листинг",
)


#let no_italic(word) = { "\u{200B}" + word }

#import "frame.typ": frame
#import "listOfDocuments.typ": listOfDocuments

#let frame = frame
#let list_of_documents = listOfDocuments

#let listing_diploma(caption, body) = [
  #" "
  #block(inset: (left: 0em))[
    #show raw: set text(font: "Courier New", size: 10pt)
    #body
  ]
  #" "
]
