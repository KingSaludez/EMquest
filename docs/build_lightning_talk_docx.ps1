$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Drawing

$root = 'C:\comscie projects\flutter educ'
$outDir = Join-Path $root 'docs'
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
$output = Join-Path $outDir 'EMQuest_Lightning_Talk.docx'
if (Test-Path $output) { Remove-Item $output -Force }

$script:body = New-Object System.Text.StringBuilder
$script:images = New-Object System.Collections.ArrayList
$script:picId = 1

function Esc([string]$text) {
  return [System.Security.SecurityElement]::Escape($text)
}

function Get-RPr([int]$size = 22, [bool]$bold = $false, [bool]$italic = $false, [string]$color = '000000') {
  $b = ''
  $i = ''
  if ($bold) { $b = '<w:b/><w:bCs/>' }
  if ($italic) { $i = '<w:i/><w:iCs/>' }
  return ('<w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/>{0}{1}<w:color w:val="{2}"/><w:sz w:val="{3}"/><w:szCs w:val="{3}"/>' -f $b, $i, $color, $size)
}

function Add-Para {
  param(
    [string]$text,
    [string]$align = 'left',
    [int]$before = 0,
    [int]$after = 120,
    [int]$size = 22,
    [bool]$bold = $false,
    [bool]$italic = $false,
    [string]$color = '000000',
    [string]$style = '',
    [bool]$keepNext = $false,
    [int]$indent = 0
  )

  $pPr = New-Object System.Text.StringBuilder
  [void]$pPr.Append('<w:pPr>')
  if ($style -ne '') { [void]$pPr.Append(('<w:pStyle w:val="{0}"/>' -f $style)) }
  if ($keepNext) { [void]$pPr.Append('<w:keepNext/>') }
  [void]$pPr.Append(('<w:spacing w:before="{0}" w:after="{1}" w:line="276" w:lineRule="auto"/>' -f $before, $after))
  [void]$pPr.Append(('<w:jc w:val="{0}"/>' -f $align))
  if ($indent -gt 0) {
    [void]$pPr.Append(('<w:ind w:left="{0}" w:hanging="180"/>' -f $indent))
  }
  [void]$pPr.Append('</w:pPr>')

  $rPr = Get-RPr -size $size -bold $bold -italic $italic -color $color
  $paragraph = '<w:p>{0}<w:r><w:rPr>{1}</w:rPr><w:t xml:space="preserve">{2}</w:t></w:r></w:p>' -f $pPr.ToString(), $rPr, (Esc $text)
  [void]$script:body.AppendLine($paragraph)
}

function Add-H1([string]$text) {
  Add-Para -text $text -before 300 -after 100 -size 30 -bold $true -color '1F4E79' -style 'Heading1' -keepNext $true
}

function Add-H2([string]$text) {
  Add-Para -text $text -before 180 -after 60 -size 24 -bold $true -color '1F4E79' -style 'Heading2' -keepNext $true
}

function Add-Bullet([string]$text) {
  Add-Para -text ('• ' + $text) -after 45 -size 21 -indent 320
}

function Add-Note([string]$text) {
  Add-Para -text $text -after 100 -size 20 -italic $true -color '404040'
}

function Add-PageBreak {
  [void]$script:body.AppendLine('<w:p><w:r><w:br w:type="page"/></w:r></w:p>')
}

function Add-ImageRel([string]$path) {
  [void]$script:images.Add($path)
  return ('rId{0}' -f ($script:images.Count + 1))
}

