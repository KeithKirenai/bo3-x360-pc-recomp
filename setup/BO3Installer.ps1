# Call of Duty: Black Ops III - Windows PC Installer GUI
# Builds the native Windows PC port (Multiplayer and/or Zombies) from your own
# Xbox 360 disc image (.iso) or GOD folder (00007000) + 4156091D folder.
# No game files are downloaded or uploaded.
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$SetupDir    = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoDir     = Split-Path -Parent $SetupDir
$SetupScript = Join-Path $SetupDir 'setup.ps1'
$PcOutDir    = Join-Path $RepoDir 'out\pc-bo3'
$LauncherCmd = Join-Path $PcOutDir 'Play Black Ops III.cmd'

# ---- Theme palette (matches BO3Launcher.ps1) --------------------------------
$BgDark    = [System.Drawing.Color]::FromArgb(20, 20, 24)
$BgPanel   = [System.Drawing.Color]::FromArgb(30, 31, 38)
$BgInput   = [System.Drawing.Color]::FromArgb(40, 42, 52)
$Accent    = [System.Drawing.Color]::FromArgb(255, 122, 24)
$OkGreen   = [System.Drawing.Color]::FromArgb(72, 212, 130)
$WarnAmber = [System.Drawing.Color]::FromArgb(245, 184, 65)
$ErrRed    = [System.Drawing.Color]::FromArgb(235, 92, 92)
$FgText    = [System.Drawing.Color]::FromArgb(236, 238, 244)
$FgMuted   = [System.Drawing.Color]::FromArgb(160, 166, 180)
$Border    = [System.Drawing.Color]::FromArgb(58, 60, 72)

function New-StyledLabel($text, $x, $y, $w = 240, $h = 22, $color = $FgText, $font = $null) {
    $l = New-Object System.Windows.Forms.Label
    $l.Text = $text
    $l.Location = New-Object System.Drawing.Point($x, $y)
    $l.Size = New-Object System.Drawing.Size($w, $h)
    $l.ForeColor = $color
    $l.BackColor = [System.Drawing.Color]::Transparent
    if ($font) { $l.Font = $font }
    return $l
}

function New-StyledButton($text, $x, $y, $w, $h, $primary = $false) {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text
    $b.Location = New-Object System.Drawing.Point($x, $y)
    $b.Size = New-Object System.Drawing.Size($w, $h)
    $b.FlatStyle = 'Flat'
    $b.FlatAppearance.BorderSize = if ($primary) { 0 } else { 1 }
    $b.FlatAppearance.BorderColor = $Border
    $b.BackColor = if ($primary) { $Accent } else { $BgInput }
    $b.ForeColor = if ($primary) { [System.Drawing.Color]::Black } else { $FgText }
    $b.Font = New-Object System.Drawing.Font('Segoe UI', 9.25, $(if ($primary) { 'Bold' } else { 'Regular' }))
    $b.Cursor = [System.Windows.Forms.Cursors]::Hand
    return $b
}

function New-StyledText($x, $y, $w) {
    $t = New-Object System.Windows.Forms.TextBox
    $t.Location = New-Object System.Drawing.Point($x, $y)
    $t.Size = New-Object System.Drawing.Size($w, 26)
    $t.BackColor = $BgInput
    $t.ForeColor = $FgText
    $t.BorderStyle = 'FixedSingle'
    return $t
}

# ---- Main Form --------------------------------------------------------------
$Form = New-Object System.Windows.Forms.Form
$Form.Text = 'Call of Duty: Black Ops III - Windows PC Installer'
$Form.ClientSize = New-Object System.Drawing.Size(720, 620)
$Form.StartPosition = 'CenterScreen'
$Form.FormBorderStyle = 'FixedDialog'
$Form.MaximizeBox = $false
$Form.BackColor = $BgDark
$Form.ForeColor = $FgText
$Form.Font = New-Object System.Drawing.Font('Segoe UI', 9.25)

# Header
$Header = New-Object System.Windows.Forms.Panel
$Header.Dock = 'Top'
$Header.Height = 72
$Header.BackColor = $BgPanel
$Form.Controls.Add($Header)

