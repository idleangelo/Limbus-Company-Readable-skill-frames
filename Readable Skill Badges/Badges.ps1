# Readable Skill Badges - installer and uninstaller for Limbus Company.
# Started by Install.bat and Uninstall.bat. Uses no network, no registry and no administrator rights.
# It only writes to two files in LimbusCompany_Data and to this mod's own folder.
param([Parameter(Mandatory = $true)][ValidateSet('Install', 'Uninstall')][string]$Action)
$ErrorActionPreference = 'Stop'

$Build = '27648395'
$Files = @(
    @{ Name     = 'resources.assets'
       Original = '7432407DAB937CFF5B3A3473B0C02FEC9458542204172B5D4953DA515F031384'
       Modded   = '5B89B0E4F79C0AD7C98991629BAC3B7F4CB67D61023466980338D338BF9E4681' },
    @{ Name     = 'sharedassets1.assets'
       Original = '043D6D9ABBE9EEE1787C4CB5768DC601BF70B57CD8B96329944E52D98ACF2866'
       Modded   = '1A2BD25BAE4EFE6C8E68A64CB2531D2D02CA50361D1BF0424664C9F07E99E25B' }
)
$ModFolder = $PSScriptRoot
$Data      = Join-Path (Split-Path $ModFolder -Parent) 'LimbusCompany_Data'
$Patches   = Join-Path $ModFolder 'patches'
$Backup    = Join-Path $ModFolder 'backup'
$Temp      = Join-Path $ModFolder 'temp'
$SteamHelp = "To get the original files back, use Steam: right-click Limbus Company > Properties > Installed Files > Verify integrity of game files."

function Stop-WithMessage([string]$Text) { Write-Host ''; Write-Host $Text; exit 1 }