function Add-Picture {
  param(
    [string]$path,
    [string]$caption = '',
    [double]$maxWidthInches = 2.0,
    [double]$maxHeightInches = 2.0
  )

  $rel = Add-ImageRel $path
  $id = $script:picId
  $script:picId++

  $img = [System.Drawing.Image]::FromFile($path)
  $pixelWidth = $img.Width
  $pixelHeight = $img.Height
  $img.Dispose()

  $maxW = [int]($maxWidthInches * 914400)
  $maxH = [int]($maxHeightInches * 914400)
  $scale = [Math]::Min($maxW / $pixelWidth, $maxH / $pixelHeight)
  $cx = [int]($pixelWidth * $scale)
  $cy = [int]($pixelHeight * $scale)

  $drawing = '<w:drawing><wp:inline distT="0" distB="0" distL="0" distR="0"><wp:extent cx="{0}" cy="{1}"/><wp:effectExtent l="0" t="0" r="0" b="0"/><wp:docPr id="{2}" name="Picture {2}"/><wp:cNvGraphicFramePr><a:graphicFrameLocks noChangeAspect="1"/></wp:cNvGraphicFramePr><a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:pic><pic:nvPicPr><pic:cNvPr id="{2}" name="Picture {2}"/><pic:cNvPicPr><a:picLocks noChangeAspect="1"/></pic:cNvPicPr></pic:nvPicPr><pic:blipFill><a:blip r:embed="{3}"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill><pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="{0}" cy="{1}"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing>' -f $cx, $cy, $id, $rel

  $p = '<w:p><w:pPr><w:keepNext/><w:spacing w:before="100" w:after="40" w:line="240" w:lineRule="auto"/><w:jc w:val="center"/></w:pPr><w:r>{0}</w:r></w:p>' -f $drawing
  [void]$script:body.AppendLine($p)

  if ($caption -ne '') {
    Add-Para -text $caption -align 'center' -after 120 -size 18 -italic $true -color '595959'
  }
}

# Title --------------------------------------------------------------------
Add-Para -text 'EMQuest' -align 'center' -after 20 -size 56 -bold $true -color '1F4E79'
Add-Para -text 'Lightning Talk' -align 'center' -after 40 -size 30 -bold $true -color '404040'
Add-Para -text 'Learn  ·  Explore  ·  Grow' -align 'center' -after 40 -size 24 -bold $true -color '7C4DFF'
Add-Para -text 'Five-slide outline with speaker notes  |  approximately 5 minutes' -align 'center' -after 260 -size 20 -italic $true -color '595959'

Add-Para -text 'Suggested timing' -after 40 -size 22 -bold $true
Add-Bullet 'Overview - 30 seconds'
Add-Bullet 'Why we built it - 45 seconds'
Add-Bullet 'User experience and mechanics - 2 minutes'
Add-Bullet 'Development tools - 30 seconds'
Add-Bullet 'Thank you and QR code - 15 seconds'

# Slide 1 ------------------------------------------------------------------
Add-H1 'Slide 1 - Overview'
Add-Para -text 'On-slide bullets' -after 30 -size 22 -bold $true
Add-Bullet 'EMQuest is an electromagnetism learning app for students and teachers.'
Add-Bullet 'It is built with Flutter for Android, web, and desktop preview.'
Add-Bullet 'The course is an eight-week campaign: Learn, Explore, Simulate, Play.'
Add-Bullet 'Students get lessons, quests, practice, quizzes, a simulator, badges, and an avatar.'
Add-Bullet 'Teachers get content management, team management, monitoring, and reports.'
Add-Note 'Speaker note: "EMQuest is not just a quiz app. It is a guided electromagnetism journey. Each week gives students a lesson, an exploration, a simulation, and a mission. Students see locks, badges, and progress, while teachers can manage the content and see how the class is doing."'

# Slide 2 ------------------------------------------------------------------
Add-H1 'Slide 2 - Why We Built This'
Add-Para -text 'On-slide bullets' -after 30 -size 22 -bold $true
Add-Bullet 'Electromagnetism is abstract: fields, waves, the spectrum, and energy transfer are hard to picture.'
Add-Bullet 'Static notes do not show cause and effect.'
Add-Bullet 'Students need structure and motivation across many topics.'
Add-Bullet 'Teachers need control over content and visibility into progress.'
Add-Bullet 'We wanted one place for lessons, quizzes, simulation, and class management.'
Add-Note 'Speaker note: "We built EMQuest because electromagnetism is full of invisible ideas. A diagram in a book cannot show what happens when you move a charge. We also wanted the teacher to be able to edit the material, and the student to know what to do next. So EMQuest combines a lesson, a simulation, a quiz, and a progression system in one app."'

