#import "@preview/touying:0.8.0": touying-slides, config-common, config-page, config-colors, config-store, config-methods, utils
#import "colors.typ": palette
#import "typography.typ": fonts, sizes, typography, weights, spacing
#import "slides.typ": slide, section-slide, closing-slide
#import "components.typ": footer as render-footer
#import "components/frame.typ": frame

#let langdev-theme(aspect-ratio: "16-9", font: fonts.body, code-font: fonts.code,
  footer: [VRC LangDev], slide-number: true, closing: true, ..configs, body) = {
  assert(sys.version == version(0, 15, 1), message: "This release is pinned to Typst 0.15.1.")
  assert(configs.named().len() == 0, message: "Pass Touying config-xxx(...) as positional arguments.")
  let defaults = config-colors(..palette, primary: palette.accent,
    neutral-light: palette.secondary, neutral-lightest: palette.background,
    neutral-darkest: palette.foreground)
  let resolved = utils.merge-dicts(defaults, config-page(..utils.page-args-from-aspect-ratio(aspect-ratio)), ..configs.pos())
  show: touying-slides.with(
    defaults,
    config-store(font: font, code-font: code-font, footer: footer, slide-number: slide-number,
      indicator-margin: .01, indicator-scale: 1.25),
    config-page(..utils.page-args-from-aspect-ratio(aspect-ratio),
      margin: (x: 42pt, top: 24pt, bottom: 116pt),
      fill: resolved.colors.background, background: frame(resolved),
      header: none, footer: render-footer, footer-descent: 0pt),
    config-common(slide-fn: slide, new-section-slide-fn: section-slide,
      zero-margin-header: false, zero-margin-footer: false,
      subslide-preamble: self => if self.headings.any(it => it.depth == 2) {
        block(above: 0pt, below: spacing.slide-rule-body,
          stack(dir: ttb, spacing: spacing.slide-title-rule,
            text(size: sizes.slide, weight: weights.title, bottom-edge: "descender", {
              set par(leading: .45em)
              utils.display-current-heading(level: 2, numbered: false)
            }),
            box(width: 100%, height: 3pt,
              place(top + left, dy: 1.5pt,
                line(length: 100%, stroke: 3pt + self.colors.primary)))))
      }),
    config-methods(init: typography,
      alert: (self: none, body) => text(weight: weights.strong, fill: self.colors.foreground, body)),
    ..configs.pos(),
  )
  body
  if closing { closing-slide() }
}
