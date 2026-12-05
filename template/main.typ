#import "@local/vrc-langdev-slide-template:0.1.0": *

// 発表タイトル・発表者・日付を変更してください。不要な項目は省略できます。
#show: langdev-theme.with(
  config-info(
    title: [自作プログラミング言語入門],
    subtitle: [字句解析と構文解析],
    author: [発表者名],
    date: datetime(year: 2026, month: 12, day: 20), // 架空の日付
    // institution: [所属],
    // edition: [第○回],
  ),
)

#title-slide()

= はじめに

== プログラミング言語を作る

- 字句解析と構文解析
- 意味解析と型検査
- コード生成

== Hello, world!

```rust
fn main() {
    println!("Hello, world!");
}
```

#focus-slide[質問・議論]
