param([string]$Aseprite="aseprite")
$ErrorActionPreference='Stop'
Push-Location (Join-Path $PSScriptRoot '..')
try {
    $dir="assets/art/estuary"
    $sources=Get-ChildItem -LiteralPath art_source/aseprite -Filter "*.aseprite"
    foreach ($file in $sources) {
        $name=$file.BaseName
        $opts=@("-b",$file.FullName,"--sheet-type","horizontal","--sheet","$dir/$name.png")
        if($name -eq "ch_skiff_cat") {
            $opts+=@("--format","json-array","--list-tags","--list-layers","--data","art_source/export_presets/ch_skiff_cat.json")
        }
        & $Aseprite @opts | Out-Null
        if ($LASTEXITCODE -ne 0) {throw "Aseprite export failed for $name"}
    }
    Write-Output "Exported $($sources.Count) masters"
} finally {Pop-Location}
