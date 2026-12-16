$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Drawing

$root = 'C:\comscie projects\flutter educ'
$shots = 'C:\Users\kings\Pictures\Screenshots'
$logo = Join-Path $root 'assets\images\emquest_logo.png'
$outDir = Join-Path $root 'docs'
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
$output = Join-Path $outDir 'EMQuest-HCI-UI.docx'
if (Test-Path $output) { Remove-Item $output -Force }

$script:body = New-Object System.Text.StringBuilder
$script:images = New-Object System.Collections.ArrayList
$script:picId = 1

function Esc([string]$text) {
  return [System.Security.SecurityElement]::Escape($text)
}

function Shot([string]$name) {
  return Join-Path $shots $name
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
    [bool]$keepNext = $false
  )

  $pPr = New-Object System.Text.StringBuilder
  [void]$pPr.Append('<w:pPr>')
  if ($style -ne '') { [void]$pPr.Append(('<w:pStyle w:val="{0}"/>' -f $style)) }
  if ($keepNext) { [void]$pPr.Append('<w:keepNext/>') }
  [void]$pPr.Append(('<w:spacing w:before="{0}" w:after="{1}" w:line="276" w:lineRule="auto"/>' -f $before, $after))
  [void]$pPr.Append(('<w:jc w:val="{0}"/>' -f $align))
  [void]$pPr.Append('</w:pPr>')

  $rPr = Get-RPr -size $size -bold $bold -italic $italic -color $color
  $paragraph = '<w:p>{0}<w:r><w:rPr>{1}</w:rPr><w:t xml:space="preserve">{2}</w:t></w:r></w:p>' -f $pPr.ToString(), $rPr, (Esc $text)
  [void]$script:body.AppendLine($paragraph)
}

function Add-H1([string]$text) {
  Add-Para -text $text -before 320 -after 140 -size 32 -bold $true -color '1F4E79' -style 'Heading1' -keepNext $true
}

function Add-H2([string]$text) {
  Add-Para -text $text -before 240 -after 80 -size 26 -bold $true -color '1F4E79' -style 'Heading2' -keepNext $true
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
    [double]$maxWidthInches = 6.1,
    [double]$maxHeightInches = 7.2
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

  $p = '<w:p><w:pPr><w:keepNext/><w:spacing w:before="120" w:after="40" w:line="240" w:lineRule="auto"/><w:jc w:val="center"/></w:pPr><w:r>{0}</w:r></w:p>' -f $drawing
  [void]$script:body.AppendLine($p)

  if ($caption -ne '') {
    Add-Para -text $caption -align 'center' -after 160 -size 17 -italic $true -color '595959'
  }
}

# Title page ---------------------------------------------------------------
Add-Para -text 'Republic of the Philippines' -align 'center' -after 20 -size 24
Add-Para -text 'North Eastern Mindanao State University' -align 'center' -after 200 -size 24
Add-Para -text 'CS 411' -align 'center' -after 20 -size 24
Add-Para -text 'HUMAN-COMPUTER INTERACTION' -align 'center' -after 200 -size 36 -bold $true

Add-Picture -path $logo -maxWidthInches 2.2 -maxHeightInches 2.2
Add-Para -text 'EMQuest' -align 'center' -after 60 -size 56 -bold $true -color '1F4E79'
Add-Para -text 'An Electromagnetism Learning Application with Student and Teacher Portals' -align 'center' -after 420 -size 26

Add-Para -text 'Submitted by:' -align 'center' -after 60 -size 24 -bold $true
Add-Para -text '[Student Name]' -align 'center' -after 20 -size 24
Add-Para -text '[Student Name]' -align 'center' -after 300 -size 24
Add-Para -text 'Submitted to:' -align 'center' -after 60 -size 24 -bold $true
Add-Para -text 'ETHEL G. DECLARO, MIS' -align 'center' -after 20 -size 24
Add-Para -text 'Instructor' -align 'center' -after 20 -size 24

Add-PageBreak

