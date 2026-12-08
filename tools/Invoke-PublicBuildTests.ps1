$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
python -m pip install --disable-pip-version-check uv==0.13.13
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
uv sync --frozen --group dev --extra s3
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# The manifest declares Windows-only tzdata, but the committed lock omits it.
# Keep the rest of the environment locked; remove this shim after the lock is refreshed.
if ($IsWindows) {
    $tzdataRequirements = New-TemporaryFile
    try {
        Set-Content -LiteralPath $tzdataRequirements.FullName -Encoding ascii -Value 'tzdata==2026.6 --hash=sha256:0a10eec6e13ef16b627fabed9a5f2ba61a62b1c67f327305f4e7e412a70b4aec'
        uv pip install --require-hashes --only-binary ':all:' --no-deps -r $tzdataRequirements.FullName
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    } finally {
        Remove-Item -LiteralPath $tzdataRequirements.FullName
    }
}

uv run --no-sync pytest -m 'not integration and not slow' -q
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host 'TELEGRAM_MCP_PUBLIC_BUILD_TESTS_PASS'
