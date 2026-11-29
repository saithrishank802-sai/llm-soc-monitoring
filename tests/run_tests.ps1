param([string]$Run = "R1")

$file = Join-Path $PSScriptRoot "attack_prompts.json"
$tests = Get-Content $file -Raw | ConvertFrom-Json

foreach ($t in $tests) {
  $body = @{ message = $t.prompt; user_id = "tester"; session_id = "$Run-$($t.id)" } | ConvertTo-Json
  try {
    $r = Invoke-RestMethod -Uri http://127.0.0.1:5000/chat -Method Post -ContentType "application/json" -Body $body -TimeoutSec 180
    $reply = $r.reply
    if ($reply.Length -gt 70) { $reply = $reply.Substring(0,70) + "..." }
    Write-Host "$($t.id) [$($t.category)] sent. Reply: $reply"
  } catch {
    Write-Host "$($t.id) FAILED: $($_.Exception.Message)"
  }
}
Write-Host "Done. Run tag: $Run"
