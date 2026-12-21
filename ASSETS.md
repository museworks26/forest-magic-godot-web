# 使用素材一覧（出典・ライセンス）

すべて CC0（Creative Commons Zero）で、商用利用・改変・再配布可、クレジット任意。
各パック同梱の LICENSE ファイルを実物確認済み（2026-12-21）。

## 1. KayKit Character Pack: Adventurers 1.0（プレイヤー）
- 内容: Knight.glb / Mage.glb（骨格＋アニメーション約70種を内蔵：
  Idle、Walking_A/B/C、Running_A/B、1H_Melee_Attack_*、1H_Ranged_Shoot、
  Dodge_*、Hit_*、Death_* など）、剣 sword_1handed.gltf
- 出典: https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0
  （作者 Kay Lousberg / kaylousberg.com）
- ライセンス: CC0 — パック同梱 `LICENSE.txt` で確認
  （取得控え: `assets-src/kaykit/LICENSE-adventures.txt`）
- 取得方法: GitHub の raw ファイルを個別に HTTPS ダウンロード
- 配置: `game/assets/characters/`、`game/assets/weapons/`

## 2. KayKit Character Pack: Skeletons 1.0（敵）
- 内容: Skeleton_Warrior / Skeleton_Minion / Skeleton_Mage / Skeleton_Rogue の各 .glb
  （歩行・攻撃・被弾・死亡・スポーン等のアニメーション内蔵）
- 出典: https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Skeletons-1.0
  （作者 Kay Lousberg / kaylousberg.com）
- ライセンス: CC0 — パック同梱 `LICENSE.txt` で確認
  （取得控え: `assets-src/kaykit/LICENSE-skeletons.txt`）
- 取得方法: GitHub の raw ファイルを個別に HTTPS ダウンロード
- 配置: `game/assets/enemies/`（土台では Skeleton_Minion を使用）

## 3. Kenney Nature Kit 2.1（森・自然の小物）
- 内容: 木・岩・キノコ・草花・切り株・丸太など全329点のうち20点を採用
- 出典: https://kenney.nl/assets/nature-kit （作者 Kenney / kenney.nl）
- 公式アーカイブ: https://kenney.nl/media/pages/assets/nature-kit/37ac38a37b-1677698939/kenney_nature-kit.zip
  - SHA-256: fa7974a0d342bfe63c38664ba9f8ec1a4aab8ea25f099bdc56870e33588c4d9d（照合済み）
- ライセンス: CC0 — パック同梱 `License.txt` で確認
  （取得控え: `assets-src/kenney-nature/License.txt`）
- 配置: `game/assets/nature/`（全モデル控えは `assets-src/kenney-nature/models/` に280点）

## 使っていないもの
- ライセンス不明・有料の素材は一切使用していない。
- `assets-src/kaykit-adventures/` と `assets-src/kaykit-skeletons/` は調査時の
  git クローン控え（プロジェクトからは参照していない。モデル本体は上記の
  raw ダウンロード版を使用）。