# 1.0 Application background ----------------------------------------------
Add-H1 '1.0 Application Background'
Add-Para -text 'EMQuest is an educational mobile and web application designed to support students in learning electromagnetism through a structured eight-week campaign. Built with Flutter, it combines concise lessons, guided exploration, interactive simulation, and mastery-based quizzes in one learning environment. The content covers electric charge, fields, the electromagnetic spectrum, transverse waves, wavelength and frequency, and the transfer of energy from a source to a receiver.' -align 'both'
Add-Para -text 'The learner experience follows a Learn, Explore, Simulate, and Play sequence. Week 1 starts unlocked; each completed stage opens the next, and a week is mastered at 80%. Mastering Week 1 also opens the broader dashboard tools, while each later week unlocks after the previous week is mastered. Students earn badges, keep their best attempts, and can replay missions to improve their scores.' -align 'both'
Add-Para -text 'EMQuest also includes a teacher portal. Teachers can create, edit, enable, disable, restore, and delete lessons, assessments, and practice drills; organize students into Duo and Group teams; monitor individual progress; and review class scores and reports. A local mock backend persists accounts, content, groups, quest progress, and scores on the device, with service boundaries prepared for a future online backend. The interface is designed for Android phones and tablets and is also available as a desktop and web preview.' -align 'both'

Add-PageBreak

# 2.0 Learner interfaces ---------------------------------------------------
Add-H1 '2.0 Learner Application Interfaces'

Add-H2 '2.1 Landing Page'
Add-Para -text 'The landing page introduces EMQuest through its cosmic artwork, application logo, and the tagline "Master Electricity & Magnetism." The Get Started button leads to the login screen.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 204121.png') -caption 'Figure 2.1 - EMQuest landing page'

Add-H2 '2.2 Log In'
Add-Para -text 'The login interface supports Student Login and Teacher Login through separate role tabs. Students and teachers use assigned account credentials, and the same screen provides an option to create a new account. Demo credentials are included in the local build for testing.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 204149.png') -caption 'Figure 2.2 - Student and teacher login'

Add-H2 '2.3 Student Dashboard'
Add-Para -text 'After signing in, the student dashboard presents the Quests entry together with the learning tools. Progression locks are visible: Week 1 must be mastered before Learn, Assessment, Practice, and Simulation become available. The student avatar, level, and progress points are displayed in the center of the hub.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213522.png') -caption 'Figure 2.3 - Student dashboard with sequential locks'

Add-H2 '2.4 Quest Map and Weekly Campaign'
Add-Para -text 'The campaign map organizes the eight-week EMQuest curriculum into a visible progression. Week 1 is open, later weeks display a lock and the requirement for unlocking, and the badge case shows the eight available achievements. Each week follows the same four-stage quest structure: Learn, Explore, Simulate, and Play.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213547.png') -caption 'Figure 2.4 - Eight-week quest map and badge case'

Add-H2 '2.5 Lessons Library'
Add-Para -text 'The lessons library lists every published lesson, including the four core electromagnetism labs and the eight campaign lessons. Selecting a lesson opens its reading view, where the student can review the content before taking the linked quiz.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213732.png') -caption 'Figure 2.5 - Lessons library'

Add-H2 '2.6 Lesson Content'
Add-Para -text 'The lesson reader presents headings, explanations, formulas, and examples in a focused reading layout. At the end of the lesson, the student can open the associated quiz or move to the next lesson.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213741.png') -caption 'Figure 2.6 - Lesson content and quiz link'

Add-H2 '2.7 Assessment Modes'
Add-Para -text 'The Assessment entry offers Solo, Duo, and Group modes. Duo Mode requires a two-member team, while Group Mode requires three or more members. In Solo Mode, the assessment picker lists every published quiz with its question count and a start button.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213808.png') -caption 'Figure 2.7 - Solo, Duo, and Group assessment modes'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213818.png') -caption 'Figure 2.8 - Solo Mode assessment picker'

Add-H2 '2.8 Practice Activities'
Add-Para -text 'Practice activities are short teacher-managed drills that provide targeted reinforcement. Each drill shows its title, description, star difficulty, and number of questions before the student begins.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213832.png') -caption 'Figure 2.9 - Practice drill list'

Add-H2 '2.9 Character Studio and Profile Settings'
Add-Para -text 'The character studio and profile screen show the student avatar, level, total points, number of activities, and average score. It also provides access to the character creator, appearance settings for light, dark, or automatic mode, and the sound-effects toggle. Progress points are earned from correct quiz answers and completed activities.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213859.png') -caption 'Figure 2.10 - Character studio, progress, and settings'

