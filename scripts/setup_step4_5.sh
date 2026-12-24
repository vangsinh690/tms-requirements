#!/usr/bin/env bash
# ==============================================================================
# Tự động hóa Bước 4, Bước 5 và Bước 8 (Mục 5.3 - Quản lý yêu cầu với GitHub)
# Dự án: TMS - Hệ thống Quản lý Đào tạo (ICTU, môn AMS331)
# Repo:  vangsinh690/tms-requirements
#
# Cách chạy:
#   - Trên Linux/macOS/Git Bash/WSL:
#       bash scripts/setup_step4_5.sh
#   - Trên Windows PowerShell (nếu không dùng Git Bash):
#       powershell -ExecutionPolicy Bypass -File .\scripts\setup_step4_5.ps1
# ==============================================================================

set -euo pipefail

REPO="${1:-vangsinh690/tms-requirements}"

echo "============================================================"
echo "  TMS Requirements Setup (Bước 5 -> Bước 4 -> Bước 8)"
echo "  Repository: ${REPO}"
echo "============================================================"

# 0. Kiểm tra GitHub CLI (gh) và trạng thái đăng nhập
if ! command -v gh >/dev/null 2>&1; then
  echo "[LỖI] Chưa cài đặt GitHub CLI (gh)."
  echo "  Windows: winget install --id GitHub.cli"
  echo "  macOS:   brew install gh"
  echo "  Sau đó chạy: gh auth login"
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "[LỖI] Bạn chưa đăng nhập GitHub CLI."
  echo "Hãy chạy lệnh sau trước khi chạy lại script:"
  echo "  gh auth login"
  exit 1
fi

# ------------------------------------------------------------------------------
# Helper: Tạo Milestone nếu chưa tồn tại (không dùng dấu / đầu để tránh lỗi MSYS)
# ------------------------------------------------------------------------------
ensure_milestone() {
  local title="$1"
  local description="$2"

  local existing
  existing=$(gh api "repos/${REPO}/milestones?state=all" --jq ".[] | select(.title == \"${title}\") | .number" || true)

  if [ -n "$existing" ]; then
    echo "  [Đã tồn tại] Milestone '${title}' (#${existing})"
  else
    gh api "repos/${REPO}/milestones" \
      -X POST \
      -f title="${title}" \
      -f description="${description}" \
      -f state="open" >/dev/null
    echo "  [Đã tạo]     Milestone '${title}'"
  fi
}

# ------------------------------------------------------------------------------
# Helper: Tạo Issue và trả về số issue (#)
# ------------------------------------------------------------------------------
create_issue() {
  local title="$1"
  local labels="$2"
  local milestone="$3"
  local body="$4"

  local url
  url=$(printf '%s' "$body" | gh issue create \
    --repo "$REPO" \
    --title "$title" \
    --label "$labels" \
    --milestone "$milestone" \
    --body-file -)

  local num
  num=$(echo "$url" | grep -oE '[0-9]+$')
  echo "  [Đã tạo] #${num} - ${title} (${url})" >&2
  echo "$num"
}

# ==============================================================================
# BƯỚC 5: Tạo 3 Milestones (Baseline theo Phase)
# ==============================================================================
echo ""
echo ">>> BƯỚC 5: Tạo 3 Milestones..."

ensure_milestone \
  "Phase 1 - MVP" \
  "Tháng 1-4: NEED-01 + FEAT-01, FEAT-02, FEAT-04. UC cốt lõi: Đăng ký môn, Xếp TKB, Đăng nhập."

ensure_milestone \
  "Phase 2 - Enhanced" \
  "Tháng 5-8: NEED-02 + FEAT-03. UC mở rộng: Tra cứu CTĐT, Xem lịch sử, Dashboard."

ensure_milestone \
  "Phase 3 - Advanced" \
  "Tháng 9-12: NEED-03 + FEAT-05. UC nâng cao: Cảnh báo học vụ, Báo cáo phân tích, AI suggestions."

# ==============================================================================
# BƯỚC 4: Tạo 9 Issues mẫu chuẩn theo giáo trình (2 NEED, 3 FEAT, 3 UC, 1 SUPL)
# ==============================================================================
echo ""
echo ">>> BƯỚC 4: Tạo 9 Issues mẫu (2 NEED, 3 FEAT, 3 UC, 1 SUPL)..."

