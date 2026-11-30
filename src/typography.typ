#import "colors.typ": syntax-theme
#let fonts = (
  // Official desktop OTF family, then Google Fonts' family name.
  // Missing-family warnings remain visible; fallback does not conceal missing LINE Seed.
  body: ("LINE Seed JP_OTF", "LINE Seed JP", "Noto Sans JP", "Noto Sans CJK JP", "DejaVu Sans"),
  code: ("JetBrains Mono", "DejaVu Sans Mono", "Liberation Mono", "Noto Sans JP"),
)
#let weights = (display: 800, title: 700, body: 400, strong: 700, current: 800, total: 700)
// Physical Touying canvas: 841.89 x 473.56 pt for 16:9.
#let sizes = (title: 38pt, section: 38pt, slide: 28pt, body: 23pt,
  code: 18pt, caption: 16pt, footer: 13pt)
#let typography(self: none, body) = {
  set text(font: self.store.font, weight: weights.body, size: sizes.body, fill: self.colors.foreground, lang: "ja")
  set par(leading: .55em, spacing: .65em)
  set list(indent: 1em, body-indent: .5em, spacing: .35em)
  set enum(indent: 1.2em, body-indent: .4em, spacing: .35em)
  set table(stroke: .8pt + self.colors.border, inset: .35em)
  show strong: set text(weight: weights.strong)
  show figure.caption: set text(size: sizes.caption, fill: self.colors.secondary)
  show footnote.entry: set text(size: sizes.footer)
  set heading(numbering: "1.1")
  show heading: set text(weight: weights.title)
  show raw: set text(font: self.store.code-font, weight: weights.body)
  set raw(theme: syntax-theme(self), tab-size: 4)
  show raw.where(block: false): it => box(fill: self.colors.surface,
    inset: (x: .18em, y: .06em), radius: 2pt, text(size: .9em, it))
  show raw.where(block: true): it => block(width: 100%, fill: self.colors.surface,
    inset: 12pt, radius: 3pt, stroke: (left: 3pt + self.colors.accent-secondary),
    { set text(size: sizes.code); set par(leading: .4em); it })
  body
}
