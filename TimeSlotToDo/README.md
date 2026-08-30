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
4. アプリ側 `Helpers/` の以下のファイルは、File Inspectorで **Target Membership に `TimeSlotToDoWidget` も追加**してください(アプリとウィジェットの両方から使う共有コードのため)。`Models/`(`TimeSlot.swift`, `ToDoItem.swift`)も同様です。
   - `TimeSlotResolver.swift`
   - `AppGroup.swift`
   - `SharedModelContainer.swift`
   - `Theme.swift`
   - `ModelContext+Sync.swift` と `NotificationScheduler.swift` はアプリ側だけで使うので、ウィジェットターゲットへの追加は不要です

### 3. App Groups(データ共有)

1. `TimeSlotToDo`(アプリ)ターゲット と `TimeSlotToDoWidget`(ウィジェット)ターゲットの両方で **Signing & Capabilities > + Capability > App Groups** を追加
2. 両方のターゲットで**同じ** App Group ID(例: `group.<あなたのBundle IDのプレフィックス>.TimeSlotToDo`)にチェック
3. `Helpers/AppGroup.swift` の `identifier` を、実際に作成したApp Group IDに書き換えてください

```swift
enum AppGroup {
    static let identifier = "group.com.example.TimeSlotToDo" // ← ここを実際のIDに変更
}
```

4. ビルド&実行(⌘R)。ホーム画面でウィジェットを長押し→「ウィジェットを追加」から `TimeSlotToDoWidget` を追加できます。ローカル通知の許可ダイアログは初回起動時に自動で表示されます(追加のCapability設定は不要です)。

## 現在の実装範囲

- データモデル
  - `TimeSlot`: `id`, `title`, `startTime`, `endTime`, `todoItems`(1対多、cascade delete)
  - `ToDoItem`: `id`, `title`, `isCompleted`, `timeSlot`(逆参照)
  - `timeSlotId` は独自プロパティとして持たせず、SwiftDataの `@Relationship` によるオブジェクト参照で紐付けを表現しています(整合性が自動で保たれるため)。
- 画面
  - 時間帯一覧(`ContentView`): 開始時刻順に表示、追加・削除
  - 時間帯の追加・編集(`TimeSlotFormView`): タイトル・開始時間・終了時間
  - 時間帯詳細(`TimeSlotDetailView`): 紐づくToDoの一覧・完了トグル・編集・削除
  - ToDoの追加・編集(`ToDoFormView`)
- デザインシステム(`Theme.swift`)
  - ダークグラファイトの背景・ディープインディゴのアクセントカラーによる、アプリ全体で統一したダークトーンUI(`.preferredColorScheme(.dark)` で固定)
  - 時間帯一覧・ウィジェットはカード型(角丸+専用背景色)のレイアウトで表示。`cardStyle()` という共通のView modifierとしてアプリ/ウィジェット両方から使えます。
- ローカル通知(`NotificationScheduler.swift`、`UserNotifications`)
  - 各TimeSlotの開始時刻に「〇〇の時間です」という開始通知
  - 各TimeSlotの終了30分前の時点で、その時間帯に未完了のToDoが残っていればリマインダー通知
  - ToDo/TimeSlotの追加・編集・削除・完了トグルのたびに `NotificationScheduler.rescheduleAll` で全通知を再計算し直すため、リマインダーは「その時点で未完了のタスクがあるか」を常に最新の状態で反映します(完了にすればそのTimeSlotのリマインダーは自動的に消えます)。
- ヘルパー
  - `TimeSlotResolver`: 現在時刻に該当する `TimeSlot` / その `ToDoItem` 一覧を抽出する `currentTimeSlot` / `currentToDoItems`。時刻の比較は時・分のみで行い、日付をまたぐ時間帯(例: 開始22:00・終了06:00の「夜のタスク」)にも対応。ウィジェットのタイムライン更新ポイントを計算する `upcomingBoundaries` も含みます。
- ウィジェット(`TimeSlotToDoWidget/`)
  - `Provider`(`TimelineProvider`): `TimeSlotResolver.upcomingBoundaries` で計算した各TimeSlotの開始時刻ごとに `TimelineEntry` を生成し、`Timeline(entries:policy:)` として返します。これによりOSが各TimeSlotの切り替え時刻ちょうどにウィジェットの表示を自動更新します。
  - `TimeSlotToDoWidgetEntryView`: アプリと同じダークテーマ・カードデザインで、現在の時間帯名とそのToDo(完了状態つき)を表示。サイズ(`.systemSmall`/`.systemMedium`/`.systemLarge`)に応じて表示件数を調整。
- データ・状態の即時同期
  - `AppGroup.swift` / `SharedModelContainer.swift`: アプリ・ウィジェットの両方が同じApp Group共有コンテナ上のSwiftDataストアを開きます。
  - `ModelContext+Sync.swift`: アプリ側でToDo/TimeSlotを追加・編集・削除・完了トグルするたびに `saveAndSync()` を呼び、(1) 変更を即座にディスクへ保存、(2) `WidgetCenter.shared.reloadAllTimelines()` でウィジェットのタイムラインを再生成、(3) `NotificationScheduler.rescheduleAll` で保留中の通知スケジュールを最新化、の3つをまとめて行います。

## 未実装 / 今後の拡張候補

- ウィジェットからの直接操作(タップでToDoを完了にする等)は今回スコープ外です。実装する場合はiOS 17+のInteractive Widgets(App Intents + `Button(intent:)`)が必要です。
- ロック画面ウィジェット(`.accessoryRectangular` 等)への対応。

## ディレクトリ構成

```
TimeSlotToDo/
  TimeSlotToDo/                        アプリ本体ターゲット
    TimeSlotToDoApp.swift              エントリーポイント(共有ModelContainer、ダークテーマ+アクセントカラー適用)
    Models/
      TimeSlot.swift
      ToDoItem.swift
    Helpers/
      TimeSlotResolver.swift           現在時刻に該当するTimeSlot/ToDoの抽出、タイムライン境界の計算 [App+Widget共有]
      AppGroup.swift                   App Group識別子 [App+Widget共有]
      SharedModelContainer.swift       App Group共有コンテナ上のModelContainer生成 [App+Widget共有]
      Theme.swift                      ダークUIのデザインシステム(色・カードスタイル) [App+Widget共有]
      NotificationScheduler.swift      ローカル通知(開始通知・未完了リマインダー)のスケジューリング [Appのみ]
      ModelContext+Sync.swift          保存+ウィジェット再読み込み+通知再スケジュールをまとめて実行 [Appのみ]
    Views/
      ContentView.swift                時間帯一覧(カード型リスト)
      TimeSlotFormView.swift           時間帯の追加・編集
      TimeSlotDetailView.swift         時間帯詳細・ToDo一覧
      ToDoFormView.swift               ToDoの追加・編集
  TimeSlotToDoWidget/                  ウィジェット拡張ターゲット
    TimeSlotToDoWidgetBundle.swift     ウィジェット拡張のエントリーポイント(@main)
    TimeSlotToDoWidget.swift           Widget定義 + ウィジェットのSwiftUIビュー(カードデザイン)
    Provider.swift                     TimelineProvider実装
    TimeSlotEntry.swift                TimelineEntry
```
