#import "@local/vrc-langdev-slide-template:0.1.0": *
#show: langdev-theme.with(closing: false)
// Compare identical Bold text with and without paint via --input marker=false.
#let review(body) = {
  if sys.inputs.at("marker", default: "true") == "false" {
    show strong: it => text(weight: 700, it.body)
    body
  } else { body }
}
#slide(setting: review)[
  日本語の *強調する文章* と通常の本文。

  English *Bold marker: Agjpqy!* and regular text.

  混在する *日本語 and English（記号：!?、。）* の強調。

  *最初の強調* と *二番目の強調*。

  *強調と _emph_ と `inline_code` と数式 $x^2 + y^2$ の組み合わせ。*
]
#slide(setting: review)[
  #block(width: 65%)[
    *複数行にまたがる長い強調文です。日本語と English words を含め、自然な位置で折り返し、各行に黄色いマーカーを表示します。Agjpqy と句読点も確認します。*
  ]
  - 箇条書きの *日本語と English*。
  - *二つ目の項目* と本文。
]
#slide(setting: review)[
  #table(columns: (1fr, 1fr), [通常のセル], [*表内の強調*], [English], [*Agjpqy 日本語*])

  #text(size: 16pt)[小さい文字の *日本語 English Agjpqy*。]

  #text(size: 30pt)[大きい文字の *日本語 Agjpqy*。]

  `inline_code` / $x^2 + y^2 = z^2$
  ```rust
  let value = 42;
  ```
]
