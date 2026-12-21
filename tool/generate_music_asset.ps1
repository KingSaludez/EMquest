$ErrorActionPreference = 'Stop'

$outDir = Join-Path (Split-Path $PSScriptRoot -Parent) 'assets\audio'
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
$sampleRate = 22050
$duration = 16.0

$chords = @(
  @{ notes = @(261.63, 329.63, 392.00); bass = 130.81 },
  @{ notes = @(220.00, 261.63, 329.63); bass = 110.00 },
  @{ notes = @(174.61, 220.00, 261.63); bass = 87.31 },
  @{ notes = @(196.00, 246.94, 293.66); bass = 98.00 }
)
$chordSeconds = $duration / $chords.Count
$chordSamples = [int]($chordSeconds * $sampleRate)
$samples = New-Object System.Collections.Generic.List[double]

for ($c = 0; $c -lt $chords.Count; $c++) {
  $chord = $chords[$c]
  for ($n = 0; $n -lt $chordSamples; $n++) {
    $t = $n / $sampleRate
    $env = [Math]::Sin([Math]::PI * $n / $chordSamples)
    $value = 0.0
    foreach ($freq in $chord.notes) {
      $value += 0.075 * [Math]::Sin(2 * [Math]::PI * $freq * $t)
      $value += 0.018 * [Math]::Sin(4 * [Math]::PI * $freq * $t)
    }
    $value += 0.085 * [Math]::Sin(2 * [Math]::PI * $chord.bass * $t)

    $step = [int](($n % ($sampleRate * 0.5)))
    $noteIndex = [int]([Math]::Floor($n / ($sampleRate * 0.5))) % $chord.notes.Count
    $bellEnv = [Math]::Exp(-$step / ($sampleRate * 0.16))
    $bellFreq = $chord.notes[$noteIndex] * 2
    $value += 0.045 * [Math]::Sin(2 * [Math]::PI * $bellFreq * $t) * $bellEnv

    $samples.Add($value * $env)
  }
}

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
  $writer.Write([int16]([Math]::Round($clamped * 28000)))
}
$writer.Flush()
$path = Join-Path $outDir 'bg_music.wav'
[System.IO.File]::WriteAllBytes($path, $stream.ToArray())
$writer.Dispose()
$stream.Dispose()
Get-Item $path | Select-Object FullName, Length
