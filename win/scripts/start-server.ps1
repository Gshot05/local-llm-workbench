[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$ServerPath,

    [Parameter(Mandatory)]
    [string]$ModelPath,

    [ValidateRange(1, 65535)]
    [int]$Port = 8080,

    [ValidateRange(1, [int]::MaxValue)]
    [int]$ContextSize = 4096
)

$ErrorActionPreference = 'Stop'

$server = Get-Item -LiteralPath $ServerPath
$model = Get-Item -LiteralPath $ModelPath
if ($server -isnot [System.IO.FileInfo] -or $server.Extension -ne '.exe') {
    throw 'ServerPath must point to a local llama-server executable.'
}
if ($model -isnot [System.IO.FileInfo] -or $model.Extension -ne '.gguf') {
    throw 'ModelPath must point to a local .gguf file.'
}

$listeners = Get-NetTCPConnection -State Listen | Where-Object LocalPort -EQ $Port
if ($listeners) {
    throw "Port $Port already has a listener. Select a free port."
}

$serverArguments = @(
    '--model', $model.FullName,
    '--alias', 'workbench-local',
    '--host', '127.0.0.1',
    '--port', $Port,
    '--ctx-size', $ContextSize,
    '--parallel', 1
)
& $server.FullName @serverArguments
exit $LASTEXITCODE