$TitleFont = New-Object System.Drawing.Font('Segoe UI', 16, 'Bold')
$SubFont   = New-Object System.Drawing.Font('Segoe UI', 8.75)
$Header.Controls.Add((New-StyledLabel 'BLACK OPS III  •  PC INSTALLER' 20 11 460 30 $FgText $TitleFont))
$Header.Controls.Add((New-StyledLabel 'Bring your own Xbox 360 files — no game data is downloaded or uploaded.' 22 43 600 20 $Accent $SubFont))

$AccentBar = New-Object System.Windows.Forms.Panel
$AccentBar.Dock = 'Bottom'
$AccentBar.Height = 2
$AccentBar.BackColor = $Accent
$Header.Controls.Add($AccentBar)

# Setup Panel
$Panel = New-Object System.Windows.Forms.Panel
$Panel.Location = New-Object System.Drawing.Point(16, 86)
$Panel.Size = New-Object System.Drawing.Size(688, 206)
$Panel.BackColor = $BgPanel
$Form.Controls.Add($Panel)

# 4156091D folder
$Panel.Controls.Add((New-StyledLabel '1. Title Update & DLC folder (4156091D):' 16 14 340 22))
$TxtDlc = New-StyledText 16 38 564
$BtnBrowseDlc = New-StyledButton 'Browse...' 588 37 84 26
$Panel.Controls.AddRange(@($TxtDlc, $BtnBrowseDlc))

$LblTu5  = New-StyledLabel '• TU5 (000B0000): not checked' 18 68 210 20 $FgMuted $SubFont
$LblDlc  = New-StyledLabel '• Packs (00000002): not checked' 235 68 220 20 $FgMuted $SubFont
$LblGod  = New-StyledLabel '• GOD (00007000): not found' 462 68 210 20 $FgMuted $SubFont
$Panel.Controls.AddRange(@($LblTu5, $LblDlc, $LblGod))

# Disc / GOD path
$Panel.Controls.Add((New-StyledLabel '2. Disc Image (.iso) or GOD folder (00007000):' 16 98 420 22))
$TxtIso = New-StyledText 16 122 454
$BtnBrowseIso = New-StyledButton 'Browse .ISO' 478 121 96 26
$BtnBrowseGod = New-StyledButton 'GOD Folder' 580 121 92 26
$Panel.Controls.AddRange(@($TxtIso, $BtnBrowseIso, $BtnBrowseGod))

# Options
$Panel.Controls.Add((New-StyledLabel '3. Components:' 16 164 112 22))
$CmbTitle = New-Object System.Windows.Forms.ComboBox
$CmbTitle.DropDownStyle = 'DropDownList'
$CmbTitle.Location = New-Object System.Drawing.Point(128, 162)
$CmbTitle.Size = New-Object System.Drawing.Size(250, 26)
$CmbTitle.BackColor = $BgInput
$CmbTitle.ForeColor = $FgText
$CmbTitle.FlatStyle = 'Flat'
[void]$CmbTitle.Items.Add('Multiplayer + Zombies (Recommended)')
[void]$CmbTitle.Items.Add('Multiplayer only')
[void]$CmbTitle.Items.Add('Zombies only')
$CmbTitle.SelectedIndex = 0

$ChkShortcut = New-Object System.Windows.Forms.CheckBox
$ChkShortcut.Text = 'Create Desktop shortcut'
$ChkShortcut.Location = New-Object System.Drawing.Point(404, 163)
$ChkShortcut.Size = New-Object System.Drawing.Size(250, 24)
$ChkShortcut.ForeColor = $FgText
$ChkShortcut.BackColor = [System.Drawing.Color]::Transparent
$ChkShortcut.Checked = $true

$Panel.Controls.AddRange(@($CmbTitle, $ChkShortcut))

# Build Output
$Form.Controls.Add((New-StyledLabel 'Build Output (portable tools download automatically — no Visual Studio required):' 18 302 680 20 $FgMuted $SubFont))

