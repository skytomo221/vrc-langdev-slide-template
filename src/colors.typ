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
