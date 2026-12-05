# vrc-langdev-slide-template

VRC LangDev（言語処理系集会）の運営・LT・技術発表に使う、独立したTouyingテーマ。
公式ロゴ、白背景、黄色い全周枠、オレンジの装飾線と円形ページインジケータを使用する。

![テンプレートのプレビュー](thumbnail.png)

Typst **0.15.1**、Touying **0.8.0**に固定。パッケージは **0.1.0**。
Typstはマニフェストの最小バージョン指定だけでなくテーマ内でも完全一致を検査する。

## ローカルインストール

以下のディレクトリを作り、`typst.toml`、`lib.typ`、`src/`、`assets/`、
`template/`、`thumbnail.png` をその中に配置する。
テーマ本体とロゴはパッケージ側に保存し、発表資料側にコピーしない。

| OS | 配置先 |
|---|---|
| Windows | `%APPDATA%/typst/packages/local/vrc-langdev-slide-template/0.1.0/` |
| macOS | `~/Library/Application Support/typst/packages/local/vrc-langdev-slide-template/0.1.0/` |
| Linux | `${XDG_DATA_HOME:-~/.local/share}/typst/packages/local/vrc-langdev-slide-template/0.1.0/` |

Typst 0.15.1をPATHに設定した環境で実行する。

```sh
typst init @local/vrc-langdev-slide-template:0.1.0 my-talk
cd my-talk
typst compile main.typ
typst watch main.typ
```

未公開なので `@local` を使用する。Universeへの公開は行っていない。

## 旧パッケージ名からの移行

旧名 `touying-vrc-langdev` を使用している場合は、上記の新しい配置先へ
パッケージを配置し、資料のimportを
`@local/vrc-langdev-slide-template:0.1.0` に変更する。
バージョンは引き続き `0.1.0`。`langdev-theme` などの公開関数名は変わらない。
旧名の互換パッケージは提供しない。

## 基本的な使用方法

```typst
#import "@local/vrc-langdev-slide-template:0.1.0": *
#show: langdev-theme.with(
  config-info(title: [自作言語入門], author: [発表者],
    subtitle: [実装から学ぶ], institution: [所属], edition: [第42回]),
)
#title-slide()
= はじめに
== 言語をつくる
- 字句解析
- 構文解析
#focus-slide[質問・議論]
```

- `langdev-theme(..configs, body)`：Touyingを適用。追加設定は標準の`config-xxx(...)`で渡す
- `title-slide(config: (:))`：`config-info`のタイトル・任意メタデータを表示
- `slide(config: (:), repeat: auto, setting: ..., composer: auto, ..bodies)`：明示的な通常スライド。普段は`==`見出しで生成できる
- `section-slide(config: (:), body)`：`=`見出しで自動的に生成。番号は標準見出しカウンターに連動
- `focus-slide(config: (:), body)`：任意のメッセージを中央に表示

`pause`、`only`、`uncover`、`meanwhile`、`alternatives`、`animate`、`cols`等も明示的に再公開する。
公開一覧は `lib.typ` を参照。段階的表示の番号は物理PDFページ数ではなく論理スライド数。
タイトル・セクション・フォーカスも番号に含む。タイトルではインジケータを隠す。
本編の末尾に中央ロゴのみのClosingを1枚自動挿入する。Closingは現在番号・総数の対象外。
`langdev-theme.with(closing: false, ...)`でClosingを無効化できる。

## カスタマイズ

```typst
#show: langdev-theme.with(
  aspect-ratio: "4-3",
  font: ("LINE Seed JP_OTF", "Noto Sans JP", "DejaVu Sans"),
  code-font: ("JetBrains Mono", "DejaVu Sans Mono"),
  footer: [VRC LangDev],
  slide-number: true,
  config-info(title: [発表タイトル], date: datetime(year: 2026, month: 12, day: 20)),
)
```

