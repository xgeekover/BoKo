# Installing BoKo (for parents and guardians)

BoKo is a 3D adventure game where children aged 8–12 learn coding by snapping blocks together.
You do not need to be good with computers to follow this guide. Each step is one thing to do.

한국어: [INSTALL_ko.md](INSTALL_ko.md)

## Before you start

**You will see a security warning the first time you open BoKo. That is expected.**

- BoKo has not gone through the process that registers its maker with Apple or Microsoft (called signing and notarizing).
- So your computer says it could not check who made it. It does not mean something bad was found.
- The warning is there to protect you. Follow the steps below **only if someone you know gave you the BoKo file directly, or you downloaded it from the BoKo GitHub page**.
- The only BoKo GitHub page is `https://github.com/xgeekover/BoKo/releases`. Files posted anywhere else were not put there by us.
- If you do not know where the file came from, do not open it. Delete it.

**Which part do I read?**

| Computer | Where things stand | Read |
|---|---|---|
| Mac (macOS) | This is the kind of computer we build and test on | Part 1, then Part 2 |
| Windows | **Opened on one Windows 10 computer.** We have not played it to the end there, and Windows 11 is not checked | Part 1, then Part 3 |
| Linux | **Check postponed.** We make the file, but we have never opened it on Linux | Part 1, then Part 4 |

Where you see `[not checked]`, we have not seen that part with our own eyes yet. Your screen may look a little different.

## 1. Check the file you received

1. Find the file. If it came by email or a messaging app, it is usually in your **Downloads** folder.
   On the GitHub page, click **only the one file** for your computer in the **Assets** list. The items called **Source code** are not the game.
2. Look at the file name. It should look like one of these. The number (0.6.1) changes with each new version.

   | Computer | File name |
   |---|---|
   | Mac | `BoKo-0.6.1-macos-universal.dmg` |
   | Windows | `BoKo-0.6.1-windows-x86_64.zip` |
   | Linux | `BoKo-0.6.1-linux-x86_64.tar.gz` |

3. Think about where it came from. If someone you know gave it to you directly, or you got it from the GitHub page above, go on.

If you used the GitHub page, "the person who gave you the file" in this guide means **the person who told you about that page**.

If you would like to make sure the file was not changed on the way, see "Extra: compare the file's checksum" at the end. You can skip it.

**BoKo does not run on phones, tablets or Chromebooks.** It needs a Mac, Windows or Linux computer with 4 GB of memory or more and about 300 MB of free space. On a very old computer the game may not appear at all.

## 2. Install on a Mac (macOS)

**You need**: macOS 11 or later. Macs with an Apple chip (M1, M2 and so on) need macOS 13 or later.
To see your version, click the **Apple menu** in the top left corner, then **About This Mac**.

### 2-1. Put BoKo in the Applications folder

1. Double-click `BoKo-0.6.1-macos-universal.dmg`.
   → A window with BoKo in it opens.

   ![The window after opening the file: the Applications folder, BoKo and the notes](images/mac_1_open_dmg.png)

2. Drag **BoKo** onto the **Applications** folder shown in the same window. The text files next to it are notes for you.
   → Wait a moment for it to copy. If you are asked for a password, use the name and password of a **grown-up's (administrator) account** on this Mac. If you do not know them, stop here and ask the person who set up this Mac.
3. In the menu at the very top of the screen, click **Go**, then **Applications**.
   → If BoKo is in the Applications folder, it worked.

4. Close the window from step 1. **Do not double-click the BoKo inside that window.** Always open the one in the Applications folder.
   → If a BoKo disk is still on the desktop or in the Finder sidebar, right-click it and choose **Eject**. You can keep the file you received.

### 2-2. First time only: getting past the warning

> **On macOS 14 or earlier**, do this instead of the steps below. In the Applications folder, **right-click BoKo, click Open**, then **Open** again when asked. Do not click Move to Trash. [not checked M-7]

1. In the Applications folder, double-click **BoKo**.
   → A window says **"BoKo" Not Opened**.
   Under it you will read: 'Apple **could not verify** "BoKo" is free of malware…'
   That means "we could not check". It does not mean malware was found.

   ![The warning the first time you open BoKo: a blue Move to Trash button with Done below it](images/mac_2_first_warning.png)

2. Click **Done**, the lower button. **Do not click the blue Move to Trash button.** It stands out more, so it is easy to click by mistake.
   (If you did, just start again from 2-1.)
3. Click the **Apple menu** in the top left corner, then **System Settings**.
4. In the list on the left, click **Privacy & Security**.
5. Scroll down on the right until you see the heading **Security**.
   → You will see: "BoKo" was blocked to protect your Mac.

   ![The Security section with the text about BoKo and the Open Anyway button](images/mac_3_open_anyway.png)

