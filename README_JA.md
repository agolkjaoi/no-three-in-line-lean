# 正方格子の no-three-in-line 問題

12月の未査読の系では、十分大きいすべての整数 `n` について、`n × n` 整数格子から**どの3点も共線でない `ceil(1.51206 n)` 点以上**を選べると主張しています。公開済みの715フェーズ構成の各フェーズを同じ比率で延ばし、11月稿の解析還元定理1.1を適用します。原稿、計算、研究ノートの作成にはAIを使用しました。[英語の証明と有理数での追試手順](docs/paper/715-corollary/README.md) · [English](README.md)

**三つの有限盤で1.522nを超える構成。** 辺長40,037で61,104点、44,453で67,688点、48,149で73,374点の全座標を公開しています。各盤で、互いに点を共有せずどの組み合わせでも適用できる小さな交換だけでも1.522nを超えます。[英語の研究ノート・座標・検証器](docs/research-notes/finite-exchanges/README.md)

元の1.512追補では角度上界60,968件を全件再計算しました。対称性を使うと型付きセル242,176個を覆い、242,172個を採用します。今回の系ではこの台帳を再利用しています。[元の715フェーズ追補](docs/paper/715-phase/README.md) · [元の追補ZIP](docs/paper/releases/no_three_line_15120_proof_supplement_20261204.zip) · [全件再計算の記録](docs/paper/715-phase/replay_receipt.json)

## 1.501の原稿

[英語PDF](docs/paper/481-phase/output/pdf/no_three_in_line_481_en.pdf)で追補が用いる解析還元定理を示し、481フェーズの構成から `ceil(1.501 * n)` の下界を導いています。[逆ランク205を再現](docs/REPRODUCING.md#reproduce-reverse-rank-205) · [481フェーズ版ZIP](docs/paper/releases/no_three_line_481_complete_en_20261110.zip)

LinuxまたはWSLで検証器をビルドし、逆ランク205の542セルを再計算できます。481フェーズの中で、記録された角度上界が最大のセルを含むフェーズです。

全件再計算では **481フェーズ、正の重みを持つ242,176個の型付きセル**が合格し、受理された481個のCSVが元の記録とバイト単位で一致しました。[論文と検証資料](docs/paper/README.md)から、編集用の原稿、厳密算術チェック、全件再計算手順、実行記録に進めます。

## Lean形式化

`target_of_archived481_cell_certificate` は、公開入力の正の重みを持つ各セルで角度上界が成り立つと仮定して、`NoThreeLine.Target` を導きます。スケジュール、質量、線の容量、確率論の部分はLeanで接続済みです。無条件の定理に必要な角度証明書の認証が残っています。[条件付き定理](NoThreeLine481/Archived481.lean) · [形式化の進捗とコンパイル記録](docs/FORMALIZATION_481.md)

監査済み3,242モジュールは初期のLeanスナップショットの範囲です。旧15,348フェーズ構成の進捗は[状態ページ](STATUS.md)、481フェーズ版のコードは[`NoThreeLine481`](NoThreeLine481/)にあります。

## ビルドと参加

Elan、Git、固定されたLeanの依存関係を用意すると、`lake build NoThreeLine.Target NoThreeLine.AffineBranch` で小さなモジュールから確認できます。[Leanのセットアップとビルド手順](docs/REPRODUCING.md#first-lean-build-on-a-new-machine) · [Leanの読み始めに向くモジュール](docs/REPRODUCING.md#lean-reading-paths)

[参加ガイド](CONTRIBUTING.md) · [研究ノート](docs/research-notes/README.md) · [更新履歴](CHANGELOG.md) · [AI使用](AI_USAGE.md) · [MITライセンス](LICENSE)