`footer: none`は左下のロゴと発表タイトル・章名を非表示、`slide-number: false`は番号を非表示にする。
`config-page(footer: none)`で共通フッター全体を非表示にできる。
`config-colors(primary: ...)`で黄色アクセントを変更でき、他の意味的トークンも同じ標準設定で上書きできる。
明示的な設定をデフォルトより優先する。通常は公式配色のまま使用する。
インジケータ専用の設定は`config-store(indicator-margin: .01, indicator-scale: 1.25)`。
余白は外枠内側からページ幅に対する比率で指定し、本文マージンとは独立する。
通常ロゴはページ幅の14%で左下に配置し、右隣に灰色の斜線・発表タイトル・斜線・章名の順を表示する。章がない場合は発表タイトルのみ表示する。
通常ページの上部はページ見出しのみとし、上余白は24pt。章扉は維持する。
Closingのロゴは65%でページ中央に配置する。
コードは標準のrawまたはコードフェンスで記述し、独自関数は不要。
シンタックスハイライトの配色はTypst標準（`raw(theme: auto)`）を使用する。

## フォント

[LINE Seed公式配布](https://seed.line.me/)から公式OTF版のLINE Seed JPを入手してOSへインストールする。コード用は[JetBrains Mono](https://www.jetbrains.com/lp/mono/)。
フォント自体はこのパッケージに含めない。

標準フォントは公式OTF版の **LINE Seed JP_OTF**。
Regular=400、Bold=700、ExtraBold=800。デフォルトの優先順位は
`LINE Seed JP_OTF`、`Noto Sans JP`、`DejaVu Sans`。
[Google Fonts版](https://fonts.google.com/specimen/LINE+Seed+JP)の`LINE Seed JP`を使う場合は、
インストールしたうえで`font: ("LINE Seed JP", "Noto Sans JP", "DejaVu Sans")`を明示的に指定する。
`typst fonts --variants`で確認する。ないファミリーの警告は抑制しないため、
LINE Seed指定の誤りをフォールバックで隠さず確認できる。
ソースコードのデフォルトはJetBrains Mono Regular。

## PDF・PNG出力

```sh
typst compile main.typ main.pdf
typst compile --format png --ppi 164.2 main.typ 'slide-{0p}.png'
```

標準16:9のページでは約1920×1080pxになる。別の縦横比では高さが変わる。

## 開発・検証

```sh
python scripts/check.py --typst path/to/typst
python scripts/verify-light.py
# 既存のPDFを開いている場合など、別の出力先を使う
python scripts/check.py --typst path/to/typst --output build/indicator-closing
python scripts/verify-light.py --output build/indicator-closing
```

前者はPython標準ライブラリだけで、隔離したローカルパッケージ、全テスト・サンプル、
`typst init`、生成されたmain.typのコンパイル、PNG出力を検査する。
後者は開発環境にPillowとPyMuPDFが必要。生成PDF内の実フォント、ロゴの画素、
外枠の四辺の幅、文字の境界、段階的表示中のインジケータを検査し、一覧画像を出力する。
`thumbnail.png`も生成テンプレートの実際の1ページ目から更新する。
生成物は`build/`、ログは`build/logs/`。

```text
lib.typ                  公開API
src/theme.typ            Touying設定・統合
src/colors.typ           ブランド・意味的パレット
src/typography.typ       フォント・文字階層・コード
src/slides.typ           スライド固有のレイアウト
src/components/          枠・ロゴ・フッター・ページインジケータ
assets/                  公式ロゴ原本・使用画像・サンプル図
template/main.typ        typst initで生成する内容
examples/                meetup / lightning-talk / showcase
tests/                   コンパイル・設定・アニメーション・表示ケース
scripts/                 開発用の検証のみ（利用者には不要）
docs/light-design.md     変更点・検証結果・制限
```

最新の[ページインジケータ・Closing変更記録](docs/indicator-closing.md)を参照。
実VRChat内での投影は未検証。ライセンスは未決定で、ロゴ配布条件と作者表記も公開前の確認事項。

通常ページは見出し下端から黄色線まで5pt以上、黄色線下端から本文領域まで28ptを確保する。下部の区切りは幅4pt・高さ8pt・線幅1ptの斜線で、左右に各8ptの間隔を置く。

本文中の見出しの前後は24pt／16pt、コードブロックの外側の前後は18pt、
コード内側は12pt。隣接するblockの余白はTypst標準の処理で相殺し、加算しない。
垂直余白は `src/typography.typ` の `spacing` に集約する。
[垂直余白の設計と検証](docs/vertical-spacing.md)を参照。