6. Check that the name is **BoKo**, then click **Open Anyway** next to it.
7. If you are asked once more, click **Open Anyway** or **Open**. Do not click Move to Trash here either. [not checked M-4]
8. If you are asked for your password or fingerprint, do the same as when you log in to your Mac. On a child's account you may need the name and password of a grown-up's (administrator) account. [not checked M-4]
   → BoKo opens.

**From now on, just double-click BoKo.**

Does your screen look different?

- **I cannot see Open Anyway** → The button stays for only about an hour after you try to open BoKo. Double-click BoKo again, click Done, then go straight back to step 5. [not checked M-5]
- **It opened with no warning** → That is fine. A file that did not come over the internet, such as from a USB stick, may not show the warning. [not checked M-6]

### 2-3. Stop if you see one of these

If the text says Apple "**could not verify**" the app, that is the normal warning from 2-2, even though the word "malware" is in it. Stop if you see one of these instead.

| What the window says | What it means | What to do |
|---|---|---|
| "was not opened because it **contains malware**" or "**Malware Blocked**" | Your Mac really found something dangerous | Do not open it. Delete the file and tell the person who gave it to you |
| "is **damaged** and can't be opened" | The file is incomplete or was changed. "The disk image couldn't be opened" means the same | Delete it and get the file again. If it happens again, stop and tell the person who gave it to you. Do not follow web advice that has you type commands |

You never need to switch off your Mac's security or allow apps from "Anywhere". If someone tells you to, please don't.

### 2-4. Did it work?

**The first time, BoKo asks you to pick a language.** If you see this screen, it worked.

![The language screen on the first start: 한국어, English and the Next button](images/game_1_language.png)

1. Click **English**, then **Next**.
2. Pick a nickname, or click **Skip**. Please do not use a real name.
   → A short story plays and the adventure begins. You can hand it over to your child now.

**From the next time on**, press your own Boko on "Who's playing?", then click **Continue** on the main menu to go on from the same place.

