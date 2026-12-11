# Windows PowerShell 5.1 or PowerShell 7 on Windows
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$form = New-Object Windows.Forms.Form
$form.Text = 'CHANAKYA OS | Desktop commands'
$form.ClientSize = New-Object Drawing.Size(620,490)
$form.StartPosition = 'CenterScreen'
$form.BackColor = [Drawing.Color]::FromArgb(9,22,33)
$form.ForeColor = [Drawing.Color]::White
$form.Font = New-Object Drawing.Font('Segoe UI',10)
function Add-Field($label,$top,$height=27) {
    $caption = New-Object Windows.Forms.Label
    $caption.Text = $label
    $caption.SetBounds(20,$top,580,22)
    $form.Controls.Add($caption)
    $field = New-Object Windows.Forms.TextBox
    $field.Multiline = $height -gt 27
    $field.SetBounds(20,($top+23),580,$height)
    $form.Controls.Add($field)
    return $field
}
function Add-Button($label,$top,$action) {
    $button = New-Object Windows.Forms.Button
    $button.Text = $label
    $button.SetBounds(20,$top,240,32)
    $button.BackColor = [Drawing.Color]::FromArgb(20,86,105)
    $button.Add_Click($action)
    $form.Controls.Add($button)
}
function Open-Chrome([string]$url) {
    $paths = @(
        "$env:ProgramFiles\Google\Chrome\Application\chrome.exe"
        "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe"
        "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
    )
    $chrome = $paths | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
    if (!$chrome) { throw 'Chrome was not found in its standard Windows installation folders.' }
    Start-Process -FilePath $chrome -ArgumentList $url -ErrorAction Stop
}
$video = Add-Field 'YouTube video link or search terms' 14
Add-Button 'Open video in Chrome' 72 {
    try {
        $v = $video.Text.Trim()
        if (!$v) { throw 'Enter a video link or search terms.' }
        $id = $null
        if ($v -match '^https?://') {
            $u = [Uri]$v
            if ($u.Host -eq 'youtu.be') { $id = $u.AbsolutePath.Trim('/') }
            elseif ($u.Host -in @('youtube.com','www.youtube.com','m.youtube.com','music.youtube.com')) {
                if ($u.AbsolutePath -eq '/watch' -and $u.Query -match '(?:^\?|&)v=([A-Za-z0-9_-]{11})(?:&|$)') { $id = $Matches[1] }
                elseif ($u.AbsolutePath -match '^/(?:shorts|live|embed)/([A-Za-z0-9_-]{11})/?$') { $id = $Matches[1] }
            }
            if ($id -cnotmatch '^[A-Za-z0-9_-]{11}$') { throw 'Please use a YouTube video link or enter search terms.' }
            Open-Chrome "https://www.youtube.com/watch?v=$id&autoplay=1"
        } else { Open-Chrome ('https://www.youtube.com/results?search_query=' + [Uri]::EscapeDataString($v)) }
    } catch { [Windows.Forms.MessageBox]::Show($_.Exception.Message) }
}
$recipient = Add-Field 'Email recipient' 121
$subject = Add-Field 'Subject' 182
$body = Add-Field 'Message' 243 124
Add-Button 'Compose in Gmail' 405 {
    try {
        $url = 'https://mail.google.com/mail/?view=cm&fs=1&to=' + [Uri]::EscapeDataString($recipient.Text) + '&su=' + [Uri]::EscapeDataString($subject.Text) + '&body=' + [Uri]::EscapeDataString($body.Text)
        if ($url.Length -gt 30000) { throw 'Shorten the message to fit a Chrome launch command.' }
        Open-Chrome $url
    } catch { [Windows.Forms.MessageBox]::Show($_.Exception.Message) }
}
[void]$form.ShowDialog()
