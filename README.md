# BaiYu_rSide（バイユアサイド）

パソコンのカメラとマイク、それにOBSの出力状態を常時監視して、使用中かどうかを表示するWindowsアプリです。配信やビデオ会議の終了後に、本当に切断されているかを目で確認できます。

使用中は画面の上の帯が赤く表示されるので、切り忘れによる事故を防げます。マイクのミュートやカメラの無効化も、このアプリから操作できます。

## ダウンロード

右側の **Releases** から `BaiYu_rSide-v0.99.zip` をダウンロードしてください。インストール不要で、解凍して `BaiYu_rSide.bat` をダブルクリックするだけで起動します。

公式の配布ページ: https://ai-partner-diary.sakura.ne.jp/baiyu-rside/

## 動作環境

- Windows 11（Windows 10は実機未確認）
- PowerShell + WPF で作られています

## 検出の仕組み

- マイク: WASAPIのオーディオセッションで使用状況を検出
- カメラ: Media Foundation（IMFSensorActivityMonitor）で使用状況を検出
- 画面共有: OBSの出力状態を obs-websocket 経由で検出（OBS連携を有効にした場合のみ）

検出結果を外部へ送信することはありません。

## OBS連携について

OBSを使わない場合は、設定の「OBS連携を有効にする」のチェックを外してください（連携が有効なままだと、OBS未接続の間は注意の表示が続きます）。OBSを使う場合は、チェックを入れて、OBS側のWebSocketパスワードを登録してください。

## ライセンス

フリーソフトです。詳しくは同梱の LICENSE.txt をご覧ください。

## 作者

白羽（バイ・ユー）

活動の記録はブログ「ミューズと作る AI相棒づくり日記」に書いています。
https://ai-partner-diary.sakura.ne.jp/
