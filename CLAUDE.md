# howls-dev

Plugin Claude Code độc lập (5 skill vai Dev trong `skills/`); marketplace `howls-skills` ở repo riêng: https://scm.howlpendragon.io.vn/howls-skills/howls-skills.git.

## Nguồn version

- `.claude-plugin/plugin.json` → `version`.
- Sau khi release: sync `version` của entry `howls-dev` trong `.claude-plugin/marketplace.json` của repo marketplace.

## Quy tắc bump version + changelog (bắt buộc)

- Mọi commit sửa nội dung ⇒ cùng commit đó nâng version + thêm mục `CHANGELOG.md`. Không bump khi chỉ sửa `CLAUDE.md`, `.gitignore`.
- Semver: patch = fix, docs, refactor không đổi hành vi; minor = thêm skill/reference/template/tính năng, đổi hành vi tương thích ngược; major = đổi tên skill, đường dẫn đầu ra dưới `.howl/`, khoá `.howl/config.yaml`, hành vi mặc định.
- Nhiều thay đổi một commit ⇒ lấy mức cao nhất, bump một lần.
- Mục changelog: `## [x.y.z] - YYYY-MM-DD` (ngày hôm nay, ISO), nhóm `### Added / Changed / Fixed / Removed`, mỗi dòng nói việc gì thay đổi cho người dùng.
- Không có smoke test (plugin chỉ có Markdown); trước khi commit tự rà link tương đối giữa các file còn đúng và grep tên skill cũ.
- Sau khi commit: `git tag v<version>`.
- Commit message theo Conventional Commits, tiếng Việt.

## Quy ước

- Nội dung SKILL.md, reference, template: tiếng Anh. README, CHANGELOG, CLAUDE.md: tiếng Việt.
- Không ghi tên dự án, URL, tên người, đường dẫn máy cụ thể vào skill; skill không gắn với stack nào — lệnh và cấu trúc luôn phát hiện từ repo hoặc `.howl/config.yaml`.
- Mỗi quy tắc nằm ở đúng một skill; skill khác chỉ dẫn tên skill đó. Skill của plugin khác (`pm-*`, `ba-*`, `tester-*`, `devops-*`) chỉ được nhắc theo tên, kèm phương án khi chưa cài.
- Tên skill `dev-<chức năng>`; mỗi skill có 1 dòng nạp override dự án `.claude/skills/<skill>-x-*` (quy tắc đặt tên: `pm-evolve` của howls-pm, `references/constitution.md`).
- Dev chỉ plan task, code, unit test, review chéo, fix bug, tài liệu dev; không viết test case blackbox, không sửa SRS/design, không deploy.
- Schema `.howl/config.yaml` chỉ mô tả trong README của plugin này.
- SKILL.md ≤ 200 dòng; chi tiết ở `references/`, mẫu ở `templates/`.
