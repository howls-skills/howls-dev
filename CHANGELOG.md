# Changelog

Format theo [Keep a Changelog](https://keepachangelog.com), version theo [Semantic Versioning](https://semver.org).

## [Unreleased]

## [9.0.0] - 2026-12-17

### Added

- `dev-docs wiki init | wiki update | wiki page <trang>`: viết wiki dự án nhiều trang, mở từ `.howl/index.html`. Bộ template gồm 26 trang chia 8 phần: tổng quan, yêu cầu, kiến trúc và thiết kế, mã nguồn, vận hành, chất lượng, hướng dẫn, kế hoạch và lịch sử. Mỗi trang quy định rõ nguồn bằng chứng, sơ đồ bắt buộc và điều không được viết.
- `dev-docs`: `references/wiki.md` mô tả cách viết từng trang, cách chia việc cho nhiều agent và cách gom câu hỏi để hỏi bạn một lần. Thiếu dữ liệu thì trang hiện "Chưa có thông tin", không đoán.

### Changed

- **BREAKING:** mọi thay đổi đều phải có một dòng changelog. Thay đổi người dùng không nhìn thấy (refactor, test, CI, build, tài liệu) ghi vào nhóm `Internal`; trước đây các thay đổi này được bỏ qua.
- **BREAKING:** `dev-docs` bỏ `disable-model-invocation`, nên skill tự chạy khi bạn nói "viết tài liệu", "cập nhật tài liệu", "cập nhật wiki" hoặc "ghi changelog".
- `dev-docs sync` cập nhật cả wiki và chỉ xong khi `wiki.mjs check` đạt; flow doc được đóng dấu nguồn bằng `wiki.mjs stamp`. Cần `howls-lib` 1.2.0 trở lên.
- `dev-review`: khi chạy ngoài `pm-orchestrate`, thiếu dòng changelog cho bất kỳ thay đổi nào là lỗi `block`. Trong một run của PM, bước tài liệu chạy sau review nên review không xét điểm này.

## [8.0.0] - 2026-12-15

### Added

- `dev-review`: mẫu `templates/review.template.html` cho trang kết quả review: bảng finding gắn nhãn `block`/`nit` theo từng trục, bảng kết quả check, đoạn kết luận bằng lời thường cho người không đọc code.

### Changed

- **BREAKING:** `dev-docs flow` ghi flow doc ra `.howl/dev/flows/<feature>.html` thay cho `.md`, tạo bằng `howls-lib/html-doc.mjs new` từ `templates/flow.template.html`: có đoạn tóm tắt dễ hiểu, sơ đồ `sequenceDiagram` đường đi của request và chỗ đặt ảnh chụp màn hình khi tính năng có UI; `verified_sha` nằm trong thẻ meta `howl:verified_sha`.
- **BREAKING:** `dev-review` ghi kết quả review + check ra `.howl/dev/reviews/<task|slug>.html` thay cho `.md`; khối `### Findings` / `### Check` trong chat giữ nguyên.
- `dev-docs changelog` và `sync` đọc `title`, `status`, `type` của SRS bằng `html-doc.mjs meta get` (SRS `.md` cũ vẫn đọc từ frontmatter); `sync` kiểm độ cũ của cả flow doc `.html` lẫn `.md` cũ, flow `.md` cũ khi dò lại sẽ được viết lại thành `.html`.
- `dev-implement`, `dev-bugfix`, `dev-review`: đọc SRS và design ở `.howl/ba/srs|design/<slug>.html`, vẫn nhận file `.md` của run cũ.

### Removed

- `dev-docs`: `templates/flow.template.md`, thay bằng `templates/flow.template.html`.

## [7.0.0] - 2026-12-14

### Added

- `dev-review`: `scripts/check.sh` chạy lint → typecheck → build → test → coverage bằng lệnh phân giải từ `howls-lib/resolve-cmds.mjs` (`--set` thay lệnh theo caveat, `--plan` chỉ xem), tính cổng C1 bằng `c1-gate.mjs`, grep parity, in sẵn khối `### Check`.
- `dev-bugfix`: `scripts/bug-rows.py` liệt kê dòng `open`/`reopened` của batch theo thứ tự `block` → `major` → `minor` kèm trạng thái fix gần nhất; `scripts/debug-clean.sh` chặn log `[DEBUG-…]` còn sót trước khi ghi fix batch.
- `dev-docs`: `scripts/readme-section.mjs` thay đúng một mục README do skill sở hữu (thiếu thì nối cuối), xem diff trước, ghi bằng `--apply`.

### Changed

- **BREAKING:** các skill dev cần skill thư viện `howls-lib` cài cạnh (`../howls-lib/scripts/`, hoặc biến `HOWLS_LIB`): `dev-codemap` / `dev-docs` kiểm độ cũ và đường dẫn bằng `git-stale.sh`, `dev-implement` tính C1 bằng `c1-gate.mjs`, `dev-docs` ghi CHANGELOG bằng `changelog.mjs`, `dev-bugfix` tạo fix batch bằng `scaffold.sh`.
- `dev-codemap`: danh sách churn do phiên chính chạy (`git-stale.sh churn`), không còn trong brief Explore số 5.

### Removed

- `dev-docs`: `templates/CHANGELOG.template.md` — thay bằng `changelog.mjs init`.

## [6.0.0] - 2026-12-04

### Added

- `dev-implement`: chế độ TDD **`vertical`** (tracer-bullet: viết 1 test tại seam → chạy đúng file/filter test đó → code tối thiểu cho xanh → lặp lại), tránh anti-pattern viết hàng loạt test rồi mới chạy (`horizontal slicing`).
- `dev-review`: hỗ trợ cờ `--axis spec|standards` để chạy 2 reviewer độc lập song song trên nhánh tích hợp (giới hạn ≤ 400 từ/trục) và bổ sung **Fowler code-smell baseline** (mức `nit`, chuẩn repo luôn thắng) ở mục D.

### Changed

- **BREAKING:** đổi chế độ TDD mặc định trong run của `dev-implement` từ `deferred` sang `vertical` (`deferred` giữ làm dự phòng khi runner không chạy tăng dần được); dời refactor không thiết yếu sang bước review.
- **BREAKING:** miễn bước tạo file `.howl/dev/plans/<task>.md` khi chạy dưới brief đầy đủ của `pm-orchestrate` / `pm-orca` (đã chốt `Files`, `Sources`, `Test seams`, `Verify`), vá xung đột với `pm-orca`; hỗ trợ đọc `context.md` và `## Technical notes & Test seams` nhúng trong SRS.
- **BREAKING:** đặt `disable-model-invocation: true` (+ `agents/openai.yaml`) cho `dev-codemap` và `dev-docs`; rút gọn `description` của `dev-implement`, `dev-review`, `dev-bugfix` xuống ≤ 240 ký tự.

## [5.0.2] - 2026-11-24

### Changed

- README: account agy gọi bằng `howl agy` thay cho `hag`.

## [5.0.1] - 2026-11-20

### Fixed

- `dev-bugfix` (`references/diagnose.md`): khi Orca đang chạy, tái hiện lỗi giao diện bằng trình duyệt nhúng của Orca ở tab mới của riêng mình (`orca tab create`, không dùng profile `default`, không đụng tab người khác) và truyền `--page` cho mọi lệnh; Playwright MCP rồi chrome-devtools MCP chỉ dùng khi Orca không chạy.

## [5.0.0] - 2026-11-19

Sửa theo benchmark ngày 18/11: `C1: statement-only` đã che việc backend chỉ đạt 87,9% nhánh.

### Changed

- **BREAKING:** repo chưa có công cụ đo nhánh thì `dev-implement` đo ngoài cây thay cho `pending: install <plugin>`: Maven chạy plugin JaCoCo bằng toạ độ (không sửa `pom.xml`); Jest / Vitest / Node chép manifest và lockfile ra ngoài, cài provider coverage đúng phiên bản runner vào worktree của task, đo, rồi chép hai tệp về. Bằng chứng ghi `C1: <n>% (out-of-tree <tool>)`. Chỉ khi không tải được công cụ (offline, registry từ chối) mới ghi `pending: <lỗi cài>`.
- `C1: statement-only` chỉ còn hợp lệ cho Go, Rust stable và driver PHP chỉ đo dòng. Ở hệ sinh thái có công cụ đo nhánh, `dev-review check` coi `statement-only` hoặc số ước lượng là `block` và tự đo ngoài cây.

## [4.0.0] - 2026-11-18

Đợt hấp thu điểm mạnh từ bộ skill của Matt Pocock (sau benchmark N4 + N6 trên ecommune) và cô đọng: mỗi luật một chủ.

### Added

- `dev-implement`: test đặt theo điểm đặt test (seam). Task plan có cột `Seam` và dòng `Verify`; có design thì seam lấy từ `## Test seams` (thiếu là `design gap:`), không có design thì dev nêu seam trong task plan để PM duyệt. Tại seam, phụ thuộc chạy được ở máy (CSDL, HTTP nội bộ, queue) chạy thật, chỉ mock thứ ngoài hệ thống; không chạy được thì ghi `pending` kèm lệnh.
- `dev-implement`: không chồng test: hành vi đã chứng minh ở seam thì không viết thêm test tầng dưới; unit test tầng dưới chỉ cho nhánh seam test không chạm tới.
- `dev-bugfix`: phải có một lệnh tái hiện (đỏ được, xác định, nhanh, agent tự chạy) trước khi sửa; giả thuyết viết dạng kiểm chứng được; log debug gắn `[DEBUG-<4 ký tự>]` và grep sạch trước khi viết fix batch; mọi giả thuyết bị bác thì thu nhỏ ca tái hiện; có `git bisect run` cho lỗi hồi quy.
- `dev-review`: kiểm tra mức code từng nằm ở mục SOLID của `pm-orchestrate` (nhánh `if status ==` thay cho bảng transition, collaborator tự dựng trong logic).

### Changed

- **BREAKING:** `dev-review` bỏ mức `should`: chỉ còn `block` (phải sửa trước merge) và `nit`. Mọi mục `should` cũ thành `block`.
- `dev-review`: review theo hai trục, báo riêng `Spec` (mỗi phát hiện trích dòng SRS / design, loại `missing | scope creep | wrong`) và `Standards`; có subagent thì hai reviewer chạy song song.
- Một chủ cho từng luật: cổng C1 (`coverage.md`), thứ tự tìm lệnh (`check.md` §1), chế độ và Iron Law (`tdd.md`), mock và CSDL thật (`writing-good-tests.md` §4), định dạng fix batch (`pm-orchestrate` `handoff.md`).
- Mô tả của 5 skill rút từ ~740–1.020 xuống ≤ 450 ký tự; bỏ các mục "When to use" và "Previous / next phase" lặp mô tả.

### Fixed

- Cổng C1: phạm vi rỗng thì ghi `C1: n/a (no source in scope)` và qua cổng; script có logic riêng trong `tests/` vẫn tính là mã nguồn.
- Assert stdout / file sinh ra không còn bị coi là dấu hiệu xấu khi output chính là hành vi.
- Task plan ghi rõ `<slug>-t<n>` là task `T-0<n>` trong plan của PM.
- `dev-docs`: repo không có mục unreleased thì trả bullet cho PM, không tự đặt version.

## [3.2.0] - 2026-11-13

### Added

- `dev-docs`: thay đổi phá vỡ tương thích ghi thành bullet bắt đầu bằng `**BREAKING:**` (`devops-release` dựa vào dấu này để chọn bump major).
- `dev-bugfix`: nêu thứ tự công cụ tự động hoá trình duyệt: CLI trình duyệt nhúng của Orca (`orca snapshot`, `orca console`, `orca network`), rồi Playwright MCP, rồi chrome-devtools MCP; không có thì báo rõ và dùng các lớp bằng chứng khác.
- `dev-implement`: định nghĩa `<task base>` là commit của `feat/<slug>` khi PM giao task brief.

### Changed

- Link cài đặt và link repo trỏ về GitHub (`github.com/howls-skills`, nguồn chuẩn); scm là bản dự phòng.
- README: ví dụ `envs.<env>.health` dùng đường dẫn `/health`, ghi chú URL tuyệt đối cũng được chấp nhận (khớp howls-devops).
- `dev-codemap`: thống nhất một cách viết lệnh `learn [<dir>] [--refresh]` ở SKILL.md, `argument-hint` và `references/project-map.md`.
- `dev-implement`: rút gọn `description` xuống ≤ 1024 ký tự, giữ nguyên câu kích hoạt và phần `Not for`.

### Fixed

- `dev-docs`: template `CHANGELOG.template.md` bỏ bullet mẫu dưới `## [Unreleased]`, file chưa sửa đọc như rỗng.

## [3.1.0] - 2026-10-14

### Changed

- `dev-bugfix`: batch fix `fix-NN.md` có Status `fixed | wontdo`; bug không phải bug / không sửa (theo thiết kế, trùng, hành vi đúng), đã được user hoặc PM xác nhận, ghi một row `wontdo` với lý do ở cột Root cause (Fix files, Regression test = `-`) thay vì bỏ khỏi bảng. Bug dev không sửa được vẫn nằm ở `## Not fixed` chuyển PM.

## [3.0.2] - 2026-10-12

### Changed

- README: thêm hướng dẫn cài bằng `npx skills` cho claude, codex, agy (project và global, kèm cấu hình agy global).

## [3.0.1] - 2026-10-09

### Fixed

- `dev-implement`: khôi phục số rule 1–13 như 2.1.0 (rule đọc `DESIGN.md` thêm từ 2.2.0 chuyển xuống cuối thành rule 14), để override dự án trích `dev-implement rule 9/10` (DB thật, C1) lại đúng; theo luật "số rule chỉ nối thêm" của hiến pháp skill.

## [3.0.0] - 2026-10-09

### Changed

- **BREAKING:** `dev-implement` và `dev-review` đọc design UI ở `.howl/ba/DESIGN.md` (theo howls-ba 3.0.0); `DESIGN.md` cũ ở gốc repo vẫn đọc được nhưng được báo để `ba-ui` chuyển vào `.howl/ba/`.

## [2.2.0] - 2026-10-09

### Changed

- `dev-implement`: task đụng UI đọc `DESIGN.md` gốc repo trước, chỉ dùng token/component/màn hình có trong đó; thiếu thì không tự chế mà báo `design gap` cho PM chuyển `ba-ui` (howls-ba); không bao giờ sửa `DESIGN.md`. Chưa có `DESIGN.md` → ghi chú và hỏi PM chạy `ba-ui` `design init`, task không phải UI vẫn làm tiếp.
- `dev-review` A: UI lệch `DESIGN.md` (màu/spacing/chữ cứng ngoài token, component ngoài contract, màn hình không có trong danh sách) bị chấm `should`; repo không có `DESIGN.md` thì bỏ qua. Mục token cứng ở E gộp vào đây.
- `dev-codemap`: mục Docs & history đọc thêm `DESIGN.md`.

## [2.1.0] - 2026-10-07

### Added

- `dev-bugfix`: thêm bước Sweep sau khi sửa. Chạy lệnh Sweep của case khớp (`pm-case-study`), không có thì grep mẫu lỗi. Chỗ dính cùng cơ chế được sửa luôn trong batch, hoặc ghi `sweep: <path>` dưới `## Not fixed`. `fix-NN.md` có dòng `SWEEP:`.
- `dev-review` security §1: biến scope `null`/rỗng làm mất bộ lọc (`if (scope) where.x = scope`, không có `else`) bị chấm `block`, scope phải fail-closed.
- `dev-review` D: màn hình gắn dữ liệu cứng/rỗng (`data={[]}`) hoặc form không có submit handler bị chấm `block`.
- `dev-review` G: bảng/cột mới không code nào đọc ghi (zombie schema), hoặc field form/DTO bị rơi khi `create`/`update`, bị chấm `should`.

## [2.0.0] - 2026-10-07

### Changed

- Đổi tên skill theo vai (`<vai>-<chức năng>`):

  | Cũ | Mới |
  |---|---|
  | `dev-learn` | `dev-codemap` |
  | `dev-tdd` | `dev-implement` |
  | `dev-debug` | `dev-bugfix` |
  | `dev-verify` | `dev-review` |
  | `dev-architecture` | `ba-design` (chuyển sang howls-ba) |

- `dev-implement`: thêm lệnh `plan <task>` ghi plan task `.howl/dev/plans/<task>.md` (PM duyệt trước khi code), lệnh `coverage` với gate C1 (branch coverage) ≥ 90% trên file đổi, bảng lệnh coverage theo hệ sinh thái (`references/coverage.md`; công cụ chỉ có statement coverage thì ghi rõ); chế độ `deferred` chạy test một lần ở cuối task thay vì cuối run; bằng chứng ghi vào plan task.
- `dev-bugfix`: nhận batch bug `.howl/tester/batches/bug-NN.md`, tái hiện + xác nhận nguyên nhân gốc, viết test hồi quy trước rồi sửa, ghi batch fix `.howl/dev/fixes/fix-NN.md` (`Testcase_ID | Root cause | Fix (files) | Regression unit test | Status`) để tester `retest`; `diagnose` / `reproduce` giữ cho lỗi lẻ.
- `dev-review`: review chéo do dev khác chạy; lệnh `test` đổi thành `check` (lint → typecheck → build → unit → C1 ≥ 90% → parity); thêm kiểm tra khớp design; bỏ `--runtime`, kiểm acceptance, bằng chứng integration/migration/deploy (thuộc tester và devops).
- SRS đọc từ `.howl/ba/srs/<slug>.md`, ADR ở `.howl/ba/adr/` (do BA sở hữu); dev chỉ đọc, thấy thiếu thì báo PM.
- Mỗi skill đọc trước override dự án `.claude/skills/<skill>-x-*/SKILL.md` nếu có; luật trong override thắng.
- `.howl/config.yaml`: thêm `commands.coverage` và `envs` (`test` / `prod`: `deploy`, `url`, `health`) dùng cho howls-devops; schema mô tả một chỗ trong README.

### Removed

- Skill `dev-architecture` (chuyển thành `ba-design` của howls-ba; ADR chuyển từ `.howl/dev/adr/` sang `.howl/ba/adr/`).

## [1.0.0] - 2026-10-06

### Added

- Skill `dev-learn`: dựng hoặc làm mới `.howl/dev/project.md`, bản đồ codebase dạng con trỏ `path:line` đã kiểm tra tồn tại, quét bằng tối đa 5 agent chỉ đọc theo phạm vi cố định; `--refresh` chỉ chạy lại phạm vi có file đổi.
- Skill `dev-architecture`: chọn bố cục module, phân tầng một chiều, quy ước API và mã lỗi, chuỗi kiểm tra sau triển khai; ghi ADR vào `.howl/dev/adr/NNNN-<slug>.md` cho mọi sai khác so với mặc định.
- Skill `dev-tdd`: vòng red → green → refactor không phụ thuộc stack, chế độ `deferred` (chạy test một lần cuối run) và `strict` (thấy đỏ từng task), quy tắc viết test tốt, kiểm tra đột biến.
- Skill `dev-debug`: chẩn đoán lỗi trước khi sửa — tái hiện, bằng chứng theo tầng, tối đa 3 giả thuyết xếp hạng, nguyên nhân gốc đã xác nhận + tên test hồi quy; ghi `.howl/dev/debug/<slug>.md`.
- Skill `dev-verify`: review theo checklist (cơ bản / `--deep`) ghi `.howl/dev/reviews/<slug>.md`, và một lần lint/typecheck/build/test cuối run lấy lệnh từ `.howl/config.yaml` hoặc tự phát hiện từ repo.
- Skill `dev-docs`: làm mới các mục README do skill sở hữu, thêm bullet vào `## [Unreleased]` của CHANGELOG, viết flow doc `.howl/dev/flows/<feature>.md` mà mọi khẳng định đều trỏ `path:line`.
- Cấu hình tuỳ chọn `.howl/config.yaml` (khoá `commands: {lint, typecheck, build, test}`).
