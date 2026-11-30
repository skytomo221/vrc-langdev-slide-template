// Deliberate public surface. No wildcard re-export of implementation modules.
#import "src/theme.typ": langdev-theme
#import "src/slides.typ": title-slide, slide, section-slide, focus-slide
#import "@preview/touying:0.8.0": (
  config-info, config-colors, config-page, config-common, config-methods,
  config-store, touying-get-config, touying-set-config,
  pause, meanwhile, only, uncover, alternatives, animate, speaker-note,
  cols, alert, utils,
)
