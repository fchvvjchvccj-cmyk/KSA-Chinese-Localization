param([Parameter(Mandatory=$true)][string]$ReportDirectory)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'scripts/support.ps1')
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('KsaSupport-Test-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $fixture | Out-Null
New-Item -ItemType Directory -Path $ReportDirectory -Force | Out-Null
$image = Join-Path $fixture '给我打赏一点吧，汉化不易.jpg'
$marker = Join-Path $fixture '.support-viewed'
try {
    Copy-Item -LiteralPath (Join-Path $root (Split-Path $image -Leaf)) -Destination $image
    $hash = (Get-FileHash -LiteralPath $image).Hash
    [IO.File]::WriteAllText($marker, $hash)
    $script:count = 0
    foreach ($mode in 'manual','auto') {
        $script:unlocked = 0
        $script:blocked = $false
        $script:attempted = $false
        Show-SupportNotice -Root $fixture -Presenter {
            param($form)
            $script:count++
            $form.ShowInTaskbar = $false
            $form.StartPosition = 'Manual'
            $form.Location = [Drawing.Point]::new(-30000, -30000)
            $form.Opacity = 0
            $form.PerformLayout()
            $picture = $form.Controls | Where-Object { $_ -is [Windows.Forms.PictureBox] }
            if (!$picture.Image -or $picture.SizeMode -ne 'Zoom' -or $picture.Bounds.IntersectsWith($form.AcceptButton.Bounds)) { throw '图片布局错误' }
            if ($form.AcceptButton.Enabled -or $form.ControlBox) { throw '初始状态错误' }
            # 真实运行窗体消息循环，在屏幕外模拟提前关闭和按键继续。
            $probe = New-Object Windows.Forms.Timer
            $probe.Interval = 40
            $probe.Tag = $form
            $probe.Add_Tick({
                param($sender, $e)
                $dialog = $sender.Tag
                $ms = $dialog.Tag.Clock.ElapsedMilliseconds
                if (!$script:attempted -and $ms -gt 100) {
                    $script:attempted = $true
                    $dialog.Close()
                    return
                }
                if ($script:attempted -and $ms -lt 3000 -and $dialog.Visible) { $script:blocked = $true }
                if ($dialog.AcceptButton.Enabled -and !$script:unlocked) {
                    $script:unlocked = $ms
                    if ($mode -eq 'manual') { $dialog.AcceptButton.PerformClick() }
                }
                if ($ms -gt 19000) { $dialog.Close() }
            })
            try {
                $probe.Start()
                [void]$form.ShowDialog()
                $elapsed = $form.Tag.Clock.ElapsedMilliseconds
                Write-Output "$mode / $script:unlocked ms / $elapsed ms"
                if (!$script:blocked -or $script:unlocked -lt 3000 -or $script:unlocked -gt 4500) { throw '提前关闭保护或解锁时间异常' }
                if ($mode -eq 'manual' -and ($elapsed -lt 3000 -or $elapsed -gt 5000)) { throw '手动关闭时间异常' }
                if ($mode -eq 'auto' -and ($elapsed -lt 15000 -or $elapsed -gt 17000)) { throw '自动关闭时间异常' }
            } finally { $probe.Dispose() }
        }
    }
    if ($script:count -ne 2) { throw '重复运行检查失败' }
    $stream = [IO.File]::Open($image, 'Open', 'ReadWrite', 'None')
    $stream.Dispose()
    [ordered]@{
        result = 'passed'
        gameBuild = (Get-Content -LiteralPath (Join-Path $root 'manifest.json') -Raw -Encoding UTF8 | ConvertFrom-Json).gameBuild
        imageSha256 = $hash.ToLowerInvariant()
        imageReleasedAfterClose = $true
    } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $ReportDirectory 'support-tests.json') -Encoding UTF8
} finally {
    foreach ($file in $marker, $image) {
        if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file }
    }
    if (![IO.Directory]::GetFileSystemEntries($fixture).Length) { Remove-Item -LiteralPath $fixture }
}
