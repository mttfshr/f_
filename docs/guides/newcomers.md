# Start here if you don't write code

You make images, maybe with video synthesis, and you've arrived at a page full of folders and files.
This is a tour of what you're looking at. You don't need to install anything, and nothing you click
while reading can break it.

Words in **bold** are explained where they first appear.

## What this is

**Max** is a program for making sound, video and interactive work by connecting boxes with lines,
instead of typing instructions. A finished arrangement of boxes and lines is called a **patch**.

**Vsynth**, by Kevin Kripper, is an add-on for Max that behaves like a video synthesizer: boxes that
generate patterns, boxes that bend and color them, patched into each other.

**f_** is a collection of extra pieces for Vsynth. Each piece is a **module**: a little panel with
dials that does one thing, such as splitting the frame between pictures, adding grain or swirling an
image. You plug pictures into its **inlets** (inputs, on top) and take the result from its **outlets**
(outputs, underneath).

If you only want to use them, stop here and follow the [install guide](install.md).

## What you're looking at

This page lives in a **repository**, or "repo": a project folder that also remembers its own history.
The tool that keeps the history is called **Git**. Each saved step is a **commit**, with a short note
saying what changed, so you can see how something came to be and go back if needed. **GitHub** is the
website where this repository is published.

On GitHub you see a list of folders and files. Click one to open it. The name at the end of a file
tells you what kind it is:

| Ends in | What it is | Can you read it? |
|---|---|---|
| `.md` | A text document with light formatting (**Markdown**). This page is one | Yes, GitHub shows it formatted |
| `.maxpat` | A Max patch | Open it in Max; as text it is unreadable |
| `.maxhelp` | A help patch: a working example of one module | Open it in Max |
| `.py` | Instructions written in **Python**, a programming language | With effort; the notes at the top often help |
| `.gen` | The instructions that paint a module's picture | With effort |

The file called **README** is a project's front page. [This one](../../README.md) has a table of every
module with a line on what it does.

The folders that matter most:

| Folder | Think of it as |
|---|---|
| `package/` | The finished work: what you install |
| `src/` | The recipes the finished work is made from |
| `tests/` | The quality checks |
| `ideas/` | The sketchbook |
| `docs/` | The manuals |
| `.specify/` | The project notebook: plans, to-do lists, open questions |
| `build/` | The machinery that turns recipes into finished modules |

## How a module is made

### The picture is painted one dot at a time

A digital image is a grid of dots called **pixels**, each with a color. To make an effect, you write a
rule that answers one question: *what color should this dot be?* The computer's graphics chip (the
**GPU**) asks that question for every dot, all at once, many times a second.

A rule like that is called a **shader**. In Max, you type it into a box called a **codebox**. "Fade
toward the negative" is a rule: look at the original dot, work out its opposite color, mix the two by
however far the dial is turned.

### The patch is printed, not drawn

Normally you build a Max patch by hand. Max is a **visual programming language**: the program is the
picture on screen. Each box, called an **object**, does one job, such as generating a number, adding
two together or drawing an image. The lines between them, **patch cords**, carry results from one box
to the next. You change the program by moving cords while it runs, and see what happens at once.

The same patch is also the thing people play. Among the boxes you can place dials, menus and switches,
then arrange just those into a tidy front panel (Max calls this **presentation mode**), hiding the
wiring behind it. That panel, the **user interface** or UI, matters a great deal. It decides what a
performer can reach, what is easy to find mid-show, and which controls invite playing. A wonderful
effect behind a confusing panel tends to go unused.

`f_` keeps all of that in the finished module and changes how it gets made. Instead of drawing each
patch by hand, the maker writes two things:

- the **codebox**, the rule for the colors
- the **definition**, a list of settings: the module's name, which dials it has, how far each turns

A small program then assembles the patch from them. This is called **building**. It is like printing
from a plate rather than painting each copy: every module comes out consistent, with its dials and
bypass switch where a player expects them, and an improvement to the program that does the printing
can reach every module.

### Checking the work

A shader that is wrong often just shows black, or something that looks almost right. So it is checked
in three steps.

1. **The mirror.** The same rule is written a second time, separately, as a plain calculation. It is
   then tried on questions with known answers: "with the dial at zero, is the picture unchanged?" A
   **test** is a small program that asks such a question and reports pass or fail.
2. **The bench.** A special Max patch runs the real shader on the graphics chip and compares its
   picture, dot by dot, with the mirror's. Think of a color proof held next to the original.
3. **Looking.** A person opens the module and plays with it. Is it beautiful? Is the dial useful? No
   test can say.

The first two catch mistakes so that the third can be about taste.

### Why not just try it in Max?

You can, and step 3 does. But looking is a poor way to find mistakes. Suppose the picture is slightly
off. Is the rule wrong? Did you wire the patch wrong? Is the graphics chip doing something you didn't
expect? Inside Max all of these look the same: a picture that isn't right. Worse, many mistakes don't
show at all until a dial is turned somewhere unusual, halfway through a performance.

The mirror separates the questions. It tests the idea with no Max and no graphics chip involved, on
numbers you can print and read one by one. Then, if the bench shows the real shader disagreeing with a
mirror you trust, you know the trouble is in the translation and not in the idea. And because both are
saved programs, they can be run again after every change, checking things nobody would think to check
by eye.

## Working with an AI

Much of `f_` was made with **Claude** working as an **agent**: it can read the files, write code and
run tests, and it asks the person before certain steps. The person decides what to make, looks at the
results and says whether they're good.

### Writing it down before building it

The project uses a **specification-based workflow**: before any building, the person and the agent
write down what is wanted, and then build from that document. The reasons:

- **The agent doesn't remember yesterday's conversation.** Whatever is only in a chat is gone. What is
  in the project's files can be read by the next session, or the next person.
- **An agent will happily build the wrong thing well.** "Make a split-screen module" leaves dozens of
  choices open. Writing them out makes the guesses visible while they are still cheap to change.
- **"Done" gets decided early.** The spec says how each feature will be checked, so success isn't
  redefined to fit whatever came out.
- **The person keeps the decisions.** Reading a page of plain description and saying "no, not that" is
  easier than discovering it in a finished patch.

The documents come in order:

- an **idea note**: "what if a module did this?"
- a **spec** (specification): what it is for, and how we'll know it works
- a **plan** and a **task list**: how to build it, and what is done
- a **handoff**: where we stopped, for next time

They aren't set in stone. When building shows that an idea was wrong, the change gets written down too. And a
tiny change doesn't need all of them.

The agent also has **skills**: written instructions for particular jobs, like a studio's house rules.

## Take a walk

Follow one module, `f_splitscreen`, which shows up to four pictures in one frame:

1. [The idea note](../../ideas/f_splitscreen.md), where it began as a description
2. [The spec](../../.specify/stable/f_splitscreen/spec.md): read the headings and "User Story" parts, skip
   the rest
3. [The task list](../../.specify/stable/f_splitscreen/tasks.md): dense, but notice each entry records who
   checked it
4. [The manual page](../f-reference/f_splitscreen.md) for the finished module

You are not expected to understand every line. Notice the shape: a wish, a description, a list, a
record, a thing you can play with.

## Where to go next

- **To play:** [install Vsynth and f_](install.md), then open a help patch.
- **To understand more:** [the concepts](concepts.md), written for people who already patch in Max.
- **To try making something:** [the tutorial](development-flow.md). It does involve typing code, and
  an agent can help you with it.

If something here didn't make sense, that is a fault in the page. Please
[open an issue](https://github.com/mttfshr/f_/issues) (GitHub's name for a note to the maker) and say
where you got lost.
