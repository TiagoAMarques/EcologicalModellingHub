param(
  [string]$PptxPath = "T21_ME_15Nov2026.pptx",
  [string]$MediaDirectory = "pptx_media",
  [string]$MapFile = "pptx_media_map.csv"
)

Add-Type -AssemblyName System.IO.Compression.FileSystem

$pptx = (Resolve-Path -LiteralPath $PptxPath).Path
$mediaPath = Join-Path (Get-Location) $MediaDirectory
New-Item -ItemType Directory -Path $mediaPath -Force | Out-Null

$archive = [System.IO.Compression.ZipFile]::OpenRead($pptx)
$map = [System.Collections.Generic.List[object]]::new()

try {
  $mediaEntries = $archive.Entries | Where-Object { $_.FullName -like "ppt/media/*" }
  foreach ($entry in $mediaEntries) {
    $destination = Join-Path $mediaPath $entry.Name
    [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $destination, $true)
  }

  $slideEntries = $archive.Entries |
    Where-Object { $_.FullName -match "^ppt/slides/slide\d+\.xml$" } |
    Sort-Object { [int]([regex]::Match($_.Name, "\d+").Value) }

  foreach ($slideEntry in $slideEntries) {
    $slideNumber = [int]([regex]::Match($slideEntry.Name, "\d+").Value)
    $relationshipEntry = $archive.GetEntry("ppt/slides/_rels/slide$slideNumber.xml.rels")
    if (-not $relationshipEntry) { continue }

    $reader = [System.IO.StreamReader]::new($relationshipEntry.Open())
    try { [xml]$relationships = $reader.ReadToEnd() } finally { $reader.Dispose() }

    foreach ($relationship in $relationships.SelectNodes("//*[local-name()='Relationship']")) {
      if ($relationship.Type -notlike "*/image") { continue }
      $mediaName = [System.IO.Path]::GetFileName($relationship.Target)
      $map.Add([pscustomobject]@{
        slide = $slideNumber
        relationship_id = $relationship.Id
        media_file = $mediaName
        relative_path = "$MediaDirectory/$mediaName"
      })
    }
  }
}
finally {
  $archive.Dispose()
}

$map | Sort-Object slide, relationship_id | Export-Csv -LiteralPath $MapFile -Encoding UTF8
Write-Output "Extracted $($mediaEntries.Count) media files and wrote $($map.Count) slide-media relationships."

