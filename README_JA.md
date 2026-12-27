# 正方格子の no-three-in-line 問題

[英語論文（PDF）](docs/research-notes/shared-157802/shared-157802.pdf) · [検算手順](docs/research-notes/shared-157802/README_JA.md#再現方法) · [検証状況](STATUS.md) · [残る課題](OPEN_PROBLEMS.md) · [English](README.md)

$n\times n$ の整数格子から、どの3点も一直線上に並ばないように、何点を選べるでしょうか。1975年に [Hall、Jackson、Sudbery、Wild](https://www.sciencedirect.com/science/article/pii/0097316575900436) が $(3/2-o(1))n$ という下界を証明しました。

[最新の研究稿](docs/research-notes/shared-157802/README_JA.md)では、[法を共有する場合の確率補題](docs/research-notes/shared-157802/FILTER_LEMMA_JA.md)とその前提となる議論が成り立てば、**十分大きいすべての $n$ で少なくとも $\lceil 1.57802n\rceil$ 点**を選べると主張しています。AIで作成した未査読の原稿で、第三者による検証が必要です。

## どこまで確認できたか

| 2026年12月27日時点 | 結果 |
|---|---|
| [数値検証](docs/research-notes/shared-157802/source/review/replay.log) | [元の表に反例](docs/research-notes/shared-157802/ORIGINAL_WITNESS.md)が見つかり、時計の値を2か所修正しました。修正後の表では、外部プログラムで末端三角形15,074,340個の上界をすべて再計算し、全件が検査に合格しました。 |
| [Lean の定理](docs/research-notes/shared-157802/lean/NTL157/NodeTarget.lean) | 研究稿の確率補題を仮定せず、**修正表の幾何証明書だけを仮定して**上記の下界を証明しました。[その証明書を Lean 内で構成する作業](OPEN_PROBLEMS.md#construct-the-missing-lean-witnesses)が残っています。 |

## 目的別の案内

- **証明を読む**　[研究稿の概要](docs/research-notes/shared-157802/README_JA.md)から、[証明の流れ（英語）](docs/research-notes/shared-157802/PROOF.md)と[確率補題の前提・検証内容](docs/research-notes/shared-157802/AUDIT_JA.md)をたどれます。
- **計算を再現する**　[検算手順](docs/research-notes/shared-157802/README_JA.md#再現方法)では、Python で保存記録を確認する方法と、上界を再計算する方法を説明しています。[検証器とデータ（ZIP）](https://raw.githubusercontent.com/agolkjaoi/no-three-in-line-lean/main/docs/research-notes/shared-157802/ntl_157802_full_replay_20261225.zip)
- **Lean で確認する**　1.57802 には[専用プロジェクト](docs/REPRODUCING.md#standalone-lean-build)を使います。[リポジトリ直下のプロジェクト](docs/REPRODUCING.md#lean-reading-paths)は以前の構成を扱います。

[下界の変遷](HISTORY.md) · [配置数の下界](HISTORY.md#configuration-counts) · [有限盤の例](HISTORY.md#finite-grids) · [研究ノート](docs/research-notes/README.md)

[参加ガイド](CONTRIBUTING.md) · [更新履歴](CHANGELOG.md) · [AIの使用](AI_USAGE.md) · [MITライセンス](LICENSE)