$TxtLog = New-Object System.Windows.Forms.TextBox
$TxtLog.Location = New-Object System.Drawing.Point(16, 326)
$TxtLog.Size = New-Object System.Drawing.Size(688, 222)
$TxtLog.Multiline = $true
$TxtLog.ReadOnly = $true
$TxtLog.ScrollBars = 'Vertical'
$TxtLog.BackColor = [System.Drawing.Color]::FromArgb(14, 14, 18)
$TxtLog.ForeColor = [System.Drawing.Color]::FromArgb(214, 222, 232)
$TxtLog.BorderStyle = 'FixedSingle'
$TxtLog.Font = New-Object System.Drawing.Font('Consolas', 8.75)
$Form.Controls.Add($TxtLog)

# Bottom action bar
$LblStatus = New-StyledLabel 'Select your 4156091D folder (and .iso if not using GOD) to begin.' 18 556 680 20 $FgMuted $SubFont
$Form.Controls.Add($LblStatus)

$BtnInstall = New-StyledButton 'INSTALL && BUILD PC VERSION' 16 580 250 32 $true
$BtnLaunch  = New-StyledButton 'Open PC Launcher' 278 580 156 32
$BtnClose   = New-StyledButton 'Close' 604 580 100 32
$BtnLaunch.Enabled = Test-Path -LiteralPath $LauncherCmd
$Form.Controls.AddRange(@($BtnInstall, $BtnLaunch, $BtnClose))

# ---- Helpers ----------------------------------------------------------------
$script:BuildProcess = $null
$script:AutoGodUsed  = $false
$script:LogQueue     = New-Object 'System.Collections.Concurrent.ConcurrentQueue[string]'
$script:EventSubs    = @()
$script:BuildTimer   = New-Object System.Windows.Forms.Timer
$script:BuildTimer.Interval = 100

function Append-Log([string]$line) {
    if ($null -eq $line -or $TxtLog.IsDisposed) { return }
    $TxtLog.AppendText($line + "`r`n")
}

$script:BuildTimer.Add_Tick({
    $item = $null
    while ($script:LogQueue.TryDequeue([ref]$item)) {
        Append-Log $item
    }
    if ($script:BuildProcess -and $script:BuildProcess.HasExited) {
        $script:BuildTimer.Stop()
        # Drain any trailing lines queued right as process exited
        while ($script:LogQueue.TryDequeue([ref]$item)) {
            Append-Log $item
        }
        $code = $script:BuildProcess.ExitCode
        foreach ($sub in $script:EventSubs) {
            Unregister-Event -SourceIdentifier $sub.Name -ErrorAction SilentlyContinue
            Remove-Job -Id $sub.Id -Force -ErrorAction SilentlyContinue
        }
        $script:EventSubs = @()
        $BtnInstall.Enabled = $true
        $BtnBrowseDlc.Enabled = $true
        $BtnBrowseIso.Enabled = $true
        $BtnBrowseGod.Enabled = $true
        $CmbTitle.Enabled = $true
        if ($code -eq 0) {
            $LblStatus.Text = 'Build complete! Click "Open PC Launcher" to play.'
            $LblStatus.ForeColor = $OkGreen
            $BtnLaunch.Enabled = Test-Path -LiteralPath $LauncherCmd
            if ($ChkShortcut.Checked -and $BtnLaunch.Enabled) { Create-DesktopShortcut }
        } else {
            $LblStatus.Text = "Setup failed (exit code $code). Check the output above or out\logs\."
            $LblStatus.ForeColor = $ErrRed
        }
    }
})

