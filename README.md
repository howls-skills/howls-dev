# howls-dev

Plugin Claude Code gồm **5 skill vai Dev**, dùng chung cho mọi dự án và mọi tech stack: lập bản đồ codebase đã xác minh, làm task theo plan + TDD + unit test C1 ≥ 90%, sửa bug theo batch, review chéo, viết tài liệu từ bằng chứng. Không skill nào giả định ngôn ngữ hay framework: lệnh build/test/coverage và cấu trúc được phát hiện từ repo (`package.json`, `pyproject.toml`, `pom.xml`, `go.mod`, `Makefile`, `CLAUDE.md` / `AGENTS.md`) hoặc lấy từ `.howl/config.yaml`.

Cần skill thư viện `howls-lib` (script dùng chung: `resolve-cmds`, `c1-gate`, `git-stale`, `scaffold`, `changelog`, `batch_table`, `html-doc`, `wiki`) cài cạnh các skill dev; ngoài ra dùng độc lập được; cài cùng `howls-pm` thì `pm-orchestrate` giao task và chuyển batch bug/fix, cài cùng `howls-ba` thì SRS (`ba-srs`), design (`ba-design`) và `.howl/ba/DESIGN.md` (`ba-ui`, nguồn sự thật UI: token, component, màn hình) là đầu vào chỉ đọc — task UI chỉ dùng những gì `.howl/ba/DESIGN.md` có, thiếu thì báo PM chuyển `ba-ui`, `dev-review` chấm `block` khi UI lệch `DESIGN.md`, cài cùng `howls-tester` thì bug đến từ `tester-run`.

## Skill

| Skill | Gọi khi nói | Việc |
|---|---|---|
| `dev-codemap` | "learn the codebase", "map this project", "làm quen codebase", "refresh project map" | Dựng / làm mới `.howl/dev/project.md`: bản đồ con trỏ `path:line` (module, entry point, chuỗi endpoint → service → storage, màn hình, lưu ý khi chạy), mọi đường dẫn đều được kiểm tra tồn tại. |
| `dev-implement` | "làm task", "implement", "TDD", "viết test trước", "coverage" | Chế độ mặc định `vertical` (tracer-bullet: 1 test tại seam → chạy targeted test → code tối thiểu → lặp) → cổng C1 (branch coverage) ≥ 90% trên file đổi; miễn file `.howl/dev/plans/<task>.md` khi chạy dưới brief đầy đủ của `pm-orchestrate`/`pm-orca`. |
| `dev-bugfix` | "sửa batch bug", "lỗi", "không chạy", "regression", stack trace | Nhận batch `.howl/tester/batches/bug-NN.md`, tái hiện, xác nhận nguyên nhân gốc, test hồi quy trước, sửa, ghi batch fix `.howl/dev/fixes/fix-NN.md` (Status `fixed`, hoặc `wontdo` kèm lý do khi user/PM xác nhận không phải bug / không sửa); `diagnose` cho lỗi lẻ. |
| `dev-review` | "review", "kiểm tra trước khi merge", "chạy lint/test" | Review 2 trục song song (`--axis spec` ∥ `--axis standards` + Fowler smell baseline, ≤ 400 từ/trục, bảo mật, mức `block`/`nit`) và `check`: lint → typecheck → build → unit → C1 ≥ 90% → parity. |
| `dev-docs` | "viết tài liệu", "cập nhật tài liệu", "cập nhật wiki", "ghi changelog" | Wiki dự án nhiều trang mở từ `.howl/index.html` (`wiki init`, `wiki update`, `wiki page`), mục README do skill sở hữu, bullet `## [Unreleased]` trong CHANGELOG cho mọi thay đổi, flow doc trỏ `path:line`. `sync` làm tất cả một lượt. |

Luồng: `dev-codemap` → (sau Gate 1) Frontier DAG `dev-implement` (targeted test) → `merger` → review 2 trục song song trên nhánh tích hợp (`dev-review --axis spec|standards`) → 1 lần `dev-review check` (full suite + C1 ≥ 90%) → `devops-deploy` → tester chạy → `dev-bugfix` theo batch → `dev-docs sync` (trước Gate 2). `dev-codemap` đặt `disable-model-invocation: true` để giảm tải context. Dev không viết test case blackbox, không sửa SRS/design, không deploy.

Project override: có `.claude/skills/<skill>-x-*/SKILL.md` trong dự án thì skill đọc trước, luật trong đó thắng (quy tắc đặt tên: `pm-evolve` của howls-pm).

## Cài đặt

```bash
claude plugin marketplace add https://github.com/howls-skills/howls-skills-marketplace.git
claude plugin install howls-dev@howls-skills
```

Repo: https://github.com/howls-skills/howls-dev.git

## Cài bằng npx skills (claude, codex, agy)

Cài vào dự án (bản gốc ở `.agents/skills/`: codex và agy đọc trực tiếp, claude qua symlink `.claude/skills/`):

```bash
npx skills add https://github.com/howls-skills/howls-dev.git -a claude-code -a codex -a antigravity-cli -y
```

Cài global (bản gốc `~/.agents/skills`, symlink sang `~/.claude/skills`, `~/.codex/skills`): thêm `-g`.

```bash
npx skills add https://github.com/howls-skills/howls-dev.git -a claude-code -a codex -a antigravity-cli -y -g
```

