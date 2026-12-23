# Loop Timer

A small Mac app that counts down, plays a soft chime, and starts again by itself.

I use it for yoga, so each exercise lasts the same time on the left and the right side.
I set the time once, switch sides when it chimes, and never have to touch the laptop.

## How it works

- Set the minutes and seconds, or pick a preset, then press Start.
- At zero it chimes softly and starts over.
- Pause (Space) stops the countdown, and Resume picks it up again.
- Reset (R) goes back to the full time. If it was running, it keeps running.
- To change the time, pause and click the numbers.

## Install

Needs macOS 14 or newer and Apple's command line tools (`xcode-select --install`).

```sh
./build.sh
```

This builds the app and puts it in your Applications folder.
