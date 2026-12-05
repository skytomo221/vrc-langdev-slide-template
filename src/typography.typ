#import "colors.typ": brand
#let fonts = (
  // Official desktop OTF family, then Google Fonts' family name.
  // Missing-family warnings remain visible; fallback does not conceal missing LINE Seed.
  body: ("LINE Seed JP_OTF", "LINE Seed JP", "Noto Sans JP", "Noto Sans CJK JP", "DejaVu Sans"),
  code: ("JetBrains Mono", "DejaVu Sans Mono", "Liberation Mono", "Noto Sans JP"),
)
#let weights = (display: 800, title: 700, body: 400, strong: 700, current: 800, total: 700)
// Internal strong style: paint only; padding must not affect text layout.
#let strong-style = (fill: brand.yellow, padding: .04em, weight: weights.strong)
#let marked-strong(body) = context {
  set text(weight: strong-style.weight)
  // LINE Seed's nominal descender is shorter than its actual g/p/q/y glyphs.
  // Include glyph bounds as well as font metrics, without changing line layout.
  let sample = [Agjpqy日本語]
  let top = calc.max(
    measure(text(top-edge: "ascender", bottom-edge: "baseline", sample)).height,
    measure(text(top-edge: "bounds", bottom-edge: "baseline", sample)).height)
  let bottom = calc.max(
    measure(text(top-edge: "baseline", bottom-edge: "descender", sample)).height,
    measure(text(top-edge: "baseline", bottom-edge: "bounds", sample)).height)
  highlight(fill: strong-style.fill, stroke: none, radius: 0pt,
    top-edge: top + strong-style.padding,
    bottom-edge: -bottom - strong-style.padding,
    extent: strong-style.padding, body)
}
// Physical Touying canvas: 841.89 x 473.56 pt for 16:9.
#let sizes = (title: 38pt, section: 38pt, slide: 28pt, body: 23pt,
  code: 18pt, caption: 16pt, footer: 13pt)
// The 10pt title gap leaves >=5pt after LINE Seed glyph descenders.
// Vertical rhythm. Block gaps collapse using Typst's normal spacing rules.
// Inset belongs inside code backgrounds; above/below belong outside them.
#let spacing = (
  slide-title-rule: 10pt, slide-rule-body: 28pt,
  heading-above: 24pt, heading-below: 16pt,
  code-above: 18pt, code-below: 18pt, code-inset: 12pt,
)
#let typography(self: none, body) = {
  set text(font: self.store.font, weight: weights.body, size: sizes.body, fill: self.colors.foreground, lang: "ja")
  set par(leading: .55em, spacing: .65em)
  set list(indent: 1em, body-indent: .5em, spacing: .35em)
  set enum(indent: 1.2em, body-indent: .4em, spacing: .35em)
  set table(stroke: .8pt + self.colors.border, inset: .35em)
  // Render the body, not the strong element, to avoid its additive weight.
  show strong: it => marked-strong(it.body)
  show figure.caption: set text(size: sizes.caption, fill: self.colors.secondary)
  show footnote.entry: set text(size: sizes.footer)
  set heading(numbering: "1.1")
  show heading: set text(weight: weights.title)
  show heading: set block(above: spacing.heading-above, below: spacing.heading-below)
  show raw: set text(font: self.store.code-font, weight: weights.body)
  set raw(theme: auto, tab-size: 4)
  show raw.where(block: false): it => box(fill: self.colors.surface,
    inset: (x: .18em, y: .06em), radius: 2pt, text(size: .9em, it))
  show raw.where(block: true): it => block(width: 100%, fill: self.colors.surface,
    above: spacing.code-above, below: spacing.code-below,
    inset: spacing.code-inset, radius: 3pt, stroke: (left: 3pt + self.colors.accent-secondary),
    { set text(size: sizes.code); set par(leading: .4em); it })
  body
}