Add-H2 '2.10 Avatar Studio'
Add-Para -text 'The avatar studio lets students customize skin tone, hair style, hair color, outfit, accessories, pet, and scene. The preview updates as choices are made, and Save Changes stores the selected look in the student account.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213919.png') -caption 'Figure 2.11 - Avatar customization studio'

Add-PageBreak

# 3.0 Teacher interfaces ---------------------------------------------------
Add-H1 '3.0 Teacher Application Interfaces'

Add-H2 '3.1 Teacher Dashboard'
Add-Para -text 'The teacher dashboard provides an overview of the class. It summarizes the number of students, teams, class average, and attempts, and it offers quick actions for creating a new assessment. The Class Workspace provides shortcuts to content management, groups, monitoring, and reports, while the Class Snapshot shows averages, the top learner, and recent activity. The layout adapts between a compact mobile view and a wide desktop view.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213024.png') -caption 'Figure 3.1 - Teacher dashboard, mobile overview'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213036.png') -caption 'Figure 3.2 - Teacher dashboard, mobile workspace continuation'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213102.png') -caption 'Figure 3.3 - Teacher dashboard, wide layout'

Add-H2 '3.2 Manage Lessons'
Add-Para -text 'The lesson management interface allows teachers to add a new lesson, edit an existing lesson title and multi-section content, publish or unpublish a lesson, delete a lesson, and restore built-in lessons. Campaign lessons appear alongside the core electromagnetism labs.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213134.png') -caption 'Figure 3.4 - Manage lessons'

Add-H2 '3.3 Manage Assessments'
Add-Para -text 'The assessment management interface lets teachers build and edit quizzes, manage questions and explanations, control whether an assessment is visible to students, delete an assessment, and restore built-in assessments.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213150.png') -caption 'Figure 3.5 - Manage assessments'

Add-H2 '3.4 Manage Practice and Challenges'
Add-Para -text 'Practice and challenge management supports short drills with star difficulty, descriptions, and editable question sets. Teachers can create a new drill, edit an existing one, toggle its visibility, or remove it.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213211.png') -caption 'Figure 3.6 - Manage practice and challenges'

Add-H2 '3.5 Manage Groups'
Add-Para -text 'The group management interface lets the teacher select at least two students and form a team. Two selected students create a Duo Mode group; three or more create a Group Mode team. Existing groups are listed above the student selector.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213240.png') -caption 'Figure 3.7 - Manage Duo and Group teams'

Add-H2 '3.6 Monitor Student Progress'
Add-Para -text 'The progress monitor lists each student with their activity status and average. It gives the teacher a quick view of who has participated and who may need additional support.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213251.png') -caption 'Figure 3.8 - Monitor student progress'

Add-H2 '3.7 Scores and Reports'
Add-Para -text 'The scores and reports interface provides the full attempt history with a student filter and class summary. Teachers can review individual quiz results, identify students who need help, and check campaign mastery across the class.' -align 'both'
Add-Picture -path (Shot 'Screenshot 2026-12-10 213314.png') -caption 'Figure 3.9 - Scores and reports'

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
'<w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:keepLines/><w:spacing w:before="320" w:after="140"/><w:outlineLvl w:val="0"/></w:pPr><w:rPr><w:b/><w:color w:val="1F4E79"/><w:sz w:val="32"/></w:rPr></w:style>' +
'<w:style w:type="paragraph" w:styleId="Heading2"><w:name w:val="heading 2"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:keepLines/><w:spacing w:before="240" w:after="80"/><w:outlineLvl w:val="1"/></w:pPr><w:rPr><w:b/><w:color w:val="1F4E79"/><w:sz w:val="26"/></w:rPr></w:style>' +
'</w:styles>'

$coreXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
'<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/" xmlns:dcmitype="http://purl.org/dc/dcmitype/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">' +
'<dc:title>EMQuest HCI UI Documentation</dc:title><dc:creator>EMQuest Development Team</dc:creator><cp:lastModifiedBy>EMQuest Development Team</cp:lastModifiedBy></cp:coreProperties>'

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
