#!/usr/bin/env python3
"""Python runner and input validator for hpe-clinic-pharmacy-inventory-kpi."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "375",
  "slug": "hpe-clinic-pharmacy-inventory-kpi",
  "title": "Quản trị tồn kho thuốc cận date và hiệu suất vận hành phòng khám/nhà thuốc",
  "description": "Xây dựng hệ thống kiểm soát tồn kho thuốc theo nguyên tắc FEFO, cảnh báo sớm thuốc cận hạn dùng (Near-expiry), tối ưu vòng quay tồn kho (DIO) và bộ chỉ số KPI hiệu suất vận hành cho phòng khám và nhà thuốc.",
  "category": "Y tế, Dược, Mỹ phẩm, TPCN & Giáo dục",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Danh mục tồn kho hiện tại",
      "detail": "Dữ liệu xuất từ phần mềm: Mã thuốc, tên hoạt chất, số lô, hạn dùng (Expiry Date), số lượng tồn và giá vốn."
    },
    {
      "field": "Lịch sử tiêu thụ 3-6 tháng",
      "detail": "Số lượng bán/kê đơn trung bình hàng tháng của từng mã thuốc và thời gian giao hàng (Lead time) từ nhà cung cấp."
    },
    {
      "field": "Chính sách đổi trả của Nhà cung cấp",
      "detail": "Thỏa thuận thu hồi/đổi hàng cận date (ví dụ trước 3-6 tháng) với các hãng dược/nhà phân phối."
    },
    {
      "field": "Dữ liệu vận hành phòng khám/nhà thuốc",
      "detail": "Số lượt bệnh nhân/khách mua hàng, doanh thu theo ngày, giá trị đơn hàng trung bình và chi phí nhân sự/mặt bằng."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Phân loại tồn kho theo Ma trận ABC - VED",
      "actions": [
        "Phân loại ABC theo giá trị doanh thu (Nhóm A chiếm 70-80% doanh thu) kết hợp VED theo mức độ thiết yếu lâm sàng (V - Vital: thuốc cấp cứu/chống sốc bắt buộc không được thiếu; E - Essential; D - Desirable).",
        "Áp dụng tần suất kiểm kê khác nhau: Nhóm AV kiểm tra hàng tuần, nhóm thông thường kiểm tra hàng tháng."
      ]
    },
    {
      "stepTitle": "Thiết lập Hệ thống cảnh báo thuốc cận date 3 tầng (Traffic Light)",
      "actions": [
        "Cài đặt cảnh báo trên phần mềm theo 3 mốc: Vùng Xanh (> 6 tháng hạn dùng); Vùng Vàng (còn 3 - 6 tháng: kích hoạt đẩy bán ưu tiên theo FEFO, thông báo bác sĩ kê đơn ưu tiên hoặc làm thủ tục đổi trả NCC); Vùng Đỏ (< 3 tháng: dán nhãn nổi bật, khóa nhập thêm, chuẩn bị biệt trữ nếu không kịp tiêu thụ).",
        "Tuyệt đối tách riêng ngay thuốc hết hạn (< 0 ngày) vào khu biệt trữ có biển 'HÀNG CHỜ HỦY', không để trên quầy bán."
      ]
    },
    {
      "stepTitle": "Tính toán Tồn kho tối thiểu (Reorder Point) và Lượng đặt hàng tối ưu",
      "actions": [
        "Thiết lập Điểm đặt hàng lại (ROP) cho từng mã thuốc nhóm A và V để tự động cảnh báo mua bổ sung trước khi hết hàng.",
        "Áp dụng nguyên tắc 'Mua ít nhưng đều' cho các thuốc đắt tiền hoặc tiêu thụ chậm (Slow-moving) để giảm đọng vốn."
      ]
    },
    {
      "stepTitle": "Xây dựng Bảng chỉ số KPI hiệu suất vận hành Phòng khám & Nhà thuốc",
      "actions": [
        "Theo dõi 5 KPI Kho dược: Tỷ lệ hủy hàng hết hạn (% Expiry Write-off); Số ngày tồn kho bình quân (DIO); Tỷ lệ hết hàng nhóm thiết yếu (Stock-out Rate); Độ chính xác kiểm kê; Tỷ lệ hàng cận date thu hồi được từ NCC.",
        "Theo dõi 5 KPI Vận hành cơ sở: Số lượt khám/đơn hàng ngày; Giá trị hóa đơn trung bình (AOV); Tỷ lệ bệnh nhân quay lại (Retention); Thời gian chờ khám trung bình; Biên lợi nhuận gộp theo nhóm dịch vụ/thuốc."
      ]
    },
    {
      "stepTitle": "Rà soát định kỳ hàng tháng và Xử lý hủy thuốc đúng luật",
      "actions": [
        "Họp rà soát tồn kho cận date vào ngày 25 hàng tháng giữa Quản lý kho, Dược sĩ phụ trách và Bộ phận mua hàng.",
        "Đối với thuốc đã hết hạn không thể đổi trả, lập Hội đồng hủy thuốc, lập Biên bản hủy thuốc và thuê đơn vị xử lý chất thải nguy hại tiêu hủy theo đúng quy định."
      ]
    }
  ],
  "rules": [
    "Điểm đặt hàng lại (ROP) = (Mức tiêu thụ trung bình/ngày x Thời gian giao hàng NCC tính bằng ngày) + Tồn kho an toàn (Safety Stock).",
    "Số ngày tồn kho bình quân (DIO) = (Giá trị tồn kho trung bình / Giá vốn hàng bán trong kỳ) x Số ngày trong kỳ (Mục tiêu nhà thuốc chuẩn thường <= 45-60 ngày).",
    "Tỷ lệ thất thoát do hết hạn (Expiry Write-off %) = (Tổng giá vốn thuốc hủy hết hạn / Tổng giá vốn hàng bán trong năm) x 100% (Ngưỡng kiểm soát tốt < 0.5%)."
  ],
  "pitfalls": [
    "Nhập hàng số lượng lớn chỉ để lấy chiết khấu cao từ trình dược viên nhưng không tính sức tiêu thụ thực tế, dẫn đến quá nửa lô hàng bị cận date.",
    "Nhân viên bán hàng lấy hộp thuốc mới nhập ở ngoài cùng cho tiện tay thay vì tuân thủ FEFO lấy hộp hạn gần hơn ở phía trong.",
    "Vứt bỏ thuốc hết hạn vào thùng rác sinh hoạt thông thường thay vì biệt trữ và tiêu hủy qua đơn vị xử lý chất thải nguy hại."
  ],
  "checklist": [
    "Bảng phân loại danh mục thuốc theo Ma trận ABC - VED và công thức tính Điểm đặt hàng lại (ROP).",
    "Quy trình cảnh báo thuốc cận date 3 tầng (6 tháng - 3 tháng - Biệt trữ hủy) và mẫu Sổ theo dõi hạn dùng.",
    "Dashboard bộ 10 chỉ số KPI quản trị tồn kho dược và hiệu suất vận hành phòng khám/nhà thuốc.",
    "Mẫu Biên bản kiểm kê, Biên bản biệt trữ và Biên bản hủy thuốc hết hạn chuẩn GPP."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
