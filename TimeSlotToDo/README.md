# TimeSlotToDo (iOS / SwiftUI + SwiftData)

時間帯(TimeSlot)ごとにToDoを管理するiOSアプリの基本構造です。
このセッションはLinux環境のためXcode/Swiftツールチェーンが無く、ビルド・実機確認はできていません。以下の手順でXcode(macOS)に取り込んでください。

## セットアップ手順(Xcode)

1. Xcodeで **File > New > Project > iOS > App** を選択
   - Product Name: `TimeSlotToDo`
   - Interface: SwiftUI
   - Storage: **SwiftData** にチェック
   - Language: Swift
2. 作成されたテンプレートの `TimeSlotToDoApp.swift` / `ContentView.swift` / `Item.swift` を削除
3. このディレクトリ配下の `TimeSlotToDo/` フォルダの中身(`TimeSlotToDoApp.swift`, `Models/`, `Views/`)をXcodeプロジェクトにドラッグ&ドロップで追加("Copy items if needed" にチェック)
4. ビルド&実行(⌘R)

## 現在の実装範囲(ステップ1)

- データモデル
  - `TimeSlot`: `id`, `title`, `startTime`, `endTime`, `todoItems`(1対多、cascade delete)
  - `ToDoItem`: `id`, `title`, `isCompleted`, `timeSlot`(逆参照)
  - `timeSlotId` は独自プロパティとして持たせず、SwiftDataの `@Relationship` によるオブジェクト参照で紐付けを表現しています(整合性が自動で保たれるため)。
- 画面
  - 時間帯一覧(`ContentView`): 開始時刻順に表示、追加・削除
  - 時間帯の追加・編集(`TimeSlotFormView`): タイトル・開始時間・終了時間
  - 時間帯詳細(`TimeSlotDetailView`): 紐づくToDoの一覧・完了トグル・編集・削除
  - ToDoの追加・編集(`ToDoFormView`)
- ヘルパー
  - `TimeSlotResolver`(ステップ2): 現在時刻に該当する `TimeSlot` / その `ToDoItem` 一覧を抽出。時刻の比較は時・分のみで行い、日付をまたぐ時間帯(例: 開始22:00・終了06:00の「夜のタスク」)にも対応しています。

## 未実装(次のステップ)

- WidgetKitウィジェット(`TimeSlotResolver` を使って現在時刻に応じたTimeSlotの自動表示切り替え)
- App Groupsを使ったアプリ⇔ウィジェット間のデータ共有
  (ウィジェットを追加する際は `modelContainer` を App Group の共有コンテナに向け、`Models/` と `Helpers/` をウィジェット拡張のターゲットメンバーシップにも追加する必要があります)

## ディレクトリ構成

```
TimeSlotToDo/
  TimeSlotToDoApp.swift      アプリのエントリーポイント(ModelContainer設定)
  Models/
    TimeSlot.swift
    ToDoItem.swift
  Helpers/
    TimeSlotResolver.swift   現在時刻に該当するTimeSlot/ToDoの抽出
  Views/
    ContentView.swift        時間帯一覧
    TimeSlotFormView.swift   時間帯の追加・編集
    TimeSlotDetailView.swift 時間帯詳細・ToDo一覧
    ToDoFormView.swift       ToDoの追加・編集
```
