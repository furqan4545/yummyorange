[CmdletBinding()]
param(
    [string] $Destination = (Join-Path $PSScriptRoot 'publish'),
    [string] $RuntimePatch = '',
    [switch] $NoRestore
)
$ErrorActionPreference = 'Stop'
$target = Join-Path $Destination 'YummyOrange-Windows-x64'
$archive = "$target.zip"
if ((Test-Path -LiteralPath $target) -or (Test-Path -LiteralPath $archive)) {
    throw 'Choose an empty destination with -Destination.'
}
$null = New-Item -ItemType Directory -Force -Path $target
$target = (Resolve-Path -LiteralPath $target).Path
$archive = "$target.zip"
$flags = @('-c','Release','-r','win-x64','--self-contained','true','-p:DebugType=None','-m:1','-nr:false','-p:UseSharedCompilation=false')
if ($RuntimePatch) { $flags += "-p:YoRuntimePatch=$RuntimePatch" }
if ($NoRestore) { $flags += '--no-restore' }
foreach ($project in 'YummyOrange','YummyOrange.Cli') {
    $projectPath = Join-Path $PSScriptRoot "src/$project/$project.csproj"
    dotnet publish $projectPath @flags -o $target
    if ($LASTEXITCODE -ne 0) { throw "Publish failed for $project" }
}
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'LICENSE') -Destination (Join-Path $target 'LICENSE-YummyOrange.txt')
$licenses = Join-Path $target 'Licenses'
$null = New-Item -ItemType Directory -Force -Path $licenses
$references = Get-Content -Raw (Join-Path $PSScriptRoot 'src/YummyOrange.Cli/obj/project.assets.json') | ConvertFrom-Json -AsHashtable
$runtime = (Get-Content -Raw (Join-Path $target 'YummyOrange.runtimeconfig.json') | ConvertFrom-Json).runtimeOptions
foreach ($framework in $runtime.includedFrameworks) {
    $label = "$($framework.name).Runtime.win-x64"
    $folder = $references.packageFolders.Keys | ForEach-Object {Join-Path $_ "$label/$($framework.version)"} | Where-Object {Test-Path $_} | Select-Object -First 1
    if (!$folder) { continue }
    foreach ($file in Get-ChildItem -LiteralPath $folder -File) {
        if ($file.Name -match '^(LICENSE|THIRD-PARTY-NOTICES)([.-]|$)') {
            Copy-Item -LiteralPath $file.FullName -Destination (Join-Path $licenses "$label-$($file.Name)")
        }
    }
}
$inventory = foreach ($package in $references.libraries.GetEnumerator()) {
    if ($package.Value.type -ne 'package') { continue }
    $folder = $references.packageFolders.Keys | ForEach-Object {Join-Path $_ $package.Value.path} | Where-Object {Test-Path $_} | Select-Object -First 1
    if (!$folder) { continue }
    $label = $package.Key.Replace('/','-')
    $metadata = Get-ChildItem -LiteralPath $folder -Filter '*.nuspec' | Select-Object -First 1
    $info = ([xml](Get-Content $metadata.FullName -Raw)).package.metadata
    foreach ($file in Get-ChildItem -LiteralPath $folder -Recurse -File) {
        if ($file.Name -match '^(LICENSE|LICENCE|COPYING|NOTICE|ThirdPartyNotices)([.-]|$)' -or $file.Directory.Name -eq 'native-licenses') {
            $to = Join-Path $licenses "$label-$($file.Name)"
            if (!(Test-Path $to)) { Copy-Item -LiteralPath $file.FullName -Destination $to }
        }
    }
    "$($package.Key)  $($info.authors)  $($info.license.InnerText)  https://www.nuget.org/packages/$($package.Key)"
}
$inventory | Sort-Object | Set-Content (Join-Path $licenses 'packages.txt') -Encoding utf8
foreach ($file in 'YummyOrange.exe','YummyOrange.runtimeconfig.json','yo.exe','yo.runtimeconfig.json','coreclr.dll','PresentationFramework.dll','tessdata/eng.traineddata') {
    if (!(Test-Path -LiteralPath (Join-Path $target $file))) { throw "Missing $file" }
}
[System.IO.Compression.ZipFile]::CreateFromDirectory($target, $archive,[System.IO.Compression.CompressionLevel]::Optimal,$true)
Get-FileHash -LiteralPath $archive
