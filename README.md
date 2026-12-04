# sash

winq (Windows 向けの宣言的シェル基盤) で作った、Windows 向けの縦バーとランチャー。

- **縦バー** (左端。画面の端から少し浮かせて角を丸めてある)
  - 上: CPU 使用率、再生中のメディア (ジャケット・再生位置。クリックで詳細、右クリックで再生・
    一時停止、中クリックで次の曲)、ワークスペース (emakiWM。クリックで移動)
  - 中央: 時計 (クリックでコントロールセンター)
  - 下: スリープ防止、ネットワーク (クリックで詳細)、Bluetooth、音量 (クリックで詳細、右クリックでミュート、
    ホイールで調整)、バッテリー (クリックで詳細)、トレイアイコン (「>」に畳んである)、検索 (ランチャー)
- **コントロールセンター** (バーから生えるパネル。押したボタンの横に開く)
  - メディア: 再生中の曲、シーク、再生操作
  - 音声: 出力・入力の音量とデバイスの切り替え、音を出しているアプリごとの音量
  - ネットワーク: 今の接続の詳細、Wi-Fi のオン・オフ、一覧、接続・切断
  - バッテリー: 残量・消費電力・電池の状態など、電源モードの切り替え
  - カレンダー
  - 天気: 都市名で検索して場所を選ぶ。今の天気、24 時間と 7 日間の予報 (Open-Meteo)
  - テーマ (配色の選択)
- **ランチャー**: アプリと emakiWM のウィンドウを一緒に検索する。ローマ字でかなに一致し (`memo` → メモ帳)、
  よく使うものが上に来る
- **配色のプリセット**: ダーク・カフェオレ・フォレスト・ナイト・ノルド・グルーヴボックス (時計から開く
  コントロールセンターのテーマのページから選ぶ。
  選んだものは保存される)

## 必要なもの

- winq 0.3.0 以降 (アプリ別音量、Wi-Fi、電池の詳細などを使う)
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
  MediaPage.qml  AudioPage.qml  NetworkPage.qml  BatteryPage.qml
  CalendarPage.qml  WeatherPage.qml  ThemePage.qml
launcher/Launcher.qml
common/
  Theme.qml             配色のプリセット・大きさ (見た目はここで変える)
  Weather.qml           天気の取得と場所の検索 (Open-Meteo)
  Icons.qml             アイコンを名前で引く (Phosphor Icons)
  Icon.qml
  fonts/                Phosphor Icons のフォントとライセンス
```

書き方は winq のガイド (`docs/GUIDE.md`) を参照。

## ライセンス

MIT — [LICENSE](LICENSE)

アイコンは [Phosphor Icons](https://phosphoricons.com/) (MIT、`common/fonts/LICENSE-Phosphor.txt`)。
天気のデータは [Open-Meteo](https://open-meteo.com/) (CC BY 4.0) から取得する。
配色のプリセットの一部は Everforest・Tokyo Night・Nord・Gruvbox (いずれも MIT) を参考にした。
