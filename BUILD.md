# デスクトップ版のビルドと Microsoft Store への提出

ビルドは GitHub Actions の「Build MSIX」で行います（Windows 上で動きます）。
手元でビルドする場合も、同じスクリプト `msix/build_exe.ps1` を使います。

## 依存ライブラリの自動更新

PyQt6 などを常に最新に保つことが一番の防御なので、更新は自動で流れるようにしています。

1. **Dependabot**（`.github/dependabot.yml`）が毎週月曜 9:00（日本時間）に更新を確認します。
   公開から3日たった版だけを対象にし（悪性リリース対策）、マイナー・パッチ更新は1つのPRにまとめます。
   セキュリティ更新は3日待たずに来ます。
2. **CI**（`.github/workflows/ci.yml`、Windows）が PR ごとに次を行います。
   - 計算エンジンの検証（`site/calc.js` との照合を含む）と画面の起動確認（pytest）
   - 入っている全パッケージの脆弱性チェック（pip-audit）
   - PyInstaller で EXE を作り、`--selftest` で起動して代表例を1件計算
3. **Dependabot auto-merge**（`.github/workflows/dependabot-auto-merge.yml`）が、CI に通った
   Dependabot の PR を自動でマージします。メジャー更新・Dependabot 以外のコミットが入った PR は
   マージせず、メジャー更新には `major-update` ラベルを付けます（内容を見て手でマージ）。
4. アプリに入る依存（`requirements.txt`）が変わったときは、`main.py` の `APP_VERSION` の
   パッチ番号を1つ上げてコミットし（例: 1.1.0 → 1.1.1）、**Build MSIX** を起動します。
   GitHub Actions のバージョンやテスト用ツールだけの更新では、MSIX は作り直しません。

ハッシュ固定（`--require-hashes`）は、Windows で Dependabot の更新が壊れるため使いません。
バージョンは `==` で固定し、Actions はコミットSHAで固定しています（どちらも Dependabot が更新）。

## Build MSIX の成果物

できたファイルは **Releases の下書き** `v<版>`（例: `v1.1.1`）に付きます。
下書きはリポジトリに書き込める人にしか見えません。

- `DelayInterestCalc_<版>_x64.msix`: Partner Center にアップロードする MSIX
- `DelayInterestCalc_<版>_x64-exe.zip`: 試用の EXE。展開して `DelayInterestCalc.exe` を起動

Actions の Artifacts には残しません。公開リポジトリの Artifacts は、GitHub にログインした人なら
誰でもダウンロードできるためです（ジョブ間の受け渡しに数分だけ使い、すぐ消します）。
PR の動作確認のビルドでは、ファイルは何も残しません。

同じ版の下書きがすでにあれば、ファイルを差し替えます。公開済みの版には付けず、エラーで止まります
（`APP_VERSION` を上げてから作り直します）。

手で作るときは Actions →「Build MSIX」→「Run workflow」。
`v1.2.0` のようなタグを push したときも動きます（タグと `APP_VERSION` が一致していること）。

## 手で版を上げるとき（機能の変更など）

`main.py` の `APP_VERSION`（例: `"1.2.0"`）だけを変えます。MSIX の版（`1.2.0.0`）は
ここから自動で作ります。Store は同じ番号・小さい番号のパッケージを受け付けません。

## 初回だけ必要な準備

### リポジトリ変数（Settings → Secrets and variables → Actions → Variables）

Partner Center →対象アプリ→「製品 ID（Product Identity）」の値と、いま Store にある版の
`AppxManifest.xml` の値を登録します。未登録だと仮の値で作り、その MSIX は Store に出せません。

| 変数 | 値 |
|---|---|
| `MSIX_IDENTITY_NAME` | Package/Identity/Name |
| `MSIX_PUBLISHER` | Package/Identity/Publisher（`CN=...`） |
| `MSIX_PUBLISHER_DISPLAY_NAME` | Package/Properties/PublisherDisplayName |
| `MSIX_DISPLAY_NAME` | Store で予約したアプリ名（完全一致） |
| `MSIX_APP_ID` | いまの `AppxManifest.xml` の `<Application Id="...">`（変えるとスタートメニューのピン留めが外れます） |

### アイコン

- `app_icon.ico`（リポジトリ直下）: EXE のアイコン
- `msix/Assets/` に `Square150x150Logo.png`（150×150）・`Square44x44Logo.png`（44×44）・`StoreLogo.png`（50×50）

無いときは仮のアイコンでビルドし、警告を出します。

## Store への提出

1. Releases の下書きから EXE を落として手元で試す
2. Partner Center → 対象アプリ → Packages で古いパッケージを Remove し、新しい MSIX をアップロード
3. 計算結果が変わる更新では、Store listing の「What's new」に変更内容を書く
4. Submit for certification

## GitHub に反映

AGPL-3.0 のため、配布したバージョンのソースを公開します。
Store に出したら、Releases の下書き `v<版>` を開いて「Publish release」を押します。
タグはそのビルドのコミットに付きます。公開すると「Strip built files from published releases」が
EXE・MSIX・zip を外すので、公開された Release に付くのは GitHub が自動で付けるソースだけです。

## 手元でビルドする場合

Windows・Python 3.10 以降・Windows SDK（`makeappx.exe`）が必要です。

```powershell
pip install -r requirements-dev.txt
python -m pytest tests
pwsh msix\build_exe.ps1
```

`dist\DelayInterestCalc\` に EXE と `_internal` フォルダができます。MSIX に入れるので `--onedir` です
（`--onefile` は不可）。パッケージの組み立ては `.github/workflows/build-msix.yml` の手順と同じです。
