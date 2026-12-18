# Quản trị tồn kho thuốc cận date và hiệu suất vận hành phòng khám/nhà thuốc

> **Nhóm chuyên môn:** Y tế, Dược, Mỹ phẩm, TPCN & Giáo dục | **Kho độc lập:** `vbc-official/hpe-clinic-pharmacy-inventory-kpi` | **Giấy phép:** MIT

Xây dựng hệ thống kiểm soát tồn kho thuốc theo nguyên tắc FEFO, cảnh báo sớm thuốc cận hạn dùng (Near-expiry), tối ưu vòng quay tồn kho (DIO) và bộ chỉ số KPI hiệu suất vận hành cho phòng khám và nhà thuốc.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Quản trị tồn kho thuốc cận date và hiệu suất vận hành phòng khám/nhà thuốc** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Nhà thuốc hoặc kho dược phòng khám thường xuyên bị hủy thuốc hết hạn (Write-off) gây thất thoát lợi nhuận nghiêm trọng.
- Cần cân bằng giữa việc không để thiếu thuốc thiết yếu (Stock-out) với việc không ôm hàng tồn kho quá mức làm đọng vốn lưu động.
- Chủ đầu tư hoặc Quản lý vận hành muốn thiết lập Dashboard KPI hàng tuần/tháng để đo lường sức khỏe tài chính và vận hành cơ sở y tế.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `hpe-clinic-pharmacy-inventory-kpi` để thực hiện: Quản trị tồn kho thuốc cận date và hiệu suất vận hành phòng khám/nhà thuốc."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Quản trị tồn kho thuốc cận date và hiệu suất vận hành phòng khám/nhà thuốc."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Quản trị tồn kho thuốc cận date và hiệu suất vận hành phòng khám/nhà thuốc."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Thông tư 02/2018/TT-BYT (GPP) và Thông tư 03/2018/TT-BYT (GDP) quy định bắt buộc về theo dõi hạn dùng thuốc, nguyên tắc FEFO và quy trình xử lý thuốc hết hạn.
- Thông tư 23/2014/TT-BYT / quy định về tiêu hủy thuốc hết hạn, thuốc kém chất lượng tại cơ sở.
- Chuẩn quản trị chuỗi cung ứng dược phẩm và tài chính vận hành (Inventory Turnover, Days Inventory Outstanding, ABC-VED Analysis).

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Danh mục tồn kho hiện tại** | Dữ liệu xuất từ phần mềm: Mã thuốc, tên hoạt chất, số lô, hạn dùng (Expiry Date), số lượng tồn và giá vốn. |
| **Lịch sử tiêu thụ 3-6 tháng** | Số lượng bán/kê đơn trung bình hàng tháng của từng mã thuốc và thời gian giao hàng (Lead time) từ nhà cung cấp. |
| **Chính sách đổi trả của Nhà cung cấp** | Thỏa thuận thu hồi/đổi hàng cận date (ví dụ trước 3-6 tháng) với các hãng dược/nhà phân phối. |
| **Dữ liệu vận hành phòng khám/nhà thuốc** | Số lượt bệnh nhân/khách mua hàng, doanh thu theo ngày, giá trị đơn hàng trung bình và chi phí nhân sự/mặt bằng. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Danh mục tồn kho hiện tại": "<Dữ liệu xuất từ phần mềm: Mã thuốc, tên hoạt chấ>",
  "Lịch sử tiêu thụ 3-6 tháng": "<Số lượng bán/kê đơn trung bình hàng tháng của từ>",
  "Chính sách đổi trả của Nhà cung cấp": "<Thỏa thuận thu hồi/đổi hàng cận date (ví dụ trướ>",
  "Dữ liệu vận hành phòng khám/nhà thuốc": "<Số lượt bệnh nhân/khách mua hàng, doanh thu theo>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Phân loại tồn kho theo Ma trận ABC - VED
  - Phân loại ABC theo giá trị doanh thu (Nhóm A chiếm 70-80% doanh thu) kết hợp VED theo mức độ thiết yếu lâm sàng (V - Vital: thuốc cấp cứu/chống sốc bắt buộc không được thiếu; E - Essential; D - Desirable).
  - Áp dụng tần suất kiểm kê khác nhau: Nhóm AV kiểm tra hàng tuần, nhóm thông thường kiểm tra hàng tháng.

### Bước 2: Thiết lập Hệ thống cảnh báo thuốc cận date 3 tầng (Traffic Light)
  - Cài đặt cảnh báo trên phần mềm theo 3 mốc: Vùng Xanh (> 6 tháng hạn dùng); Vùng Vàng (còn 3 - 6 tháng: kích hoạt đẩy bán ưu tiên theo FEFO, thông báo bác sĩ kê đơn ưu tiên hoặc làm thủ tục đổi trả NCC); Vùng Đỏ (< 3 tháng: dán nhãn nổi bật, khóa nhập thêm, chuẩn bị biệt trữ nếu không kịp tiêu thụ).
  - Tuyệt đối tách riêng ngay thuốc hết hạn (< 0 ngày) vào khu biệt trữ có biển 'HÀNG CHỜ HỦY', không để trên quầy bán.

