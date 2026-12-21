# 作業ノート

判断の経緯と作業ログ（日付つき）。方針・ルールは AGENTS.md。

## 2026-12-19 AGENTS.md等を追加

- Opuさんの方針（LTLの全リポジトリにそろえる、黙って足して報告）で、スキル ltl-repo-agent-setup のひな形を入れた。アプリと Web版の動きは変えていない。
- AGENTS.md・CLAUDE.md（`@AGENTS.md` と記録ルール）・.claude/settings.json（main への push・マージ・消すと戻せない git 操作を止める）を新設。
- scripts/check.sh: `python -m pytest -v -rs tests`。CI（ci.yml の test ジョブ）のテストの行を check.sh に置き換えた。pip-audit と EXE のビルド確認はそのまま。
- 依存のハッシュ固定はしていない（BUILD.md のとおり Windows で Dependabot の更新が壊れるため）。
- main のブランチ保護（Rulesets）は入れない（Opuさんが決めた）。理由: 大きな改修の予定がなく、main に入るのはほぼ Dependabot の更新だけ。保護で「PRを必須」にすると、dependabot-auto-merge.yml の bump-and-build（main に直接 push して APP_VERSION を上げる）が止まり、自動更新とビルドが続けられなくなる。AI が main に push・マージしないことは、.claude/settings.json と AGENTS.md の決まりで止める（GitHub 側では止まらない）。
