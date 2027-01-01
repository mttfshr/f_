# New to Max?

This page explains what's in `f_` and how the modules get made, for people who make images and don't write code. You don't need to install anything to read it.

If you just want to play with the modules, go to the [install guide](install.md).

## Max, Vsynth and f_

[Max](https://cycling74.com/) is a program for making sound, video, and interactive work. Instead of typing instructions, you connect boxes with lines, and the result is called a patch.

[Vsynth](https://www.kevinkripper.com/vsynth), by Kevin Kripper, adds a video synthesizer to Max, with boxes that make patterns and boxes that bend and color them.

`f_` is my set of extra pieces for Vsynth. Each one is a module, a small panel with dials that does one thing, eg. splitting the frame between pictures, adding grain, or swirling an image. You plug pictures in at the top and take the result from the bottom.

![A Max patch: four pictures go through a router, then into a Splitscreen module and a Blend module](images/demo-route.png)

*One of the demo patches. Pictures flow down the cords; the black panels are `f_` modules.*

## How a module works

Modules work in different ways. Some make or change pictures, others work with sound or send control signals to other modules.

```text
 a picture in  ──>  [ module: a panel of dials ]  ──>  a picture out
                              ^
                              └── control signals from other modules
```

Many of the image-related modules start from the same idea. You write a rule that answers one question: what color should a given pixel be? The graphics chip asks that for every pixel at once, many times a second. A rule like that is called a shader.

For example, to fade toward the negative, you take the original pixel, work out its opposite color, and mix the two by however far the dial is turned.

## How I build them

Normally you build a Max patch by hand, adding boxes and dragging cords. The patch layout IS the code's representation, and you can wire up UI elements like dials and switches in the same interface alongside boxes that represent functions and operators. In that respect your layout matters a lot, since it needs to be clear.

Vsynth differs a little from many other areas in Max in that the creator made sure that most modules have a presentation layout that's ready to perform with, eg. the dials and sliders are all well labeled and thoughtfully arranged. 

For `f_` I don't make each module's layout by hand. Instead I generate the layouts programmatically. The development process outputs key files that the scripts read to build the layout:

- the **definition**, a list of settings: the module's name, which dials it has, and how far each one turns
- the **codebox** (or a few), which does the work. In a shader, this is the rule for the colors

The build script re-lays out the module on each run, and the dials and bypass switch land in the same places from one module to the next. When I improve the script, every module can pick up the change.

I'm getting better at this kind of templated layout concept, and I admit some layouts are more successful than others. 

## How I check them

A broken shader often just shows black, or something that looks almost right. Looking at it is a poor way to find mistakes, so for a shader I check in three steps:

1. **A mirror file written in Python.** I write the shader math a second time with automated unit tests. This helps me iterate on and confirm the underlying math.
2. **The bench.** A Max patch runs the real shader on the graphics chip and compares its picture, pixel by pixel, with the mirror's.
3. **Visual checks.** I open the module and play it. No test can tell me whether it looks good or whether a dial is worth turning.

If the bench disagrees with a mirror I trust, I know the problem is in the shader and the idea is probably fine. The [concepts guide](concepts.md) goes further into this.

## What's in the repository

The code lives in a [repository on GitHub](https://github.com/mttfshr/f_), a project folder that keeps its own history. These are the folders that matter most:

| Folder | What's in it |
|---|---|
| `package/` | The finished modules, which is what you install |
| `src/` | The codeboxes and definitions they're built from |
| `tests/` | The checks |
| `ideas/` | Notes on things I might make |
| `docs/` | The manuals |
| `.specify/` | Plans, task lists, and open questions |
| `build/` | The scripts that turn `src/` into `package/` |

## How the documents record the workflow

To follow one module all the way through, look at `f_gs`, which grows spots, worms, and mazes out of a simulated chemical reaction (Gray-Scott reaction-diffusion): the [idea note](https://github.com/mttfshr/f_/blob/main/ideas/f_gs.md), the [spec](https://github.com/mttfshr/f_/blob/main/.specify/stable/f_gs/spec.md), the [task list](https://github.com/mttfshr/f_/blob/main/.specify/stable/f_gs/tasks.md), and the [reference page](https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_gs.md) for the finished module. You don't need to follow every line. Where it came from is recorded too: the [credits](../../package/credits.md) say what follows other people's work, what license that's under, and what was cited from memory.

## Where to go next

- To play: [install Vsynth and f_](install.md), then open a help patch.
- To see how I work with AI: [how I build with AI and specs](method.md).
- To try making something: [the tutorial](development-flow.md). It involves typing code, and an agent can help with that.

If something here didn't make sense, please [open an issue](https://github.com/mttfshr/f_/issues) and tell me where you got lost.