# Slide 3 ------------------------------------------------------------------
Add-H1 'Slide 3 - User Experience and Mechanics'
Add-H2 'Student experience'
Add-Bullet 'Log in, then land on a dashboard with an avatar, level, and points.'
Add-Bullet 'Only Quests starts open. Week 1 must be mastered before the other tools unlock.'
Add-Bullet 'Inside a week, Learn unlocks Explore, then Simulate, then Play.'
Add-Bullet 'A week is mastered at 80%. Mastery earns a badge and unlocks the next week.'
Add-Bullet 'The simulator lets students drag charges, use presets, see field lines, move a test probe, and adjust a live circuit.'
Add-Bullet 'Duo Mode is exactly two students. Group Mode is three or more.'
Add-H2 'Teacher experience'
Add-Bullet 'Dashboard overview of students, teams, averages, and attempts.'
Add-Bullet 'Manage lessons, assessments, and practice drills: add, edit, publish, delete, restore.'
Add-Bullet 'Create Duo and Group teams, monitor individual students, and view scores and reports.'
Add-H2 'Mechanics'
Add-Bullet 'Best attempt determines mastery.'
Add-Bullet 'Stage progress and quiz attempts are saved on the device.'
Add-Bullet 'Content is editable at runtime; built-in content can be restored.'
Add-Note 'Speaker note: "The main mechanic is sequential mastery. The student cannot skip ahead. Week 1 unlocks the dashboard tools, each stage unlocks the next, and 80 percent mastery unlocks the next week. The simulator is the hands-on part: students can move charges and immediately see the field change. Teachers can edit the same lessons and quizzes that students use, so the class can adapt without rebuilding the app."'

# Slide 4 ------------------------------------------------------------------
Add-H1 'Slide 4 - Development Tools'
Add-Para -text 'On-slide bullets' -after 30 -size 22 -bold $true
Add-Bullet 'Flutter and Dart with Material 3.'
Add-Bullet 'SharedPreferences with a JSON mock backend for accounts, content, groups, progress, and quest stages.'
Add-Bullet 'Custom painters for the electric field, circuit, avatars, and backgrounds.'
Add-Bullet 'Flutter Test with 32 passing automated tests; the analyzer is clean.'
Add-Bullet 'Git and GitHub for source control and documentation.'
Add-Bullet 'Vercel for the web build and an Android APK for the mobile build.'
Add-Bullet 'Future backend can be connected at AuthService and AppStore without redesigning the UI.'
Add-Note 'Speaker note: "We used Flutter so one codebase can run on Android, web, and desktop. The data layer is a local mock backend behind two service classes, so a real server can replace it later. We tested the screens and flows, including the final Week 8 task, and we prepared both a web deployment and an Android APK."'

# Slide 5 ------------------------------------------------------------------
Add-H1 'Slide 5 - Thank You'
Add-Para -text 'Thank you!' -align 'center' -before 120 -after 20 -size 44 -bold $true -color '1F4E79'
Add-Para -text 'Questions?' -align 'center' -after 120 -size 28 -color '404040'
Add-Para -text 'Scan to download the Android app:' -align 'center' -after 60 -size 22
Add-Picture -path (Join-Path $root 'docs\EMQuest-app-download-QR.png') -maxWidthInches 1.7 -maxHeightInches 1.7
Add-Para -text 'github.com/KingSaludez/educmerge' -align 'center' -after 80 -size 20 -bold $true -color '1F4E79'
Add-Note 'Speaker note: "Thank you for listening. The QR code downloads the Android beta, and the GitHub repository contains the full source and documentation. We are happy to answer questions."'

[void]$script:body.AppendLine('<w:sectPr><w:pgSz w:w="12240" w:h="15840"/><w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440" w:header="720" w:footer="720" w:gutter="0"/></w:sectPr>')

$documentXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
'<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture">' +
'<w:body>' + $script:body.ToString() + '</w:body></w:document>'

