#import "@local/vrc-langdev-slide-template:0.1.0": *
#show: langdev-theme.with(closing: false)
#slide[
  インラインコード `eval(expr)` と言語指定のあるRust。

```rust
// 子の式から評価する / evaluate children
fn add(lhs: i64, rhs: i64) -> i64 {
    let result = lhs + rhs;
    println!("result = {}", result);
    result
}
```
]
#slide[
  言語指定のないコードとインラインコード `plain(value)`。

```
plain(value)
    indented text = 42
<unclassified> "string" // comment
```
]
