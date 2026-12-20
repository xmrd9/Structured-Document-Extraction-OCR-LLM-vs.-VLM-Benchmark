$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = $PSScriptRoot
$docDir = Join-Path $root 'documents'
New-Item -ItemType Directory -Force -Path $docDir | Out-Null
$rows = @'
[
{"id":"doc01","type":"Invoice","idv":"INV-1041","org":"Cedar & Finch Supply","date":"2026-04-02","amount":"128.40","status":"PAID","item":"Printer paper | 4 boxes | 72.00"},
{"id":"doc02","type":"Invoice","idv":"INV-1042","org":"Northstar Office Goods","date":"2026-04-07","amount":"86.25","status":"DUE","item":"Desk lamps | 3 units | 51.00"},
{"id":"doc03","type":"Invoice","idv":"INV-1043","org":"Maple Street Books","date":"2026-04-09","amount":"214.90","status":"PAID","item":"Reference books | 10 copies | 190.00"},
{"id":"doc04","type":"Invoice","idv":"INV-1044","org":"Harborview Kitchen Co","date":"2026-04-12","amount":"49.75","status":"OVERDUE","item":"Ceramic mugs | 5 sets | 37.50"},
{"id":"doc05","type":"Invoice","idv":"INV-1045","org":"Bright Path Gardeners","date":"2026-04-15","amount":"302.10","status":"DUE","item":"Seed trays | 12 packs | 246.00"},
{"id":"doc06","type":"Receipt","idv":"RC-2081","org":"Juniper Market","date":"2026-05-01","amount":"34.62","status":"COMPLETE","item":"Apples | 2 kg | 8.40"},
{"id":"doc07","type":"Receipt","idv":"RC-2082","org":"Stationery Corner","date":"2026-05-03","amount":"18.95","status":"COMPLETE","item":"Blue notebooks | 5 | 14.95"},
{"id":"doc08","type":"Receipt","idv":"RC-2083","org":"Willow Cafe","date":"2026-05-05","amount":"22.50","status":"REFUNDED","item":"Lunch bowls | 2 | 19.00"},
{"id":"doc09","type":"Receipt","idv":"RC-2084","org":"Greenhouse Local","date":"2026-05-08","amount":"57.30","status":"COMPLETE","item":"Basil plants | 6 | 42.00"},
{"id":"doc10","type":"Receipt","idv":"RC-2085","org":"Riverside Hardware","date":"2026-05-10","amount":"91.08","status":"COMPLETE","item":"Work gloves | 4 pairs | 36.00"},
{"id":"doc11","type":"Work Order","idv":"WO-3301","org":"Elmwood Repair Desk","date":"2026-06-02","amount":"75.00","status":"OPEN","item":"Lamp rewiring | 1 job | 75.00"},
{"id":"doc12","type":"Work Order","idv":"WO-3302","org":"Pine Hill Bicycle Shop","date":"2026-06-04","amount":"42.50","status":"CLOSED","item":"Brake adjustment | 1 job | 42.50"},
{"id":"doc13","type":"Work Order","idv":"WO-3303","org":"West Gate Print Room","date":"2026-06-06","amount":"118.00","status":"OPEN","item":"Poster run | 40 prints | 118.00"},
{"id":"doc14","type":"Work Order","idv":"WO-3304","org":"Lakeside Sewing Studio","date":"2026-06-09","amount":"29.90","status":"ON HOLD","item":"Coat repair | 1 item | 29.90"},
{"id":"doc15","type":"Work Order","idv":"WO-3305","org":"Acorn Tech Support","date":"2026-06-11","amount":"64.00","status":"CLOSED","item":"Keyboard service | 1 unit | 64.00"},
{"id":"doc16","type":"Delivery Note","idv":"DN-4410","org":"Meadow Lane Ceramics","date":"2026-07-01","amount":"156.00","status":"SHIPPED","item":"Bowls | 12 cartons | 156.00"},
{"id":"doc17","type":"Delivery Note","idv":"DN-4411","org":"Cobalt Paper Works","date":"2026-07-03","amount":"88.20","status":"IN TRANSIT","item":"Card stock | 6 reams | 88.20"},
{"id":"doc18","type":"Delivery Note","idv":"DN-4412","org":"Orchard Tool Library","date":"2026-07-05","amount":"0.00","status":"DELIVERED","item":"Pruning shears | 3 tools | 0.00"},
{"id":"doc19","type":"Delivery Note","idv":"DN-4413","org":"Silver Birch Events","date":"2026-07-08","amount":"240.00","status":"DELAYED","item":"Folding chairs | 20 | 240.00"},
{"id":"doc20","type":"Delivery Note","idv":"DN-4414","org":"Blue Finch Music Room","date":"2026-07-10","amount":"63.75","status":"DELIVERED","item":"Music stands | 5 | 63.75"}
]
'@ | ConvertFrom-Json
$labels = @{}
$font = New-Object System.Drawing.Font('Arial', 20)
$bold = New-Object System.Drawing.Font('Arial', 28, [System.Drawing.FontStyle]::Bold)
$small = New-Object System.Drawing.Font('Arial', 16)
foreach ($r in $rows) {
    $bmp = New-Object System.Drawing.Bitmap(1200, 850)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.Color]::FromArgb(249, 247, 240))
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $ink = [System.Drawing.Brushes]::Black
    $g.DrawString($r.type.ToUpper(), $bold, $ink, 70, 45)
    $g.DrawString($r.org, $font, $ink, 70, 100)
    $g.DrawString("Document no.  $($r.idv)", $font, $ink, 70, 170)
    $g.DrawString("Date  $($r.date)", $font, $ink, 650, 170)
    $g.DrawLine([System.Drawing.Pens]::Black, 70, 225, 1120, 225)
    # Table layout varies between alternating rows to exercise key-value and tabular reading.
    if ([int]$r.id.Substring(3) % 2 -eq 0) {
        $g.DrawString('DETAILS', $bold, $ink, 70, 260)
        $g.DrawString($r.item, $font, $ink, 100, 330)
        $g.DrawLine([System.Drawing.Pens]::Gray, 70, 390, 1120, 390)
        $g.DrawString("TOTAL  $($r.amount)", $bold, $ink, 650, 440)
        $g.DrawString("STATUS  $($r.status)", $font, $ink, 650, 510)
    } else {
        $g.DrawString('DESCRIPTION', $small, $ink, 75, 270)
        $g.DrawString('QTY / PRICE', $small, $ink, 560, 270)
        $g.DrawLine([System.Drawing.Pens]::Black, 70, 300, 1120, 300)
        $parts = $r.item -split '\|'
        $g.DrawString($parts[0].Trim(), $font, $ink, 75, 330)
        $g.DrawString(($parts[1].Trim() + '   ' + $parts[2].Trim()), $font, $ink, 560, 330)
        $g.DrawLine([System.Drawing.Pens]::Gray, 70, 390, 1120, 390)
        $g.DrawString("AMOUNT DUE:  $($r.amount)", $bold, $ink, 600, 440)
        $g.DrawString("Current status: $($r.status)", $font, $ink, 600, 510)
    }
    $g.DrawString("Reference copy  |  $($r.id)", $small, [System.Drawing.Brushes]::DimGray, 70, 760)
    $quality = 'table_layout_a'
    if ([int]$r.id.Substring(3) % 2 -eq 0) { $quality = 'table_layout_b' }
    if ([int]$r.id.Substring(3) -ge 16) {
        $quality = 'low_quality'
        $smallBmp = New-Object System.Drawing.Bitmap(600, 425)
        $smallGraphics = [System.Drawing.Graphics]::FromImage($smallBmp)
        $smallGraphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
        $smallGraphics.DrawImage($bmp, 0, 0, 600, 425)
        $smallGraphics.Dispose()
        $rough = New-Object System.Drawing.Bitmap(1200, 850)
        $roughGraphics = [System.Drawing.Graphics]::FromImage($rough)
        $roughGraphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
        $roughGraphics.DrawImage($smallBmp, 0, 0, 1200, 850)
        $roughGraphics.Dispose(); $smallBmp.Dispose(); $g.Dispose(); $bmp.Dispose()
        $bmp = $rough
    }
    $path = Join-Path $docDir ($r.id + '.png')
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose(); $bmp.Dispose()
    $labels[$r.id] = @{ document_type=$r.type; document_id=$r.idv; organization=$r.org; date=$r.date; amount=$r.amount; status=$r.status; condition=$quality }
    $r | Add-Member -NotePropertyName condition -NotePropertyValue $quality -Force
}
$labels | ConvertTo-Json -Depth 5 | Set-Content -Encoding utf8 (Join-Path $root 'labels.json')
$rows | Select-Object @{n='id';e={$_.id}}, @{n='image_path';e={"documents/$($_.id).png"}}, type, condition | Export-Csv -NoTypeInformation -Encoding utf8 (Join-Path $root 'manifest.csv')
Write-Host "Created $($rows.Count) synthetic document page images and labels.json"
