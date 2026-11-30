#import "@preview/touying:0.8.0": utils
// An explicit page-sized canvas avoids the zero-height intrinsic background box.
// All four strips use page WIDTH, so their physical thickness is identical.
#let frame(self, thick: false) = {
  let (width, height) = utils.get-page-dimensions(self)
  let thickness = width * if thick { .02 } else { .01 }
  let strip = rect.with(fill: self.colors.primary, stroke: none)
  box(width: width, height: height, {
    place(top + left, strip(width: width, height: thickness))
    place(bottom + left, strip(width: width, height: thickness))
    place(top + left, strip(width: thickness, height: height))
    place(top + right, strip(width: thickness, height: height))
  })
}