function Update-DlcChecklist {
    $dlc = $TxtDlc.Text.Trim().Trim('"')
    if (-not $dlc -or -not (Test-Path -LiteralPath $dlc -PathType Container)) {
        $LblTu5.Text = '• TU5 (000B0000): missing'; $LblTu5.ForeColor = $FgMuted
        $LblDlc.Text = '• Packs (00000002): missing'; $LblDlc.ForeColor = $FgMuted
        $LblGod.Text = '• GOD (00007000): not found'; $LblGod.ForeColor = $FgMuted
        return
    }
    $hasTu5 = Test-Path -LiteralPath (Join-Path $dlc '000B0000') -PathType Container
    $hasDlc = Test-Path -LiteralPath (Join-Path $dlc '00000002') -PathType Container
    $godDir = Join-Path $dlc '00007000'
    $hasGod = Test-Path -LiteralPath $godDir -PathType Container

    if ($hasTu5) { $LblTu5.Text = '✓ TU5 (000B0000): found'; $LblTu5.ForeColor = $OkGreen }
    else { $LblTu5.Text = '✗ TU5 (000B0000): missing'; $LblTu5.ForeColor = $ErrRed }

    if ($hasDlc) { $LblDlc.Text = '✓ Packs (00000002): found'; $LblDlc.ForeColor = $OkGreen }
    else { $LblDlc.Text = '✗ Packs (00000002): missing'; $LblDlc.ForeColor = $WarnAmber }

    if ($hasGod) {
        $LblGod.Text = '✓ GOD (00007000): auto-detected'; $LblGod.ForeColor = $OkGreen
        if (-not $TxtIso.Text.Trim() -or $script:AutoGodUsed) {
            $TxtIso.Text = $godDir
            $script:AutoGodUsed = $true
        }
    } else {
        $LblGod.Text = '• GOD (00007000): pick .iso below'; $LblGod.ForeColor = $FgMuted
        if ($script:AutoGodUsed) {
            $TxtIso.Text = ''
            $script:AutoGodUsed = $false
        }
    }
}

function Create-DesktopShortcut {
    try {
        $desktop = [Environment]::GetFolderPath('Desktop')
        $lnkPath = Join-Path $desktop 'Call of Duty - Black Ops III.lnk'
        $shell = New-Object -ComObject WScript.Shell
        $sc = $shell.CreateShortcut($lnkPath)
        $sc.TargetPath = $LauncherCmd
        $sc.WorkingDirectory = $PcOutDir
        $sc.Description = 'Call of Duty: Black Ops III - Native PC Port Launcher'
        $sc.Save()
        Append-Log "Created Desktop shortcut: $lnkPath"
    } catch {
        Append-Log "Warning: could not create Desktop shortcut: $($_.Exception.Message)"
    }
}

# ---- Event handlers ---------------------------------------------------------
$TxtDlc.Add_TextChanged({ Update-DlcChecklist })
$TxtIso.Add_TextChanged({
    $dlc = $TxtDlc.Text.Trim().Trim('"')
    $godDir = if ($dlc) { Join-Path $dlc '00007000' } else { '' }
    if ($TxtIso.Text.Trim().Trim('"') -ne $godDir) { $script:AutoGodUsed = $false }
})

$BtnBrowseDlc.Add_Click({
    $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
    $fbd.Description = 'Select your Black Ops III 4156091D folder (containing 000B0000, 00000002, and optionally 00007000)'
    if ($TxtDlc.Text -and (Test-Path -LiteralPath $TxtDlc.Text)) { $fbd.SelectedPath = $TxtDlc.Text }
    if ($fbd.ShowDialog() -eq 'OK') {
        $TxtDlc.Text = $fbd.SelectedPath
        Update-DlcChecklist
    }
})

$BtnBrowseIso.Add_Click({
    $ofd = New-Object System.Windows.Forms.OpenFileDialog
    $ofd.Title = 'Select your Call of Duty: Black Ops III Xbox 360 disc image'
    $ofd.Filter = 'Xbox 360 ISO (*.iso)|*.iso|All files (*.*)|*.*'
    if ($ofd.ShowDialog() -eq 'OK') {
        $script:AutoGodUsed = $false
        $TxtIso.Text = $ofd.FileName
    }
})

$BtnBrowseGod.Add_Click({
    $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
    $fbd.Description = 'Select your GOD folder (00007000 or .data folder)'
    if ($TxtIso.Text -and (Test-Path -LiteralPath $TxtIso.Text -PathType Container)) { $fbd.SelectedPath = $TxtIso.Text }
    if ($fbd.ShowDialog() -eq 'OK') {
        $script:AutoGodUsed = $false
        $TxtIso.Text = $fbd.SelectedPath
    }
})

