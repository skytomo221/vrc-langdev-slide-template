#import "../typography.typ": weights
// Geometry uses the approved 220-unit coordinate system. Only the whole canvas scales.
#let indicator-bounds = (left: 12, top: 8, right: 205.5, bottom: 201.5)
#let indicator-size(page-width, scale: 1.25) = calc.min(88pt, page-width * .105) * scale
#let page-indicator(current, total, colors, font, width: 110pt) = {
  assert(total >= 0 and current >= 0)
  let progress = if total == 0 { 0 } else { calc.clamp(current / total, 0, 1) }
  let unit = width / 220
  let point(x, y) = (x * unit, y * unit)
  let at(x, y, body) = place(top + left, dx: x * unit, dy: y * unit, body)
  let digits = str(current).len()
  let total-digits = str(total).len()
  let current-size = if digits == 1 { 68 } else if digits == 2 { 59 } else if digits == 3 { 47 } else { 140 / digits }
  let total-size = if total-digits <= 2 { 39 } else if total-digits == 3 { 28.5 } else { 72 / total-digits }
  let number(value, radius, size, weight) = box(width: 2 * radius * unit,
    height: 2 * radius * unit, align(center + horizon,
      text(font: font, size: size * unit, weight: weight,
        fill: colors.accent-foreground, str(value))))
  box(width: width, height: width, {
    at(29, 25, circle(radius: 65 * unit, fill: colors.background,
      stroke: 10 * unit + colors.primary))
    // Quarter-circle cubic Beziers, subdivided at <= 90 degrees. Round ends;
    // at 100% use an actual circle to close the ring without a seam.
    if progress == 1 {
      at(18, 14, circle(radius: 76 * unit, fill: none,
        stroke: 12 * unit + colors.accent-secondary))
    } else if progress > 0 {
      let angle = 360deg * progress
      let count = calc.ceil(angle / 90deg)
      let step = angle / count
      let segments = (curve.move(point(94, 14)),)
      for i in range(count) {
        let a = -90deg + step * i
        let b = a + step
        let k = 4 / 3 * calc.tan(step / 4)
        let x0 = 94 + 76 * calc.cos(a)
        let y0 = 90 + 76 * calc.sin(a)
        let x1 = 94 + 76 * calc.cos(b)
        let y1 = 90 + 76 * calc.sin(b)
        segments.push(curve.cubic(
          point(x0 - k * 76 * calc.sin(a), y0 + k * 76 * calc.cos(a)),
          point(x1 + k * 76 * calc.sin(b), y1 - k * 76 * calc.cos(b)),
          point(x1, y1)))
      }
      at(0, 0, curve(stroke: (paint: colors.accent-secondary,
        thickness: 12 * unit, cap: "round"), ..segments))
    }
    at(113.5, 109.5, circle(radius: 43.5 * unit, fill: colors.background,
      stroke: 10 * unit + colors.primary))
    at(29, 25, number(current, 65, current-size, weights.current))
    at(113.5, 109.5, number(total, 43.5, total-size, weights.total))
  })
}
