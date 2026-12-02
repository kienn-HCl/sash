# sash

winq (Windows 向けの宣言的シェル基盤) で作った、Windows 向けのバーとランチャー。

- **バー** (左端の縦バー。`common/Theme.qml` で上端の横バーにもできる)
  - ワークスペース (emakiWM。クリックで移動)
  - 前面ウィンドウのタイトル
  - トレイアイコン (左クリック・右クリックでアプリへ)
  - 音量 (クリックでミュート、ホイールで調整)・ネットワーク・バッテリー
  - スリープ防止の切り替え (☕)
  - 時計
- **ランチャー**: アプリと emakiWM のウィンドウを一緒に検索する。ローマ字でかなに一致し (`memo` → メモ帳)、よく使うものが上に来る

## 必要なもの

- winq 0.1.0 以降
- emakiWM 0.5.0 以降 (ワークスペースの表示と移動、ランチャーのウィンドウ候補。なくてもバーとランチャーは動く)
- タスクバーを自動的に隠すには、タスクバーが画面下部にあること (Windows 11 の制限)

## 使い方

好きな場所に clone して、winq で起動する。

```powershell
git clone <このリポジトリ> C:\path\to\sash
winq -p C:\path\to\sash
```

winq の既定のシェル (`winq` を引数なしで起動したときに使われる) にする場合は、ジャンクションを作る。

```powershell
cmd /c mklink /J "%USERPROFILE%\.config\winq\default" C:\path\to\sash
winq
```

ファイルを保存すると、起動中の sash にすぐ反映される。

### emakiWM の設定例

```toml
startup = ["winq"]                                    # emakiWM と一緒に起動する

[keybinds]
"$mod+d" = "spawn winqcw ipc call launcher toggle"   # ランチャーを開く
```

キーバインドからは `winqcw` (コンソールを作らない版) を使う。

## 構成

```
shell.qml           Bar と Launcher を置く
bar/Bar.qml         バー
launcher/Launcher.qml
common/Theme.qml    色・大きさ・縦横の切り替え (見た目はここで変える)
```

書き方は winq のガイド (`docs/GUIDE.md`) を参照。

## ライセンス

MIT — [LICENSE](LICENSE)
