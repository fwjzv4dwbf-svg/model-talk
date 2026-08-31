# To Do リストアプリ

Expo (React Native) + TypeScript で作られた、時間帯ごとにToDoを管理するスマホアプリです。

## 機能

- 時間帯(例: 午前ワーク 09:00-12:00)の追加・削除
- 各時間帯に紐づくタスクの追加・完了トグル・削除
- 現在時刻が含まれる時間帯を一覧でハイライト表示(日をまたぐ時間帯にも対応)
- `AsyncStorage` によるローカル永続化(アプリを閉じても保持されます)

## セットアップ

```bash
cd todo-app
npm install
```

## 起動

```bash
npm start        # Expo Dev Tools / QRコードでExpo Goアプリから起動
npm run android  # Androidエミュレータ/実機
npm run ios      # iOSシミュレータ(macOSのみ)
npm run web      # ブラウザで確認する場合は react-dom / react-native-web の追加インストールが必要
```

## 構成

```
App.tsx                          メイン画面(時間帯一覧⇔時間帯詳細の切り替え)
components/TimeSlotCard.tsx      時間帯一覧のカード(現在の時間帯をハイライト)
components/TimeSlotFormModal.tsx 時間帯の追加フォーム
components/TodoRow.tsx           タスク1件分の行コンポーネント
storage.ts                       AsyncStorageへの読み書き(時間帯・タスクを別キーで保存)
time.ts                          時刻のパース/表示、現在時刻が時間帯に含まれるかの判定
types.ts                         TimeSlot / Todo の型定義
```

## 備考

ホーム画面・ロック画面ウィジェットはExpo Go上では実現できません(ウィジェット付きのネイティブビルドが必要なため)。ネイティブ版は `TimeSlotToDo/`(iOS / SwiftUI + WidgetKit、要Xcode)を参照してください。
