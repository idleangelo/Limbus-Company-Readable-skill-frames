# Readable Skill Badges for Limbus Company (Updated for Dec 31 2026 patch)

Replaces the ornament at the top right of skill portraits with a plain label, so you can tell skills apart at a glance:

- Skill 1 shows **1**
- Skill 2 shows **2**
- Skill 3 shows **EX**

Only the frames for skills 1, 2 and 3 were edited.

[Youtube Video demo ](https://youtu.be/pJXHJKnUOVc)

![Skill portraits in battle with 1, 2 and EX badges](images/skill-badges.png)

## Read this first: ban risk

Limbus Company's [terms of service](https://limbuscompany.com/terms-of-service/) (Article 10.12 and 10.13) forbid modifying the game and allow penalties up to a permanent ban. This mod changes two of the game's files. It only changes how the badges look, but there is no official permission for it. **Use it at your own risk.**

I am using this on my main account. I am willing to risk losing everything if the account gets flagged. I really just want to be able to read the skills. I will immediately stop updating and archive the mod if that happens.
<img width="699" height="173" alt="image" src="https://github.com/user-attachments/assets/567fda5e-13b6-429c-9826-c892d0d1f8a7" />


## Supported version
A game update can remove the badges, and a new release of the mod is then needed. (untested, will update Jan 7)

## Install

You need about 500 MB of free disk space.

1. Close Limbus Company.
2. Download the zip from this repository's [Releases](https://github.com/idleangelo/Limbus-Company-Readable-skill-frames/releases) page and extract it into Limbus Company Folder.
   
   On steam: right click limbus company -> Manage -> Browse local files.

   The `Readable Skill Badges` folder should sit right next to `LimbusCompany.exe`.
4. Open the `Readable Skill Badges` folder and double-click `Install.bat`.

Keep the folder afterwards. It holds the backup of your original files.

## Uninstall

1. Close Limbus Company.
2. Double-click `Uninstall.bat` in the same folder.

If that doesn't work, or the game has updated since you installed, use Steam's **Properties > Installed Files > Verify integrity of game files**.

## What the installer does

`Install.bat` and `Uninstall.bat` only start `Badges.ps1`, a plain PowerShell script you can open and read. There is no exe, and the script doesn't use the internet, ask for administrator rights or change the registry. The `.bat` files start PowerShell with `-ExecutionPolicy Bypass`, which lets this script run without changing your Windows settings.

1. Checks that the game is closed and that your files are the supported version.
2. Builds the changed files in a temporary folder, from your own copies plus the patches in `patches/`, and checks them.
3. Backs up your originals inside the mod folder, then replaces these two files in `LimbusCompany_Data`:
   - `resources.assets`
   - `sharedassets1.assets`

If replacing a file fails, the installer puts your originals back. If a file is locked during uninstall, close whatever is using it and run `Uninstall.bat` again.

Windows may warn you about a downloaded `.bat` file. Read the scripts before you decide to run them.

## Known limits
- It doesn't work through mod managers or LimbusModLoader.

## Credits

This is an unofficial fan project, not affiliated with or endorsed by Project Moon. Limbus Company and its artwork belong to Project Moon. This repository doesn't include the full game files, but the badge images contain redrawn parts of the original frame art.

The badge images, installer and this page were made with AI help.
