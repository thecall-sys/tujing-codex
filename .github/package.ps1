#Requires -Version 7.2
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = Split-Path -Parent $PSScriptRoot
$folder = Join-Path $root 'plugins/tujing'
function Read-Manifest([string]$Path) {
    Get-Content -LiteralPath $Path -Raw -Encoding utf8 | ConvertFrom-Json
}
$catalog = Read-Manifest (Join-Path $root '.agents/plugins/marketplace.json')
$plugin = Read-Manifest (Join-Path $folder 'plugin.json')
$compat = Read-Manifest (Join-Path $folder '.codex-plugin/plugin.json')
$mcp = Read-Manifest (Join-Path $folder 'mcp.json')
$legacy = Read-Manifest (Join-Path $folder '.mcp.json')
$version = $plugin.version
if ($catalog.name -cne 'tujing' -or $catalog.plugins.Count -ne 1 -or
    $catalog.plugins[0].name -cne 'tujing' -or $catalog.plugins[0].source.path -cne './plugins/tujing' -or
    $plugin.name -cne 'tujing' -or $compat.name -cne $plugin.name -or $compat.version -cne $version -or
    $plugin.'$schema' -cne 'https://agent-plugins.org/schemas/1.0.0/plugin.schema.json' -or
    $mcp.'$schema' -cne 'https://agent-plugins.org/schemas/1.0.0/mcp.schema.json' -or
    $compat.skills -cne './skills/' -or $compat.mcpServers -cne './.mcp.json') {
    throw 'Check the marketplace, portable manifest and Codex compatibility manifest.'
}
foreach ($manifest in $mcp,$legacy) {
    $server = $manifest.mcpServers.tujing
    if (@($manifest.mcpServers.PSObject.Properties).Count -ne 1 -or
        ($server.PSObject.Properties.Name | Sort-Object) -join ',' -cne 'type,url' -or
        $server.url -cne 'https://tujing.art/prod-api/mcp') {
        throw 'Only the public Tujing endpoint is permitted. No local commands or embedded credentials.'
    }
}
if ($mcp.mcpServers.tujing.type -cne 'streamable-http' -or $legacy.mcpServers.tujing.type -cne 'http') {
    throw 'Unexpected transport'
}

$tag = "v$version"
if ($version -cnotmatch '^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$' -or
    ($env:GITHUB_REF_TYPE -eq 'tag' -and $env:GITHUB_REF_NAME -cne $tag)) {
    throw "Expected version tag $tag"
}

$out = Join-Path $root 'release'
[void][IO.Directory]::CreateDirectory($out)

# Keep a fixed file list. Git metadata, credentials, and unrelated working files never enter the archives.
function New-ReleaseZip([string]$FileName, [string]$Source, [string[]]$Files, [string]$Prefix = '') {
    $target = Join-Path $out $FileName
    if (Test-Path -LiteralPath $target) { throw "Use a clean checkout. File already exists: $target" }
    $zip = [IO.Compression.ZipFile]::Open($target, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($relative in $Files) {
            $file = Get-Item -Force -LiteralPath (Join-Path $Source $relative)
            if ($file.LinkType -or $file.PSIsContainer) { throw "Expected regular file: $relative" }
            $entry = $zip.CreateEntry("$Prefix$relative")
            $entry.LastWriteTime = [DateTimeOffset]'2000-01-01T00:00:00Z'
            $entry.ExternalAttributes = [Convert]::ToInt32('100644',8) -shl 16
            $output = $entry.Open()
            try {
                $inputFile = $file.OpenRead()
                try { $inputFile.CopyTo($output) } finally { $inputFile.Dispose() }
            } finally { $output.Dispose() }
        }
    } finally { $zip.Dispose() }

    $zip = [IO.Compression.ZipFile]::OpenRead($target)
    try {
        if ($zip.Entries.Count -ne $Files.Count) { throw 'Wrong file count' }
        foreach ($relative in $Files) {
            $stream = $zip.GetEntry("$Prefix$relative").Open()
            try {
                $digest = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($stream))
                if ($digest -ne (Get-FileHash -LiteralPath (Join-Path $Source $relative)).Hash) {
                    throw "Content mismatch: $relative"
                }
            } finally { $stream.Dispose() }
        }
    } finally { $zip.Dispose() }
    $hash = (Get-FileHash -LiteralPath $target).Hash.ToLowerInvariant()
    [IO.File]::WriteAllText("$target.sha256", "$hash  $FileName" + [char]10)
    Write-Host "$hash  $FileName"
}

$pluginFiles = 'plugin.json', 'mcp.json', '.mcp.json', '.codex-plugin/plugin.json', 'assets/tujing.svg', 'skills/tujing/SKILL.md'
$catalogFiles = @('README.md', '.agents/plugins/marketplace.json') + @($pluginFiles | ForEach-Object { "plugins/tujing/$_" })
New-ReleaseZip "tujing-codex-$version-universal.zip" $root $catalogFiles
New-ReleaseZip "tujing-$version-plugin.zip" $folder $pluginFiles 'tujing/'
