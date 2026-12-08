# english-skill installer (Windows / PowerShell).
# Installs the skills english-a1, english-b1, english-c1 for your AI assistants.
#
# One-line install (all tools), in PowerShell:
#   irm https://raw.githubusercontent.com/jamacio/english-skill/main/install.ps1 | iex
# One tool only:
#   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/jamacio/english-skill/main/install.ps1))) copilot
# From a clone:
#   powershell -ExecutionPolicy Bypass -File .\install.ps1 [TOOL] [-Project] [-Uninstall]
#
# TOOL (default: all):
#   claude    Claude Code                     ~\.claude\skills       -Project: .\.claude\skills
#   copilot   GitHub Copilot (VS Code + CLI)  ~\.copilot\skills      -Project: .\.github\skills
#   codex     OpenAI Codex                    ~\.agents\skills
#   gemini    Gemini CLI commands             ~\.gemini\commands     -Project: .\.gemini\commands
#   export    Files for ChatGPT, Gemini web or any chat: ~\english-skill-prompts
#   all       All of the above (global only)
param(
  [ValidateSet('all', 'claude', 'copilot', 'codex', 'gemini', 'export')]
  [string]$Tool = 'all',
  [switch]$Project,
  [switch]$Uninstall
)

# Everything runs in a child scope, so nothing leaks into your PowerShell session
# when the script is run with "irm ... | iex".
& {
  $ErrorActionPreference = 'Stop'
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

  $Ref      = if ($env:ENGLISH_SKILL_REF) { $env:ENGLISH_SKILL_REF } else { 'main' }
  $Raw      = "https://raw.githubusercontent.com/jamacio/english-skill/$Ref"
  $Skills   = @('english-a1', 'english-b1', 'english-c1')
  $AllTools = @('claude', 'copilot', 'codex', 'gemini', 'export')
  $UserDir  = $env:USERPROFILE
  $Here     = (Get-Location).Path
  $Utf8     = New-Object System.Text.UTF8Encoding($false)   # UTF-8 without BOM

  if ($Tool -eq 'all' -and $Project) {
    Write-Host '-Project needs a tool: claude, copilot or gemini (e.g. install.ps1 copilot -Project).' -ForegroundColor Red
    return
  }

  # -------------------------------------------------------------------------
  # Where the skill files come from: the local clone, or a download from GitHub.
  # -------------------------------------------------------------------------
  $RepoDir = $PSScriptRoot   # empty when run with "irm ... | iex"
  $TempDir = $null
  if ($RepoDir -and (Test-Path (Join-Path $RepoDir 'skills'))) {
    $SrcDir = Join-Path $RepoDir 'skills'
  } elseif (-not $Uninstall) {
    $TempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("english-skill-" + [guid]::NewGuid())
    $SrcDir  = $TempDir
    Write-Host "Downloading english-skill ($Ref) from GitHub...`n"
    foreach ($s in $Skills) {
      New-Item -ItemType Directory -Force -Path (Join-Path $SrcDir $s) | Out-Null
      Invoke-WebRequest -UseBasicParsing -Uri "$Raw/skills/$s/SKILL.md" -OutFile (Join-Path $SrcDir "$s\SKILL.md")
    }
  }

  # A -Project install writes into the current folder: never into this repository itself.
  if ($Project -and -not $Uninstall -and $RepoDir -and ($Here.TrimEnd('\') -eq $RepoDir.TrimEnd('\'))) {
    Write-Host ("This command writes files into the current folder, and you are inside the english-skill repository.`n" +
                "Go to the project where you want the skills, then run it with the full path:`n" +
                "  cd C:\path\to\your-project; powershell -ExecutionPolicy Bypass -File `"$RepoDir\install.ps1`" $Tool -Project") -ForegroundColor Red
    return
  }

  # -------------------------------------------------------------------------
  # Helpers
  # -------------------------------------------------------------------------
  function Write-Utf8([string]$Path, [string]$Text) { [System.IO.File]::WriteAllText($Path, $Text, $Utf8) }

  # Body of a SKILL.md without its front-matter block.
  function Get-Body([string]$File) {
    $marks = 0; $out = New-Object System.Collections.Generic.List[string]
    foreach ($l in [System.IO.File]::ReadAllLines($File, $Utf8)) {
      if ($marks -ge 2) { $out.Add($l); continue }
      if ($l -match '^---\s*$') { $marks++ }
    }
    return ($out -join "`n")
  }

  # One front-matter field (single line) of a SKILL.md.
  function Get-Field([string]$File, [string]$Name) {
    foreach ($l in [System.IO.File]::ReadAllLines($File, $Utf8)) {
      if ($l -match "^${Name}:\s*(.*)$") { return $Matches[1].Trim().Trim('"') }
    }
    return ''
  }

  function Copy-Skills([string]$Target) {
    New-Item -ItemType Directory -Force -Path $Target | Out-Null
    foreach ($s in $Skills) {
      $dest = Join-Path $Target $s
      if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
      Copy-Item -Recurse (Join-Path $SrcDir $s) $dest
      Write-Host "  installed $dest"
    }
  }

  function Remove-Skills([string]$Dir, [string]$Suffix = '') {
    foreach ($s in $Skills) {
      $p = Join-Path $Dir "$s$Suffix"
      if (Test-Path $p) { Remove-Item -Recurse -Force $p; Write-Host "  removed $p" }
    }
    # Remove the folder (and an empty .github / .gemini parent) if nothing else is left in it.
    foreach ($d in @($Dir, (Split-Path $Dir -Parent))) {
      if ((Test-Path $d) -and -not (Get-ChildItem -Force $d)) { Remove-Item -Force $d }
    }
  }

  # -------------------------------------------------------------------------
  # One tool
  # -------------------------------------------------------------------------
  function Invoke-Tool([string]$T) {
    switch ($T) {
      'claude' {
        Write-Host 'Claude Code'
        $dir = if ($Project) { Join-Path $Here '.claude\skills' } else { Join-Path $UserDir '.claude\skills' }
        if ($Uninstall) { Remove-Skills $dir; return }
        Copy-Skills $dir
        Write-Host '  -> restart Claude Code, then type: /english-a1 SpaceX'
      }
      'copilot' {
        Write-Host 'GitHub Copilot'
        $dir = if ($Project) { Join-Path $Here '.github\skills' } else { Join-Path $UserDir '.copilot\skills' }
        if ($Uninstall) {
          Remove-Skills $dir
          if ($Project) { Remove-Skills (Join-Path $Here '.github\prompts') '.prompt.md' }  # older versions
          return
        }
        Copy-Skills $dir
        Write-Host '  -> restart VS Code, then in Copilot Chat type: /english-a1 SpaceX'
      }
      'codex' {
        Write-Host 'OpenAI Codex'
        if ($Project) { Write-Host '  only the global install is supported' -ForegroundColor Red; return }
        $dir = Join-Path $UserDir '.agents\skills'
        if ($Uninstall) { Remove-Skills $dir; Remove-Skills (Join-Path $UserDir '.codex\skills'); return }
        Copy-Skills $dir
        Write-Host '  -> restart Codex, then ask: talk about SpaceX in basic English'
      }
      'gemini' {
        Write-Host 'Gemini CLI'
        $dir = if ($Project) { Join-Path $Here '.gemini\commands' } else { Join-Path $UserDir '.gemini\commands' }
        if ($Uninstall) { Remove-Skills $dir '.toml'; return }
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        foreach ($s in $Skills) {
          $f    = Join-Path $SrcDir "$s\SKILL.md"
          $desc = (Get-Field $f 'description').Replace('\', '\\').Replace('"', '\"')
          $toml = "description = `"$desc`"`nprompt = '''`n" + (Get-Body $f) +
                  "`n`nThe topic, news, link or text from the user: {{args}}`n'''`n"
          $dest = Join-Path $dir "$s.toml"
          Write-Utf8 $dest $toml
          Write-Host "  installed $dest"
        }
        Write-Host '  -> in Gemini CLI type: /english-a1 SpaceX'
      }
      'export' {
        Write-Host 'Files for ChatGPT / Gemini web / any chat'
        $dir = Join-Path $UserDir 'english-skill-prompts'
        if ($Uninstall) {
          if (Test-Path $dir) { Remove-Item -Recurse -Force $dir; Write-Host "  removed $dir" }
          return
        }
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        foreach ($s in $Skills) {
          $dest = Join-Path $dir "$s.md"
          Write-Utf8 $dest (Get-Body (Join-Path $SrcDir "$s\SKILL.md"))
          Write-Host "  exported $dest"
        }
        Write-Host '  -> upload or paste one of these files into ChatGPT, Gemini or any chat'
      }
    }
  }

  try {
    $tools = if ($Tool -eq 'all') { $AllTools } else { @($Tool) }
    foreach ($t in $tools) { Invoke-Tool $t; Write-Host '' }
    if ($Uninstall) { Write-Host 'english-skill removed.' } else { Write-Host 'english-skill installed.' }
  } finally {
    if ($TempDir -and (Test-Path $TempDir)) { Remove-Item -Recurse -Force $TempDir }
  }
}
