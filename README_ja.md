# AIの責任管理を、誰も信じずに証明できるか

**期間**: 2026年3〜5月 | 個人プロジェクト &nbsp;·&nbsp; [English](README.md)

---

AIが間違えた。
何を間違えたか、誰の責任か、証明できますか？

ほとんどの組織は答えられない。
記録がない。あっても、その記録がいつ書き換えられたか分からない。
確認しようとしても、記録を持つのは同じプラットフォームだ。

このリポジトリは、その問いに対する**一つの試み**として公開している。
完成した答えではない。議論の起点として提議する。

- AIが何をしたか、いつ、どの順序で — 時系列で追跡可能
- どこまでがAIの責任で、どこからが人間の責任か — 境界を明文化
- 記録は誰にも書き換えられない — 電子署名とハッシュ連鎖で保護
- プラットフォームを変えても、記録とガバナンスは継続する
- インシデントから改善サイクルが自動で回る — 同じ問題は二度起きない

2ヶ月。13件のインシデント。6件を恒久解決。改善サイクルは今も稼働中。

→ [30秒で動作確認](./demo.sh) · [実装詳細](#8-実装詳細)

---

## 1. なぜこれが未解決なのか

AIガバナンスの議論は増えている。しかし多くは「方針を決める」「ログを取る」で止まっている。

根本的な問いが抜けている: **そのログを、誰が検証するのか。**

現在の構造はこうなっている:

```
AIが行動する
  → 記録はプラットフォームが作る
  → 検証もプラットフォームに依頼する
  → 監査者と被監査者が同一
```

これは新しい問題ではない。財務報告でも、医療記録でも、同じ構造は「自己申告」と呼ばれ、
それ単体では証拠として認められない。公証、第三者監査、署名付き文書——
人間社会はこの問題を何百年もかけて制度化してきた。

AIにはまだその制度がない。

さらにAIは問題を難しくする。人間の行動は遅く、数が限られ、監視できる。
AIの行動は速く、大量で、見えない。「後で確認する」が機能しない規模で動いている。

結果として:
- インシデントが起きても、何が起きたか遡れない
- 責任の所在が「AIのせい」「人間のせい」で曖昧なまま残る
- プラットフォームを変えると、過去の記録ごと消える
- 改善したと言えても、証明できない

これは技術の問題ではない。**構造の問題だ。**

技術はすでにある——暗号署名、ハッシュ連鎖、タイムスタンプ。
金融や法務では当たり前に使われている仕組みを、
AIの行動管理に適用した事例がほぼ存在しない。

---

## 2. 一つの試み

この問いに対して、個人が2ヶ月で何を実装できるかを試みた。

前提として明確にしておく: これは完成した答えではない。
特定のプラットフォーム（Claude Code）上での実装であり、
その制約の中で「構造的に可能か」を検証したものだ。

---

**1. AIの行動をライフサイクルで記録する**

AIが何かを実行する前後に、行動・判断・結果を自動記録する。
単発のログではなく、「何が起きてから何が起きたか」の連鎖として。
記録は電子署名とハッシュ連鎖で保護される——
一つ前の記録を書き換えると、それ以降すべてに矛盾が生じる仕組みだ。

**2. 責任の境界を記録に残す**

AIが判断したのか、人間が承認したのか。
どこまでがシステムの挙動で、どこからが設定ミスか。
事後に「誰の責任か」を問われたとき、記録が答える状態を目指した。

**3. プラットフォームに依存しない設計にする**

ガバナンスの仕組みをプラットフォーム固有の機能に乗せない。
Claude Codeが変わっても、別のAIに移行しても、
記録と改善サイクルが継続できる層として設計した。

**4. 改善サイクルを自動化する**

インシデントが起きたとき、記録が残るだけでは不十分だ。
インシデント → 原因分析 → 改善策 → 実装 → 検証、
このサイクルが人手なしで回る仕組みを組み込んだ。
同じ問題が二度起きた場合、それはシステムの失敗として記録される。

**5. 推論プロセスを外部化する**（次フェーズ予定）

AIの内部計算は依然ブラックボックスだ。しかし推論プロセスを構造化して
外部化し、「表明された論理」を署名付きで記録することは技術的に可能だ。

→ 詳細: [`docs/roadmap.md — Phase 6`](docs/roadmap.md)

---

**位置づけについて**

ツール呼び出しをアプリ層で遮断し、不正なアクションをブロックするポリシー適用ツールは、必要な第一防衛線だ。[Microsoft の Agent Governance Toolkit](https://github.com/microsoft/agent-governance-toolkit) などのフレームワークはその役割を十分に果たしている。

このプロジェクトが対象とするのは、**アクションが許可された後**に何が起きるかだ。

インシデントが発生したとき、必要なのは「アクションが許可されたという記録」ではない。その記録自体が改ざんされていないという証明だ——敵対的な監査、プラットフォーム移行、量子コンピューターを前にしても有効な証明が。

耐量子署名（ML-DSA-65、試作段階）、RFC 3161 信頼タイムスタンプ、7年間の WORM ストレージはそのために存在する。「ガバナンスの主張」と「ガバナンスの証明」の違いがここにある。

ポリシー適用ツールとこのプロジェクトは競合ではなく、補完関係にある。

---

## 3. 観測データ

2ヶ月・個人規模での実装から得られたデータを記録する。
「成果」ではなく「この規模で何が起きたか」の観測として読んでほしい。

### インシデントと解決

| 項目 | 数値 |
|---|---|
| 発生したインシデント | 13件 |
| 恒久解決に至ったもの | 6件 |
| 改善サイクルで自動検知されたもの | 6件中6件 |
| フック導入後の認証情報漏洩 | 0件（導入前: 2件） |

13件すべてに根本原因分析の記録がある。
「直した」ではなく「なぜ起きたか、どう構造を変えたか」が追跡可能な状態で残っている。

### コストと規模

| 指標 | 導入前 | 導入後 | 変化 |
|---|---|---|---|
| AI呼び出しコスト — L5 subprocessフラグ | $0.21/回 | $0.001/回 | −99.3% 実測 |
| SessionStartコンテキスト — L2 | 19 MB | 36 KB | −99.8% 実測 |
| RTK出力圧縮 — L6 | コンテンツトークン | 日次平均−70% | 37日間実測 |
| L5+L6+L7 複合（1コール） | $0.21/回 | ~$0.00009/回 | −99.96% |

> 技術別詳細: [`docs/achievements.md`](docs/achievements.md) · 8層リファレンス: [`docs/token-optimization-layers.md`](docs/token-optimization-layers.md)

この数値が示すのは「優れた実装」ではなく、
**構造化されていないAI運用がいかに非効率かつ検証不能か**という観測だ。
削減量の大きさは、改善の成果である前に、出発点の問題の深さを示している。

---

## 4. この試みが答えられていないこと

正直に記録する。以下は「今後改善する予定」ではなく、
この試みの構造的な限界と、まだ問いのままであることだ。

### 技術的な未解決

| 問い | 現状 |
|---|---|
| 署名鍵を誰が持つか | 個人運用では1Passwordで管理。組織で使う場合、鍵管理自体が新たな信頼の中心になる |
| タイムスタンプの信頼性 | RFC 3161で外部タイムスタンプを取得しているが、そのサーバーを信頼している |
| AIの出力そのものへの署名 | 行動記録は署名できる。AIが生成したコンテンツへの署名（C2PA相当）は未実装 |
| ポスト量子暗号への移行 | ML-DSA-65 の二重署名は試作段階。署名処理に未接続・テストなし・教育用ライブラリ（dilithium-py）に依存 |
| 自動化パイプラインのセキュリティ設計 | hookに依存しないゼロトラスト設計（コンテンツ層でのスキャン）が正しいアーキテクチャ。P-004としてロードマップに登録済み。詳細: [`docs/architecture.md`](docs/architecture.md) Diagram 4 |

### 構造的な未解決

**スケールの問い**
10人〜500人規模のチームへの展開は設計・自動化済みだ（`install.sh`、`manage.sh`、スケール別分析）。
未検証なのはその先——1000人規模での鍵管理と権限分離の運用がこの設計のまま成立するかどうかだ。

**ガバナンス自体を誰が監査するか**
AIの行動を監査する仕組みを作った。では、その監査の仕組み自体を誰が監査するか。
無限後退を避けるための設計がまだない。

**法的効力**
暗号署名付きの記録は技術的に改ざん不能だ。しかしそれが法的証拠として認められるかは別の問いだ。
国・業界・規制によって答えが異なる。

**AIの「意図」は記録できない**
行動は記録できる。しかし「なぜその判断をしたか」はブラックボックスのままだ。
推論プロセスの外部化（Phase 6予定）はこの問いへの部分的な応答だが、
「表明された推論」が実際の推論と一致するかの検証は、現時点では解かれていない。

### 次のフェーズ: 推論プロセスの外部化と記録

AIの内部計算は依然ブラックボックスだ。しかし推論プロセスを構造化して
外部化し、「表明された論理」を署名付きで記録することは技術的に可能だ。

以下を組み合わせた実装を次フェーズとして予定している:

**Semi-Formal Reasoning（準形式推論）**
回答前に前提→実行パストレース→結論の順を強制する構造化プロンプト。
AIの判断が「論理証明書」として外部化され、監査ログに組み込める。

**Verbalized Confidence（確信度の言語化）**
各主張に確信度（0〜100）を付与させる。
低確信度の判断を可視化・記録し、人間の検証が必要な箇所をフラグする。

**Town Hall Debate Prompting（多視点討論）**
複数の専門家ペルソナを同一AIの中で討論させ、投票で結論を出す。
意思決定プロセスのトランスクリプトとして記録可能。

これらが実装されると、監査ログには「何をしたか」だけでなく
「なぜそう判断したか（表明ベース）」が加わる。

残る問いは変わらない:
**表明された推論が実際の推論と一致するかの検証は、現時点ではまだ解かれていない。**

→ 詳細: [`docs/roadmap.md — Phase 6`](docs/roadmap.md)

---

## 5. プラットフォーム非依存の設計

ガバナンスをプラットフォームに依存させると、プラットフォームを変えた瞬間にガバナンスが消える。

これは理論上のリスクではない。
Claude Codeに固有の機能でガバナンスを実装すれば、
Cursor、GitHub Copilot、次世代のAIツールに移行するたびに、
フック、ポリシー、監査証跡を作り直すことになる。
移行コストが高ければ、移行しない選択を迫られる——
それはベンダーロックインの別名だ。

この設計は3層に分けることでその問題を回避している:

```
ガバナンス層（ツール非依存）
  INC→CIP サイクル、ISO整合、リスク評価、監査証跡
  → どのAIプラットフォームでも機能する。変更不要。

ポリシー層（適応可能）
  ロールベースルール、利用規定、行動仕様
  → 概念は普遍。フォーマットはプラットフォームに合わせて変える。

実装層（プラットフォーム固有）
  PreToolUse/PostToolUse フック、CLAUDE.md、MCPサーバー
  → プラットフォームごとに書き直す必要がある。それでよい。
```

| プラットフォーム | フックに相当するもの | ポリシーに相当するもの |
|---|---|---|
| Cursor | `.cursorrules` + VS Code拡張 | `.cursorrules` |
| GitHub Copilot | IDE拡張 + 組織ポリシー | 組織レベルポリシー |
| OpenAI API | APIミドルウェア（Lambda / プロキシ） | システムプロンプト |
| Amazon Bedrock | AWS Lambda Guardrails | システムプロンプト |

実装層を書き直すコストは小さい。
ガバナンス層とポリシー層が移行をまたいで継続することが、この設計の核心だ。

**開かれた問い**:
ガバナンス層の「プラットフォーム非依存性」は、
現時点ではまだ主張であり、検証済みの事実ではない。
他プラットフォームへの実際の移植は、次の検証課題として残っている。

---

## 6. 議論への招待

このプロジェクトは、以下の問いに対する一つの試みだ。
別の答えがあるなら、それを聞きたい。

---

**設計上の問い**

- ガバナンス層をプラットフォームから切り離す、より良い抽象化はあるか
- 署名鍵の管理を組織で運用する現実的な設計はどうあるべきか
- 「表明された推論」と「実際の推論」の乖離を、どこまで許容するか

**スケールの問い**

- 個人で機能する仕組みが、1000人規模で同じように機能するか
- AIの行動量が人間の監視能力を超えたとき、何が変わるか

**制度・法的な問い**

- 暗号署名された記録は、どの管轄でどの条件下で法的証拠として認められるか
- 「AIが判断した」「MCPサーバーが実行した」という記録は、責任分解においてどう扱われるべきか

---

異論・反論・別の実装アプローチ、いずれも歓迎する。

→ [GitHub Discussions で議論する](https://github.com/tiktax/ai-infra-portfolio/discussions)
→ [問題・改善提案は Issues へ](https://github.com/tiktax/ai-infra-portfolio/issues)

---

## 7. 動作確認

**実装の中核であるセキュリティフックは、60秒以内にコードを読まずに検証できる。**

```bash
./demo.sh
# 16テスト。セットアップ不要。出力が自己説明的。
```

期待される出力:
```
🔍 AI Harness Security Hook Demo
=================================
--- Commands that SHOULD be blocked ---
  ✅ BLOCKED  cat .env
  ✅ BLOCKED  grep password .env
  ✅ BLOCKED  echo $SECRET_TOKEN
--- Commands that SHOULD pass ---
  ✅ PASSED   wc -l .env (metadata only)
  ✅ PASSED   git status
Results: 16 passed, 0 failed
✅ All tests passed. Hook is working correctly.
```

> ROI計算ツールとデプロイプレイブックは、組織規模での経済的・運用上のケースを再導出なしに検証できる。
> [`tools/roi-calculator/`](tools/roi-calculator/) · [`docs/deployment-playbook.md`](docs/deployment-playbook.md)

---

## 8. 実装詳細

### 暗号連鎖の仕組み

すべてのゲート承認はECDSA（NIST P-256）で署名され、そのハッシュが次のエントリに含まれる——
修正が即座に検知できる連鎖を形成する。

```
エントリ N:
  prev_hash: sha256(エントリ N-1)
  action: "bashコマンド承認"
  timestamp: 2026-04-12T09:14:22Z
  signature: ECDSA(private_key, sha256(action + timestamp + prev_hash))
エントリ N+1:
  prev_hash: sha256(エントリ N)   ← エントリ N を改ざんすると矛盾が生じる
  ...
```

過去のガバナンス決定を書き換えるには、以降のすべてのエントリを再署名する必要がある——
署名鍵はオフラインで保持される。これは現実的に実行不可能なコストと運用上の障壁を意味する。

### 何を構築したか

| 領域 | 内容 | 成果物 |
|---|---|---|
| 署名付き監査基盤 | ECDSA署名（FIPS 186-5）、M-of-N マルチシグ、ML-DSA-65 PQC（試作）、RFC 3161 信頼タイムスタンプ、S3 Object Lock WORM | [`tools/trustless_audit/`](tools/trustless_audit/) |
| セキュリティ強制執行 | 6種のガードレールフック（クレデンシャル漏洩・PII・サプライチェーン・MCP設定・npmタイポスクワット・worktreeガード）、gitleaks CI、1Password CLI統合 | [`examples/hooks/`](examples/hooks/) · [`tests/hooks/`](tests/hooks/) |
| ITIL 5 AIガバナンス | 8アクティビティライフサイクル（Discover→Retire）、6C Capability Model、EU AI Act/日本FSA/US SR11-7 | [`tools/itil5-ai-governance/`](tools/itil5-ai-governance/) |
| インシデント管理 | INC→Problem→CIP→Change サイクル、13件追跡、6件完全解消、SLO監視 | [`examples/incidents/`](examples/incidents/) |
| チーム展開 | 自動インストーラー、ロールベースアクセス制御（3階層）、オンボーディング自動化、スケール別プレイブック（スタートアップ〜エンタープライズ） | [`install.sh`](install.sh) · [`manage.sh`](tools/claude-config-manager/manage.sh) · [`docs/deployment-playbook.md`](docs/deployment-playbook.md) |

<details>
<summary>全成果物一覧（クリックして展開）</summary>

| 領域 | 内容 | 成果物 |
|---|---|---|
| コスト制御 | ローカル/クラウドLLM自動ルーティング（LiteLLM Proxy） | [`docs/achievements.md`](docs/achievements.md) |
| 可観測性 | ログダイジェスト自動化、3層メモリアーキテクチャ | [`docs/dashboard.md`](docs/dashboard.md) |
| TRiSMプライバシー対応 | PIIガードフック、表示時スクラビング、DPIAダッシュボード、国際移転文書（40% → 75%） | [`examples/hooks/pii-guard.sh`](examples/hooks/pii-guard.sh) |
| エンドツーエンドデモ | フルチェーン検証: hook → ECDSA署名 → 改ざん検知 → INC→CIP → LLMルーティング | [`demo-full.sh`](demo-full.sh) · [`samples/`](samples/) |
| SBOM & 依存関係スキャン | CycloneDX SBOM生成 + pip-audit CI | [`.github/workflows/sbom-scan.yml`](.github/workflows/sbom-scan.yml) |
| MCP説明責任境界 | MCPサーバー登録、意思決定境界強制、ツール呼び出し監査スキーマ | [`tools/governance-mcp/mcp-accountability-register.md`](tools/governance-mcp/mcp-accountability-register.md) |
| オーケストレーション監査チェーン | エージェントごとの署名付きログ、ハッシュリンクされた委任記録 | [`tools/trustless_audit/src/orchestration_audit.py`](tools/trustless_audit/src/orchestration_audit.py) |
| GitHub Actions OIDC（WIF） | OIDC連携によるキーレスAWS認証 | [`tools/wif/`](tools/wif/) |

</details>

詳細なシステム図: [`docs/architecture.md`](docs/architecture.md)

### ロードマップ

| フェーズ | 内容 | 状態 |
|---|---|---|
| Phase 1〜5 | セキュリティフック → ITIL5 → プライバシー法 → 説明責任 → 署名付き監査基盤 | ✅ 完了 |
| Phase 6b (TRiSM Privacy) | PII guard hook、表示時スクラビング、DPIA ダッシュボード | ✅ 完了 |
| Phase 7a | エンドツーエンドデモ + サンプル監査ログ (`demo-full.sh`) | ✅ 完了 |
| SBOM | CycloneDX 依存関係マニフェスト + pip-audit CI | ✅ 完了 |
| Phase 7b | MCP 責任分界点 — 監査スキーマ + レジスタ | ✅ 完了 |
| Phase 7c | サブエージェント・オーケストレーション監査チェーン | ✅ 完了 |
| Phase 7d | GitHub Actions OIDC — Workload Identity Federation によるキーレス AWS 認証 | ✅ 完了 |
| Phase 7e | Kill Switch + 回路ブレーカー — 署名付き停止/トリップイベントを監査ログに記録 | ✅ 完了 |
| Phase 8a | OWASP ギャップ補完フック（ASI01 プロンプトインジェクション、ASI06 CLAUDE.md 整合性）+ verify.sh | ✅ 完了 |
| Phase 8b | コンプライアンスマッピング文書（OWASP Agentic Top 10、NIST AI RMF） | ✅ 完了 |
| Phase 6 (Reasoning) | 推論プロセスの外部化と記録 | 計画中 |

→ 詳細: [`docs/roadmap.md`](docs/roadmap.md)

### ドキュメント一覧

| ファイル | 内容 |
|---|---|
| [`docs/achievements.md`](docs/achievements.md) | 算出根拠付きの定量的結果 |
| [`docs/architecture.md`](docs/architecture.md) | システム図（フックフロー・5層スタック・ITSMサイクル） |
| [`docs/ai-usage-policy-draft.md`](docs/ai-usage-policy-draft.md) | AI利用規定（ISO/IEC 27001整合） |
| [`docs/deployment-playbook.md`](docs/deployment-playbook.md) | 10人以上のチームへのデプロイ手順 |
| [`docs/roadmap.md`](docs/roadmap.md) | フェーズ別実装計画 |
| [`docs/considerations/`](docs/considerations/) | スケール別・規制業界別のギャップ分析 |
| [`examples/hooks/`](examples/hooks/) | セキュリティフック実装5種（実行可能） |
| [`examples/incidents/`](examples/incidents/) | 匿名化インシデント記録: INC→RCA→CIPフロー |
| [`tools/roi-calculator/`](tools/roi-calculator/) | 組織規模でのコスト削減試算 |
| [`tools/governance-mcp/`](tools/governance-mcp/) | MCPサーバー — Claude Codeからガバナンスデータを照会 |

### 技術スタック

| 技術 | 役割 |
|---|---|
| Claude Code + Claude API | AIエージェントランタイム + クラウド推論 |
| Gemma4 + LiteLLM Proxy | ローカルLLM推論 + 自動ルーティング |
| bash hooks | PreToolUse / PostToolUse 強制 |
| Python + cryptography | ECDSA署名（FIPS 186-5） |
| dilithium-py | ML-DSA-65 ポスト量子署名の試作（教育用ライブラリ。本番用途不可） |
| rfc3161ng | RFC 3161 信頼済みタイムスタンプ |
| boto3 + AWS S3 Object Lock | 7年 COMPLIANCE モード WORM ストレージ |
| gitleaks | CI でのシークレットスキャン |
| 1Password CLI | 認証情報管理 |
| GitHub API + Notion API + Telegram Bot API | インシデント管理・ナレッジベース・通知 |

