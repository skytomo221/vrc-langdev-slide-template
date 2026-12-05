#import "@preview/touying:0.8.0": touying-slide-wrapper, touying-slide, config-common, config-page, utils
#import "typography.typ": sizes, weights
#import "components.typ": rule
#import "components/frame.typ": frame
#import "components/branding.typ": branding
#import "components/logo.typ": logo

#let slide(config: (:), repeat: auto, setting: body => body, composer: auto, ..bodies) = touying-slide-wrapper(self => {
  let effective = utils.merge-dicts(self, config)
  let overlay = branding(effective)
  touying-slide(self: effective, config: config-page(foreground: overlay + effective.page.at("foreground", default: none)), repeat: repeat,
    setting: body => {
      // Measure the body using font edges; keep footer/indicator metrics untouched.
      set text(top-edge: "ascender", bottom-edge: "descender")
      setting(body)
    }, composer: composer, ..bodies)
})
#let special(self, config, setting, body, indicator: true) = {
  let effective = utils.merge-dicts(self, config-page(header: none),
    config-common(subslide-preamble: none), config)
  touying-slide(self: effective,
    config: config-page(
      background: frame(effective, thick: true),
      foreground: branding(effective, thick: true, indicator: indicator) + effective.page.at("foreground", default: none)), setting: setting, body)
}
#let present(value) = value != none and value != [] and value != ""

#let title-slide(config: (:)) = touying-slide-wrapper(self => {
  special(self, config, body => align(left + horizon, body), {
    let edition = self.info.at("edition", default: none)
    if present(edition) {
      block(below: 10pt, box(fill: self.colors.primary, inset: (x: 8pt, y: 4pt),
        text(size: sizes.caption, fill: self.colors.accent-foreground, edition)))
    }
    block(above: 0pt, below: 10pt,
      text(size: sizes.title, weight: weights.display, self.info.title))
    if present(self.info.subtitle) {
      block(above: 0pt, below: 10pt, text(size: sizes.body, fill: self.colors.secondary, self.info.subtitle))
    }
    block(above: 0pt, below: 10pt, rule(self))
    set text(size: sizes.caption, fill: self.colors.secondary)
    let details = (self.info.author, self.info.institution).filter(present)
    if present(self.info.date) {
      let date = self.info.date
      details.push(if type(date) == datetime { date.display("[year]-[month]-[day]") } else { date })
    }
    details.join([ #h(.35em) · #h(.35em) ])
  }, indicator: false)
})
#let section-slide(config: (:), body) = touying-slide-wrapper(self => {
  special(self, config, body => align(left + horizon, body), [
    #text(size: sizes.section, weight: weights.display,
      utils.display-current-heading-number(level: 1, numbering: "01"))
    #v(10pt)
    #rule(self)
    #v(16pt)
    #text(size: sizes.section, weight: weights.display,
      utils.display-current-heading(level: 1, numbered: false))
    #body
  ])
})
#let focus-slide(config: (:), body) = touying-slide-wrapper(self => {
  special(self, config, body => align(center + horizon, body), [
    #text(size: sizes.section, weight: weights.display, body)
    #v(18pt)
    #rule(self)
  ])
})

// Internal only: appended once by the theme. Both standard counter controls
// are explicit, including when the surrounding document is already an appendix.
#let closing-slide() = touying-slide-wrapper(self => {
  let (width, height) = utils.get-page-dimensions(self)
  touying-slide(self: self,
    config: utils.merge-dicts(
      config-common(appendix: true, freeze-slide-counter: true, subslide-preamble: none),
      config-page(margin: 0pt, header: none, footer: none, foreground: none,
        fill: self.colors.background, background: frame(self, thick: true))),
    setting: body => align(center + horizon, body), logo(width * .65))
})