function Get-Sha256([string]$Path) {
    $sha = [Security.Cryptography.SHA256]::Create()
    $stream = [IO.File]::Open($Path, 'Open', 'Read', 'ReadWrite')
    try { return [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-', '') }
    finally { $stream.Dispose(); $sha.Dispose() }
}

function Test-File([string]$Path, [string]$Hash) {
    return ([IO.File]::Exists($Path) -and (Get-Sha256 $Path) -eq $Hash)
}

function Assert-GameClosed {
    if (Get-Process -Name 'LimbusCompany' -ErrorAction SilentlyContinue) {
        Stop-WithMessage 'Limbus Company is running. Close the game and try again. Nothing was changed.'
    }
}

# Swaps a finished file into place in one step, so the game never has a half-written file.
function Move-IntoPlace([string]$NewFile, [string]$Target) {
    [IO.File]::Replace($NewFile, $Target, [NullString]::Value)
}

# Builds the modded file. A patch is a list of steps: 0 = take new bytes from the patch,
# 1 = copy bytes from the original .assets file, 2 = copy bytes from the game's .assets.resS file.
function New-PatchedFile([string]$Name, [string]$Destination) {
    $original = Join-Path $Data $Name
    $open = @(); $buffer = New-Object byte[] 1048576
    try {
        $patch = [IO.File]::OpenRead((Join-Path $Patches "$Name.patch")); $open += $patch
        $reader = New-Object IO.BinaryReader($patch)
        if ([Text.Encoding]::ASCII.GetString($reader.ReadBytes(8)) -ne 'RSBPATCH' -or $reader.ReadInt32() -ne 1) { throw "$Name.patch is damaged." }
        $count = $reader.ReadInt32()
        $kinds = New-Object byte[] $count; $offsets = New-Object long[] $count; $lengths = New-Object int[] $count
        for ($i = 0; $i -lt $count; $i++) { $kinds[$i] = $reader.ReadByte(); $offsets[$i] = $reader.ReadInt64(); $lengths[$i] = $reader.ReadInt32() }
        # The new bytes start right after the list of steps, and are used in order.
        $sources = @($patch, $null, $null)
        $sources[1] = [IO.File]::Open($original, 'Open', 'Read', 'Read'); $open += $sources[1]
        $sources[2] = [IO.File]::Open("$original.resS", 'Open', 'Read', 'Read'); $open += $sources[2]
        $out = [IO.File]::Create($Destination); $open += $out
        for ($i = 0; $i -lt $count; $i++) {
            $source = $sources[$kinds[$i]]; $left = $lengths[$i]
            if ($kinds[$i] -ne 0) { [void]$source.Seek($offsets[$i], 'Begin') }
            while ($left -gt 0) {
                $read = $source.Read($buffer, 0, [Math]::Min($left, $buffer.Length))
                if ($read -le 0) { throw "A file ended too early while building $Name." }
                $out.Write($buffer, 0, $read); $left -= $read
            }
        }
        $out.Flush($true)
    }
    finally { foreach ($s in $open) { $s.Dispose() } }
}

# Puts back the original of every file that is not the original right now. Returns $true if both are originals afterwards.
function Restore-Originals {
    $ok = $true
    foreach ($f in $Files) {
        $target = Join-Path $Data $f.Name
        try {
            if (Test-File $target $f.Original) { continue }
            $copy = Join-Path $Temp "$($f.Name).restore"
            [IO.File]::Copy((Join-Path $Backup $f.Name), $copy, $true)
            if (-not (Test-File $copy $f.Original)) { throw 'The copy of the backup is damaged.' }
            if ([IO.File]::Exists($target)) { Move-IntoPlace $copy $target } else { [IO.File]::Move($copy, $target) }
            if (-not (Test-File $target $f.Original)) { throw 'The restored file is not the original.' }
        }
        catch { $ok = $false; Write-Host "Could not restore $($f.Name): $($_.Exception.Message)" }
    }
    return $ok
}

function Remove-Temp { if ([IO.Directory]::Exists($Temp)) { try { [IO.Directory]::Delete($Temp, $true) } catch { } } }

function Get-FileStates {
    foreach ($f in $Files) {
        $path = Join-Path $Data $f.Name
        if (-not [IO.File]::Exists($path)) { 'missing'; continue }
        $hash = Get-Sha256 $path
        if ($hash -eq $f.Original) { 'original' } elseif ($hash -eq $f.Modded) { 'modded' } else { 'unknown' }
    }
}

function Install-Badges {
    $states = @(Get-FileStates)
    if (@($states | Where-Object { $_ -eq 'modded' }).Count -eq 2) { Stop-WithMessage 'The badges are already installed. Nothing was changed.' }
    if (@($states | Where-Object { $_ -eq 'original' }).Count -ne 2) {
        Stop-WithMessage "This mod does not match your game files. It only works with game build $Build and unmodified files.`r`nThe game may have been updated, or another mod may have changed the same files. Nothing was changed."
    }
    $swapping = $false
    try {
        [void][IO.Directory]::CreateDirectory($Temp); [void][IO.Directory]::CreateDirectory($Backup)
        Write-Host 'Building the new files. This can take a minute...'
        foreach ($f in $Files) {
            $new = Join-Path $Temp $f.Name
            New-PatchedFile $f.Name $new
            if (-not (Test-File $new $f.Modded)) { throw "The new $($f.Name) did not come out right. Your game version may differ from build $Build." }
        }
        Write-Host 'Backing up the original files...'
        foreach ($f in $Files) {
            $copy = Join-Path $Backup $f.Name
            if (-not (Test-File $copy $f.Original)) {
                [IO.File]::Copy((Join-Path $Data $f.Name), $copy, $true)
                if (-not (Test-File $copy $f.Original)) { throw "The backup of $($f.Name) could not be verified." }
            }
        }
        Assert-GameClosed
        Write-Host 'Swapping the files in...'
        $swapping = $true
        foreach ($f in $Files) {
            $target = Join-Path $Data $f.Name
            Move-IntoPlace (Join-Path $Temp $f.Name) $target
            if (-not (Test-File $target $f.Modded)) { throw "$($f.Name) could not be verified after the swap." }
        }
    }
    catch {
        Write-Host ''; Write-Host "Something went wrong: $($_.Exception.Message)"
        if (-not $swapping) { Stop-WithMessage 'The badges were not installed. Your game files were not changed.' }
        if (Restore-Originals) { Stop-WithMessage 'The badges were not installed. Both original game files are in place.' }
        Stop-WithMessage "The original files could not all be put back. $SteamHelp"
    }
    Write-Host ''; Write-Host 'Done. The badges are installed.'
    Write-Host 'Keep this folder: Uninstall.bat needs the backup inside it.'
}

function Uninstall-Badges {
    $states = @(Get-FileStates)
    if (@($states | Where-Object { $_ -eq 'original' }).Count -eq 2) { Stop-WithMessage 'The badges are not installed. Your files are already the originals. Nothing was changed.' }
    if (@($states | Where-Object { $_ -eq 'unknown' -or $_ -eq 'missing' }).Count -gt 0) {
        Stop-WithMessage "The game files are not the ones this mod installed. The game was probably updated. Nothing was changed.`r`n$SteamHelp"
    }
    foreach ($f in $Files) {
        if (-not (Test-File (Join-Path $Backup $f.Name) $f.Original)) { Stop-WithMessage "The backup of $($f.Name) is missing or damaged. Nothing was changed.`r`n$SteamHelp" }
    }
    Write-Host 'Putting the original files back...'
    [void][IO.Directory]::CreateDirectory($Temp)
    if (-not (Restore-Originals)) { Stop-WithMessage "Not all files could be restored. Close the game and Steam, then run Uninstall.bat again.`r`n$SteamHelp" }
    Write-Host ''; Write-Host 'Done. Both original files are back. You can delete this mod folder now.'
}

try {
    Write-Host "Readable Skill Badges (for Limbus Company build $Build)"; Write-Host ''
    if (-not [IO.Directory]::Exists($Data)) {
        Stop-WithMessage "LimbusCompany_Data was not found.`r`nPut the whole 'Readable Skill Badges' folder inside the Limbus Company game folder, next to LimbusCompany.exe, and try again.`r`nNothing was changed."
    }
    Assert-GameClosed
    Write-Host 'Checking your game files...'
    if ($Action -eq 'Install') { Install-Badges } else { Uninstall-Badges }
    exit 0
}
catch { Stop-WithMessage "Stopped: $($_.Exception.Message)" }
finally { Remove-Temp }
