#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="375"
SKILL_SLUG="hpe-clinic-pharmacy-inventory-kpi"
REPO_URL="https://github.com/vbc-official/hpe-clinic-pharmacy-inventory-kpi.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Danh mục tồn kho hiện tại" "Dữ liệu xuất từ phần mềm: Mã thuốc, tên hoạt chất, số lô, hạn dùng (Expiry Date), số lượng tồn và giá vốn."
  printf '  - %s: %s\n' "Lịch sử tiêu thụ 3-6 tháng" "Số lượng bán/kê đơn trung bình hàng tháng của từng mã thuốc và thời gian giao hàng (Lead time) từ nhà cung cấp."
  printf '  - %s: %s\n' "Chính sách đổi trả của Nhà cung cấp" "Thỏa thuận thu hồi/đổi hàng cận date (ví dụ trước 3-6 tháng) với các hãng dược/nhà phân phối."
  printf '  - %s: %s\n' "Dữ liệu vận hành phòng khám/nhà thuốc" "Số lượt bệnh nhân/khách mua hàng, doanh thu theo ngày, giá trị đơn hàng trung bình và chi phí nhân sự/mặt bằng."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bảng phân loại danh mục thuốc theo Ma trận ABC - VED và công thức tính Điểm đặt hàng lại (ROP)."
  printf '%s\n' "2. [ ] Quy trình cảnh báo thuốc cận date 3 tầng (6 tháng - 3 tháng - Biệt trữ hủy) và mẫu Sổ theo dõi hạn dùng."
  printf '%s\n' "3. [ ] Dashboard bộ 10 chỉ số KPI quản trị tồn kho dược và hiệu suất vận hành phòng khám/nhà thuốc."
  printf '%s\n' "4. [ ] Mẫu Biên bản kiểm kê, Biên bản biệt trữ và Biên bản hủy thuốc hết hạn chuẩn GPP."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
