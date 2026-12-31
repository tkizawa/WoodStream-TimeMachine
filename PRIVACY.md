# Privacy Policy / プライバシーポリシー

## 日本語

**WoodStream TimeMachine**（開発者: Tomokazu Kizawa）は、ユーザーのプライバシーを最優先に設計されています。

1. **収集・保存されるデータ**
   - 本アプリケーションは、ユーザーの設定に基づき定期的にデスクトップのスクリーンショットを撮影し、**ユーザーが指定したローカルフォルダ**（既定: `ピクチャ\WoodStreamTimeMachineImage`）に保存します。
   - OCR 機能を有効にした場合、Windows 標準のローカル OCR エンジン（`Windows.Media.Ocr`）を使用してテキストを抽出し、**同じ保存先フォルダ内の `DB\timeline_ocr.db`（SQLite）** に保存します。
   - アプリケーションの設定は `%LOCALAPPDATA%\WoodStreamTimeMachine\settings.json` にローカル保存されます。

2. **外部送信・第三者提供の不存在**
   - 撮影された画像、OCR で抽出されたテキスト、および設定データは、**一切外部サーバーへ送信されません**。
   - 広告トラッキング、分析（テレメトリ）、クラウド同期機能は含まれていません。

3. **データの管理と削除**
   - 保存された画像・データベース・設定ファイルは、ユーザーご自身の管理下にあり、アプリ内の機能またはエクスプローラーからいつでも削除できます。
   - 保存容量上限を超えた古い画像や重複画像は、設定に従いローカルで自動削除されます。

4. **お問い合わせ**
   - 本プライバシーポリシーに関するお問い合わせは、GitHub リポジトリの Issue よりご連絡ください。

---

## English

**WoodStream TimeMachine** (Developer: Tomokazu Kizawa) is designed with user privacy as a top priority.

1. **Data Collected and Stored**
   - Based on your settings, the application periodically captures desktop screenshots and stores them exclusively in **a local folder chosen by you** (default: `Pictures\WoodStreamTimeMachineImage`).
   - When OCR is enabled, text extraction is performed locally using the built-in Windows OCR engine (`Windows.Media.Ocr`) and stored in `DB\timeline_ocr.db` (SQLite) inside your chosen storage folder.
   - Application settings are stored locally in `%LOCALAPPDATA%\WoodStreamTimeMachine\settings.json`.

2. **No External Transmission or Third-Party Sharing**
   - Captured images, extracted OCR text, and settings are **never transmitted to any external server**.
   - The application does not include advertising trackers, analytics/telemetry, or cloud sync features.

3. **Data Control and Deletion**
   - All stored images, databases, and settings remain under your control and can be deleted at any time from within the app or via File Explorer.
   - Old or duplicate captures exceeding your configured storage limit are automatically deleted locally.

4. **Contact**
   - For questions regarding this privacy policy, please open an issue on the project's GitHub repository.
