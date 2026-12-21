# 森の魔法アクション（Godot版・土台）

スマホ向け「剣＋銃」アクションの Godot 4.4 プロジェクト。
左スティック移動、距離で剣／銃が切り替わる設計の 3D 版土台です。

## Web版（スマホで遊ぶ）

`main` に push すると GitHub Actions が

1. CC0 素材を取得（`tools/fetch_assets.sh`、バイナリはリポジトリに置かない）
2. Godot 4.4 で Web 書き出し
3. GitHub Pages へ公開

まで自動で行います。公開URLは
`https://museworks26.github.io/forest-magic-godot-web/` の形になります。

初回だけ、リポジトリの Settings → Pages → Build and deployment で
「GitHub Actions」を選ぶ必要がある場合があります。

## ローカルで開く

```bash
bash tools/fetch_assets.sh
# Godot 4.4 で game/project.godot をインポートして実行
```

## 素材

全て CC0。出典とライセンスは `ASSETS.md` を参照。
