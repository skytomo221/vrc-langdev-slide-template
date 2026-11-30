#import "@preview/touying:0.8.0": utils
#import "logo.typ": logo
#import "../typography.typ": sizes
#import "page-indicator.typ": page-indicator, indicator-bounds, indicator-size
// Fixed vector separators: no font glyphs or font-dependent metrics.
#let separator(color) = box(width: 4pt, height: 8pt, baseline: -1pt,
  place(top + left,
    line(start: (0pt, 8pt), end: (4pt, 0pt), stroke: 1pt + color)))
// Page-wide foreground, independent of text margins. Clip only the unused
// space around the CONSTANT maximum geometry bounds, never the actual circles.
#let branding(self, thick: false, indicator: true) = {
  let (width, height) = utils.get-page-dimensions(self)
  let frame = width * if thick { .02 } else { .01 }
  let inset = frame + width * self.store.indicator-margin
  let canvas = indicator-size(width, scale: self.store.indicator-scale)
  let unit = canvas / 220
  let bounds = indicator-bounds
  let visible-width = (bounds.right - bounds.left) * unit
  let visible-height = (bounds.bottom - bounds.top) * unit
  // Honor the existing footer visibility controls for compatibility.
  let visible = self.page.at("footer", default: none) != none
  box(width: width, height: height, {
    if visible and self.store.footer != none {
      let logo-width = width * .14
      let gap = 8pt
      // Reserve the indicator's maximum bounds, even on title pages.
      let text-width = width - 2 * inset - logo-width - gap - visible-width - gap
      place(bottom + left, dx: inset, dy: -inset,
        grid(columns: (logo-width, text-width), gutter: gap, align: horizon,
          logo(logo-width),
          text(size: sizes.footer, fill: self.colors.secondary, context {
            set par(leading: .25em, spacing: 0pt)
            let title = self.info.at("title", default: none)
            let has-title = title != none and title != [] and title != ""
            let section = utils.current-heading(level: 1)
            let has-section = section != none
            if has-title or has-section {
              separator(self.colors.secondary)
              h(8pt)
              if has-title { title }
              if has-title and has-section {
                h(8pt)
                separator(self.colors.secondary)
                h(8pt)
              }
              if has-section {
                utils.display-current-heading(level: 1, numbered: false)
              }
            }
          })))
    }
    if visible and indicator and self.store.slide-number {
      place(bottom + right, dx: -inset, dy: -inset,
        block(width: visible-width, height: visible-height, clip: true, {
          place(top + left, dx: -bounds.left * unit, dy: -bounds.top * unit,
            context page-indicator(utils.slide-counter.get().first(),
              utils.last-slide-counter.final().first(), self.colors,
              self.store.font, width: canvas))
        }))
    }
  })
}
