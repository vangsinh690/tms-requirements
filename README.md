# TMS - Hệ thống Quản lý Đào tạo (ICTU)

## Thông tin dự án
- **Môn học:** Phân tích và Quản lý Yêu cầu (AMS331)
- **Thời gian:** 12 tháng
- **Team:** 12 người (3 BA, 5 Dev, 2 QA, 1 PO, 1 RE Lead)
- **Mô hình:** Hybrid (upfront planning + Agile/Scrum)

## Cấu trúc quản lý yêu cầu

### Phân cấp yêu cầu
- **NEED:** Epic issue với label `NEED-xx` + Milestone theo Phase
- **FEAT:** Epic issue với label `feature` + Task List liên kết UC con
- **UC:** Issue với label `use-case` (bắt buộc khai báo `FEAT ID:`)
- **SUPL:** Issue với label `non-functional` + phân loại `FURPS-*`

### Trạng thái yêu cầu
| Cột Projects | Ý nghĩa |
| :--- | :--- |
| Backlog | Chưa được ưu tiên cho sprint hiện tại |
| In Analysis | BA đang phân tích |
| Specified | Đã có acceptance criteria (Ready for Dev) |
| In Development | Developer đang code |
| In Review | QA đang test / PR đang review |
| Done | Đã hoàn thành, đã merge |

### Traceability
- Mỗi Epic `NEED` / `FEAT` chứa Task List (`- [ ] #x`) liên kết đến các issue con tương ứng.
- Mỗi UC issue khai báo rõ `FEAT ID: FEAT-xx (#x)` và được kiểm tra định kỳ qua GitHub Actions (`Check Traceability`).
- Mỗi PR (Pull Request) phải mention ít nhất 1 issue (`Closes #x` / `Fixes #x` / `Resolves #x`).

### Liên kết nhanh
- [Kanban Board — TMS Requirement Tracker](https://github.com/users/vangsinh690/projects/3)
- [Issue Templates](https://github.com/vangsinh690/tms-requirements/issues/new/choose)
- [Traceability Matrix](https://github.com/vangsinh690/tms-requirements/blob/main/docs/Traceability-Matrix.md)
- [Milestones](https://github.com/vangsinh690/tms-requirements/milestones)
