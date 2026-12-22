# Run with PowerShell 7 and Microsoft Edge on Windows.
param([string]$Edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe')
$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$work = Join-Path $project '.godot/web-host-test'
New-Item -ItemType Directory -Force $work | Out-Null
$preset = Get-Content (Join-Path $project 'export_presets.cfg') -Raw
if ($preset -notmatch 'html/custom_html_shell="res://web_host/index.html"' -or $preset -notmatch 'html/canvas_resize_policy=0') {
    throw 'Web export must use the tested HTML shell with manual canvas sizing.'
}
$hostHtml = (Get-Content (Join-Path $project 'web_host/index.html') -Raw).Replace('$GODOT_HEAD_INCLUDE', '').Replace('$GODOT_URL', 'stub.js').Replace('$GODOT_CONFIG', '{canvasResizePolicy:0}')
Set-Content -Encoding utf8 (Join-Path $work 'host.html') $hostHtml
@'
class Engine {
  constructor(config) {
    if (config.canvasResizePolicy !== 0) throw Error('Incorrect resize policy');
  }
  startGame() { return Promise.resolve(); }
}
'@ | Set-Content (Join-Path $work 'stub.js')
@'
<!doctype html><html><body><pre id="result">WAIT</pre><script>
(async () => {
  for (const [width, height] of [[1280,720], [390,844], [960,300]]) {
    const iframe = document.createElement('iframe');
    iframe.style.cssText = `width:${width}px;height:${height}px;border:0`;
    iframe.src = 'host.html';
    await new Promise(resolve => { iframe.onload = resolve; document.body.append(iframe); });
    const doc = iframe.contentDocument;
    const win = iframe.contentWindow;
    const canvas = doc.querySelector('#canvas');
    const frame = doc.querySelector('.frame');
    const button = doc.querySelector('#btn-fullscreen');
    const c = canvas.getBoundingClientRect();
    const f = frame.getBoundingClientRect();
    if (Math.abs(c.width / c.height - 16 / 9) > 0.015 || c.width > f.width + 1 || c.height > f.height + 1 || c.width <= 0) throw Error(`Canvas layout ${width}x${height}`);
    if (doc.documentElement.scrollWidth > width || doc.documentElement.scrollHeight > height) throw Error(`Page overflow ${width}x${height}`);
    if (canvas.width !== 1152 || canvas.height !== 648) throw Error('Game resolution changed');
    if (doc.activeElement !== canvas) throw Error('Startup focus');
    let requests = 0;
    frame.requestFullscreen = async () => { requests++; };
    button.disabled = false;
    button.focus();
    button.click();
    await new Promise(resolve => setTimeout(resolve, 25));
    if (doc.activeElement !== canvas || requests !== 1) throw Error('Toolbar focus or fullscreen request');
    button.focus();
    canvas.dispatchEvent(new win.Event('pointerdown'));
    if (doc.activeElement !== canvas) throw Error('Pointer focus');
    canvas.dispatchEvent(new win.KeyboardEvent('keydown', {code: 'KeyF'}));
    await new Promise(resolve => setTimeout(resolve, 25));
    if (requests !== 2) throw Error('Fullscreen shortcut');
    button.focus();
    doc.dispatchEvent(new win.Event('fullscreenchange'));
    if (doc.activeElement !== canvas) throw Error('Fullscreen transition focus');
    iframe.remove();
  }
  document.querySelector('#result').textContent = 'PASS WEB HOST';
})().catch(error => document.querySelector('#result').textContent = 'FAIL ' + error.message);
</script></body></html>
'@ | Set-Content (Join-Path $work 'test.html')
$profile = Join-Path $work 'edge-profile'
$url = ([uri](Join-Path $work 'test.html')).AbsoluteUri
$output = Join-Path $work 'browser-out.txt'
$errors = Join-Path $work 'browser-err.txt'
$browser = Start-Process -FilePath $Edge -ArgumentList @('--headless', '--disable-gpu', '--no-first-run', '--disable-extensions', '--allow-file-access-from-files', "`"--user-data-dir=$profile`"", '--virtual-time-budget=5000', '--dump-dom', $url) -WindowStyle Hidden -RedirectStandardOutput $output -RedirectStandardError $errors -PassThru
if (-not $browser.WaitForExit(30000)) {
    $browser.Kill()
    throw 'Browser test timed out.'
}
if ($browser.ExitCode -ne 0 -or -not (Select-String -LiteralPath $output -SimpleMatch '<pre id="result">PASS WEB HOST</pre>' -Quiet)) {
    throw "Web host check failed. See $output and $errors"
}
Write-Output 'PASS WEB HOST (three viewport sizes, keyboard and pointer focus, fullscreen request)'