$BtnLaunch.Add_Click({
    if (Test-Path -LiteralPath $LauncherCmd) {
        Start-Process -FilePath $LauncherCmd -WorkingDirectory $PcOutDir
    }
})

$BtnClose.Add_Click({ $Form.Close() })

$BtnInstall.Add_Click({
    if ($script:BuildProcess -and -not $script:BuildProcess.HasExited) { return }
    $dlc = $TxtDlc.Text.Trim().Trim('"')
    $iso = $TxtIso.Text.Trim().Trim('"')

    if (-not $dlc -or -not (Test-Path -LiteralPath $dlc -PathType Container)) {
        [System.Windows.Forms.MessageBox]::Show('Please select your valid 4156091D folder.', 'Missing folder', 'OK', 'Warning') | Out-Null
        return
    }
    if (-not (Test-Path -LiteralPath (Join-Path $dlc '000B0000') -PathType Container)) {
        [System.Windows.Forms.MessageBox]::Show('The selected 4156091D folder is missing 000B0000 (Title Update 5).', 'Missing Title Update 5', 'OK', 'Warning') | Out-Null
        return
    }
    $autoGod = Join-Path $dlc '00007000'
    if (-not $iso -and -not (Test-Path -LiteralPath $autoGod -PathType Container)) {
        [System.Windows.Forms.MessageBox]::Show('Please select your Black Ops III .iso image or GOD folder (00007000).', 'Missing disc image', 'OK', 'Warning') | Out-Null
        return
    }

    $titleArg = switch ($CmbTitle.SelectedIndex) { 1 { 'sp' } 2 { 'mp' } default { 'both' } }
    $argList = "-NoProfile -ExecutionPolicy Bypass -File `"$SetupScript`" -Game bo3 -Build pc -Title $titleArg -Dlc `"$dlc`" -Yes"
    if ($iso -and -not $script:AutoGodUsed) {
        $argList += " -Iso `"$iso`""
    }

    $TxtLog.Clear()
    Append-Log "Starting setup: $argList"
    $BtnInstall.Enabled = $false
    $BtnBrowseDlc.Enabled = $false
    $BtnBrowseIso.Enabled = $false
    $BtnBrowseGod.Enabled = $false
    $CmbTitle.Enabled = $false
    $LblStatus.Text = 'Building Black Ops III for Windows PC... please wait (first run takes ~10-15 min).'
    $LblStatus.ForeColor = $WarnAmber

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = 'powershell.exe'
    $psi.Arguments = $argList
    $psi.WorkingDirectory = $RepoDir
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true

    $proc = New-Object System.Diagnostics.Process
    $proc.StartInfo = $psi

    $outSub = Register-ObjectEvent -InputObject $proc -EventName OutputDataReceived -MessageData $script:LogQueue -Action {
        if ($null -ne $EventArgs.Data) { $Event.MessageData.Enqueue($EventArgs.Data) }
    }
    $errSub = Register-ObjectEvent -InputObject $proc -EventName ErrorDataReceived -MessageData $script:LogQueue -Action {
        if ($null -ne $EventArgs.Data) { $Event.MessageData.Enqueue($EventArgs.Data) }
    }
    $script:EventSubs = @($outSub, $errSub)
    $script:BuildProcess = $proc
    [void]$proc.Start()
    $proc.BeginOutputReadLine()
    $proc.BeginErrorReadLine()
    $script:BuildTimer.Start()
})

$Form.Add_FormClosing({
    if ($script:BuildProcess -and -not $script:BuildProcess.HasExited) {
        $res = [System.Windows.Forms.MessageBox]::Show(
            'A build is still running. Close the installer anyway (the build process may stop)?',
            'Build in progress', 'YesNo', 'Warning')
        if ($res -ne 'Yes') { $_.Cancel = $true; return }
    }
    $script:BuildTimer.Stop()
    $script:BuildTimer.Dispose()
    foreach ($sub in $script:EventSubs) {
        Unregister-Event -SourceIdentifier $sub.Name -ErrorAction SilentlyContinue
        Remove-Job -Id $sub.Id -Force -ErrorAction SilentlyContinue
    }
})

[void]$Form.ShowDialog()
