# Hướng dẫn các bước thao tác tay trên giao diện GitHub Web (Bước 6, 7.1 & 8.3)

Tài liệu này tổng hợp ngắn gọn các thao tác **bắt buộc làm trên giao diện web của GitHub** sau khi bạn đã push code và chạy script tạo Milestones + Issues.

Repo: `https://github.com/vangsinh690/tms-requirements`

---

## 1. Bước 6 — Tạo GitHub Project Kanban `TMS Requirement Tracker`

1. Vào repo `https://github.com/vangsinh690/tms-requirements` → chọn tab **Projects** → nhấn mũi tên cạnh nút **Link a project** → chọn **New project** (hoặc vào `https://github.com/users/vangsinh690/projects` → **New project**).
2. Chọn template **Kanban** (hoặc **Board**).
3. Đặt tên Project: **`TMS Requirement Tracker`** → nhấn **Create project**.
4. **Cấu hình đủ 6 cột** (mặc định có 3 cột `Todo`, `In Progress`, `Done` → đổi tên và thêm cột mới bằng nút `+` bên phải hoặc trong menu **Settings → Status**):
   1. `Backlog` — Yêu cầu đã ghi nhận, chưa ưu tiên cho sprint hiện tại
   2. `In Analysis` — BA đang phân tích, viết Acceptance Criteria
   3. `Specified` — Đã đặc tả đầy đủ, sẵn sàng cho Dev (*Ready for Dev*)
   4. `In Development` — Developer đang code (có branch/PR)
   5. `In Review` — QA đang test, PR đang được review
   6. `Done` — Đã merge, deploy và verify
5. **Liên kết Project với repository:**
   - Vào lại repo `tms-requirements` → tab **Projects** → nhấn **Link a project** → chọn **`TMS Requirement Tracker`**.
6. **Thêm các Issues đã tạo vào Board:**
   - Trong trang Project, nhấn **+ Add item** ở cuối cột `Backlog`, gõ `#` → chọn repo `vangsinh690/tms-requirements` → thêm toàn bộ 9 issues (từ `#1` đến `#9`).
   - Kéo thả (drag-and-drop) một vài issue sang các cột phù hợp (ví dụ: `FEAT-04`, `UC-DK-01`, `SUPL-P-01` sang `Specified`; `NEED-01`, `FEAT-01`, `UC-DK-02` sang `In Analysis`; các issue còn lại ở `Backlog`) để Kanban Board trực quan khi chụp ảnh báo cáo.

---

## 2. Bước 7.1 — Bật Built-in Automation trong GitHub Projects

Trong trang Project **`TMS Requirement Tracker`**, nhấn biểu tượng **`...`** (góc trên bên phải) → chọn **Workflows**, sau đó bật và cấu hình 4 quy tắc sau:

1. **Auto-add to project**
   - Nhấn **Edit** → chọn repository `vangsinh690/tms-requirements`.
   - Tại ô filter nhập: `is:issue label:use-case`
   - *(Lưu ý: GitHub Projects v2 đặt mặc định Status là `Backlog` nếu `Backlog` là tùy chọn đầu tiên trong trường Status, hoặc bạn có thể kiểm tra trong mục **Item added to project** đặt `Set value → Status: Backlog`.)*
   - Nhấn **Save and turn on workflow**.
2. **Item closed**
   - Bật workflow → đảm bảo cấu hình: **When:** `Item closed` → **Set value:** `Status` = **`Done`**.
3. **Pull request merged**
   - Bật workflow → nhấn **Edit** → đổi **Set value:** `Status` = **`In Review`** (mặc định GitHub để `Done`, nhớ đổi sang `In Review` theo đúng giáo trình Mục 5.3.8).
4. **Item reopened**
   - Bật workflow → nhấn **Edit** → đổi **Set value:** `Status` = **`In Analysis`**.

---

## 3. Bước 8.3 — Dán Traceability Matrix vào GitHub Wiki

1. Vào repo → tab **Wiki** (nếu chưa thấy tab Wiki, vào **Settings → General → Features → tích chọn Wikis**).
2. Nhấn **Create the first page**.
3. Đặt **Title** là: `Traceability` (để URL thành `.../wiki/Traceability`, khớp với link trong `.github/ISSUE_TEMPLATE/config.yml`).
4. Mở file `docs/Traceability-Matrix.md`, copy toàn bộ bảng ma trận dán vào nội dung Wiki → nhấn **Save Page**.

---

## 4. Kiểm tra nhanh GitHub Actions (Bước 7.2 & Mục 5.3.10)

1. Vào tab **Actions** của repo `https://github.com/vangsinh690/tms-requirements`.
2. Chọn workflow **Check Traceability** ở thanh bên trái → nhấn **Run workflow** → **Run workflow** để chạy thử thủ công và xem báo cáo ở trang kết quả run.
3. Kiểm tra **Auto-label new issues**: thử mở 1 issue mới không có label `bug` (hệ thống tự gắn `needs-analysis`) và 1 issue dùng template `Bug Report` (có label `bug` → workflow bị bỏ qua, không gắn `needs-analysis`).
