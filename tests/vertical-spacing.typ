#import "@local/vrc-langdev-slide-template:0.1.0": *
#show: langdev-theme.with(closing: false)
== Title to code
```rust
fn title_code() {}
```
== Multiple lines gyp 日本語のスライド見出しを十分に長くして折り返し後のコードとの余白を確認する
```rust
fn multiline_code() {}
```
== Body code body
Before paragraph.

```rust
fn between() {}
```
After paragraph.
== Heading code
Before heading.
=== Inner heading
```rust
fn after_heading() {}
```
== Code heading
```rust
fn before_heading() {}
```
=== Following heading
After heading.
== Adjacent code
```rust
fn first() {}
```
```rust
fn second() {}
```
== List code
- Before list item.
```rust
fn after_list() {}
```
== Code list
```rust
fn before_list() {}
```
- After list item.
== Heading body
Before heading.
=== Body heading
After heading.
== Columns
#cols(columns: (1fr, 1fr))[
Left before.
```rust
fn left() {}
```
Left after.
][
Right before.
```rust
fn right() {}
```
Right after.
]
== Progressive reveal
Before reveal.
```rust
fn revealed() {}
```
#pause
After reveal.
