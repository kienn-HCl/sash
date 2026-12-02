# sash

winq (Windows 向けの宣言的シェル基盤) で作った、Windows 向けの縦バーとランチャー。

- **縦バー** (左端)
  - 上: CPU 使用率、再生中のメディア (ジャケット・再生位置)、ワークスペース (emakiWM。クリックで移動)
  - 中央: 時計 (クリックでコントロールセンター)
  - 下: スリープ防止、配色の切り替え、ネットワーク、Bluetooth、音量 (クリックでミュート、ホイールで調整)、
    バッテリー、トレイアイコン、検索 (ランチャー)
- **コントロールセンター**: カレンダー、テーマ (配色の選択)
- **ランチャー**: アプリと emakiWM のウィンドウを一緒に検索する。ローマ字でかなに一致し (`memo` → メモ帳)、
  よく使うものが上に来る
- **配色のプリセット**: ダーク・カフェオレ・フォレスト・ナイト・ノルド・グルーヴボックス (バーのパレットのボタンで開く
  コントロールセンターのテーマのページから選ぶ。
  選んだものは保存される)

## 必要なもの

- winq 0.2.0 以降 (`FileView`・`SystemStats` を使う。それまでは winq の main ブランチ)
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
"$mod+c" = "spawn winqcw ipc call bar controlCenter" # コントロールセンターを開く
```

キーバインドからは `winqcw` (コンソールを作らない版) を使う。

## 構成

```
shell.qml               Bar と Launcher を置く
bar/
  Bar.qml               縦バー
  BarButton.qml         アイコン + 小さな文字のボタン
  CpuWidget.qml  MediaWidget.qml  Workspaces.qml  ClockWidget.qml  Tray.qml
  ControlCenter.qml     コントロールセンター (左のレールでページを切り替える)
  CalendarPage.qml  ThemePage.qml
launcher/Launcher.qml
common/
  Theme.qml             配色のプリセット・大きさ (見た目はここで変える)
  Icons.qml             アイコンを名前で引く (Phosphor Icons)
  Icon.qml
  fonts/                Phosphor Icons のフォントとライセンス
```

書き方は winq のガイド (`docs/GUIDE.md`) を参照。

## ライセンス

MIT — [LICENSE](LICENSE)

アイコンは [Phosphor Icons](https://phosphoricons.com/) (MIT、`common/fonts/LICENSE-Phosphor.txt`)。
配色のプリセットの一部は Everforest・Tokyo Night・Nord・Gruvbox (いずれも MIT) を参考にした。
