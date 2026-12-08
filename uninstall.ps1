# english-skill uninstaller (Windows / PowerShell): removes the skills from every AI tool (global installs).
#
#   irm https://raw.githubusercontent.com/jamacio/english-skill/main/uninstall.ps1 | iex
#
# For a -Project install, run inside that project:  install.ps1 <tool> -Project -Uninstall
& {
  $u      = $env:USERPROFILE
  $skills = @('english-a1', 'english-b1', 'english-c1')

  function Remove-IfEmpty([string]$d) {
    if ((Test-Path $d) -and -not (Get-ChildItem -Force $d)) { Remove-Item -Force $d }
  }

  $skillDirs = @(
    "$u\.claude\skills",    # Claude Code
    "$u\.copilot\skills",   # GitHub Copilot
    "$u\.agents\skills",    # OpenAI Codex
    "$u\.codex\skills"      # OpenAI Codex (older location)
  )
  foreach ($d in $skillDirs) {
    foreach ($s in $skills) {
      if (Test-Path "$d\$s") { Remove-Item -Recurse -Force "$d\$s"; Write-Host "removed $d\$s" }
    }
    Remove-IfEmpty $d; Remove-IfEmpty (Split-Path $d -Parent)
  }

  foreach ($s in $skills) {   # Gemini CLI
    $f = "$u\.gemini\commands\$s.toml"
    if (Test-Path $f) { Remove-Item -Force $f; Write-Host "removed $f" }
  }
  Remove-IfEmpty "$u\.gemini\commands"; Remove-IfEmpty "$u\.gemini"

  if (Test-Path "$u\english-skill-prompts") {   # exported files
    Remove-Item -Recurse -Force "$u\english-skill-prompts"; Write-Host "removed $u\english-skill-prompts"
  }

  Write-Host 'english-skill removed.'
}
