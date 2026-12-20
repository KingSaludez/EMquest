$ErrorActionPreference = 'Stop'

$outDir = Join-Path (Split-Path $PSScriptRoot -Parent) 'assets\audio'
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
$sampleRate = 22050

function New-ToneList {
  return New-Object System.Collections.Generic.List[double]
}

function Add-Tone {
  param(
    [System.Collections.Generic.List[double]]$samples,
    [double]$frequency,
    [int]$milliseconds,
    [double]$volume
  )
  $count = [int]($sampleRate * $milliseconds / 1000)
  $attack = [Math]::Max(1, [int]($sampleRate * 0.006))
  $release = [Math]::Max(1, [int]($sampleRate * 0.025))
  for ($i = 0; $i -lt $count; $i++) {
    $t = $i / $sampleRate
    $envelope = 1.0
    if ($i -lt $attack) { $envelope = $i / $attack }
    $remaining = $count - $i
    if ($remaining -lt $release) { $envelope *= $remaining / $release }
    $wave = [Math]::Sin(2 * [Math]::PI * $frequency * $t)
    $wave += 0.22 * [Math]::Sin(4 * [Math]::PI * $frequency * $t)
    $samples.Add($wave * $volume * $envelope)
  }
}

function Save-Wav {
  param(
    [string]$name,
    [System.Collections.Generic.List[double]]$samples
  )
  $path = Join-Path $outDir $name
  $dataSize = $samples.Count * 2
  $stream = New-Object System.IO.MemoryStream
  $writer = New-Object System.IO.BinaryWriter($stream)
  $writer.Write([Text.Encoding]::ASCII.GetBytes('RIFF'))
  $writer.Write([int](36 + $dataSize))
  $writer.Write([Text.Encoding]::ASCII.GetBytes('WAVE'))
  $writer.Write([Text.Encoding]::ASCII.GetBytes('fmt '))
  $writer.Write([int]16)
  $writer.Write([int16]1)
  $writer.Write([int16]1)
  $writer.Write([int]$sampleRate)
  $writer.Write([int]($sampleRate * 2))
  $writer.Write([int16]2)
  $writer.Write([int16]16)
  $writer.Write([Text.Encoding]::ASCII.GetBytes('data'))
  $writer.Write([int]$dataSize)
  foreach ($sample in $samples) {
    $clamped = [Math]::Max(-1.0, [Math]::Min(1.0, $sample))
    $writer.Write([int16]([Math]::Round($clamped * 30000)))
  }
  $writer.Flush()
  [System.IO.File]::WriteAllBytes($path, $stream.ToArray())
  $writer.Dispose()
  $stream.Dispose()
}

$tap = New-ToneList
Add-Tone $tap 680 35 0.28
Save-Wav 'tap.wav' $tap

$correct = New-ToneList
Add-Tone $correct 880 70 0.32
Add-Tone $correct 1174 110 0.30
Save-Wav 'correct.wav' $correct

$wrong = New-ToneList
Add-Tone $wrong 220 90 0.28
Add-Tone $wrong 165 130 0.26
Save-Wav 'wrong.wav' $wrong

$unlock = New-ToneList
Add-Tone $unlock 523 75 0.26
Add-Tone $unlock 659 75 0.26
Add-Tone $unlock 784 130 0.26
Save-Wav 'unlock.wav' $unlock

$complete = New-ToneList
Add-Tone $complete 523 90 0.25
Add-Tone $complete 659 90 0.25
Add-Tone $complete 784 90 0.25
Add-Tone $complete 1046 180 0.28
Save-Wav 'complete.wav' $complete

Get-ChildItem $outDir -File | Select-Object Name, Length
