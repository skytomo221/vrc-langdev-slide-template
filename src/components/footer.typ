#import "../typography.typ": sizes
// Only optional custom footer text flows through Typst's page footer.
// Branding has its own page-wide layer and does not inherit body margins.
#let footer(self) = {
  if self.store.footer != none and self.store.footer != [VRC LangDev] {
    text(size: sizes.footer, fill: self.colors.secondary,
      if type(self.store.footer) == function { (self.store.footer)(self) } else { self.store.footer })
  }
}
