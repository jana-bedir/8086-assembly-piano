# Keyboard Piano in 8086 Assembly

A simple virtual piano that uses the computer keyboard to play notes through the PC speaker. It was made as a Third Year Computer Science Assembly course project.

## About the project

I like music and enjoy playing the organ and accordion. That inspired me to try turning a computer keyboard into a small virtual instrument.

The program displays piano keys in graphics mode. Pressing a mapped computer key plays a note and highlights its piano key. The letters are shown on the piano keys to make the controls easier to follow.

## Features

- Plays notes through the PC speaker.
- Maps computer keys to piano notes.
- Highlights the active piano key.
- Shows the computer-key mapping on the piano.
- Supports white and black piano keys.
- Uses `Esc` to exit.

## Controls

| Piano key | Computer key |
| --- | --- |
| White keys | `A S D F G H J K L ;` |
| Black keys | `W E T Y U` |
| Exit | `Esc` |

## How it works

The program is written in 8086 Assembly. It uses keyboard scan codes to detect key presses and releases, the Programmable Interval Timer (PIT) to set the PC speaker frequency for each note, and BIOS video services to display the piano and its key labels. When a mapped key is pressed, the program starts its note and changes the corresponding piano key’s color. When that key is released, it stops the sound and restores the key’s original color.

## Requirements

- An 8086-compatible assembler, such as TASM
- DOSBox or another DOS-compatible environment
- A PC speaker emulation supported by the environment

## Running the program

1. Assemble `PIANO.ASM` with TASM.
2. Run the resulting program in DOSBox or a compatible DOS environment.
3. Press the mapped keys to play; press `Esc` to quit.

Exact commands can vary depending on how TASM is installed and configured.

## Development notes

I used Claude and Gemini to discuss the idea and help me understand possible implementation approaches. I then worked on simplifying the suggested code and adapting it to the behavior I wanted, including switching to a newly pressed note and making the active key visually clear.

## Project file

- `PIANO.ASM` — the Assembly source code.
