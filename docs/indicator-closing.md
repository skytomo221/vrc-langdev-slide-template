# ページインジケータ・ロゴ配置・Closingの修正記録

2026-11-30。パッケージ0.1.0、Typst 0.15.1、Touying 0.8.0を維持。
既存のブランドカラー・タイポグラフィ・コード表示・テンプレートを変更していない。
Git操作、公開操作、新しい依存パッケージの追加は行っていない。

## 変更したファイル

| ファイル | 変更内容 |
|---|---|
| `src/components/page-indicator.typ` | 新しい中心・半径・総数の文字サイズ、全体スケール、固定最大外接矩形 |
| `src/components/branding.typ` | 新規。左下ロゴと右下インジケータをページ全体の前景に配置 |
| `src/components/footer.typ` | 旧左下ロゴを除去。既存のカスタムフッター文字だけを保持 |
| `src/slides.typ` | 各スライドに共通ブランド配置を適用、タイトルの番号非表示、内部Closing関数 |
| `src/theme.typ` | Closingの自動挿入・無効化設定、インジケータ専用設定、上下の安全余白 |
| `tests/closing-counts.typ` | タイトルを含む本編5ページとClosingの受け入れテスト |
| `tests/closing-disabled.typ` | Closingを無効化した場合のテスト |
| `tests/title-only.typ` | タイトルのみの本編にClosingを追加するテスト |
| `tests/appendix-counts.typ` | 標準Appendixとの併用を検証 |
| `scripts/check.py` | カウンターの実測、Closing無効化テスト、任意の出力ディレクトリ |
| `scripts/verify-light.py` | 新仕様に沿ったページ数・位置・寸法・中央揃え等の生成物検証 |
| `thumbnail.png` | 最新テンプレートの実際の1ページ目から再生成 |
| `README.md` | 現行の使用方法・配置・Closing設定を記載 |
| `docs/light-design.md` | 旧デザインの記録であることと最新記録への参照を明記 |

`lib.typ`の公開関数一覧、既存スライド関数のシグネチャは変更していない。
必要な設定として、テーマの引数に`closing: true`だけを追加した。
Closing関数は内部実装であり、公開APIとして追加していない。

## インジケータの形状と拡大率

220×220の内部座標系を維持する。

| 要素 | 中心 | 半径 | 線幅 | 基本文字サイズ |
|---|---|---:|---:|---:|
| 主円 | (94, 90) | 65 | 10 | 68 / ExtraBold |
| 進捗リング | (94, 90) | 76 | 12 | — |
| 総数の円 | (157, 153) | 43.5 | 10 | 39 / Bold |

主円の外半径70とリングの内半径70が一致するため、間に白い隙間はない。
総数の円は29から43.5へ、基本文字サイズは26から39へそれぞれ1.5倍。
中心は今回指定された座標に固定し、数字の桁数によって動かさない。
現在番号は1桁68、2桁59、3桁47、総数は1〜2桁39、3桁28.5。
4桁以上は桁数に応じて文字だけ縮小し、円の中心と大きさは固定する。

全体の名目キャンバス幅は、以前の`min(88pt, ページ幅×.105)`に1.25を一度だけ掛ける。
標準16:9では88ptから110pt、内部単位は0.5ptとなる。
従って主円半径32.5pt、リング半径38pt、総数の円半径21.75pt、
主円・総数の円の線幅5pt、リング線幅6pt。
小円の形状変更と全体のスケール変更は別々に実装しており、重複適用しない。

描画順は主円→リング→小円→現在番号→総数。
Typst標準の`circle`と`curve.cubic`で描き、12時から時計回りに進める。
端は丸くし、未到達トラックは描かない。100%は完全な`circle`を描く。
数字はそれぞれの円の水平・垂直中央に固定する。

## インジケータの配置

全進捗に共通する最大描画範囲は、線幅込みで
`(left: 12, top: 8, right: 205.5, bottom: 201.5)`。
100%のリングと総数円を含む193.5×193.5の矩形であり、
標準16:9の実描画領域は96.75×96.75pt。
この固定矩形の右下を基準に配置し、進捗率に応じて再計算しない。
未使用の220×220キャンバス余白だけを除き、円や線は切り取らない。

外枠の内側から右・下ともページ幅の1%。1920px幅なら19.2px。
通常枠では外端から合計38.4px、特殊枠では合計57.6pxとなる。
本文マージンとは独立した`config-store(indicator-margin: .01)`で指定する。
全体の倍率は`config-store(indicator-scale: 1.25)`で管理する。

## ロゴと本文の配置

通常のロゴは共通の`branding`から`assets/logo.png`を読み込み、左下にページ幅の14%で表示し、その右に灰色の斜線・発表タイトル・斜線・章名の順を添える。
黄色枠との間にはページ幅の1%を確保する。縦横比は画像のまま維持する。
右上には通常ロゴを配置しない。

ロゴと拡大インジケータの領域を確保するため、上下マージンを24pt・116ptとする。通常ページ上部の章名は省略し、ページ見出しと本文の領域を広げる。
左右は従来の42ptのまま。タイトル・見出し・コードのサイズや基本レイアウトは維持する。
ロゴとページ番号は本文・フッターのレイアウトから独立したページ全体の前景に配置する。
既存の`footer: none`、`slide-number: false`、`config-page(footer: none)`による非表示設定を尊重する。

## Closingの自動挿入とカウント

