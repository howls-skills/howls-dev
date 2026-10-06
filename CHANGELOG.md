# Changelog

Format theo [Keep a Changelog](https://keepachangelog.com), version theo [Semantic Versioning](https://semver.org).

## [1.0.0] - 2026-10-06

### Added

- Skill `dev-learn`: dựng hoặc làm mới `.howl/dev/project.md`, bản đồ codebase dạng con trỏ `path:line` đã kiểm tra tồn tại, quét bằng tối đa 5 agent chỉ đọc theo phạm vi cố định; `--refresh` chỉ chạy lại phạm vi có file đổi.
- Skill `dev-architecture`: chọn bố cục module, phân tầng một chiều, quy ước API và mã lỗi, chuỗi kiểm tra sau triển khai; ghi ADR vào `.howl/dev/adr/NNNN-<slug>.md` cho mọi sai khác so với mặc định.
- Skill `dev-tdd`: vòng red → green → refactor không phụ thuộc stack, chế độ `deferred` (chạy test một lần cuối run) và `strict` (thấy đỏ từng task), quy tắc viết test tốt, kiểm tra đột biến.
- Skill `dev-debug`: chẩn đoán lỗi trước khi sửa — tái hiện, bằng chứng theo tầng, tối đa 3 giả thuyết xếp hạng, nguyên nhân gốc đã xác nhận + tên test hồi quy; ghi `.howl/dev/debug/<slug>.md`.
- Skill `dev-verify`: review theo checklist (cơ bản / `--deep`) ghi `.howl/dev/reviews/<slug>.md`, và một lần lint/typecheck/build/test cuối run lấy lệnh từ `.howl/config.yaml` hoặc tự phát hiện từ repo.
- Skill `dev-docs`: làm mới các mục README do skill sở hữu, thêm bullet vào `## [Unreleased]` của CHANGELOG, viết flow doc `.howl/dev/flows/<feature>.md` mà mọi khẳng định đều trỏ `path:line`.
- Cấu hình tuỳ chọn `.howl/config.yaml` (khoá `commands: {lint, typecheck, build, test}`).
