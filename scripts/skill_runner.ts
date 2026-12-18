import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
