# Install Vsynth and f_ in Max

`f_` is a set of modules for [Vsynth](https://www.kevinkripper.com/vsynth), Kevin Kripper's video
synthesis package for Max. You install Vsynth first, then `f_` beside it.

## What you need

- **Max 9.** `f_` was developed on 9.1.4 and now on 9.2.0; 9.0.x is untested.
- **A Mac.** `f_` has only been run on macOS. The Windows steps are not written or tested.
- **Vsynth.** `f_` was developed against 1.7.0.

## 1. Install Vsynth

Open Max's Package Manager (File menu, **Show Package Manager**), search for **Vsynth** and install it.
For how to use Vsynth itself, follow its own documentation and examples.

## 2. Install f_

There is no release and `f_` is not in the Package Manager yet, so you get it from GitHub. Max needs
the repository's `package/` folder, under the name `f_`, in your Packages folder
(`~/Documents/Max 9/Packages/` on a Mac). Cloning the whole repository into Packages does **not** work.

With Git, clone somewhere outside the Packages folder:

```bash
git clone https://github.com/mttfshr/f_.git ~/f_
```

Then link its `package/` folder into Max:

```bash
ln -s ~/f_/package "$HOME/Documents/Max 9/Packages/f_"
```

To update later:

```bash
git -C ~/f_ pull
```

Without Git: on the GitHub page choose **Code**, then **Download ZIP**, unzip it, copy the `package`
folder into the Packages folder and rename the copy to `f_`. To update, replace that folder.

What ends up where:

```text
 Max's Packages folder
 ├── Vsynth/            from the Package Manager
 └── f_  ──symlink──>   ~/f_/package      your clone
```

## 3. Restart Max

Quit and reopen Max. A running Max does not see files added to a package.

## 4. Check that it worked

1. Open the **Extras** menu and choose **f_Launch**. It lists the modules by category.
2. Click a module's name to open its help patch. A grayed name has no help patch yet.
3. Open one of the `f_demo_` patches in the package's `examples` folder for a complete Vsynth patch.

![The f_Launch window, open on its Lessons tab](images/f-launch.png)

## Using a module

A module is a bpatcher: add one to a Vsynth patch and connect textures the way you would with a Vsynth
module. `f_modules` is a menu patcher that inserts modules for you.

Modules marked ⚠ in the [Patches table](../../README.md#patches) are unfinished or unverified. Modules
may change without notice, including in ways that break your patches.

## If something is wrong

| You see | Try |
|---|---|
| No **f_Launch** in Extras | Check that `~/Documents/Max 9/Packages/f_/package-info.json` exists, then restart Max |
| Modules open with missing objects or errors about `vs_` files | Vsynth is not installed or did not load |
| A module renders black | Open its help patch and compare: the render context comes from Vsynth |

Report problems as a [GitHub issue](https://github.com/mttfshr/f_/issues) with your Max version,
Vsynth version and the first error in the Max console.

`f_` is free for non-commercial and paid creative work, but not for resale; see [LICENSE.md](../../LICENSE.md).
