#import "@local/vrc-langdev-slide-template:0.1.0": *
#show: langdev-theme.with(config-info(
  title: [小さな式評価器をつくる], subtitle: [5分で見る再帰下降パーサ],
  author: [発表者A（サンプル）], institution: [個人開発],
))
#title-slide()
== 自己紹介
- VRChatで自作言語を開発しています
- 最近の関心：小さな実装から設計を学ぶ
== 課題：演算子の優先順位
`1 + 2 * 3` を左から計算すると `9`。

期待する値は *7*。構文の構造を保持する必要があります。
== 構文木の定義
```rust
enum Expr {
    Num(i64),
    Add(Box<Expr>, Box<Expr>),
}
```
== 解決方法：構文木を再帰的に評価
```rust
fn eval(e: &Expr) -> i64 {
    match e {
        Expr::Num(n) => *n,
        Expr::Add(a, b) => eval(a) + eval(b),
    }
}
```
== 文法を階層に分ける
#cols(columns: (1fr, 1fr))[
  *構文解析*
  - 加減算を外側に置く
  - 乗除算を先にまとめる
][
  *評価*
  - 子の式から再帰的に計算
  - 木の形が優先順位を表す
]
== まとめ
- 優先順位は文法で表現できる
- ASTは構文と評価の橋渡し
- 次は変数と型を追加したい
#focus-slide[質問・議論]
