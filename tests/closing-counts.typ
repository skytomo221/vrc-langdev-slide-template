#import "@local/vrc-langdev-slide-template:0.1.0": *
#let observe(self) = context [#metadata((
  current: utils.slide-counter.get().first(),
  total: utils.last-slide-counter.final().first(),
  appendix: self.appendix, frozen: self.freeze-slide-counter,
)) <count-test>]
#show: langdev-theme.with(closing: sys.inputs.at("closing", default: "true") == "true",
  config-info(title: [5ページの本編]), config-common(page-preamble: observe))
#title-slide()
= Section
== Third
日本語 / English
#focus-slide[Fourth]
== Final
本編の最終スライド
