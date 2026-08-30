# TimeSlotToDo (iOS / SwiftUI + SwiftData + WidgetKit)

時間帯(TimeSlot)ごとにToDoを管理するiOSアプリと、現在の時間帯のToDoを表示するホーム画面ウィジェットです。
このセッションはLinux環境のためXcode/Swiftツールチェーンが無く、ビルド・実機確認はできていません。以下の手順でXcode(macOS)に取り込んでください。

## セットアップ手順(Xcode)

### 1. アプリ本体

1. Xcodeで **File > New > Project > iOS > App** を選択
   - Product Name: `TimeSlotToDo`
   - Interface: SwiftUI
   - Storage: **SwiftData** にチェック
   - Language: Swift
2. 作成されたテンプレートの `TimeSlotToDoApp.swift` / `ContentView.swift` / `Item.swift` を削除
3. このリポジトリの `TimeSlotToDo/TimeSlotToDo/` フォルダの中身(`TimeSlotToDoApp.swift`, `Models/`, `Helpers/`, `Views/`)をXcodeプロジェクトのアプリターゲットにドラッグ&ドロップで追加("Copy items if needed" にチェック)

### 2. ウィジェット拡張ターゲット

1. **File > New > Target > Widget Extension** を選択
   - Product Name: `TimeSlotToDoWidget`
   - "Include Configuration Intent" は**チェックしない**(設定不要な `TimelineProvider` で実装しているため)
2. 生成されたテンプレートの `TimeSlotToDoWidget.swift` / `TimeSlotToDoWidgetBundle.swift`(および `AppIntent.swift` があれば)を削除
3. このリポジトリの `TimeSlotToDo/TimeSlotToDoWidget/` フォルダの中身を、Xcodeの `TimeSlotToDoWidget` ターゲットに追加
4. `Models/`(`TimeSlot.swift`, `ToDoItem.swift`)と `Helpers/`(`TimeSlotResolver.swift`, `AppGroup.swift`, `SharedModelContainer.swift`)のFile Inspectorで、**Target Membership に `TimeSlotToDoWidget` も追加**してください(アプリとウィジェットの両方から使う共有コードのため)
   - `ModelContext+WidgetReload.swift` はアプリ側だけで使うので、ウィジェットターゲットへの追加は不要です

### 3. App Groups(データ共有)

1. `TimeSlotToDo`(アプリ)ターゲット と `TimeSlotToDoWidget`(ウィジェット)ターゲットの両方で **Signing & Capabilities > + Capability > App Groups** を追加
2. 両方のターゲットで**同じ** App Group ID(例: `group.<あなたのBundle IDのプレフィックス>.TimeSlotToDo`)にチェック
3. `Helpers/AppGroup.swift` の `identifier` を、実際に作成したApp Group IDに書き換えてください

```swift
enum AppGroup {
    static let identifier = "group.com.example.TimeSlotToDo" // ← ここを実際のIDに変更
}
```

4. ビルド&実行(⌘R)。ホーム画面でウィジェットを長押し→「ウィジェットを追加」から `TimeSlotToDoWidget` を追加できます

## 現在の実装範囲

- データモデル(ステップ1)
  - `TimeSlot`: `id`, `title`, `startTime`, `endTime`, `todoItems`(1対多、cascade delete)
  - `ToDoItem`: `id`, `title`, `isCompleted`, `timeSlot`(逆参照)
  - `timeSlotId` は独自プロパティとして持たせず、SwiftDataの `@Relationship` によるオブジェクト参照で紐付けを表現しています(整合性が自動で保たれるため)。
- 画面(ステップ1)
  - 時間帯一覧(`ContentView`): 開始時刻順に表示、追加・削除
  - 時間帯の追加・編集(`TimeSlotFormView`): タイトル・開始時間・終了時間
  - 時間帯詳細(`TimeSlotDetailView`): 紐づくToDoの一覧・完了トグル・編集・削除
  - ToDoの追加・編集(`ToDoFormView`)
- ヘルパー
  - `TimeSlotResolver`(ステップ2/3): 現在時刻に該当する `TimeSlot` / その `ToDoItem` 一覧を抽出。時刻の比較は時・分のみで行い、日付をまたぐ時間帯(例: 開始22:00・終了06:00の「夜のタスク」)にも対応。ステップ3では、直近24時間以内にある各TimeSlotの開始時刻をタイムライン更新ポイントとして計算する `upcomingBoundaries` を追加しました。
- ウィジェット(ステップ3、`TimeSlotToDoWidget/`)
  - `Provider`(`TimelineProvider`): `TimeSlotResolver.upcomingBoundaries` で計算した各TimeSlotの開始時刻ごとに `TimelineEntry` を生成し、`Timeline(entries:policy:)` として返します。これによりOSが各TimeSlotの切り替え時刻ちょうどにウィジェットの表示を自動更新します。
  - `TimeSlotToDoWidgetEntryView`: 現在の時間帯名と、その時間帯のToDo(完了状態つき)を表示。サイズ(`.systemSmall`/`.systemMedium`/`.systemLarge`)に応じて表示件数を調整。
- データ共有(ステップ4)
  - `AppGroup.swift` / `SharedModelContainer.swift`: アプリ・ウィジェットの両方が同じApp Group共有コンテナ上のSwiftDataストアを開きます。
  - `ModelContext+WidgetReload.swift`: アプリ側でToDo/TimeSlotを追加・編集・削除・完了トグルするたびに `saveAndReloadWidgets()` を呼び、変更を即座にディスクへ保存したうえで `WidgetCenter.shared.reloadAllTimelines()` によりウィジェットのタイムラインを再生成させます。

## 未実装 / 今後の拡張候補

- ウィジェットからの直接操作(タップでToDoを完了にする等)は今回スコープ外です。実装する場合はiOS 17+のInteractive Widgets(App Intents + `Button(intent:)`)が必要です。
- ロック画面ウィジェット(`.accessoryRectangular` 等)への対応。

## ディレクトリ構成

```
TimeSlotToDo/
  TimeSlotToDo/                        アプリ本体ターゲット
    TimeSlotToDoApp.swift              エントリーポイント(共有ModelContainerを使用)
    Models/
      TimeSlot.swift
      ToDoItem.swift
    Helpers/
      TimeSlotResolver.swift           現在時刻に該当するTimeSlot/ToDoの抽出、タイムライン境界の計算
      AppGroup.swift                   App Group識別子
      SharedModelContainer.swift       App Group共有コンテナ上のModelContainer生成
      ModelContext+WidgetReload.swift  保存+ウィジェットのタイムライン再読み込み
    Views/
      ContentView.swift                時間帯一覧
      TimeSlotFormView.swift           時間帯の追加・編集
      TimeSlotDetailView.swift         時間帯詳細・ToDo一覧
      ToDoFormView.swift               ToDoの追加・編集
  TimeSlotToDoWidget/                  ウィジェット拡張ターゲット
    TimeSlotToDoWidgetBundle.swift     ウィジェット拡張のエントリーポイント(@main)
    TimeSlotToDoWidget.swift           Widget定義 + ウィジェットのSwiftUIビュー
    Provider.swift                     TimelineProvider実装
    TimeSlotEntry.swift                TimelineEntry
```