$contentTypes = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
'<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">' +
'<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>' +
'<Default Extension="xml" ContentType="application/xml"/>' +
'<Default Extension="png" ContentType="image/png"/>' +
'<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>' +
'<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>' +
'<Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>' +
'<Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>' +
'</Types>'

$rootRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
'<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' +
'<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>' +
'<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/>' +
'<Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/>' +
'</Relationships>'

$docRels = New-Object System.Text.StringBuilder
[void]$docRels.Append('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
[void]$docRels.Append('<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">')
[void]$docRels.Append('<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>')
for ($i = 0; $i -lt $script:images.Count; $i++) {
  [void]$docRels.Append(('<Relationship Id="rId{0}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image{1}.png"/>' -f ($i + 2), ($i + 1)))
}
[void]$docRels.Append('</Relationships>')

$stylesXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
'<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">' +
'<w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:sz w:val="22"/><w:szCs w:val="22"/></w:rPr></w:rPrDefault><w:pPrDefault><w:pPr><w:spacing w:after="120" w:line="276" w:lineRule="auto"/></w:pPr></w:pPrDefault></w:docDefaults>' +
'<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/><w:qFormat/></w:style>' +
'<w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:keepLines/><w:spacing w:before="300" w:after="100"/><w:outlineLvl w:val="0"/></w:pPr><w:rPr><w:b/><w:color w:val="1F4E79"/><w:sz w:val="30"/></w:rPr></w:style>' +
'<w:style w:type="paragraph" w:styleId="Heading2"><w:name w:val="heading 2"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:keepLines/><w:spacing w:before="180" w:after="60"/><w:outlineLvl w:val="1"/></w:pPr><w:rPr><w:b/><w:color w:val="1F4E79"/><w:sz w:val="24"/></w:rPr></w:style>' +
'</w:styles>'

$coreXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
'<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/" xmlns:dcmitype="http://purl.org/dc/dcmitype/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">' +
'<dc:title>EMQuest Lightning Talk</dc:title><dc:creator>EMQuest Development Team</dc:creator><cp:lastModifiedBy>EMQuest Development Team</cp:lastModifiedBy></cp:coreProperties>'

$appXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
'<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties" xmlns:vt="http://schemas.openxmlformats.org/officeDocument/2006/docPropsVTypes">' +
'<Application>Microsoft Office Word</Application><DocSecurity>0</DocSecurity><ScaleCrop>false</ScaleCrop><AppVersion>16.0000</AppVersion></Properties>'

$archive = [System.IO.Compression.ZipFile]::Open($output, [System.IO.Compression.ZipArchiveMode]::Create)
try {
  function Add-TextPart([string]$name, [string]$content) {
    $entry = $archive.CreateEntry($name, [System.IO.Compression.CompressionLevel]::Optimal)
    $stream = $entry.Open()
    $writer = New-Object System.IO.StreamWriter($stream, (New-Object System.Text.UTF8Encoding($false)))
    $writer.Write($content)
    $writer.Dispose()
  }

  Add-TextPart '[Content_Types].xml' $contentTypes
  Add-TextPart '_rels/.rels' $rootRels
  Add-TextPart 'word/document.xml' $documentXml
  Add-TextPart 'word/styles.xml' $stylesXml
  Add-TextPart 'word/_rels/document.xml.rels' $docRels.ToString()
  Add-TextPart 'docProps/core.xml' $coreXml
  Add-TextPart 'docProps/app.xml' $appXml

  for ($i = 0; $i -lt $script:images.Count; $i++) {
    $entry = $archive.CreateEntry(('word/media/image{0}.png' -f ($i + 1)), [System.IO.Compression.CompressionLevel]::Optimal)
    $entryStream = $entry.Open()
    $fileStream = [System.IO.File]::OpenRead($script:images[$i])
    $fileStream.CopyTo($entryStream)
    $fileStream.Dispose()
    $entryStream.Dispose()
  }
}
finally {
  $archive.Dispose()
}

Write-Output "Created: $output"
Write-Output "Images: $($script:images.Count)"
