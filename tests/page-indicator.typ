// Isolated geometry cases, not a replacement slide counter.
#import "../src/components/page-indicator.typ": page-indicator
#import "../src/colors.typ": palette
#import "../src/typography.typ": fonts
#set page(width: 900pt, height: 560pt, margin: 20pt, fill: palette.background)
#set text(font: fonts.body, fill: palette.foreground, size: 16pt)
#let colors = palette + (primary: palette.accent)
#grid(columns: (1fr,) * 5, rows: (1fr, 1fr, 1fr), gutter: 10pt,
  ..((1,1), (1,20), (5,20), (10,20), (15,20), (20,20), (9,100), (10,100), (99,100), (100,100), (1000,1000)).map(((current,total)) => [
    #align(center)[#page-indicator(current,total,colors,fonts.body,width:100pt)

#current of #total]
  ]))