# --- 4.1. Hai NEED/Epic ---
NEED01_BODY=$(cat <<'EOF'
## Mô tả NEED (Business Need)
- **NEED ID:** NEED-01
- **Mục tiêu nghiệp vụ:** Tự động hóa quy trình đăng ký môn học trực tuyến, giảm thời gian xử lý từ 5 ngày xuống dưới 1 ngày và giảm tỉ lệ sai sót từ 3% xuống dưới 0.1%.

## Stakeholder được hưởng lợi
- Sinh viên (primary)
- Phòng Đào tạo (primary)
- Cố vấn học tập (secondary)

## Các FEAT liên quan (Task List)
- *(Đang cập nhật tự động ở Bước 8...)*

## Tiêu chí thành công (Success Metrics)
- [ ] 100% sinh viên đăng ký môn học trực tuyến thay cho phiếu giấy
- [ ] Thời gian hoàn tất đăng ký cho toàn trường <= 1 ngày
- [ ] Hệ thống chịu tải ổn định 5.000 người dùng đồng thời (CCU)
EOF
)
NEED01_NUM=$(create_issue \
  "[NEED-01] Tự động hóa đăng ký môn học" \
  "feature,NEED-01,P0-Critical,needs-analysis" \
  "Phase 1 - MVP" \
  "$NEED01_BODY")

NEED02_BODY=$(cat <<'EOF'
## Mô tả NEED (Business Need)
- **NEED ID:** NEED-02
- **Mục tiêu nghiệp vụ:** Minh bạch hóa thông tin đào tạo giúp sinh viên, giảng viên và phòng đào tạo tra cứu chương trình đào tạo (CTĐT), tiến độ tín chỉ, lịch học và kết quả học tập theo thời gian thực.

## Stakeholder được hưởng lợi
- Sinh viên (primary)
- Giảng viên & Cố vấn học tập (secondary)
- Phòng Đào tạo & Ban Giám hiệu (secondary)

## Các FEAT dự kiến (Phase 2)
- FEAT-03: Tra cứu CTĐT, tiến độ tích lũy tín chỉ và Dashboard học tập

## Tiêu chí thành công (Success Metrics)
- [ ] Giảm >= 70% yêu cầu hỏi đáp thủ công về tín chỉ/CTĐT tại Phòng Đào tạo
- [ ] Sinh viên tra cứu được tiến độ học tập và lịch sử đăng ký mọi lúc trên web/mobile
EOF
)
NEED02_NUM=$(create_issue \
  "[NEED-02] Minh bạch thông tin đào tạo" \
  "feature,NEED-02,P1-High,needs-analysis" \
  "Phase 2 - Enhanced" \
  "$NEED02_BODY")