### Bước 3: Tính toán Tồn kho tối thiểu (Reorder Point) và Lượng đặt hàng tối ưu
  - Thiết lập Điểm đặt hàng lại (ROP) cho từng mã thuốc nhóm A và V để tự động cảnh báo mua bổ sung trước khi hết hàng.
  - Áp dụng nguyên tắc 'Mua ít nhưng đều' cho các thuốc đắt tiền hoặc tiêu thụ chậm (Slow-moving) để giảm đọng vốn.

### Bước 4: Xây dựng Bảng chỉ số KPI hiệu suất vận hành Phòng khám & Nhà thuốc
  - Theo dõi 5 KPI Kho dược: Tỷ lệ hủy hàng hết hạn (% Expiry Write-off); Số ngày tồn kho bình quân (DIO); Tỷ lệ hết hàng nhóm thiết yếu (Stock-out Rate); Độ chính xác kiểm kê; Tỷ lệ hàng cận date thu hồi được từ NCC.
  - Theo dõi 5 KPI Vận hành cơ sở: Số lượt khám/đơn hàng ngày; Giá trị hóa đơn trung bình (AOV); Tỷ lệ bệnh nhân quay lại (Retention); Thời gian chờ khám trung bình; Biên lợi nhuận gộp theo nhóm dịch vụ/thuốc.

### Bước 5: Rà soát định kỳ hàng tháng và Xử lý hủy thuốc đúng luật
  - Họp rà soát tồn kho cận date vào ngày 25 hàng tháng giữa Quản lý kho, Dược sĩ phụ trách và Bộ phận mua hàng.
  - Đối với thuốc đã hết hạn không thể đổi trả, lập Hội đồng hủy thuốc, lập Biên bản hủy thuốc và thuê đơn vị xử lý chất thải nguy hại tiêu hủy theo đúng quy định.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Điểm đặt hàng lại (ROP) = (Mức tiêu thụ trung bình/ngày x Thời gian giao hàng NCC tính bằng ngày) + Tồn kho an toàn (Safety Stock).
- Số ngày tồn kho bình quân (DIO) = (Giá trị tồn kho trung bình / Giá vốn hàng bán trong kỳ) x Số ngày trong kỳ (Mục tiêu nhà thuốc chuẩn thường <= 45-60 ngày).
- Tỷ lệ thất thoát do hết hạn (Expiry Write-off %) = (Tổng giá vốn thuốc hủy hết hạn / Tổng giá vốn hàng bán trong năm) x 100% (Ngưỡng kiểm soát tốt < 0.5%).

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Nhập hàng số lượng lớn chỉ để lấy chiết khấu cao từ trình dược viên nhưng không tính sức tiêu thụ thực tế, dẫn đến quá nửa lô hàng bị cận date.
- [!] Nhân viên bán hàng lấy hộp thuốc mới nhập ở ngoài cùng cho tiện tay thay vì tuân thủ FEFO lấy hộp hạn gần hơn ở phía trong.
- [!] Vứt bỏ thuốc hết hạn vào thùng rác sinh hoạt thông thường thay vì biệt trữ và tiêu hủy qua đơn vị xử lý chất thải nguy hại.

### Checklist đầu ra bắt buộc
- [ ] Bảng phân loại danh mục thuốc theo Ma trận ABC - VED và công thức tính Điểm đặt hàng lại (ROP).
- [ ] Quy trình cảnh báo thuốc cận date 3 tầng (6 tháng - 3 tháng - Biệt trữ hủy) và mẫu Sổ theo dõi hạn dùng.
- [ ] Dashboard bộ 10 chỉ số KPI quản trị tồn kho dược và hiệu suất vận hành phòng khám/nhà thuốc.
- [ ] Mẫu Biên bản kiểm kê, Biên bản biệt trữ và Biên bản hủy thuốc hết hạn chuẩn GPP.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/hpe-clinic-pharmacy-inventory-kpi.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\hpe-clinic-pharmacy-inventory-kpi` (Windows) hoặc `~/.gemini/config/plugins/hpe-clinic-pharmacy-inventory-kpi` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/hpe-clinic-pharmacy-inventory-kpi/` vào `.agents/skills/hpe-clinic-pharmacy-inventory-kpi` hoặc `.claude/skills/hpe-clinic-pharmacy-inventory-kpi`.

### Cấu trúc tệp trong Repository
```text
hpe-clinic-pharmacy-inventory-kpi/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/hpe-clinic-pharmacy-inventory-kpi/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
