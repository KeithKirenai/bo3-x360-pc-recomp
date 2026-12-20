# Call of Duty: Black Ops III - Native PC Launcher & Settings GUI
# Reads and writes .env beside this script (preserving any unknown keys).
# Settings marked [LIVE] apply within ~0.5s to a running bo3.exe / bo3zm.exe!
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$EnvFile   = Join-Path $ScriptDir '.env'
$MpExe     = Join-Path $ScriptDir 'bo3.exe'
$ZmExe     = Join-Path $ScriptDir 'bo3zm.exe'

# ---- Theme palette ----------------------------------------------------------
$BgDark    = [System.Drawing.Color]::FromArgb(20, 20, 24)
$BgPanel   = [System.Drawing.Color]::FromArgb(30, 31, 38)
$BgInput   = [System.Drawing.Color]::FromArgb(40, 42, 52)
$Accent    = [System.Drawing.Color]::FromArgb(255, 122, 24)
$LiveGreen = [System.Drawing.Color]::FromArgb(72, 212, 130)
$FgText    = [System.Drawing.Color]::FromArgb(236, 238, 244)
$FgMuted   = [System.Drawing.Color]::FromArgb(160, 166, 180)
$Border    = [System.Drawing.Color]::FromArgb(58, 60, 72)

# ---- .env read / write (order & unknown keys preserved) ---------------------
function Read-EnvMap {
    $map = [ordered]@{}
    $order = New-Object System.Collections.Generic.List[string]
    if (Test-Path $EnvFile) {
        foreach ($raw in [IO.File]::ReadAllLines($EnvFile)) {
            $line = $raw.Trim()
            if ($line -match '^([A-Za-z_][A-Za-z0-9_]*)=(.*)$') {
                $k = $Matches[1]; $v = $Matches[2]
                if (-not $map.Contains($k)) { [void]$order.Add($k) }
                $map[$k] = $v
            } elseif ($line -ne '') {
                [void]$order.Add($raw)
            }
        }
    }
    return @{ Map = $map; Order = $order }
}

function Write-EnvMap($envObj, [hashtable]$updates) {
    $map = $envObj.Map
    $order = $envObj.Order
    foreach ($k in $updates.Keys) {
        $v = $updates[$k]
        if ($null -eq $v -or "$v" -eq '') {
            if ($map.Contains($k)) { $map.Remove($k) }
        } else {
            if (-not $map.Contains($k)) { [void]$order.Add($k) }
            $map[$k] = "$v"
        }
    }
    $lines = New-Object System.Collections.Generic.List[string]
    $emitted = @{}
    foreach ($item in $order) {
        if ($map.Contains($item)) {
            if (-not $emitted[$item]) {
                [void]$lines.Add("$item=$($map[$item])")
                $emitted[$item] = $true
            }
        } elseif ($item -notmatch '^([A-Za-z_][A-Za-z0-9_]*)=(.*)$') {
            [void]$lines.Add($item)
        }
    }
    [IO.File]::WriteAllText($EnvFile, (($lines -join "`r`n") + "`r`n"))
}

$EnvData = Read-EnvMap
function Get-Env($k, $default = '') {
    if ($EnvData.Map.Contains($k) -and $EnvData.Map[$k] -ne '') { return $EnvData.Map[$k] }
    return $default
}

function Get-RunningGame {
    $p = Get-Process -Name 'bo3', 'bo3zm' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($p) { return $p.ProcessName }
    return $null
}

# ---- Control helpers --------------------------------------------------------
function New-StyledLabel($text, $x, $y, $w = 225, $h = 24, $color = $FgText, $font = $null) {
    $l = New-Object System.Windows.Forms.Label
    $l.Text = $text
    $l.Location = New-Object System.Drawing.Point($x, $y)
    $l.Size = New-Object System.Drawing.Size($w, $h)
    $l.ForeColor = $color
    $l.BackColor = [System.Drawing.Color]::Transparent
    if ($font) { $l.Font = $font }
    return $l
}

function New-StyledCombo($items, $x, $y, $w = 200) {
    $c = New-Object System.Windows.Forms.ComboBox
    $c.DropDownStyle = 'DropDownList'
    $c.Location = New-Object System.Drawing.Point($x, $y)
    $c.Size = New-Object System.Drawing.Size($w, 26)
    $c.BackColor = $BgInput
    $c.ForeColor = $FgText
    $c.FlatStyle = 'Flat'
    foreach ($it in $items) { [void]$c.Items.Add($it) }
    return $c
}