agy global: agy không đọc `~/.gemini/antigravity-cli/skills`; tạo một lần (thư mục config dùng chung cho mọi account `howl agy`):

```bash
printf '{"entries":[{"path":"%s/.agents/skills"}]}\n' "$HOME" > ~/.gemini/config/skills.json
```

## Đầu ra trong dự án (commit được vào git)

```
.howl/dev/project.md            bản đồ codebase (dev-codemap)
.howl/dev/plans/<task>.md       plan task + bằng chứng TDD/coverage (dev-implement)
.howl/dev/fixes/fix-NN.md       batch fix trả lời bug-NN (dev-bugfix)
.howl/dev/debug/<slug>.md       chẩn đoán lỗi lẻ (dev-bugfix diagnose)
.howl/dev/reviews/<slug>.html   kết quả review + check, trang HTML (dev-review)
.howl/dev/flows/<feature>.html  flow doc, trang HTML có sơ đồ (dev-docs)
.howl/index.html                cổng vào wiki dự án, sinh bằng howls-lib/wiki.mjs build (dev-docs)
.howl/wiki/                     các trang wiki, manifest wiki.json, chỉ mục tìm kiếm (dev-docs)
README.md, CHANGELOG.md         giữ nguyên vị trí thường dùng (dev-docs)
```

## Wiki dự án

Mở `.howl/index.html` bằng trình duyệt là đọc được, không cần chạy server. Wiki có 8 phần: tổng quan, yêu cầu, kiến trúc và thiết kế, mã nguồn, vận hành, chất lượng, hướng dẫn, kế hoạch và lịch sử. SRS, design, ADR, flow, báo cáo và release notes giữ nguyên chỗ cũ, wiki chỉ gom chúng vào cây trang.

- **Tìm kiếm:** gõ `/` rồi nhập từ khoá, có dấu hay không dấu đều ra kết quả.
- **Xuất tài liệu:** nút "Xuất" tạo PDF hoặc DOCX, cho riêng trang đang mở hoặc kèm các trang con.
- **Không ghi mật khẩu:** trang môi trường chỉ ghi tên biến và nơi lưu giá trị. `wiki.mjs check` báo lỗi khi một giá trị trong `.env` xuất hiện trong tài liệu.
- **Cổng kiểm tra:** `wiki.mjs check` báo lỗi khi code đổi mà CHANGELOG không đổi, khi trang trích dẫn một file đã thay đổi, khi thiếu trang hoặc thiếu sơ đồ bắt buộc. `pm-orchestrate` chạy lệnh này trước Gate 2, `devops-release` chạy trước khi chốt version. Muốn chặn ngay lúc commit thì cài hook bằng `wiki.mjs hook --apply`.

Sơ đồ dùng Mermaid tải từ CDN, nên khi không có mạng trang sẽ hiện mã nguồn sơ đồ thay cho hình.

## Cấu hình dự án (tuỳ chọn): `.howl/config.yaml`

Một file dùng chung cho howls-team (pm, ba, dev, tester, devops); đây là nơi duy nhất mô tả schema.

```yaml
commands:                 # dev-implement, dev-review, devops-pipeline
  lint: npm run lint
  typecheck: npx tsc --noEmit
  build: npm run build
  test: npm test
  coverage: npx vitest run --coverage --coverage.reporter=json-summary
envs:                     # devops-deploy, devops-monitor (howls-devops)
  test:
    deploy: ./scripts/deploy.sh test     # lệnh deploy, chạy từ thư mục gốc repo
    url: https://test.example.com        # URL môi trường test
    health: /health                      # đường dẫn (nối vào url) hoặc URL tuyệt đối
  prod:
    deploy: ./scripts/deploy.sh prod     # chỉ chạy khi user xác nhận
    url: https://example.com
    health: /health
```

- `commands.*`: mỗi lệnh chạy ở thư mục gốc repo; thiếu khoá nào thì skill tự phát hiện từ repo (`package.json` scripts, `pyproject.toml`, `pom.xml`, `build.gradle`, `go.mod`, `Cargo.toml`, `Makefile`, `CLAUDE.md` / `AGENTS.md`). Không phát hiện được → bước đó báo `pending: no <step> command`, không tự bịa lệnh.
- `commands.coverage` phải sinh báo cáo đọc được số nhánh (bảng lệnh theo hệ sinh thái: `dev-implement` `references/coverage.md`). Repo chưa có công cụ đo nhánh thì dev đo ngoài cây (mục 1b của file đó), không sửa manifest hay lockfile được commit.
- `envs.<env>.health`: đường dẫn (`/health`, nối vào `url`) hoặc URL tuyệt đối (`https://…`, dùng nguyên); cả hai đều hợp lệ.
- `envs`: không ghi secret; secret chỉ qua biến môi trường. Thiếu `envs` thì devops hỏi hoặc PM ghi cách chạy local.
- Không có file → phát hiện toàn bộ; skill không tự tạo file này.

## Cấu trúc

```
.claude-plugin/plugin.json          version nguồn
skills/<skill>/SKILL.md             5 skill (+ references/, templates/, scripts/)
```

Script tất định nằm ở `skills/<skill>/scripts/` (`dev-review/scripts/check.sh`, `dev-bugfix/scripts/bug-rows.py` + `debug-clean.sh`, `dev-docs/scripts/readme-section.mjs`); mỗi script có `--help` và `--self-check`.
