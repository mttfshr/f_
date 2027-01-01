# How I build with AI and specs

I've made a lot of `f_` with Claude working as an agent: it reads the files, writes code, and runs tests. Part of the research here is figuring out a way to make modules that feels like software development, eg. spec-based, testable, and repeatable. 

Here's the whole loop. The lines marked "me" are where I come in.

```
idea note            me: worth building?
    |
    v
spec, plan, tasks    me: "no, not that"
    |
    v
write  <--------+    codebox, mirror, definition
    |           |
    v           |
checks          |    scripts: mirror, then bench
    |           |
    v           |
build           |    a script makes the patch
    |           |
    v           |
play with it ---+    me: ranges, feel, is it good?
    |
    v
help patch and reference page
```

## It starts as a note

I wonder "what if a module did this?" and that goes into an idea note. Many ideas stop right there, which is fine. My part is deciding whether it's worth building, and whether Vsynth or something else already does it.

## Then we write down what we're after

If it's worth building, the note turns into a spec: what the module is for, and how we'll know it works. After that comes a plan for how to build it and a list of tasks.

This matters more with an agent than you might think. "Make a split-screen module" leaves a ton of choices open, and writing them out shows me what's being guessed while it's still cheap to change. It's way easier to read a page of plain description and say "no, not that" than to find out from a finished patch. It also means the agent, which doesn't remember yesterday, can pick up from the files next time.

## Then it gets built

The agent mostly takes it from here. It writes the codebox and the definition, and a script builds the patch from them. Along the way it checks that the math is right, using a second copy of it called a mirror, and then that the graphics chip does what the mirror does. For a lot of this I invoke a set of skills, which are written instructions for particular jobs, eg. writing a spec, building a Vsynth module, or wrapping up a session. One of them keeps a running list of things that quietly fail in a codebox. You can use these too, with [APM installation instructions here](dev-environment.md#the-agent-skills-optional).

## Then I play with it and iterate

I never got past Algebra II in high school, and up until this point in the workflow I'm really working hard to understand just some of the math basics. The checks so far can say the math is right, but they can't say whether the module does something valuable. I open it up and experiment with ranges and defaults until I have a good idea whether it does anything I'd want to use. What I find goes back into the codebox or the definition, and the checks run again.

## Then it gets written up

A finished module gets a help patch, a reference page, a menu entry, and a demo. The task list keeps a record of what got checked. When we stop partway, a handoff note says where we were.

None of this is set in stone. When building shows an idea was wrong, I write that down too, and a tiny change doesn't need the whole stack. It's still changing.

## Where things come from

I've tried to do a decent job citing my sources and not violating any licenses, and working with an LLM makes that trickier. It can read somebody's shader and carry their particular constants into a spec, or produce a well-known snippet from memory with no record of where it came from. It can also write "no code was taken" when nobody has really checked.

To try to address that, we write down a source and its license the first time we read it, and for each borrowing ask what came across (an idea, particular choices, or the code itself), what the author's terms allow, and whether they'd think the credit was honest. I also try to say where I asked the LLM to derive something outright and where we used a known technique. The [credits](../../package/credits.md) list what's been checked so far.

## What it opens up

The most exciting part for me is that AI is really beginning to unlock the idea that I can figure out how to get Max to do whatever I want.

## Try it yourself

The [tutorial](development-flow.md) builds a small module by hand and then goes through the same steps with an agent. The [concepts guide](concepts.md) explains the checks, and if you want to dig around, the [documentation trail](documentation-trail.md) says where all these documents live.