function New-StyledCheck($text, $x, $y, $w = 280) {
    $cb = New-Object System.Windows.Forms.CheckBox
    $cb.Text = $text
    $cb.Location = New-Object System.Drawing.Point($x, $y)
    $cb.Size = New-Object System.Drawing.Size($w, 24)
    $cb.ForeColor = $FgText
    $cb.BackColor = [System.Drawing.Color]::Transparent
    return $cb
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

# ---- Main Form --------------------------------------------------------------
$Form = New-Object System.Windows.Forms.Form
$Form.Text = 'Call of Duty: Black Ops III - PC Launcher & Settings'
$Form.ClientSize = New-Object System.Drawing.Size(680, 610)
$Form.StartPosition = 'CenterScreen'
$Form.FormBorderStyle = 'FixedDialog'
$Form.MaximizeBox = $false
$Form.BackColor = $BgDark
$Form.ForeColor = $FgText
$Form.Font = New-Object System.Drawing.Font('Segoe UI', 9.25)

# Header
$Header = New-Object System.Windows.Forms.Panel
$Header.Dock = 'Top'
$Header.Height = 68
$Header.BackColor = $BgPanel
$Form.Controls.Add($Header)

$TitleFont = New-Object System.Drawing.Font('Segoe UI', 16, 'Bold')
$SubFont   = New-Object System.Drawing.Font('Segoe UI', 8.75)
$Header.Controls.Add((New-StyledLabel 'BLACK OPS III' 20 11 320 30 $FgText $TitleFont))
$Header.Controls.Add((New-StyledLabel 'Native PC Port (Vulkan)  •  Extended Settings & Live Reload' 22 41 420 20 $Accent $SubFont))

$LblRunState = New-StyledLabel '● Game stopped' 440 24 220 22 $FgMuted
$LblRunState.TextAlign = 'MiddleRight'
$Header.Controls.Add($LblRunState)

$AccentBar = New-Object System.Windows.Forms.Panel
$AccentBar.Dock = 'Bottom'
$AccentBar.Height = 2
$AccentBar.BackColor = $Accent
$Header.Controls.Add($AccentBar)

# Tabs
$Tabs = New-Object System.Windows.Forms.TabControl
$Tabs.Location = New-Object System.Drawing.Point(16, 82)
$Tabs.Size = New-Object System.Drawing.Size(648, 442)
$Form.Controls.Add($Tabs)

$TabGfx  = New-Object System.Windows.Forms.TabPage; $TabGfx.Text  = '  Graphics  ';             $TabGfx.BackColor  = $BgPanel; $Tabs.TabPages.Add($TabGfx)
$TabPerf = New-Object System.Windows.Forms.TabPage; $TabPerf.Text = '  Performance & Adv  ';    $TabPerf.BackColor = $BgPanel; $Tabs.TabPages.Add($TabPerf)
$TabCtrl = New-Object System.Windows.Forms.TabPage; $TabCtrl.Text = '  Controls & Game  ';      $TabCtrl.BackColor = $BgPanel; $Tabs.TabPages.Add($TabCtrl)
$TabNet  = New-Object System.Windows.Forms.TabPage; $TabNet.Text  = '  Online & Paths  ';       $TabNet.BackColor  = $BgPanel; $Tabs.TabPages.Add($TabNet)

# ---- Graphics Tab -----------------------------------------------------------
$TabGfx.Controls.Add((New-StyledLabel 'Presets:' 18 16 62 24 $FgMuted))
$BtnPrePotato  = New-StyledButton 'Potato (360p)'    80 12 102 28
$BtnPreLow     = New-StyledButton 'Low (540p)'      188 12 92 28
$BtnPreConsole = New-StyledButton 'Console (720p)'  286 12 108 28
$BtnPreBal     = New-StyledButton 'Balanced (120)'  400 12 108 28
$BtnPreBest    = New-StyledButton 'Best (1440p)'    514 12 110 28
$TabGfx.Controls.AddRange(@($BtnPrePotato, $BtnPreLow, $BtnPreConsole, $BtnPreBal, $BtnPreBest))

$y = 54
$TabGfx.Controls.Add((New-StyledLabel 'Base render resolution' 18 $y 215 24))
$RenderChoices = @('1280x720 (Console)', '1024x576', '960x540 (Low)', '800x448 (Very Low)', '640x360 (Potato)')
$RenderValues  = @('', '1024x576', '960x540', '800x448', '640x360')
$CmbRender = New-StyledCombo $RenderChoices 238 ($y - 2) 200
$TabGfx.Controls.Add($CmbRender)

$y += 34
$TabGfx.Controls.Add((New-StyledLabel 'Resolution multiplier' 18 $y 215 24))
$CmbScale = New-StyledCombo @('1x (Use Base Render)', '2x (1440p)', '3x (4K)') 238 ($y - 2) 200
$TabGfx.Controls.Add($CmbScale)

$y += 34
$TabGfx.Controls.Add((New-StyledLabel '3D scene scale (HUD stays sharp)' 18 $y 215 24))
$SceneChoices = @('100% (Console)', 'Dynamic (Auto)', 'Fixed 84%', 'Fixed 76%', 'Fixed 70%', 'Fixed 64%', 'Fixed 58%', 'Fixed 50%', 'Fixed 42%', 'Fixed 35% (Lowest)')
$SceneShares  = @('', 'auto', '84', '76', '70', '64', '58', '50', '42', '35')
$CmbScene = New-StyledCombo $SceneChoices 238 ($y - 2) 200
$TabGfx.Controls.Add($CmbScene)

$y += 34
$TabGfx.Controls.Add((New-StyledLabel 'FPS limit  [LIVE]' 18 $y 215 24 $LiveGreen))
$FpsChoices = @('20 (Ultra Low)', '25', '30', '40', '45', '60 (Console)', '90', '120', '144', '165', '240', '0 (Uncapped)')
$FpsValues  = @('20', '25', '30', '40', '45', '60', '90', '120', '144', '165', '240', '0')
$CmbFps = New-StyledCombo $FpsChoices 238 ($y - 2) 200
$TabGfx.Controls.Add($CmbFps)

$y += 34
$TabGfx.Controls.Add((New-StyledLabel 'Sun shadows  [LIVE]' 18 $y 215 24 $LiveGreen))
$CmbShadows = New-StyledCombo @('On', 'Off (Faster)') 238 ($y - 2) 200
$TabGfx.Controls.Add($CmbShadows)

$y += 34
$TabGfx.Controls.Add((New-StyledLabel 'Shadow map scale' 18 $y 215 24))
$CmbShadowScale = New-StyledCombo @('1x (Console)', '2x', '3x', '4x') 238 ($y - 2) 200
$TabGfx.Controls.Add($CmbShadowScale)

$y += 34
$TabGfx.Controls.Add((New-StyledLabel 'Anisotropic filtering' 18 $y 215 24))
$CmbAniso = New-StyledCombo @('Console (Default)', '2x', '4x', '8x', '16x') 238 ($y - 2) 200
$TabGfx.Controls.Add($CmbAniso)

$y += 34
$TabGfx.Controls.Add((New-StyledLabel 'Anti-aliasing (MSAA)' 18 $y 215 24))
$CmbMsaa = New-StyledCombo @('Console (Default)', 'Off (Faster)', '2x', '4x', '8x') 238 ($y - 2) 200
$TabGfx.Controls.Add($CmbMsaa)

$y += 36
$LblSharpen = New-StyledLabel 'Sharpening (RCAS): 0%  [LIVE]' 18 $y 218 24 $LiveGreen
$TabGfx.Controls.Add($LblSharpen)
$TrkSharpen = New-Object System.Windows.Forms.TrackBar
$TrkSharpen.Minimum = 0; $TrkSharpen.Maximum = 100; $TrkSharpen.TickFrequency = 10
$TrkSharpen.Location = New-Object System.Drawing.Point(236, ($y - 4))
$TrkSharpen.Size = New-Object System.Drawing.Size(204, 32)
$TrkSharpen.BackColor = $BgPanel
$TrkSharpen.Add_Scroll({ $LblSharpen.Text = "Sharpening (RCAS): $($TrkSharpen.Value)%  [LIVE]" })
$TabGfx.Controls.Add($TrkSharpen)

# Right column checkboxes
$ChkFullscreen = New-StyledCheck 'Borderless fullscreen' 456 56 175
$ChkStretch    = New-StyledCheck 'Stretch to fill window' 456 90 175
$Chk43         = New-StyledCheck '4:3 picture shape' 456 124 175
$TabGfx.Controls.AddRange(@($ChkFullscreen, $ChkStretch, $Chk43))

# Keep MW2_SCALE > 1 mutually exclusive with lowered MW2_RENDER / MW2_SCENE_SHARE
$CmbScale.Add_SelectedIndexChanged({
    if ($CmbScale.SelectedIndex -gt 0) {
        $CmbRender.SelectedIndex = 0
        $CmbScene.SelectedIndex = 0
    }
})
$CmbRender.Add_SelectedIndexChanged({
    if ($CmbRender.SelectedIndex -gt 0 -and $CmbScale.SelectedIndex -gt 0) { $CmbScale.SelectedIndex = 0 }
})
$CmbScene.Add_SelectedIndexChanged({
    if ($CmbScene.SelectedIndex -gt 0 -and $CmbScale.SelectedIndex -gt 0) { $CmbScale.SelectedIndex = 0 }
})

$NoteGfx = New-StyledLabel 'Green [LIVE] options apply immediately while the game is running when you click Apply / Save. Other graphics options apply on next launch.' 18 374 606 34 $FgMuted $SubFont
$TabGfx.Controls.Add($NoteGfx)

# ---- Performance & Advanced Tab ---------------------------------------------
$y = 24
$TabPerf.Controls.Add((New-StyledLabel 'Texture cache budget  [LIVE]' 18 $y 225 24 $LiveGreen))
$TexChoices = @('Auto (Default)', '64 MB (Minimum)', '128 MB (Very Low)', '256 MB (Low)', '512 MB', '1024 MB', '2048 MB', '4096 MB')
$TexValues  = @('', '64', '128', '256', '512', '1024', '2048', '4096')
$CmbTex = New-StyledCombo $TexChoices 250 ($y - 2) 210
$TabPerf.Controls.Add($CmbTex)

$y += 38
$TabPerf.Controls.Add((New-StyledLabel 'Busy-wait yield sleep (CPU)' 18 $y 225 24))
$YieldChoices = @('0 us (Fastest / Default PC)', '50 us (Balanced)', '100 us (Lower CPU usage)')
$YieldValues  = @('', '50', '100')
$CmbYield = New-StyledCombo $YieldChoices 250 ($y - 2) 210
$TabPerf.Controls.Add($CmbYield)

$y += 44
$ChkAdaptive = New-StyledCheck 'Adaptive FPS governor (MW2_FPS_AUTO)  [LIVE]' 18 $y 380
$ChkAdaptive.ForeColor = $LiveGreen
$y += 32
$ChkAsyncPipe = New-StyledCheck 'Compile shaders in background (MW2_ASYNC_PIPELINES)' 18 $y 420
$y += 32
$ChkParallelPipe = New-StyledCheck 'Parallel pipeline compilation (MW2_PARALLEL_PIPELINES)' 18 $y 420
$y += 32
$ChkKnownPipe = New-StyledCheck 'Warm up known pipelines on load (MW2_KNOWN_PIPELINES)' 18 $y 420
$y += 32
$ChkNoAudio = New-StyledCheck 'Disable audio playback (MW2_NO_AUDIO)' 18 $y 380
$y += 32
$ChkReport = New-StyledCheck 'Write end-of-run performance report (MW2_REPORT)' 18 $y 420
$y += 32
$ChkReportSec = New-StyledCheck 'Log per-second FPS / GPU timings (MW2_REPORT_SECONDS)' 18 $y 420

$TabPerf.Controls.AddRange(@($ChkAdaptive, $ChkAsyncPipe, $ChkParallelPipe, $ChkKnownPipe, $ChkNoAudio, $ChkReport, $ChkReportSec))

$NotePerf = New-StyledLabel 'For the lowest-end PCs: choose the Potato (360p) preset on Graphics, lower Texture Cache to 128 MB, and enable Async Shaders.' 18 374 606 34 $FgMuted $SubFont
$TabPerf.Controls.Add($NotePerf)

# ---- Controls & Game Tab ----------------------------------------------------
$y = 26
$ChkMouse = New-StyledCheck 'Enable mouse look & menu pointer' 18 $y 340
$TabCtrl.Controls.Add($ChkMouse)

$y += 40
$LblSens = New-StyledLabel 'Mouse sensitivity: 5.0  [LIVE]' 18 $y 225 24 $LiveGreen
$TabCtrl.Controls.Add($LblSens)
$TrkSens = New-Object System.Windows.Forms.TrackBar
$TrkSens.Minimum = 2; $TrkSens.Maximum = 40; $TrkSens.TickFrequency = 2  # 0.5 steps (1.0 .. 20.0)
$TrkSens.Location = New-Object System.Drawing.Point(246, ($y - 4))
$TrkSens.Size = New-Object System.Drawing.Size(260, 32)
$TrkSens.BackColor = $BgPanel
$TrkSens.Add_Scroll({ $LblSens.Text = "Mouse sensitivity: $([math]::Round($TrkSens.Value / 2.0, 1).ToString('0.0'))  [LIVE]" })
$TabCtrl.Controls.Add($TrkSens)

$y += 48
$ChkUnlockAll = New-StyledCheck 'Unlock everything (all weapons, items, etc.)' 18 $y 380
$TabCtrl.Controls.Add($ChkUnlockAll)

$y += 44
$TabCtrl.Controls.Add((New-StyledLabel 'Game language / locale' 18 $y 215 24))
$LangOptions = @(
    @{ Label = 'Default (English - US)';      Lang = '';   Loc = '' },
    @{ Label = 'English (US)';                Lang = '1';  Loc = '36' },
    @{ Label = 'Spanish (Spain)';             Lang = '5';  Loc = '31' },
    @{ Label = 'Spanish (Mexico / LatAm)';    Lang = '5';  Loc = '22' },
    @{ Label = 'French';                      Lang = '4';  Loc = '12' },
    @{ Label = 'German';                      Lang = '3';  Loc = '14' },
    @{ Label = 'Italian';                     Lang = '6';  Loc = '17' },
    @{ Label = 'Portuguese (Brazil)';         Lang = '9';  Loc = '3' },
    @{ Label = 'Polish';                      Lang = '11'; Loc = '27' },
    @{ Label = 'Russian';                     Lang = '12'; Loc = '29' }
)
$CmbLang = New-StyledCombo ($LangOptions | ForEach-Object { $_.Label }) 246 ($y - 2) 246
$TabCtrl.Controls.Add($CmbLang)

$y += 62
$HotkeysText = "In-game hotkeys:`r`n  •  F8  —  Toggle borderless fullscreen / windowed`r`n  •  F2  —  Release or recapture the mouse cursor`r`n  •  Alt+Tab  —  Automatically releases the mouse`r`n`r`nTip: Keep this window open while playing to tweak [LIVE] options on the fly!"
$TabCtrl.Controls.Add((New-StyledLabel $HotkeysText 18 $y 590 120 $FgMuted))

# ---- Online & Paths Tab -----------------------------------------------------
$y = 26
$TabNet.Controls.Add((New-StyledLabel 'Player name (max 15 chars)' 18 $y 215 24))
$TxtName = New-Object System.Windows.Forms.TextBox
$TxtName.Location = New-Object System.Drawing.Point(242, ($y - 2)); $TxtName.Size = New-Object System.Drawing.Size(270, 26)
$TxtName.MaxLength = 15; $TxtName.BackColor = $BgInput; $TxtName.ForeColor = $FgText; $TxtName.BorderStyle = 'FixedSingle'
$TabNet.Controls.Add($TxtName)

$y += 40
$TabNet.Controls.Add((New-StyledLabel 'Network mode' 18 $y 215 24))
$CmbNet = New-StyledCombo @('server (Online relay)', 'lan (Local network)', 'none (Offline)') 242 ($y - 2) 270
$TabNet.Controls.Add($CmbNet)

$y += 40
$TabNet.Controls.Add((New-StyledLabel 'Relay server' 18 $y 215 24))
$TxtServer = New-Object System.Windows.Forms.TextBox
$TxtServer.Location = New-Object System.Drawing.Point(242, ($y - 2)); $TxtServer.Size = New-Object System.Drawing.Size(270, 26)
$TxtServer.BackColor = $BgInput; $TxtServer.ForeColor = $FgText; $TxtServer.BorderStyle = 'FixedSingle'
$TabNet.Controls.Add($TxtServer)

$y += 44
$TabNet.Controls.Add((New-StyledLabel 'DLC / TU5 folder (4156091D)' 18 $y 215 24))
$TxtDlc = New-Object System.Windows.Forms.TextBox
$TxtDlc.Location = New-Object System.Drawing.Point(242, ($y - 2)); $TxtDlc.Size = New-Object System.Drawing.Size(288, 26)
$TxtDlc.BackColor = $BgInput; $TxtDlc.ForeColor = $FgText; $TxtDlc.BorderStyle = 'FixedSingle'
$TabNet.Controls.Add($TxtDlc)
$BtnBrowseDlc = New-StyledButton 'Browse...' 536 ($y - 3) 84 26
$BtnBrowseDlc.Add_Click({
    $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
    $fbd.Description = 'Select your Black Ops III 4156091D folder'
    if ($TxtDlc.Text -and (Test-Path $TxtDlc.Text)) { $fbd.SelectedPath = $TxtDlc.Text }
    if ($fbd.ShowDialog() -eq 'OK') { $TxtDlc.Text = $fbd.SelectedPath }
})
$TabNet.Controls.Add($BtnBrowseDlc)

$y += 44
$TabNet.Controls.Add((New-StyledLabel 'Log file' 18 $y 215 24))
$TxtLog = New-Object System.Windows.Forms.TextBox
$TxtLog.Location = New-Object System.Drawing.Point(242, ($y - 2)); $TxtLog.Size = New-Object System.Drawing.Size(270, 26)
$TxtLog.BackColor = $BgInput; $TxtLog.ForeColor = $FgText; $TxtLog.BorderStyle = 'FixedSingle'
$TabNet.Controls.Add($TxtLog)

# ---- Load values from .env into controls ------------------------------------
$renVal = Get-Env 'MW2_RENDER' ''
$ri = [array]::IndexOf($RenderValues, $renVal)
$CmbRender.SelectedIndex = if ($ri -ge 0) { $ri } else { 0 }

$scaleVal = Get-Env 'MW2_SCALE' '1'
$CmbScale.SelectedIndex = switch ($scaleVal) { '2' { 1 } '3' { 2 } default { 0 } }

if ((Get-Env 'MW2_SCENE_DYNAMIC' '0') -eq '1') {
    $CmbScene.SelectedIndex = 1
} else {
    $scVal = Get-Env 'MW2_SCENE_SHARE' ''
    $si = [array]::IndexOf($SceneShares, $scVal)
    $CmbScene.SelectedIndex = if ($si -ge 0) { $si } else { 0 }
}

$fpsVal = Get-Env 'MW2_FPS_LIMIT' '60'
$fi = [array]::IndexOf($FpsValues, $fpsVal)
$CmbFps.SelectedIndex = if ($fi -ge 0) { $fi } else { 5 }

$CmbShadows.SelectedIndex = if ((Get-Env 'MW2_SHADOWS' '1') -eq '0') { 1 } else { 0 }

$ssVal = Get-Env 'MW2_SHADOW_SCALE' '1'
$CmbShadowScale.SelectedIndex = switch ($ssVal) { '2' { 1 } '3' { 2 } '4' { 3 } default { 0 } }

$anisoVal = Get-Env 'MW2_ANISOTROPY' ''
$CmbAniso.SelectedIndex = switch ($anisoVal) { '2' { 1 } '4' { 2 } '8' { 3 } '16' { 4 } default { 0 } }

if ((Get-Env 'MW2_NO_MSAA' '0') -eq '1') { $CmbMsaa.SelectedIndex = 1 }
else {
    $msaaVal = Get-Env 'MW2_MSAA' ''
    $CmbMsaa.SelectedIndex = switch ($msaaVal) { '2' { 2 } '4' { 3 } '8' { 4 } default { 0 } }
}

$sharpenVal = 0; [void][int]::TryParse((Get-Env 'MW2_SHARPEN' '0'), [ref]$sharpenVal)
$TrkSharpen.Value = [Math]::Max(0, [Math]::Min(100, $sharpenVal))
$LblSharpen.Text = "Sharpening (RCAS): $($TrkSharpen.Value)%  [LIVE]"

$ChkFullscreen.Checked = (Get-Env 'MW2_FULLSCREEN' '0') -eq '1'
$ChkStretch.Checked    = (Get-Env 'MW2_STRETCH' '0') -eq '1'
$Chk43.Checked         = (Get-Env 'MW2_PICTURE_43' '0') -eq '1'

$texVal = Get-Env 'MW2_TEXTURE_BUDGET_MB' ''
$ti = [array]::IndexOf($TexValues, $texVal)
$CmbTex.SelectedIndex = if ($ti -ge 0) { $ti } else { 0 }

$yVal = Get-Env 'MW2_YIELD_SLEEP_US' ''
$yi = [array]::IndexOf($YieldValues, $yVal)
$CmbYield.SelectedIndex = if ($yi -ge 0) { $yi } else { 0 }

$ChkAdaptive.Checked     = (Get-Env 'MW2_FPS_AUTO' '0') -eq '1'
$ChkAsyncPipe.Checked    = (Get-Env 'MW2_ASYNC_PIPELINES' '0') -eq '1'
$ChkParallelPipe.Checked = (Get-Env 'MW2_PARALLEL_PIPELINES' '0') -eq '1'
$ChkKnownPipe.Checked    = (Get-Env 'MW2_KNOWN_PIPELINES' '0') -eq '1'
$ChkNoAudio.Checked      = (Get-Env 'MW2_NO_AUDIO' '0') -eq '1'
$ChkReport.Checked       = (Get-Env 'MW2_REPORT' '0') -eq '1'
$ChkReportSec.Checked    = (Get-Env 'MW2_REPORT_SECONDS' '0') -eq '1'

$ChkMouse.Checked = (Get-Env 'MW2_MOUSE' '1') -ne '0'
$sensRaw = 5.0; [void][double]::TryParse((Get-Env 'MW2_MOUSE_SENSITIVITY' '5'), [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$sensRaw)
$TrkSens.Value = [Math]::Max(2, [Math]::Min(40, [int][Math]::Round($sensRaw * 2.0)))
$LblSens.Text = "Mouse sensitivity: $([math]::Round($TrkSens.Value / 2.0, 1).ToString('0.0'))  [LIVE]"

$ChkUnlockAll.Checked = (Get-Env 'MW2_UNLOCK_ALL' '1') -ne '0'

$curLang = Get-Env 'MW2_LANGUAGE' ''; $curLoc = Get-Env 'MW2_LOCALE' ''
$CmbLang.SelectedIndex = 0
for ($i = 0; $i -lt $LangOptions.Count; $i++) {
    if ($LangOptions[$i].Lang -eq $curLang -and $curLang -ne '') {
        $CmbLang.SelectedIndex = $i
        if ($LangOptions[$i].Loc -eq $curLoc) { break }
    }
}

$TxtName.Text   = Get-Env 'MW2_NAME' 'Player'
$netVal = Get-Env 'MW2_NETWORK' 'server'
$CmbNet.SelectedIndex = switch ($netVal) { 'lan' { 1 } 'none' { 2 } default { 0 } }
$TxtServer.Text = Get-Env 'MW2_SERVER' 'mw3.yassin.app:3074'
$TxtDlc.Text    = Get-Env 'MW2_DLC_DIR' ''
$TxtLog.Text    = Get-Env 'MW2_LOG_FILE' 'bo3.log'

# ---- Presets ----------------------------------------------------------------
$BtnPrePotato.Add_Click({
    $CmbScale.SelectedIndex = 0
    $CmbRender.SelectedIndex = 4       # 640x360
    $CmbScene.SelectedIndex = 7        # Fixed 50%
    $CmbFps.SelectedIndex = 2          # 30
    $CmbShadows.SelectedIndex = 1      # Off
    $CmbShadowScale.SelectedIndex = 0
    $CmbAniso.SelectedIndex = 0
    $CmbMsaa.SelectedIndex = 1         # Off
    $CmbTex.SelectedIndex = 2          # 128 MB
    $TrkSharpen.Value = 0; $LblSharpen.Text = 'Sharpening (RCAS): 0%  [LIVE]'
    $ChkAsyncPipe.Checked = $true
})
$BtnPreLow.Add_Click({
    $CmbScale.SelectedIndex = 0
    $CmbRender.SelectedIndex = 2       # 960x540
    $CmbScene.SelectedIndex = 4        # Fixed 70%
    $CmbFps.SelectedIndex = 5          # 60
    $CmbShadows.SelectedIndex = 1      # Off
    $CmbShadowScale.SelectedIndex = 0
    $CmbAniso.SelectedIndex = 1        # 2x
    $CmbMsaa.SelectedIndex = 1         # Off
    $CmbTex.SelectedIndex = 3          # 256 MB
    $TrkSharpen.Value = 0; $LblSharpen.Text = 'Sharpening (RCAS): 0%  [LIVE]'
    $ChkAsyncPipe.Checked = $true
})
$BtnPreConsole.Add_Click({
    $CmbScale.SelectedIndex = 0
    $CmbRender.SelectedIndex = 0       # 1280x720
    $CmbScene.SelectedIndex = 0        # 100%
    $CmbFps.SelectedIndex = 5          # 60
    $CmbShadows.SelectedIndex = 0      # On
    $CmbShadowScale.SelectedIndex = 0
    $CmbAniso.SelectedIndex = 0
    $CmbMsaa.SelectedIndex = 0
    $CmbTex.SelectedIndex = 0
    $TrkSharpen.Value = 0; $LblSharpen.Text = 'Sharpening (RCAS): 0%  [LIVE]'
    $ChkAsyncPipe.Checked = $false
})
$BtnPreBal.Add_Click({
    $CmbScale.SelectedIndex = 0
    $CmbRender.SelectedIndex = 0
    $CmbScene.SelectedIndex = 0
    $CmbFps.SelectedIndex = 7          # 120
    $CmbShadows.SelectedIndex = 0
    $CmbShadowScale.SelectedIndex = 0
    $CmbAniso.SelectedIndex = 3        # 8x
    $CmbMsaa.SelectedIndex = 0
    $CmbTex.SelectedIndex = 0
    $TrkSharpen.Value = 25; $LblSharpen.Text = 'Sharpening (RCAS): 25%  [LIVE]'
    $ChkAsyncPipe.Checked = $true
})
$BtnPreBest.Add_Click({
    $CmbRender.SelectedIndex = 0
    $CmbScene.SelectedIndex = 0
    $CmbScale.SelectedIndex = 1        # 2x (1440p)
    $CmbFps.SelectedIndex = 7          # 120
    $CmbShadows.SelectedIndex = 0
    $CmbShadowScale.SelectedIndex = 1  # 2x
    $CmbAniso.SelectedIndex = 4        # 16x
    $CmbMsaa.SelectedIndex = 0
    $CmbTex.SelectedIndex = 6          # 2048 MB
    $TrkSharpen.Value = 40; $LblSharpen.Text = 'Sharpening (RCAS): 40%  [LIVE]'
    $ChkAsyncPipe.Checked = $true
})

# ---- Save / Apply helper ----------------------------------------------------
function Save-Settings {
    $scale = switch ($CmbScale.SelectedIndex) { 1 { '2' } 2 { '3' } default { '' } }
    $render = if ($scale -ne '') { '' } else { $RenderValues[$CmbRender.SelectedIndex] }
    $sceneVal = $SceneShares[$CmbScene.SelectedIndex]
    $sceneDyn = if ($scale -eq '' -and $sceneVal -eq 'auto') { '1' } else { '' }
    $sceneShare = if ($scale -eq '' -and $sceneVal -ne '' -and $sceneVal -ne 'auto') { $sceneVal } else { '' }

    $fps    = $FpsValues[$CmbFps.SelectedIndex]
    $shd    = if ($CmbShadows.SelectedIndex -eq 1) { '0' } else { '1' }
    $shdSc  = switch ($CmbShadowScale.SelectedIndex) { 1 { '2' } 2 { '3' } 3 { '4' } default { '' } }
    $aniso  = switch ($CmbAniso.SelectedIndex) { 1 { '2' } 2 { '4' } 3 { '8' } 4 { '16' } default { '' } }
    $noMsaa = if ($CmbMsaa.SelectedIndex -eq 1) { '1' } else { '' }
    $msaa   = switch ($CmbMsaa.SelectedIndex) { 2 { '2' } 3 { '4' } 4 { '8' } default { '' } }
    $tex    = $TexValues[$CmbTex.SelectedIndex]
    $yld    = $YieldValues[$CmbYield.SelectedIndex]
    $net    = switch ($CmbNet.SelectedIndex) { 1 { 'lan' } 2 { 'none' } default { 'server' } }
    $langOpt = $LangOptions[$CmbLang.SelectedIndex]
    $sensOut = [math]::Round($TrkSens.Value / 2.0, 1).ToString('0.0', [System.Globalization.CultureInfo]::InvariantCulture)

    $updates = @{
        MW2_RENDER             = $render
        MW2_SCALE              = $scale
        MW2_SCENE_DYNAMIC      = $sceneDyn
        MW2_SCENE_SHARE        = $sceneShare
        MW2_FPS_LIMIT          = $fps
        MW2_ADAPTIVE           = $(if ($ChkAdaptive.Checked) { '1' } else { '' })
        MW2_FPS_AUTO           = $(if ($ChkAdaptive.Checked) { '1' } else { '' })
        MW2_SHADOWS            = $shd
        MW2_SHADOW_SCALE       = $shdSc
        MW2_ANISOTROPY         = $aniso
        MW2_NO_MSAA            = $noMsaa
        MW2_MSAA               = $msaa
        MW2_SHARPEN            = $(if ($TrkSharpen.Value -gt 0) { "$($TrkSharpen.Value)" } else { '' })
        MW2_TEXTURE_BUDGET_MB  = $tex
        MW2_YIELD_SLEEP_US     = $yld
        MW2_FULLSCREEN         = $(if ($ChkFullscreen.Checked) { '1' } else { '0' })
        MW2_STRETCH            = $(if ($ChkStretch.Checked) { '1' } else { '' })
        MW2_PICTURE_43         = $(if ($Chk43.Checked) { '1' } else { '' })
        MW2_ASYNC_PIPELINES    = $(if ($ChkAsyncPipe.Checked) { '1' } else { '' })
        MW2_PARALLEL_PIPELINES = $(if ($ChkParallelPipe.Checked) { '1' } else { '' })
        MW2_KNOWN_PIPELINES    = $(if ($ChkKnownPipe.Checked) { '1' } else { '' })
        MW2_NO_AUDIO           = $(if ($ChkNoAudio.Checked) { '1' } else { '' })
        MW2_REPORT             = $(if ($ChkReport.Checked) { '1' } else { '' })
        MW2_REPORT_SECONDS     = $(if ($ChkReportSec.Checked) { '1' } else { '' })
        MW2_MOUSE              = $(if ($ChkMouse.Checked) { '' } else { '0' })
        MW2_MOUSE_SENSITIVITY  = $(if ($sensOut -ne '5.0') { $sensOut } else { '' })
        MW2_UNLOCK_ALL         = $(if ($ChkUnlockAll.Checked) { '1' } else { '0' })
        MW2_LANGUAGE           = $langOpt.Lang
        MW2_LOCALE             = $langOpt.Loc
        MW2_NAME               = $TxtName.Text.Trim()
        MW2_NETWORK            = $net
        MW2_SERVER             = $TxtServer.Text.Trim()
        MW2_DLC_DIR            = $TxtDlc.Text.Trim()
        MW2_LOG_FILE           = $TxtLog.Text.Trim()
    }
    Write-EnvMap $script:EnvData $updates
    $running = Get-RunningGame
    if ($running) {
        $script:LblStatus.Text = "Saved at $(Get-Date -Format 'HH:mm:ss') — [LIVE] options sent to running $running.exe!"
        $script:LblStatus.ForeColor = $LiveGreen
    } else {
        $script:LblStatus.Text = "Saved settings to .env at $(Get-Date -Format 'HH:mm:ss')."
        $script:LblStatus.ForeColor = $FgMuted
    }
}

# ---- Bottom action bar ------------------------------------------------------
$LblStatus = New-StyledLabel 'Ready.' 18 532 640 20 $FgMuted $SubFont
$Form.Controls.Add($LblStatus)

$BtnMP   = New-StyledButton 'PLAY MULTIPLAYER' 16 558 172 40 $true
$BtnZM   = New-StyledButton 'PLAY ZOMBIES'     196 558 150 40 $true
$BtnSave = New-StyledButton 'Apply / Save'     354 558 128 40
$BtnLog  = New-StyledButton 'View Log'         490 558 88 40
$BtnEnv  = New-StyledButton '.env'             586 558 78 40

$BtnSave.Add_Click({ Save-Settings })
$BtnMP.Add_Click({
    Save-Settings
    if (-not (Test-Path $MpExe)) { [System.Windows.Forms.MessageBox]::Show("Missing $MpExe", 'Error') | Out-Null; return }
    Start-Process -FilePath $MpExe -ArgumentList 'game\default.xex', 'game' -WorkingDirectory $ScriptDir
    $LblStatus.Text = 'Launched Multiplayer.'
})
$BtnZM.Add_Click({
    Save-Settings
    if (-not (Test-Path $ZmExe)) { [System.Windows.Forms.MessageBox]::Show("Missing $ZmExe", 'Error') | Out-Null; return }
    Start-Process -FilePath $ZmExe -ArgumentList 'game\default_zm.xex', 'game' -WorkingDirectory $ScriptDir
    $LblStatus.Text = 'Launched Zombies.'
})
$BtnLog.Add_Click({
    $logName = if ($TxtLog.Text.Trim()) { $TxtLog.Text.Trim() } else { 'bo3.log' }
    $logPath = Join-Path $ScriptDir $logName
    if (Test-Path $logPath) { Start-Process notepad.exe -ArgumentList "`"$logPath`"" }
    else { [System.Windows.Forms.MessageBox]::Show("No log file found yet at $logPath", 'Log') | Out-Null }
})
$BtnEnv.Add_Click({
    Save-Settings
    Start-Process notepad.exe -ArgumentList "`"$EnvFile`""
})

$Form.Controls.AddRange(@($BtnMP, $BtnZM, $BtnSave, $BtnLog, $BtnEnv))

# ---- Running-game live status timer -----------------------------------------
$Timer = New-Object System.Windows.Forms.Timer
$Timer.Interval = 2000
$UpdateRunState = {
    $r = Get-RunningGame
    if ($r) {
        $LblRunState.Text = "● $r.exe running (LIVE)"
        $LblRunState.ForeColor = $LiveGreen
    } else {
        $LblRunState.Text = '● Game stopped'
        $LblRunState.ForeColor = $FgMuted
    }
}
$Timer.Add_Tick($UpdateRunState)
& $UpdateRunState
$Timer.Start()
$Form.Add_FormClosed({ $Timer.Stop(); $Timer.Dispose() })

[void]$Form.ShowDialog()
