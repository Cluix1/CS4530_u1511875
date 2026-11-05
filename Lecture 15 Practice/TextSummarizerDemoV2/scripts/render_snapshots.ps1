Add-Type -AssemblyName System.Drawing

$projectRoot = Split-Path -Parent $PSScriptRoot
$snapshotDir = Join-Path $projectRoot "snapshots"
New-Item -ItemType Directory -Force -Path $snapshotDir | Out-Null

function Draw-WrappedText {
    param(
        [System.Drawing.Graphics]$Graphics,
        [string]$Text,
        [System.Drawing.Font]$Font,
        [System.Drawing.Brush]$Brush,
        [float]$X,
        [float]$Y,
        [float]$Width
    )

    $format = New-Object System.Drawing.StringFormat
    $format.Trimming = [System.Drawing.StringTrimming]::Word
    $format.FormatFlags = [System.Drawing.StringFormatFlags]::LineLimit
    $bounds = New-Object System.Drawing.RectangleF $X, $Y, $Width, 260
    $Graphics.DrawString($Text, $Font, $Brush, $bounds, $format)
    $format.Dispose()
}

function New-SummarizerSnapshot {
    param(
        [string]$FileName,
        [string]$InputText,
        [string]$SummaryText
    )

    $bitmap = New-Object System.Drawing.Bitmap 432, 768
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $graphics.Clear([System.Drawing.ColorTranslator]::FromHtml("#FFFBFE"))

    $dark = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml("#1D1B20"))
    $muted = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml("#49454F"))
    $field = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml("#F3EDF7"))
    $accent = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml("#6750A4"))
    $blue = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml("#1A73E8"))
    $white = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::White)
    $linePen = New-Object System.Drawing.Pen ([System.Drawing.ColorTranslator]::FromHtml("#79747E")), 1
    $titleFont = New-Object System.Drawing.Font "Segoe UI", 25, ([System.Drawing.FontStyle]::Regular)
    $bodyFont = New-Object System.Drawing.Font "Segoe UI", 15, ([System.Drawing.FontStyle]::Regular)
    $labelFont = New-Object System.Drawing.Font "Segoe UI", 12, ([System.Drawing.FontStyle]::Regular)
    $buttonFont = New-Object System.Drawing.Font "Segoe UI Semibold", 14, ([System.Drawing.FontStyle]::Regular)
    $summaryFont = New-Object System.Drawing.Font "Segoe UI", 16, ([System.Drawing.FontStyle]::Regular)

    $graphics.DrawString("12:00", $labelFont, $dark, 18, 10)
    $graphics.DrawString("Text Summarizer", $titleFont, $dark, 92, 110)

    $graphics.FillRectangle($field, 32, 172, 368, 228)
    $graphics.DrawLine($linePen, 32, 399, 400, 399)
    $graphics.DrawString("Text to summarize", $labelFont, $muted, 48, 182)
    Draw-WrappedText -Graphics $graphics -Text $InputText -Font $bodyFont -Brush $dark -X 48 -Y 208 -Width 336

    $graphics.FillRectangle($accent, 139, 426, 154, 50)
    $graphics.DrawString("Summarize", $buttonFont, $white, 183, 440)
    $graphics.DrawString("Summary", $titleFont, $blue, 32, 520)

    if ($SummaryText) {
        Draw-WrappedText -Graphics $graphics -Text $SummaryText -Font $summaryFont -Brush $dark -X 32 -Y 568 -Width 368
    } else {
        $graphics.DrawString("Tap Summarize to generate a concise summary.", $bodyFont, $muted, 32, 572)
    }

    $graphics.FillRectangle($dark, 166, 745, 100, 4)
    $bitmap.Save((Join-Path $snapshotDir $FileName), [System.Drawing.Imaging.ImageFormat]::Png)

    $summaryFont.Dispose(); $buttonFont.Dispose(); $labelFont.Dispose(); $bodyFont.Dispose(); $titleFont.Dispose()
    $linePen.Dispose(); $white.Dispose(); $blue.Dispose(); $accent.Dispose(); $field.Dispose(); $muted.Dispose(); $dark.Dispose()
    $graphics.Dispose(); $bitmap.Dispose()
}

$input = "Artificial intelligence is changing how people work and learn. It can help summarize information, answer questions, and automate repetitive tasks. People should still review AI results carefully for accuracy and bias."
$summary = "Artificial intelligence can support work and learning by summarizing information, answering questions, and automating routine tasks. Its results should still be reviewed for accuracy and bias."

New-SummarizerSnapshot -FileName "01-before-summarization.png" -InputText $input -SummaryText ""
New-SummarizerSnapshot -FileName "02-after-summarization.png" -InputText $input -SummaryText $summary