テーマはTouyingの`show: touying-slides.with(...)`を適用した内容の末尾に、
内部の`closing-slide()`を一度だけ追加する。見出しや画像を利用者が追加する必要はない。
Closing関数を公開しておらず、自動挿入と手動挿入の重複は発生させない。
無効化する場合は以下を指定する。

```typst
#show: langdev-theme.with(
  closing: false,
  config-info(title: [発表タイトル]),
)
```

Closingは白背景とタイトル同等の2%枠、ページ幅65%の中央ロゴだけで構成する。
余白0のページ上で水平・垂直中央に合わせ、左下ロゴ・見出し・フッター・番号・補助文字は置かない。

使用バージョンの`.tools/touying/src/core/slides.typ`で、公開された設定の挙動を確認した。
Touyingの`appendix`は総数を凍結するが、現在番号は進める。
このためClosingには両方を指定する。

```typst
config-common(appendix: true, freeze-slide-counter: true)
```

現在番号は`utils.slide-counter`、総数は`utils.last-slide-counter.final()`を参照する。
独自カウンターやスライド管理処理は追加していない。
タイトルは通常通りカウントし、表示だけを無効化する。
同じ論理スライドの段階的表示では番号と進捗率は変化しない。

## 実行した検証と結果

```powershell
python scripts/check.py --typst .tools/typst-x86_64-pc-windows-msvc/typst.exe --output build/indicator-closing
D:/scoop/apps/python/current/python.exe scripts/verify-light.py --output build/indicator-closing
```

- コンパイル・テンプレート生成・PNG出力・カウンター取得の28コマンド成功
- 全既存テスト・3サンプル、新規4テストをコンパイル
- 生成物のアサーション387項目成功
- `typst init`で生成されたmain.typの無変更コンパイル成功
- PDFの線の寸法から黄色の外周とオレンジの内周の一致を検証
- 右・下の余白が枠内側からそれぞれ1%であることをPDFの外接矩形から検証
- 現在番号・総数のテキスト矩形がそれぞれの円の中央にあることを検証
- 標準16:9のスケールが1.25で、線幅が5pt・6ptになることを検証
- 段階的表示のインジケータ領域が画素単位で一致
- 実フォントのLINE Seed Regular / Bold / ExtraBoldとJetBrains Monoを確認
- 全サンプルと受け入れ資料をPDF・PNGで出力し、コンタクトシートと主要ページを目視
- 1桁・2桁・3桁・4桁の円、各進捗角度、100%の閉じたリングを目視
- ロゴ・タイトル・本文・インジケータの重なりや描画の欠けは確認されなかった

### 本編5ページの実測

| PDFページ | 現在番号 | 総数 | インジケータ |
|---:|---:|---:|---|
| 1（タイトル） | 1 | 5 | 非表示 |
| 2 | 2 | 5 | 40% |
| 3 | 3 | 5 | 60% |
| 4（フォーカス） | 4 | 5 | 80% |
| 5（本編最終） | 5 | 5 | 100% |
| 6（Closing） | 5のまま | 5のまま | 非表示 |

`closing: false`ではPDFが5ページとなり、全本編のカウンター値が上表と一致した。
タイトルのみでは本編1＋Closing1の2ページとなり、両ページとも番号を表示しない。
標準Appendix併用時は、本編2→補足3/2→Closingでも現在3・総数2のままを確認した。

ショーケースは本編14論理スライド・段階的表示込み17物理ページ＋Closing1＝18ページ。
meetupは本編8＋Closing1＝9、lightning-talkは本編7＋Closing1＝8ページ。

### 生成物

すべて`build/indicator-closing/`に保存。

- `showcase.pdf`、`showcase-01.png`〜`showcase-18.png`
- `meetup.pdf`、`meetup-01.png`〜`meetup-09.png`
- `lightning-talk.pdf`、`lightning-talk-01.png`〜`lightning-talk-08.png`
- `closing-counts.pdf`、`closing-counts-01.png`〜`closing-counts-06.png`
- `closing-off.pdf`、`closing-off-01.png`〜`closing-off-05.png`
- `closing-disabled.pdf`、`title-only.pdf`、`appendix-counts.pdf`
- `page-indicator.pdf`、`page-indicator-01.png`（独立した11ケース）
- `long-title.pdf`、`long-title-01.png`〜`long-title-03.png`
- `*-contact-*.png`（確認用一覧）、`template.pdf`、`template-preview.png`
- `test-results.json`、`light-validation.json`、`closing-counts.json`、`closing-off-counts.json`、`appendix-counts.json`、`logs/`

## 設計上の調整・制限

指定された仕様からの形状・カウントの逸脱はない。
共通配置のため`branding.typ`を追加し、本文との衝突を避けるため上下余白だけを調整した。
既存のPDFが別プロセスで開かれていて上書きできなかったため、今回の生成物を別の出力ディレクトリに保存した。
初回の書き込み失敗は成功に含めていない。以後の全コマンドは別ディレクトリで成功した。

実際のVRChat内での視認性とWindows以外での実機表示は未検証。
利用者が明示的に凍結・Appendix・非表示設定を行った場合は、Touying標準設定が優先される。
特にAppendixの補足資料自体は標準通り現在番号が本編総数を超えることがある。
Closingによってその値が増えることはない。

通常ページは見出し下端から黄色線まで5pt以上、黄色線下端から本文領域まで21ptを確保する。下部の区切りは幅4pt・高さ8pt・線幅1ptの斜線で、左右に各8ptの間隔を置く。

2026-12-05追記：上記の本文前21ptは[垂直余白の改善](vertical-spacing.md)で28ptに更新した。