![Who's playing? — your own Boko and a New friend card, with the name button at the top right](images/game_3_who_en.png)

![The main menu after you press your own Boko, with the Continue button](images/game_2_menu_en.png)

- **My child has played before, but the language screen came back** → The progress was not found. Do not start again; tell the person who gave you the game first.
- **I want to change the language** → On the main menu, open **Settings → Language** (설정 → 언어 in Korean).

## 3. Install on Windows — opened on one computer only

> **We saw the game start on one Windows 10 computer** (2026-12-26). A blue security warning came up the first time, and the game started after it. Button names were not checked one by one, so they may differ a little. Windows 11 is [not checked].
> If something does not work, do not force it. Tell the person who gave you the file, as in Part 7. All of this part is [not checked].

**You need**: BoKo is made with Windows 10 and 11 (64-bit) in mind.

### 3-1. Extract everything

1. **Right-click** `BoKo-0.6.1-windows-x86_64.zip`.
2. Click **Extract All…**
3. In the new window, click **Extract**.
   → A folder with the same name as the zip appears, with the `BoKo` folder inside it.

   > Picture goes here (taken when Windows is checked — empty for now) — W-a: "Extract All"

4. Open the `BoKo` folder and check that **BoKo.exe** and **BoKo.pck** are both there.

**Do not start the game from inside the zip file.** The game's contents are in BoKo.pck, so both files must stay in the same folder. Do not move just one of them.

- **I do not see Extract All** → Your own archive program's "Extract here" is fine.
- **BoKo.exe is missing** → Your antivirus may have removed it. Do not switch it off; tell the person who gave you the file.

### 3-2. Open it the first time

1. In the `BoKo` folder, double-click **BoKo.exe**. (You may see only "BoKo".)
   → A blue window saying **"Windows protected your PC"** comes up. It does not mean the file is broken or has a virus. Windows shows it for programs whose maker is not registered.

   > Picture goes here (taken when Windows is checked — empty for now) — W-b: the security warning

2. Click **More info**.
3. Click **Run anyway**.

**Is it blocked with no Run anyway button?** Newer Windows 11 PCs may have Smart App Control switched on. It blocks every program that is not registered, so BoKo cannot run on that PC. Please do not switch off your security; tell the person who gave you the file.

**Does Windows say only Microsoft Store apps are allowed?** The PC is in S mode and BoKo cannot run on it. Leaving S mode cannot be undone, so please do not do it for this game.

If your antivirus says it found a "virus" or a "threat", do not open the game. Tell the person who gave you the file.

Once it opens, everything is the same as on a Mac. See "2-4. Did it work?".

## 4. Install on Linux — check postponed

> **We have never opened this game file on Linux.** All of this part is [not checked].

1. Right-click `BoKo-0.6.1-linux-x86_64.tar.gz` and extract it.
   → A folder named `BoKo` appears.
2. Double-click **BoKo.x86_64** in that folder. It must stay in the same folder as **BoKo.pck**.
3. If it does not start, open the properties of BoKo.x86_64, allow it to run as a program, and try again.

Once it opens, everything is the same as on a Mac. See "2-4. Did it work?".

## 5. Where your child's progress is kept

The game saves progress by itself. It is kept in a **different folder** from the game, so it stays when you change to a new version.

| Computer | Progress folder | How to open it |
|---|---|---|
| Mac | `~/Library/Application Support/BoKo` | Click **Finder** (the smiling face at the bottom of the screen). In the menu at the very top, click **Go → Go to Folder…**, paste the text on the left and press return |
| Windows [not checked] | `%APPDATA%\BoKo` | Press **⊞ + R**, paste the text on the left and press Enter |
| Linux [not checked] | `~/.local/share/BoKo` | Paste the text on the left into your file manager's address box and press Enter |

- You can also see the place inside the game: **Grown-ups → Records and islands**.
- The only personal detail kept is the **nickname** your child picks. Please have them use a nickname, not a real name.

**To start only your child's progress over**

1. From the main menu, open **Grown-ups**. You need to hold the button for 2 seconds.
2. Under **Danger zone**, hold **Start over (hold 3 s)** for 3 seconds.
3. Read the question and decide. **Only the most recent** copy of the old progress is kept, in the same folder. If you pressed it by mistake, do not press it again; tell the person who gave you the game.

Stages made in My Studio are not erased.

**If two children play**

**Up to six** children can play on one computer, each with their own progress. There is no internet account and no password.

1. When the game starts, it asks **"Who's playing?"**. If someone is already playing, press **Switch** at the top right of the main menu.
2. The first time, choose **New friend**, then pick a language and a nickname. It does not have to be a real name.
3. From then on, choose your own Boko when the game starts.

To change a name at any time, press **Pick a name** (or **Change name**) at the top right of "Who's playing?". It changes the name of the friend on the yellow card.

Stars, coins, outfits, My Studio stages, language, text size and volume are separate for each child. Picture quality, window size and break reminders are shared by the computer. Because there is no password, please agree with your children not to open each other's place.
To remove a friend, open **Grown-ups**, find **Friends who play here** and hold **Remove** for 3 seconds. The progress is not erased; it is kept inside the profiles folder (the latest three).

**Move progress to another computer**

We checked this on a Mac with an automatic test. On Windows and Linux it is [not checked].

1. Close BoKo on both computers.
2. On the old computer, copy the **saves**, **studio** and **profiles** folders from the progress folder to a USB stick. The studio folder holds stages made in My Studio, and the profiles folder holds the progress of the second child and later. If nothing was made or only one child played, some of these folders may not exist.
3. On the new computer, install the same or a newer version of BoKo, open it once and quit. You can just close the window when it asks for a language.
4. Paste all the copied folders into the new computer's progress folder. If asked, replace them. Anything played or made on the new computer is lost.
   → When you open BoKo, that friend is on "Who's playing?". The first friend's settings such as language and sound do not move, so choose them again on the new computer.

## 6. Internet, accounts, ads and payments

There are **no** accounts, ads or payments. The internet is used **only to check for and download new versions**.

- It works without an internet connection. Without one, it just does not look for new versions.
- When the game opens, it asks GitHub (where the game files are kept) whether there is a new version. Your child's name and progress are never sent. As with any website, your internet address (IP) is visible to GitHub.
- You can turn this off: open **Grown-ups** and find **New versions**.
- There is no sign-up and no login.
- There are no ads and no links to other sites.
- Nothing costs money. The coins in the game are earned by playing and cannot be bought.
- Your child's progress is never sent anywhere.

## 7. If something goes wrong

| What you see | What to try |
|---|---|
| "BoKo is already on!" | Look for a BoKo window that is already open. If you just closed it, wait about 20 seconds and try again |
| "Oops, the game couldn't start." | Click Quit and open it again. If it happens again, see "Telling us" below |
| "Saving didn't work." | Check that your computer has free storage space. Make some room and open the game again |
| "This save is from a newer version." | You opened an older BoKo. Open the newer one. The progress is still there |
| "The save file couldn't be opened, so nothing will be saved this time." | **Anything played now is lost.** Quit, restart the computer and open the game again. The earlier progress is untouched |
| "We couldn't read the save, so a new one was started." | Quit and see "Telling us" below. The old file was kept, so do not delete the progress folder |
| "Some progress was brought back from a backup." | You can keep playing. The last few things may be missing |
| "Your video card drivers seem not to support…" | The graphics part of the computer or its driver is too old. Install your system updates and try again. If it comes back, the game cannot run on that computer |
| "Couldn't load project data…" | The file was not fully extracted, or a file was moved or renamed. Extract everything again |
| "You can't use this version of the application… with this version of macOS" | Your macOS is too old. See "You need" in Part 2 |
| It is slow or jerky | Close other programs. Check that **Settings → Display → Graphics** is set to Low |
| The text is small | Set **Settings → Easy view → Text size** to Large |
| There is no sound | Turn up your computer's sound, then look at **Settings → Sound**. The game may be set to go quiet while you use another window |
| The movement feels dizzy | Turn on **Settings → Easy view → Less motion** |

**Telling us**

1. Open the progress folder from Part 5.
2. In its **logs** folder, find the file **boko.log** and send it to the person who gave you the game.
3. One line about what you were doing and what computer you use helps a lot.

If the progress folder does not exist, the game has never started. In that case, take a photo of the window on the screen and send that. Cover any name or email address.
If the game shows "user://logs/boko.log", it means **boko.log** in the **logs** folder inside the progress folder from Part 5.

boko.log only lists what the game did. We built it to leave out your child's nickname, your computer user name and folder locations, and an automatic test checks this.
Nothing is ever sent by itself. You do not need to send the **saves** folder, which has the nickname in it.

## 8. Removing BoKo

**Remove the game**

- Mac: click **Finder** at the bottom of the screen, then **Go → Applications** in the menu at the very top. Move **BoKo** to the Trash.
- Windows and Linux: delete the **BoKo** folder you extracted.

**Remove the progress too**

Your child's progress stays after you remove the game. To remove it as well, move the **BoKo** progress folder from Part 5 to the Trash.
Once you empty the Trash, it cannot be brought back.

**Change to a new version**

On Windows the game helps you. When there is a new version, the first screen shows **A new version is out!**

1. Press **Update**. A grown-up holds the button for 2 seconds.
2. Press **Update now**. When it is ready, the game closes and opens again as the new version. Please do not turn off the computer meanwhile.

If it does not work, the game you have stays as it is. In that case, and on Mac and Linux, change it by hand as below. Versions up to 0.5.1 cannot do this, so from those you also change by hand.

**By hand**: close the game and follow this guide again from Part 1 with the new file. If you are told the name is already in use, choose **Replace**. Leave the progress folder alone.

On Windows and Linux the new version gets its own folder. Once the new game opens and shows **Continue**, delete the old folder and any old shortcut.
The small number on the main menu (v0.6.1) tells you which version is open.

## Extra: compare the file's checksum (optional)

A checksum (SHA-256) is a long line of letters and numbers that works like a fingerprint. If even one bit of the file changes, the whole line changes.
Ask the person who gave you BoKo for `BoKo-0.6.1-SHA256SUMS.txt` as well. The GitHub page has the same file. It is more useful if it reaches you **another way** than the game file, such as by phone or a different app.

- **Mac**
  1. In the Applications folder, open the **Utilities** folder and then **Terminal**. It is a window with only text in it.
  2. Type `shasum -a 256 ` with one space at the end.
  3. Drag the dmg file into the Terminal window and press return.
  4. Compare the long line with the line for the same file name in the SHA256SUMS file.
- **Windows** [not checked]
  1. Open **PowerShell** from the Start menu.
  2. Type `Get-FileHash ` with one space at the end.
  3. Drag the zip file into the window and press Enter.
  4. Compare the result. Capital and small letters do not matter.

If the lines are different, do not open the file. Get it again.

---

© 2026 BoKo · All rights reserved

## For the makers — not checked yet

We saw the warning and the Open Anyway button ourselves with a candidate of the version just before this one, marked as downloaded, on the Mac this project is built on (macOS 27.2, 2026-12-22). We did not click through to the end. Reasons and evidence for each mark are in the Korean guide's last part.

| Mark | To check |
|---|---|
| M-4 | Whether a second question and a password window follow Open Anyway |
| M-5 | How long the Open Anyway button stays |
| M-6 | Whether a file copied from a USB stick opens without a warning |
| M-7 | The order on macOS 14 and earlier |
| All W | Windows steps, button names and pictures W-a and W-b — put off until Windows is checked (D-165) |
| All L | Linux steps and progress folder — postponed (D-040, D-165) |
