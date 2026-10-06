# howls-dev

Plugin Claude Code gồm **6 skill cho lập trình viên**, dùng chung cho mọi dự án và mọi tech stack: lập bản đồ codebase đã xác minh, chốt kiến trúc + ADR, TDD, chẩn đoán lỗi theo bằng chứng, review + kiểm tra cuối run, viết tài liệu từ bằng chứng. Không skill nào giả định ngôn ngữ hay framework: lệnh build/test và cấu trúc được phát hiện từ repo (`package.json`, `pyproject.toml`, `pom.xml`, `go.mod`, `Makefile`, `CLAUDE.md` / `AGENTS.md`) hoặc lấy từ `.howl/config.yaml`.

Dùng độc lập được; khi cài cùng `howls-pm` thì `pm-hub` gọi các skill này theo từng phase, cài cùng `howls-ba` thì đặc tả từ `ba-spec` là đầu vào.

## Skill

| Skill | Gọi khi nói | Việc |
|---|---|---|
| `dev-learn` | "learn the codebase", "map this project", "làm quen codebase", "refresh project map" | Dựng / làm mới `.howl/dev/project.md`: bản đồ con trỏ `path:line` (module, entry point, chuỗi endpoint → service → storage, màn hình, lưu ý khi chạy), mọi đường dẫn đều được kiểm tra tồn tại. |
| `dev-architecture` | "chốt kiến trúc", "module layout", "API conventions", "viết ADR" | Bố cục module, phân tầng một chiều, bảng API + mã lỗi, chuỗi kiểm tra sau triển khai; ADR cho mọi sai khác so với mặc định. |
| `dev-tdd` | "viết test trước", "TDD", "red green" | Red → green → refactor, quy tắc viết test tốt, chế độ `deferred` / `strict`. |
| `dev-debug` | "lỗi", "không chạy", "regression", "debug cái này", stack trace | Tái hiện, bằng chứng theo tầng, ≤ 3 giả thuyết, nguyên nhân gốc đã xác nhận + tên test hồi quy. |
| `dev-verify` | "review", "kiểm tra trước khi bàn giao", "chạy lint/test" | Review theo checklist (block / should / nit) và một lần lint → typecheck → build → test cuối run. |
| `dev-docs` | "cập nhật README", "thêm changelog", "viết flow của tính năng X" | Mục README do skill sở hữu, bullet `## [Unreleased]` trong CHANGELOG, flow doc trỏ `path:line`. |

Luồng thường dùng: `dev-learn` → `dev-architecture` → `dev-tdd` (mỗi task) → `dev-verify` → `dev-docs`; `dev-debug` chen vào khi có lỗi.

## Cài đặt

```bash
claude plugin marketplace add https://scm.howlpendragon.io.vn/howls-skills/howls-skills.git
claude plugin install howls-dev@howls-skills
```

Repo: https://scm.howlpendragon.io.vn/howls-skills/howls-dev.git

## Đầu ra trong dự án (commit được vào git)

```
.howl/dev/project.md            bản đồ codebase (dev-learn)
.howl/dev/adr/NNNN-<slug>.md    ADR (dev-architecture)
.howl/dev/debug/<slug>.md       chẩn đoán lỗi (dev-debug)
.howl/dev/reviews/<slug>.md     kết quả review + verify (dev-verify)
.howl/dev/flows/<feature>.md    flow doc (dev-docs)
README.md, CHANGELOG.md         giữ nguyên vị trí thường dùng (dev-docs)
```

## Cấu hình dự án (tuỳ chọn): `.howl/config.yaml`

Dùng chung cho cả `howls-pm`, `howls-ba`, `howls-dev`. Khoá duy nhất:

```yaml
commands:
  lint: npm run lint
  typecheck: npx tsc --noEmit
  build: npm run build
  test: npm test
```

- Mỗi lệnh chạy ở thư mục gốc repo; bỏ trống hoặc thiếu khoá nào thì skill tự phát hiện lệnh đó từ repo (`package.json` scripts, `pyproject.toml`, `pom.xml`, `build.gradle`, `go.mod`, `Cargo.toml`, `Makefile`, `CLAUDE.md` / `AGENTS.md`).
- Không phát hiện được lệnh nào → bước đó báo `pending: no <step> command`, không tự bịa lệnh.
- Không có file → phát hiện toàn bộ; skill không tự tạo file này.

## Cấu trúc

```
.claude-plugin/plugin.json          version nguồn
skills/<skill>/SKILL.md             6 skill (+ references/, templates/)
```
