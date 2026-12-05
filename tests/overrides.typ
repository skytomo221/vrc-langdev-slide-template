#import "@local/vrc-langdev-slide-template:0.1.0": *
#let check(self) = {
  assert.eq(self.colors.primary, rgb("F6BD80"))
  assert.eq(self.colors.background, rgb("101820"))
  assert.eq(self.page.width, 720pt)
  assert.eq(self.page.height, 540pt)
  assert.eq(self.store.font, ("DejaVu Sans", "Noto Sans JP"))
  assert.eq(self.store.code-font, ("DejaVu Sans Mono",))
  assert.eq(self.store.footer, none)
  assert.eq(self.store.slide-number, false)
}
#show: langdev-theme.with(
  font: ("Noto Sans JP",), footer: [SHOULD NOT APPEAR], slide-number: true,
  config-info(title: [Overrides], subtitle: [], author: "", institution: none, date: none, edition: []),
  config-colors(primary: rgb("F6BD80"), background: rgb("101820")),
  config-page(width: 720pt, height: 540pt, footer: none),
  config-store(font: ("DejaVu Sans", "Noto Sans JP"), code-font: ("DejaVu Sans Mono",), footer: none, slide-number: false),
  config-common(slide-preamble: check),
)
#title-slide()
= Custom section
== Custom configuration
#context { assert.eq(text.font, ("dejavu sans", "noto sans jp")) }
*Accent override* / 日本語
```rust
let value = 42;
```
