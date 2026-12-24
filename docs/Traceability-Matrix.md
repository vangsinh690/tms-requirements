# Traceability Matrix --- TMS

> **Hướng dẫn dùng cho GitHub Wiki:** Bạn có thể copy toàn bộ nội dung file này và dán vào trang Wiki tên `Traceability` tại địa chỉ:
> `https://github.com/vangsinh690/tms-requirements/wiki/Traceability`
> (khớp với đường dẫn đã cấu hình sẵn trong `.github/ISSUE_TEMPLATE/config.yml`).
>
> *Lưu ý:* Số `#1`–`#9` bên dưới tương ứng với thứ tự issue được tạo tự động khi chạy `scripts/setup_step4_5.sh` (hoặc `scripts/setup_step4_5.ps1`) trên repo chưa có issue nào. Nếu số `#` thực tế khác, hãy cập nhật lại cột `REQ ID` theo bảng in ra sau khi chạy script.

## Ma trận truy vết tổng quan (NEED -> FEAT -> UC -> SUPL)

| REQ ID | NEED | FEAT | UC | SUPL | Status | Sprint |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| [#1](https://github.com/vangsinh690/tms-requirements/issues/1) | NEED-01 | --- | --- | --- | In Analysis | Phase 1 (Sprint 0) |
| [#2](https://github.com/vangsinh690/tms-requirements/issues/2) | NEED-02 | --- | --- | --- | Backlog | Phase 2 (Sprint 5) |
| [#3](https://github.com/vangsinh690/tms-requirements/issues/3) | NEED-01 | FEAT-01 | --- | --- | In Analysis | Phase 1 (Sprint 1) |
| [#4](https://github.com/vangsinh690/tms-requirements/issues/4) | NEED-01 | FEAT-02 | --- | --- | Backlog | Phase 1 (Sprint 2) |
| [#5](https://github.com/vangsinh690/tms-requirements/issues/5) | NEED-01 | FEAT-04 | --- | --- | Specified | Phase 1 (Sprint 1) |
| [#6](https://github.com/vangsinh690/tms-requirements/issues/6) | NEED-01 | FEAT-01 | UC-DK-01 | --- | Specified | Phase 1 (Sprint 1) |
| [#7](https://github.com/vangsinh690/tms-requirements/issues/7) | NEED-01 | FEAT-01 | UC-DK-02 | --- | In Analysis | Phase 1 (Sprint 2) |
| [#8](https://github.com/vangsinh690/tms-requirements/issues/8) | NEED-01 | FEAT-01 | UC-DK-03 | --- | Backlog | Phase 1 (Sprint 2) |
| [#9](https://github.com/vangsinh690/tms-requirements/issues/9) | NEED-01 | FEAT-01, FEAT-02 | UC-DK-01 | SUPL-P-01 | Specified | Phase 1 (Sprint 1) |

## Quy ước trạng thái (Status)

| Trạng thái | Ý nghĩa |
| :--- | :--- |
| `Backlog` | Yêu cầu đã ghi nhận, chưa đưa vào sprint hiện tại |
| `In Analysis` | BA đang phân tích, làm rõ nghiệp vụ |
| `Specified` | Đã hoàn thiện đặc tả và Acceptance Criteria (Ready for Dev) |
| `In Development` | Developer đang triển khai (có branch / PR liên kết) |
| `In Review` | QA đang kiểm thử / PR đang review |
| `Done` | Đã merge, deploy và nghiệm thu |

## Quy tắc duy trì Traceability

1. **NEED -> FEAT:** Mỗi Epic `NEED` chứa Task List liên kết tới các `FEAT` con; mỗi `FEAT` khai báo `NEED ID` tương ứng.
2. **FEAT -> UC:** Mỗi Epic `FEAT` chứa Task List (`- [ ] #<issue> ...`) trỏ tới các `UC` con; mỗi `UC` bắt buộc có dòng `- FEAT ID: FEAT-xx (#<issue>)` trong mô tả.
3. **SUPL -> FEAT / UC:** Mỗi `SUPL` liệt kê rõ các `FEAT` / `UC` chịu tác động và gắn label `non-functional` + nhóm `FURPS-*`.
4. **Kiểm tra tự động:** Workflow `.github/workflows/check-traceability.yml` chạy định kỳ 9h sáng UTC thứ Hai hàng tuần (hoặc chạy tay qua `workflow_dispatch`) để cảnh báo mọi issue `use-case` thiếu `FEAT ID:`.
