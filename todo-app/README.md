# To Do リストアプリ

Expo (React Native) + TypeScript で作られたシンプルな To Do リストのスマホアプリです。

## 機能

- タスクの追加・完了トグル・削除
- 「すべて / 未完了 / 完了」でのフィルター表示
- 完了済みタスクの一括削除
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
App.tsx                 メイン画面(入力欄・フィルター・一覧)
components/TodoItem.tsx タスク1件分の行コンポーネント
storage.ts               AsyncStorageへの読み書き
types.ts                 Todo / Filter の型定義
```
