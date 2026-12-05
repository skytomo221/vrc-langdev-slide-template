# 垂直余白の設計と検証

2026-12-05 / Typst 0.15.1、Touying 0.8.0

## 共通設定

`src/typography.typ` の内部トークン `spacing` で管理する。

| トークン | 値 | 用途 |
|---|---|---|
| slide-title-rule | 10pt | 公称文字下端から下線上端まで。描画された文字からも5pt以上を確保 |
| slide-rule-body | 28pt | 下線下端から本文・コード背景まで |
| heading-above / heading-below | 24pt / 16pt | 本文中の見出しの外側 |
| code-above / code-below | 18pt / 18pt | コード背景の外側 |
| code-inset | 12pt | コード背景の内側 |

スライド見出しは `subslide-preamble` の通常フローで描画し、
複数行の実際の高さを計測した後に下線・本文を配置する。
本文中の見出しは標準headingのblock設定、コードは標準blockのabove/belowを使う。
本文・コードの文字計測にdescenderを含め、文字下端から所定の間隔を確保する。
LINE Seedのg/y/pは公称descenderより下へ出るため、見出し下線前は初期値5ptから10ptに調整した。
画像の画素境界でも最低5ptを確認する。
行間・フォントサイズは変更しない。内部insetと外部余白は分けて管理する。

隣接する余白はTypst標準の処理に任せる。コード同士は18pt、
見出し→コードはmax(16pt,18pt)=18pt、コード→見出しはmax(18pt,24pt)=24ptとなる。
フロー先頭や末尾の外側余白は通常どおり除去される。
絶対座標・手動のv・クリッピング・文字縮小は使用しない。

## サンプルの情報量

lightning-talkの10行のコードは、新しい余白では1枚に収まらないため、
構文木の定義と評価関数の2枚に分割した。コードの内容を保持し、
文字サイズやコード行間を詰めずにフッター領域を保つ。PDFは8枚から9枚となる。

## 検証

`tests/vertical-spacing.typ` は指定の11種類の組み合わせを収録し、
段階的表示を含む12物理ページを生成する。
`scripts/verify-light.py` は既存heading-spacingの21pt固定検査を28ptに更新し、
文字境界・コード背景・下線から実測する検査を追加した。
見出し5pt以上／本文前28pt／見出し前後24pt・16pt／コード前後18pt／
内側12pt、2カラム、余白の相殺、段階表示での位置維持を確認する。
全サンプルと余白テストの本文・コードがフッター領域へ侵入しないことも検査する。

```powershell
python scripts/check.py --typst .tools/typst-x86_64-pc-windows-msvc/typst.exe --output build/spacing
python scripts/verify-light.py --output build/spacing
```

verify-lightは従来どおりサムネイルも更新するため、今回の確認実行では
末尾のサムネイルコピーだけを抑止し、既存サムネイルは変更していない。

結果：コンパイル35コマンド、表示・座標・画素解析990項目が成功した。
全12ページの余白ケースと分割後のLTサンプルを描画して目視確認した。
strongの3ページの回帰検査も成功した。Showcaseの全ページで、変更前と
フッター・ページ番号の文字位置／フォント／サイズ／色、およびロゴの境界が一致した。
文字下端の計測設定は通常スライドの本文setting内に限定し、装飾へ波及させない。
