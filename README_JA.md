# 正方格子の no-three-in-line 問題

**2026年12月25日の研究稿**　[法を共有し、二つの時計を使う下界案](docs/research-notes/shared-157802/README_JA.md)では、[法を共有する場合の確率補題](docs/research-notes/shared-157802/source/theory/shared_ja.md)を前提に、十分大きいすべての $n$ について、$n\times n$ 格子に共線三点を含まない **少なくとも $\lceil1.57802n\rceil$ 点** を置けると主張しています。元の表に反例が見つかったため、時計の2か所を修正し、末端三角形15,074,340個の上界を全件再計算しました。AIを用いた未査読稿です。

**2026年12月27日、Lean部分形式化**　[独立したLeanプロジェクト](docs/research-notes/shared-157802/lean/README.md)で、修正表の幾何証明書を仮定すると、十分大きいすべての格子で1.57802の結論が従うことを[証明しました](docs/research-notes/shared-157802/lean/NTL157/NodeTarget.lean)。角度リスクは外部プログラムで全件検査済みです。実データから全証明書をLean内で構成する作業が残っています。

[証明の流れ（英語）](docs/research-notes/shared-157802/PROOF.md) · [全件再検算ログ](docs/research-notes/shared-157802/source/review/replay.log) · [再現方法](docs/research-notes/shared-157802/README_JA.md#再現方法) · [再現用ZIP](https://raw.githubusercontent.com/agolkjaoi/no-three-in-line-lean/main/docs/research-notes/shared-157802/ntl_157802_full_replay_20261225.zip) · [確率補題の統合稿](docs/research-notes/shared-157802/FILTER_LEMMA_JA.md) · [監査と追試](docs/research-notes/shared-157802/AUDIT_JA.md)

## 前稿の八層構成

**2026年12月24日の研究稿**　[八層の順序を使った下界案](docs/research-notes/structural-1573/README_JA.md)では、十分大きいすべての $n$ について、$n\times n$ 格子に共線三点を含まない **少なくとも $\lceil1.573008n\rceil$ 点** を置けると主張しています。転置対称性を使って後続の全10,954セルを直接検査しました。従来の角度上界 (A) を仮定せず、[52層版の確率論的帰着](docs/research-notes/layered-15716/layered.pdf)を使います。AIを用いた未査読稿で、Lean証明の対象外です。

[図解PDF](docs/research-notes/structural-1573/structural-1573.pdf) · [英語の証明](docs/research-notes/structural-1573/PROOF.md) · [検算手順](docs/research-notes/structural-1573/README_JA.md#検算) · [補償の下界の計算](docs/research-notes/structural-1573/METHOD_JA.md)

## 前稿の配置数の下界

**2026年12月23日の研究稿**　[先頭三層の処理順を変えた下界案](docs/research-notes/three-orders/README_JA.md)では、十分大きいすべての $n$ で、共線三点を含まない **ちょうど $\lceil1.572234n\rceil$ 点** の集合が少なくとも $n^{0.05101n}$ 個あると主張しています。[52層版](docs/research-notes/layered-15716/README_JA.md)の先頭三層で処理順を変えた、AI生成の未査読稿です。Alswek123 の角度上界と両稿の確率論の議論が前提です。既存のLean証明の対象外です。

[英語PDF](docs/research-notes/three-orders/three-orders.pdf) · [検算手順と記録](docs/research-notes/three-orders/README_JA.md#検算方法) · [以前の二重フィルタ版 1.57163016](docs/research-notes/double-filter/README_JA.md)

## 定理1.1と1.55045の構成

$n\times n$ の整数格子から、どの3点も一直線上に並ばないように、何点を選べるでしょうか。1975年、Hall、Jackson、Sudbery、Wild は少なくとも $(3/2-o(1))n$ 点を選べることを示しました。この**AI支援による未査読の原稿**は、定理1.1を前提に、**十分大きいすべての整数 $n$ で少なくとも $\lceil 1.55045n\rceil$ 点**を選べると主張しています。[1975年の原論文](https://www.sciencedirect.com/science/article/pii/0097316575900436) · [1.55045 の証明と検算手順](docs/paper/triangle-155045/README.md) · [English](README.md)

右上の密度を増やし、160×160格子のうち36セルを別の順序で最後に投入します。厳密な質量は 1.550453205372615067… で、角度リスクの全域検算で未解決の箱はゼロです。以前の 1.54509 の構成は補正した平方根時計を全域に用います。[二段階の入力と検証器](docs/paper/triangle-155045/README.md) · [以前の 1.54509 の証明](docs/paper/warped-wavefront/README.md) · [1.517 の証明書](docs/paper/wavefront-1517/README.md) · [Leanの進捗](docs/FORMALIZATION_481.md)

**三つの有限盤で1.522nを超える構成。** 辺長40,037で61,104点、44,453で67,688点、48,149で73,374点の全座標を公開しています。各盤で、互いに点を共有せずどの組み合わせでも適用できる小さな交換だけでも1.522nを超えます。[英語の研究ノート・座標・検証器](docs/research-notes/finite-exchanges/README.md)

以前の715フェーズ版では、60,968件の角度上界から係数 **1.51206** を得ています。対称性を用いて型付きセル242,176個を覆い、そのうち242,172個を採用しました。[再スケーリングの証明](docs/paper/715-corollary/README.md) · [715フェーズ版ZIP](docs/paper/releases/no_three_line_15120_proof_supplement_20261204.zip) · [全件再計算の記録](docs/paper/715-phase/replay_receipt.json)

## 1.501の原稿

[英語PDF](docs/paper/481-phase/output/pdf/no_three_in_line_481_en.pdf)で追補が用いる解析還元定理を示し、481フェーズの構成から `ceil(1.501 * n)` の下界を導いています。[逆ランク205を再現](docs/REPRODUCING.md#reproduce-reverse-rank-205) · [481フェーズ版ZIP](docs/paper/releases/no_three_line_481_complete_en_20261110.zip)

LinuxまたはWSLで検証器をビルドし、逆ランク205の542セルを再計算できます。481フェーズの中で、記録された角度上界が最大のセルを含むフェーズです。

全件再計算では **481フェーズ、正の重みを持つ242,176個の型付きセル**が合格し、受理された481個のCSVが元の記録とバイト単位で一致しました。[論文と検証資料](docs/paper/README.md)から、編集用の原稿、厳密算術チェック、全件再計算手順、実行記録に進めます。

## Lean形式化

1.57802の[ビルド手順（英語）](docs/research-notes/shared-157802/lean/README.md#reproduction)は独立しています。リポジトリ直下のビルドは以下の旧構成が対象です。

定理1.1を、各セルの投入率が $[0,1]$ の任意の値をとる有限長方形スケジュールについてLeanで証明しました。連続側の線容量と、各点の最終使用時刻での角度リスクを仮定すると、元の停止過程がすべての標本経路で合法な配置を出し、期待点数は $\mathbb E|S_n|/n\to A$ を満たします。これを $1.55045$ に適用するには、そのスケジュールの幾何条件と質量のLean検証が残っています。[定理1.1のLeanソース](NoThreeLine481/ManuscriptReduction.lean) · [証明の構成とコンパイル記録](docs/FORMALIZATION_481.md#theorem-11-for-finite-rectangular-schedules)

715フェーズ版の既存の定理は、二値スケジュールの盤面上の線容量・ペア和・質量収束を仮定して $\lceil 1.51206n\rceil$ を導きます。公開データからこれらの仮定を導くLean証明が残っています。[715フェーズ版の定理](NoThreeLine481/Reduction715.lean) · [仮定の詳細](docs/FORMALIZATION_481.md#expected-output-for-the-715-phase-parameters)

`target_of_archived481_cell_certificate` は、公開入力の正の重みを持つ各セルで角度上界が成り立つと仮定して、`NoThreeLine.Target` を導きます。スケジュール、質量、線の容量、確率論の部分はLeanで接続済みです。無条件の定理に必要な角度証明書の認証が残っています。[条件付き定理](NoThreeLine481/Archived481.lean) · [形式化の進捗とコンパイル記録](docs/FORMALIZATION_481.md)

監査済み3,242モジュールは初期のLeanスナップショットの範囲です。旧15,348フェーズ構成の進捗は[状態ページ](STATUS.md)、481フェーズ版のコードは[`NoThreeLine481`](NoThreeLine481/)にあります。

## ビルドと参加

Elan、Git、固定されたLeanの依存関係を用意すると、`lake build NoThreeLine.Target NoThreeLine.AffineBranch` で小さなモジュールから確認できます。[Leanのセットアップとビルド手順](docs/REPRODUCING.md#first-lean-build-on-a-new-machine) · [Leanの読み始めに向くモジュール](docs/REPRODUCING.md#lean-reading-paths)

[参加ガイド](CONTRIBUTING.md) · [研究ノート](docs/research-notes/README.md) · [更新履歴](CHANGELOG.md) · [AI使用](AI_USAGE.md) · [MITライセンス](LICENSE)
