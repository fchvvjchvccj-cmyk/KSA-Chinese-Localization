function New-SupportForm([string]$ImagePath) {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    $area = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea
    $width = [Math]::Min(680, [Math]::Max(280, $area.Width - 80))
    $height = [Math]::Min($width + 90, [Math]::Max(300, $area.Height - 100))
    $form = New-Object Windows.Forms.Form
    try {
        $form.Text = 'Kitten Space Agency'
        $form.ControlBox = $false
        $form.StartPosition = 'CenterScreen'
        $form.ClientSize = New-Object Drawing.Size($width, $height)
        $form.MaximizeBox = $false
        $form.MinimizeBox = $false
        $form.AutoScaleMode = 'None'
        $form.BackColor = [Drawing.Color]::White
        $form.Font = New-Object Drawing.Font('Microsoft YaHei', 10)
        $picture = New-Object Windows.Forms.PictureBox
        $picture.Dock = 'Fill'
        $picture.SizeMode = 'Zoom'
        $button = New-Object Windows.Forms.Button
        $button.Dock = 'Bottom'
        $button.Height = 48
        $button.Enabled = $false
        $button.Text = '3'
        $button.Add_Click({ param($sender, $eventArgs) $sender.FindForm().Close() })
        $form.Controls.Add($picture)
        $form.Controls.Add($button)
        $form.AcceptButton = $button
        $form.KeyPreview = $true
        $form.Add_KeyDown({
            param($sender, $eventArgs)
            if ($eventArgs.KeyCode -eq 'Escape' -and $sender.AcceptButton.Enabled) {
                $eventArgs.Handled = $true
                $sender.Close()
            }
        })

        $timer = New-Object Windows.Forms.Timer
        $timer.Interval = 50
        $timer.Tag = $form
        $form.Tag = [pscustomobject]@{
            Clock = [Diagnostics.Stopwatch]::new()
            Timer = $timer
            Image = $null
            Interrupted = $false
        }
        $form.Add_Disposed({
            param($sender, $eventArgs)
            $state = $sender.Tag
            $state.Timer.Stop()
            $state.Timer.Tag = $null
            $state.Timer.Dispose()
            if ($state.Image) { $state.Image.Dispose() }
        })
        $form.Tag.Image = [Drawing.Image]::FromFile($ImagePath)
        $picture.Image = $form.Tag.Image
        # 从首次绘制完成后计时，避免图片加载时间挤占展示时间。
        $form.Add_Shown({
            param($sender, $eventArgs)
            $sender.Refresh()
            $sender.Tag.Clock.Start()
            $sender.Tag.Timer.Start()
        })
        $form.Add_FormClosing({
            param($sender, $eventArgs)
            if ($eventArgs.CloseReason -in @('WindowsShutDown','TaskManagerClosing','ApplicationExitCall')) {
                $sender.Tag.Interrupted = $true
            } elseif ($sender.Tag.Clock.ElapsedMilliseconds -lt 3000) {
                $eventArgs.Cancel = $true
            }
        })
        # 以实际经过时间为准，消息循环短暂繁忙时不会累计延迟。
        $timer.Add_Tick({
            param($sender, $eventArgs)
            $window = $sender.Tag
            $ms = $window.Tag.Clock.ElapsedMilliseconds
            if ($ms -ge 15000) {
                $sender.Stop()
                $window.Close()
                return
            }
            $next = $window.AcceptButton
            if ($ms -lt 3000) {
                $next.Text = [string][Math]::Ceiling((3000 - $ms) / 1000.0)
            } else {
                if (!$next.Enabled) {
                    $next.Enabled = $true
                    $window.ControlBox = $true
                }
                $next.Text = '进入游戏 (' + [Math]::Ceiling((15000 - $ms) / 1000.0) + ')'
            }
        })
        return $form
    } catch {
        $form.Dispose()
        throw
    }
}

function Show-SupportNotice {
    param(
        [string]$Root,
        [scriptblock]$Presenter = { param($form) [void]$form.ShowDialog() }
    )
    $form = New-SupportForm (Join-Path $Root '给我打赏一点吧，汉化不易.jpg')
    try {
        & $Presenter $form
        if ($form.Tag.Interrupted) { throw '启动已取消。' }
    } finally {
        $form.Dispose()
    }
}
