#import "@local/vrc-langdev-slide-template:0.1.0": *
#show: langdev-theme.with(config-info(
  title: [言語をつくる、その先へ。], subtitle: [VRC LangDev theme showcase],
  author: [サンプル発表者], institution: [言語処理系コミュニティ],
  date: datetime(year: 2026, month: 12, day: 20), edition: [第42回（架空）],
))
#title-slide()
= Design & Structure
== 日本語とEnglishを、ひとつの画面に
言語処理系のアイデアを、明快な構造で伝える。

*Readable by design.* 実装・理論・実験のための余白。

- 字句解析 / Lexical analysis
- 構文解析 / Parsing
- 型検査 / Type checking
== リストに階層を与える
#cols(columns: (1fr, 1fr))[
  - フロントエンド
    - Lexer
    - Parser
  - バックエンド
    - Code generation
][
  + トークンを読む
  + 構文木を構築する
  + 意味を検査する
]
== 表と数式：型のある世界
#cols(columns: (1fr, 1fr))[
  #table(columns: 2,
    [*構文*], [*型*],
    [`42`], [`Int`],
    [`true`], [`Bool`],
  )
][
  $ Gamma tack.r e : tau $

  環境 $Gamma$ のもとで、式 $e$ は型 $tau$ を持つ。
]
= Implementation
== ソースコードは標準のrawで
インラインコード `eval(expr)` と、複数行のブロック。

```rust
// 子の式から評価する / evaluate children
fn add(lhs: i64, rhs: i64) -> i64 {
    let result = lhs + rhs;
    println!("result = {}", result);
    result
}
```
== 図形と2カラムレイアウト
#cols(columns: (1fr, 1fr))[
  *AST / 抽象構文木*

  #align(center)[
    #rect(radius: 4pt, stroke: 1pt, inset: 12pt)[Add]
    #v(10pt)
    #grid(columns: 2, gutter: 18pt,
      rect(inset: 12pt)[Num(1)], rect(inset: 12pt)[Num(2)])
  ]
][
  木構造をそのまま表す。

  #figure(image("../assets/pipeline.svg", width: 100%), caption: [解析から評価へ])
]
== 段階的表示 / Progressive reveal
- まず、文法を定義する
#pause
- 次に、パーサを実装する
#pause
- 最後に、プログラムを動かす
== 標準のonlyとuncover
#only(1)[最初の表示：ソースからトークンへ]
#only(2)[次の表示：トークンから構文木へ]

#uncover(2)[空間を保持しながら、後から説明を追加する。]
== 長いスライドタイトルも自然に折り返して表示できることを確認するための実装例
タイトル領域を固定高にせず、本文との間隔を保ちます。

- スライドの情報量は発表者が調整します
- 内容が多いときは複数のスライドに分けましょう
#focus-slide[小さく実装し、
大きく考える。]
// Touying標準の設定更新。省略項目は空の値を明示してリセット。
#show: touying-set-config.with(config-info(title: [最小限のメタデータ],
  subtitle: none, author: none, institution: none, date: none, edition: none))
#title-slide()
#focus-slide[質問・議論]
