// Official brand values are separate from semantic roles.
#let brand = (yellow: rgb("FCEE21"), orange: rgb("FBB03B"), black: rgb("000000"), white: rgb("F2F2F2"))
#let palette = (
  background: rgb("FFFFFF"), surface: rgb("F5F5F5"),
  foreground: rgb("202020"), secondary: rgb("555555"), muted: rgb("767676"),
  accent: brand.yellow, accent-secondary: brand.orange,
  accent-foreground: rgb("202020"), border: rgb("DDDDDD"),
  success: rgb("237A45"), warning: rgb("986000"), error: rgb("C62828"),
)
#let accent(self) = self.colors.primary
// Standard TextMate settings; Typst owns tokenization and highlighting.
// Yellow/orange are decorative colors, never body or syntax text colors.
#let syntax-theme(self) = {
  let settings = (("keyword, storage", self.colors.foreground),
    ("string", self.colors.success), ("constant", self.colors.warning),
    ("entity.name.function, entity.name.type", self.colors.foreground),
    ("comment", self.colors.secondary), ("invalid", self.colors.error))
  let base = "<dict><key>settings</key><dict><key>foreground</key><string>" + self.colors.foreground.to-hex() + "</string></dict></dict>"
  let entries = settings.map(((scope, color)) =>
    "<dict><key>scope</key><string>" + scope + "</string><key>settings</key><dict><key>foreground</key><string>" + color.to-hex() + "</string></dict></dict>").join()
  bytes("<?xml version=\"1.0\"?><plist version=\"1.0\"><dict><key>name</key><string>LangDev Light</string><key>settings</key><array>" + base + entries + "</array></dict></plist>")
}