# --- 4.2. Ba FEAT ---
FEAT01_BODY=$(cat <<EOF
## NEED liên quan
- NEED ID: NEED-01 (#${NEED01_NUM})
- Mô tả NEED: Tự động hóa đăng ký môn học, giảm thời gian từ 5 ngày xuống < 1 ngày.

## Mô tả FEAT
Cho phép sinh viên chọn môn từ danh sách lớp học phần được mở trong học kỳ. Hệ thống tự động kiểm tra điều kiện tiên quyết, sĩ số còn trống và lịch trùng trước khi xác nhận đăng ký.

## Stakeholder được hưởng lợi
- Sinh viên (primary)
- Phòng Đào tạo (secondary)

## Các UC liên quan (Task List)
- *(Đang cập nhật tự động ở Bước 8...)*

## Tiêu chí chấp nhận (Acceptance Criteria)
- [ ] Sinh viên đăng ký, hủy đăng ký và xem lịch sử đăng ký trực tuyến
- [ ] Tự động kiểm tra điều kiện tiên quyết, sĩ số và trùng lịch học
- [ ] Gửi email xác nhận sau khi đăng ký thành công

## Phân loại Kano
Performance --- càng mượt, càng nhanh, sinh viên càng hài lòng.

## Phụ thuộc (Dependencies)
- Phụ thuộc vào FEAT-04: Quản lý danh mục môn học (cần có danh sách môn mở trước)
- Phụ thuộc vào FEAT-00: Đăng nhập & Xác thực (cần xác thực tài khoản sinh viên trước)
EOF
)
FEAT01_NUM=$(create_issue \
  "[FEAT] FEAT-01: Đăng ký môn học trực tuyến" \
  "feature,NEED-01,P0-Critical,needs-analysis" \
  "Phase 1 - MVP" \
  "$FEAT01_BODY")

FEAT02_BODY=$(cat <<EOF
## NEED liên quan
- NEED ID: NEED-01 (#${NEED01_NUM})
- Mô tả NEED: Tự động hóa đăng ký môn học và tối ưu vận hành đào tạo.

## Mô tả FEAT
Hệ thống tự động xếp thời khóa biểu (TKB) dựa trên danh sách lớp học phần mở, phòng học khả dụng và lịch giảng dạy của giảng viên, đảm bảo không xảy ra xung đột phòng học hoặc trùng giờ dạy.

## Stakeholder được hưởng lợi
- Phòng Đào tạo (primary)
- Giảng viên (secondary)
- Sinh viên (secondary)

## Tiêu chí chấp nhận (Acceptance Criteria)
- [ ] Tự động phát hiện và ngăn chặn trùng phòng học, trùng giảng viên
- [ ] Hỗ trợ xuất TKB cho từng lớp học phần, giảng viên và sinh viên
- [ ] Thời gian sinh TKB cho toàn học kỳ dưới 5 phút

## Phân loại Kano
Performance --- giảm mạnh công sức xếp lịch thủ công cho Phòng Đào tạo.

## Phụ thuộc (Dependencies)
- Phụ thuộc vào FEAT-04: Quản lý danh mục môn học
EOF
)
FEAT02_NUM=$(create_issue \
  "[FEAT] FEAT-02: Xếp thời khóa biểu tự động" \
  "feature,NEED-01,P1-High,needs-analysis" \
  "Phase 1 - MVP" \
  "$FEAT02_BODY")

FEAT04_BODY=$(cat <<EOF
## NEED liên quan
- NEED ID: NEED-01 (#${NEED01_NUM})
- Mô tả NEED: Chuẩn hóa dữ liệu môn học làm nền tảng cho đăng ký môn và xếp thời khóa biểu.

## Mô tả FEAT
Cho phép cán bộ Phòng Đào tạo tạo, cập nhật, lưu trữ danh mục môn học, số tín chỉ, môn học tiên quyết và danh sách lớp học phần mở theo từng học kỳ.

## Stakeholder được hưởng lợi
- Phòng Đào tạo (primary)
- Sinh viên & Giảng viên (secondary - sử dụng dữ liệu đầu ra)

## Tiêu chí chấp nhận (Acceptance Criteria)
- [ ] Hỗ trợ CRUD đầy đủ thông tin môn học (mã môn, tên môn, số tín chỉ, môn tiên quyết)
- [ ] Cho phép mở/đóng lớp học phần theo học kỳ kèm giới hạn sĩ số
- [ ] Không cho phép xóa môn học đang có sinh viên đăng ký

## Phân loại Kano
Basic --- tính năng nền tảng bắt buộc phải có trước khi triển khai đăng ký môn học.

## Phụ thuộc (Dependencies)
- Không phụ thuộc vào FEAT nghiệp vụ khác (chỉ yêu cầu phân quyền cán bộ Phòng Đào tạo).
EOF
)
FEAT04_NUM=$(create_issue \
  "[FEAT] FEAT-04: Quản lý danh mục môn học" \
  "feature,NEED-01,P0-Critical,ready-for-dev" \
  "Phase 1 - MVP" \
  "$FEAT04_BODY")

# --- 4.3. Ba UC con thuộc FEAT-01 ---
UC1_BODY=$(cat <<EOF
## User Story
**Là một** sinh viên,
**tôi muốn** chọn môn học từ danh sách môn được mở và đăng ký,
**để** tôi có thể hoàn thành việc đăng ký môn học cho học kỳ mà không cần đến Phòng Đào tạo.

## FEAT liên quan
- FEAT ID: FEAT-01 (#${FEAT01_NUM} - Đăng ký môn học trực tuyến)

## Acceptance Criteria
- [ ] Sinh viên đã đăng nhập có thể xem danh sách môn được mở
- [ ] Hệ thống tự động kiểm tra điều kiện tiên quyết
- [ ] Hệ thống kiểm tra sĩ số còn trống
- [ ] Hệ thống kiểm tra trùng lịch học
- [ ] Sau khi đăng ký thành công, email xác nhận được gửi trong vòng 5 phút

## Main Flow (Happy Path)
1. Sinh viên chọn chức năng "Đăng ký môn học"
2. Hệ thống hiển thị danh sách lớp học phần được mở trong học kỳ
3. Sinh viên chọn lớp học phần và nhấn "Đăng ký"
4. Hệ thống kiểm tra tất cả điều kiện (tiên quyết, sĩ số, trùng lịch, giới hạn tín chỉ)
5. Hệ thống xác nhận đăng ký thành công, cập nhật sĩ số và gửi email xác nhận

## Exception Flows
1. **Không đủ điều kiện tiên quyết:** Hiển thị thông báo cụ thể môn tiên quyết còn thiếu
2. **Trùng lịch học:** Báo khung giờ trùng và đề xuất lớp học phần khác (nếu có)
3. **Hết chỗ (full sĩ số):** Thông báo lớp đã đầy và đề xuất đưa vào danh sách chờ

## Pre-conditions
- Sinh viên đã đăng nhập hệ thống và đang trong thời gian mở cổng đăng ký môn học

## Post-conditions
- Bản ghi đăng ký môn học được lưu vào CSDL và sĩ số còn trống giảm đi 1

## Special Requirements (FURPS+)
- SUPL-P-01: Thời gian phản hồi <= 2 giây với 5.000 CCU
EOF
)
UC1_NUM=$(create_issue \
  "[UC] UC-DK-01: Đăng ký môn học" \
  "use-case,NEED-01,P0-Critical,ready-for-dev" \
  "Phase 1 - MVP" \
  "$UC1_BODY")

UC2_BODY=$(cat <<EOF
## User Story
**Là một** sinh viên,
**tôi muốn** hủy lớp học phần đã đăng ký trong thời gian cho phép điều chỉnh,
**để** tôi có thể sắp xếp lại kế hoạch học tập phù hợp với lịch cá nhân.

## FEAT liên quan
- FEAT ID: FEAT-01 (#${FEAT01_NUM} - Đăng ký môn học trực tuyến)

## Acceptance Criteria
- [ ] Sinh viên chỉ được hủy môn trong thời gian cho phép rút/điều chỉnh học phần
- [ ] Hệ thống yêu cầu hộp thoại xác nhận trước khi thực hiện hủy
- [ ] Sau khi hủy thành công, sĩ số còn trống của lớp học phần tăng thêm 1 ngay lập tức
- [ ] Hệ thống gửi thông báo/email xác nhận hủy đăng ký thành công

## Main Flow (Happy Path)
1. Sinh viên mở danh sách các môn học đã đăng ký trong học kỳ hiện tại
2. Sinh viên nhấn nút "Hủy đăng ký" ở lớp học phần muốn rút
3. Hệ thống hiển thị hộp thoại xác nhận và cảnh báo tác động tín chỉ
4. Sinh viên xác nhận hủy
5. Hệ thống cập nhật trạng thái hủy, hoàn lại 1 chỗ trống và lưu lịch sử thao tác

## Exception Flows
1. **Quá thời hạn hủy môn:** Vô hiệu hóa nút hủy và thông báo đã hết hạn điều chỉnh
2. **Tổng tín chỉ sau khi hủy thấp hơn mức tối thiểu quy định:** Hiển thị cảnh báo yêu cầu xác nhận hoặc liên hệ cố vấn học tập

## Pre-conditions
- Sinh viên đã đăng nhập và đã đăng ký thành công ít nhất 1 lớp học phần trong học kỳ

## Post-conditions
- Lớp học phần bị gỡ khỏi thời khóa biểu học kỳ hiện tại của sinh viên và lịch sử hủy được ghi log

## Special Requirements (FURPS+)
- Đảm bảo tính nhất quán dữ liệu (ACID transaction) khi hoàn trả chỗ trống đồng thời cho người dùng khác
EOF
)
UC2_NUM=$(create_issue \
  "[UC] UC-DK-02: Hủy đăng ký môn học" \
  "use-case,NEED-01,P1-High,needs-analysis" \
  "Phase 1 - MVP" \
  "$UC2_BODY")

UC3_BODY=$(cat <<EOF
## User Story
**Là một** sinh viên,
**tôi muốn** xem lại lịch sử đăng ký và hủy môn học theo từng học kỳ,
**để** tôi có thể đối chiếu thời điểm thao tác, trạng thái môn học và giải quyết khiếu nại khi cần.

## FEAT liên quan
- FEAT ID: FEAT-01 (#${FEAT01_NUM} - Đăng ký môn học trực tuyến)

## Acceptance Criteria
- [ ] Hiển thị danh sách đầy đủ các thao tác đăng ký/hủy theo thứ tự thời gian mới nhất
- [ ] Hỗ trợ lọc lịch sử theo học kỳ và trạng thái (Thành công / Đã hủy)
- [ ] Mỗi bản ghi hiển thị rõ: mã lớp học phần, tên môn, số tín chỉ, hành động, thời gian thực hiện
- [ ] Cho phép xuất bảng xác nhận đăng ký học phần dạng PDF

## Main Flow (Happy Path)
1. Sinh viên chọn mục "Lịch sử đăng ký môn học"
2. Hệ thống tải danh sách lịch sử đăng ký của sinh viên theo học kỳ hiện tại
3. Sinh viên chọn bộ lọc học kỳ (nếu muốn xem các kỳ trước)
4. Hệ thống hiển thị chi tiết từng lần đăng ký/hủy môn

## Exception Flows
1. **Chưa có dữ liệu đăng ký trong học kỳ đã chọn:** Hiển thị thông báo trống kèm gợi ý chuyển sang trang đăng ký môn

## Pre-conditions
- Sinh viên đã đăng nhập thành công vào hệ thống TMS

## Post-conditions
- Sinh viên xem hoặc tải về được lịch sử đăng ký chính xác theo dữ liệu hệ thống

## Special Requirements (FURPS+)
- Thời gian tải trang lịch sử <= 1.5 giây; chỉ cho phép sinh viên xem dữ liệu của chính mình
EOF
)
UC3_NUM=$(create_issue \
  "[UC] UC-DK-03: Xem lịch sử đăng ký" \
  "use-case,NEED-01,P2-Medium,needs-analysis" \
  "Phase 1 - MVP" \
  "$UC3_BODY")

# --- 4.4. Một SUPL (Yêu cầu phi chức năng) ---
SUPL1_BODY=$(cat <<EOF
## Loại SUPL
Performance (FURPS-P)

## FEAT & UC liên quan
- FEAT-01 (#${FEAT01_NUM}): Đăng ký môn học trực tuyến
- FEAT-02 (#${FEAT02_NUM}): Xếp thời khóa biểu tự động
- UC-DK-01 (#${UC1_NUM}): Đăng ký môn học

## Mô tả
Hệ thống phải phản hồi trong <= 2 giây với tối đa 5.000 người dùng đồng thời (CCU) trong giờ cao điểm mở cổng đăng ký môn học.

## Acceptance Criteria
- [ ] Performance test với JMeter: 5.000 CCU, thời gian phản hồi trung bình <= 2s, percentile 95 <= 3s
- [ ] Tỉ lệ lỗi request (error rate) < 0.5% trong suốt kịch bản stress test 30 phút
- [ ] Test hiệu năng được thực hiện trước mỗi đợt đăng ký môn học chính thức

## Cách kiểm thử
- Dùng JMeter script \`tests/performance/registration-load-test.jmx\`
- Chạy trên môi trường staging với cấu hình tương đương production
EOF
)
SUPL1_NUM=$(create_issue \
  "[SUPL] SUPL-P-01: Hiệu năng <= 2s với 5.000 CCU" \
  "non-functional,FURPS-P,NEED-01,P0-Critical,ready-for-dev" \
  "Phase 1 - MVP" \
  "$SUPL1_BODY")

# ==============================================================================
# BƯỚC 8: Cập nhật Task List & Cross-Reference tự động với số # thật
# ==============================================================================
echo ""
echo ">>> BƯỚC 8: Cập nhật Task List liên kết số # thật..."

# 8.1. Cập nhật FEAT-01 với Task List 3 UC con và liên kết FEAT-04
FEAT01_UPDATED=$(cat <<EOF
## NEED liên quan
- NEED ID: NEED-01 (#${NEED01_NUM})
- Mô tả NEED: Tự động hóa đăng ký môn học, giảm thời gian từ 5 ngày xuống < 1 ngày.

## Mô tả FEAT
Cho phép sinh viên chọn môn từ danh sách lớp học phần được mở trong học kỳ. Hệ thống tự động kiểm tra điều kiện tiên quyết, sĩ số còn trống và lịch trùng trước khi xác nhận đăng ký.

## Stakeholder được hưởng lợi
- Sinh viên (primary)
- Phòng Đào tạo (secondary)

## Các UC liên quan (Task List)
- [ ] #${UC1_NUM} UC-DK-01: Đăng ký môn học
- [ ] #${UC2_NUM} UC-DK-02: Hủy đăng ký môn học
- [ ] #${UC3_NUM} UC-DK-03: Xem lịch sử đăng ký

## Tiêu chí chấp nhận (Acceptance Criteria)
- [ ] Sinh viên đăng ký, hủy đăng ký và xem lịch sử đăng ký trực tuyến
- [ ] Tự động kiểm tra điều kiện tiên quyết, sĩ số và trùng lịch học
- [ ] Gửi email xác nhận sau khi đăng ký thành công

## Phân loại Kano
Performance --- càng mượt, càng nhanh, sinh viên càng hài lòng.

## Phụ thuộc (Dependencies)
- Phụ thuộc vào FEAT-04 (#${FEAT04_NUM}): Quản lý danh mục môn học (cần có danh sách môn mở trước)
- Phụ thuộc vào FEAT-00: Đăng nhập & Xác thực (cần xác thực tài khoản sinh viên trước)
- Ràng buộc hiệu năng: SUPL-P-01 (#${SUPL1_NUM})
EOF
)
printf '%s' "$FEAT01_UPDATED" | gh issue edit "$FEAT01_NUM" --repo "$REPO" --body-file - >/dev/null
echo "  [Đã cập nhật] FEAT-01 (#${FEAT01_NUM}) <- Task List: #${UC1_NUM}, #${UC2_NUM}, #${UC3_NUM}"

# 8.2. Cập nhật NEED-01 với Task List 3 FEAT con
NEED01_UPDATED=$(cat <<EOF
## Mô tả NEED (Business Need)
- **NEED ID:** NEED-01
- **Mục tiêu nghiệp vụ:** Tự động hóa quy trình đăng ký môn học trực tuyến, giảm thời gian xử lý từ 5 ngày xuống dưới 1 ngày và giảm tỉ lệ sai sót từ 3% xuống dưới 0.1%.

## Stakeholder được hưởng lợi
- Sinh viên (primary)
- Phòng Đào tạo (primary)
- Cố vấn học tập (secondary)

## Các FEAT liên quan (Task List)
- [ ] #${FEAT01_NUM} FEAT-01: Đăng ký môn học trực tuyến
- [ ] #${FEAT02_NUM} FEAT-02: Xếp thời khóa biểu tự động
- [ ] #${FEAT04_NUM} FEAT-04: Quản lý danh mục môn học

## Tiêu chí thành công (Success Metrics)
- [ ] 100% sinh viên đăng ký môn học trực tuyến thay cho phiếu giấy
- [ ] Thời gian hoàn tất đăng ký cho toàn trường <= 1 ngày
- [ ] Hệ thống chịu tải ổn định 5.000 người dùng đồng thời (CCU) — xem #${SUPL1_NUM}
EOF
)
printf '%s' "$NEED01_UPDATED" | gh issue edit "$NEED01_NUM" --repo "$REPO" --body-file - >/dev/null
echo "  [Đã cập nhật] NEED-01 (#${NEED01_NUM}) <- Task List: #${FEAT01_NUM}, #${FEAT02_NUM}, #${FEAT04_NUM}"

# 8.3. Cập nhật UC-DK-01 để trỏ đúng số # của SUPL-P-01
UC1_UPDATED=$(cat <<EOF
## User Story
**Là một** sinh viên,
**tôi muốn** chọn môn học từ danh sách môn được mở và đăng ký,
**để** tôi có thể hoàn thành việc đăng ký môn học cho học kỳ mà không cần đến Phòng Đào tạo.

## FEAT liên quan
- FEAT ID: FEAT-01 (#${FEAT01_NUM} - Đăng ký môn học trực tuyến)

## Acceptance Criteria
- [ ] Sinh viên đã đăng nhập có thể xem danh sách môn được mở
- [ ] Hệ thống tự động kiểm tra điều kiện tiên quyết
- [ ] Hệ thống kiểm tra sĩ số còn trống
- [ ] Hệ thống kiểm tra trùng lịch học
- [ ] Sau khi đăng ký thành công, email xác nhận được gửi trong vòng 5 phút

## Main Flow (Happy Path)
1. Sinh viên chọn chức năng "Đăng ký môn học"
2. Hệ thống hiển thị danh sách lớp học phần được mở trong học kỳ
3. Sinh viên chọn lớp học phần và nhấn "Đăng ký"
4. Hệ thống kiểm tra tất cả điều kiện (tiên quyết, sĩ số, trùng lịch, giới hạn tín chỉ)
5. Hệ thống xác nhận đăng ký thành công, cập nhật sĩ số và gửi email xác nhận

## Exception Flows
1. **Không đủ điều kiện tiên quyết:** Hiển thị thông báo cụ thể môn tiên quyết còn thiếu
2. **Trùng lịch học:** Báo khung giờ trùng và đề xuất lớp học phần khác (nếu có)
3. **Hết chỗ (full sĩ số):** Thông báo lớp đã đầy và đề xuất đưa vào danh sách chờ

## Pre-conditions
- Sinh viên đã đăng nhập hệ thống và đang trong thời gian mở cổng đăng ký môn học

## Post-conditions
- Bản ghi đăng ký môn học được lưu vào CSDL và sĩ số còn trống giảm đi 1

## Special Requirements (FURPS+)
- SUPL-P-01 (#${SUPL1_NUM}): Thời gian phản hồi <= 2 giây với 5.000 CCU
EOF
)
printf '%s' "$UC1_UPDATED" | gh issue edit "$UC1_NUM" --repo "$REPO" --body-file - >/dev/null
echo "  [Đã cập nhật] UC-DK-01 (#${UC1_NUM}) <- liên kết SUPL-P-01 (#${SUPL1_NUM})"

echo ""
echo "============================================================"
echo "  HOÀN TẤT BƯỚC 4, BƯỚC 5 VÀ BƯỚC 8!"
echo "============================================================"
echo "Bảng tổng hợp Issue thật (dùng cập nhật Wiki Traceability nếu cần):"
echo "| REQ ID | NEED | FEAT | UC | SUPL |"
echo "|--------|------|------|----|------|"
echo "| #${NEED01_NUM} | NEED-01 | --- | --- | --- |"
echo "| #${NEED02_NUM} | NEED-02 | --- | --- | --- |"
echo "| #${FEAT01_NUM} | NEED-01 | FEAT-01 | --- | --- |"
echo "| #${FEAT02_NUM} | NEED-01 | FEAT-02 | --- | --- |"
echo "| #${FEAT04_NUM} | NEED-01 | FEAT-04 | --- | --- |"
echo "| #${UC1_NUM} | NEED-01 | FEAT-01 | UC-DK-01 | --- |"
echo "| #${UC2_NUM} | NEED-01 | FEAT-01 | UC-DK-02 | --- |"
echo "| #${UC3_NUM} | NEED-01 | FEAT-01 | UC-DK-03 | --- |"
echo "| #${SUPL1_NUM} | NEED-01 | FEAT-01, FEAT-02 | UC-DK-01 | SUPL-P-01 |"
echo ""
echo "Bước tiếp theo: Làm theo hướng dẫn trong docs/MANUAL_STEPS.md để tạo Kanban Project (Bước 6) & bật Built-in Automation (Bước 7.1)."
