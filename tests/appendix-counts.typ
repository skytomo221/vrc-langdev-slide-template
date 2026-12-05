#import "@local/vrc-langdev-slide-template:0.1.0": *
#import "@preview/touying:0.8.0": appendix
#let observe(self) = context [#metadata((
  current: utils.slide-counter.get().first(), total: utils.last-slide-counter.final().first(),
  appendix: self.appendix, frozen: self.freeze-slide-counter,
)) <count-test>]
#show: langdev-theme.with(config-info(title: [Appendix compatibility]),
  config-common(page-preamble: observe))
#title-slide()
== Main final
Main progress reaches 100% here.
#show: appendix
== Supplement
Native appendix numbering remains available.
