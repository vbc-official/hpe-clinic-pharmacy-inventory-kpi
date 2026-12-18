<#
.SYNOPSIS
PowerShell runner for standalone skill repository hpe-clinic-pharmacy-inventory-kpi.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/hpe-clinic-pharmacy-inventory-kpi'
)

$ErrorActionPreference = 'Stop'
$SkillId = '375'
$SkillSlug = 'hpe-clinic-pharmacy-inventory-kpi'
$RepoUrl = 'https://github.com/vbc-official/hpe-clinic-pharmacy-inventory-kpi.git'

$RequiredInputs = @(
    @{ Field = 'Danh mục tồn kho hiện tại'; Detail = 'Dữ liệu xuất từ phần mềm: Mã thuốc, tên hoạt chất, số lô, hạn dùng (Expiry Date), số lượng tồn và giá vốn.' },
    @{ Field = 'Lịch sử tiêu thụ 3-6 tháng'; Detail = 'Số lượng bán/kê đơn trung bình hàng tháng của từng mã thuốc và thời gian giao hàng (Lead time) từ nhà cung cấp.' },
    @{ Field = 'Chính sách đổi trả của Nhà cung cấp'; Detail = 'Thỏa thuận thu hồi/đổi hàng cận date (ví dụ trước 3-6 tháng) với các hãng dược/nhà phân phối.' },
    @{ Field = 'Dữ liệu vận hành phòng khám/nhà thuốc'; Detail = 'Số lượt bệnh nhân/khách mua hàng, doanh thu theo ngày, giá trị đơn hàng trung bình và chi phí nhân sự/mặt bằng.' }
)
$Checklist = @(
    'Bảng phân loại danh mục thuốc theo Ma trận ABC - VED và công thức tính Điểm đặt hàng lại (ROP).',
    'Quy trình cảnh báo thuốc cận date 3 tầng (6 tháng - 3 tháng - Biệt trữ hủy) và mẫu Sổ theo dõi hạn dùng.',
    'Dashboard bộ 10 chỉ số KPI quản trị tồn kho dược và hiệu suất vận hành phòng khám/nhà thuốc.',
    'Mẫu Biên bản kiểm kê, Biên bản biệt trữ và Biên bản hủy thuốc hết hạn chuẩn GPP.'
)

$WorkflowSteps = @(
    @{ Step = 'Phân loại tồn kho theo Ma trận ABC - VED'; Actions = @('Phân loại ABC theo giá trị doanh thu (Nhóm A chiếm 70-80% doanh thu) kết hợp VED theo mức độ thiết yếu lâm sàng (V - Vital: thuốc cấp cứu/chống sốc bắt buộc không được thiếu; E - Essential; D - Desirable).', 'Áp dụng tần suất kiểm kê khác nhau: Nhóm AV kiểm tra hàng tuần, nhóm thông thường kiểm tra hàng tháng.') },
    @{ Step = 'Thiết lập Hệ thống cảnh báo thuốc cận date 3 tầng (Traffic Light)'; Actions = @('Cài đặt cảnh báo trên phần mềm theo 3 mốc: Vùng Xanh (> 6 tháng hạn dùng); Vùng Vàng (còn 3 - 6 tháng: kích hoạt đẩy bán ưu tiên theo FEFO, thông báo bác sĩ kê đơn ưu tiên hoặc làm thủ tục đổi trả NCC); Vùng Đỏ (< 3 tháng: dán nhãn nổi bật, khóa nhập thêm, chuẩn bị biệt trữ nếu không kịp tiêu thụ).', 'Tuyệt đối tách riêng ngay thuốc hết hạn (< 0 ngày) vào khu biệt trữ có biển ''HÀNG CHỜ HỦY'', không để trên quầy bán.') },
    @{ Step = 'Tính toán Tồn kho tối thiểu (Reorder Point) và Lượng đặt hàng tối ưu'; Actions = @('Thiết lập Điểm đặt hàng lại (ROP) cho từng mã thuốc nhóm A và V để tự động cảnh báo mua bổ sung trước khi hết hàng.', 'Áp dụng nguyên tắc ''Mua ít nhưng đều'' cho các thuốc đắt tiền hoặc tiêu thụ chậm (Slow-moving) để giảm đọng vốn.') },
    @{ Step = 'Xây dựng Bảng chỉ số KPI hiệu suất vận hành Phòng khám & Nhà thuốc'; Actions = @('Theo dõi 5 KPI Kho dược: Tỷ lệ hủy hàng hết hạn (% Expiry Write-off); Số ngày tồn kho bình quân (DIO); Tỷ lệ hết hàng nhóm thiết yếu (Stock-out Rate); Độ chính xác kiểm kê; Tỷ lệ hàng cận date thu hồi được từ NCC.', 'Theo dõi 5 KPI Vận hành cơ sở: Số lượt khám/đơn hàng ngày; Giá trị hóa đơn trung bình (AOV); Tỷ lệ bệnh nhân quay lại (Retention); Thời gian chờ khám trung bình; Biên lợi nhuận gộp theo nhóm dịch vụ/thuốc.') },
    @{ Step = 'Rà soát định kỳ hàng tháng và Xử lý hủy thuốc đúng luật'; Actions = @('Họp rà soát tồn kho cận date vào ngày 25 hàng tháng giữa Quản lý kho, Dược sĩ phụ trách và Bộ phận mua hàng.', 'Đối với thuốc đã hết hạn không thể đổi trả, lập Hội đồng hủy thuốc, lập Biên bản hủy thuốc và thuê đơn vị xử lý chất thải nguy hại tiêu hủy theo đúng quy định.') }
)
$Rules = @(
    'Điểm đặt hàng lại (ROP) = (Mức tiêu thụ trung bình/ngày x Thời gian giao hàng NCC tính bằng ngày) + Tồn kho an toàn (Safety Stock).',
    'Số ngày tồn kho bình quân (DIO) = (Giá trị tồn kho trung bình / Giá vốn hàng bán trong kỳ) x Số ngày trong kỳ (Mục tiêu nhà thuốc chuẩn thường <= 45-60 ngày).',
    'Tỷ lệ thất thoát do hết hạn (Expiry Write-off %) = (Tổng giá vốn thuốc hủy hết hạn / Tổng giá vốn hàng bán trong năm) x 100% (Ngưỡng kiểm soát tốt < 0.5%).'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Quản trị tồn kho thuốc cận date và hiệu suất vận hành phòng khám/nhà thuốc'
            Category = 'Y tế, Dược, Mỹ phẩm, TPCN & Giáo dục'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
