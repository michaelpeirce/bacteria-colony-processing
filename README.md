# Bacteria Colony

An interactive generative artwork exploring emergent, colony-like behaviour using metaballs and contour extraction.

This sketch simulates a living “bacteria colony” where soft bodies merge, split, pulse, and drift organically over time. Shapes are generated via an implicit scalar field and rendered using a marching squares algorithm, resulting in smooth, fluid boundaries rather than discrete circles.

## Features
- Organic metaball rendering using marching squares
- Autonomous blob behaviour with splitting and merging
- Temporal trails and dual-pass contour drawing
- Subtle internal “nuclei” to reinforce a biological aesthetic
- Real-time interaction and frame capture

## Controls
- **Space** — Toggle trails
- **Up / Down** — Increase or decrease colony size
- **S** — Save a screenshot (`.png`)

## Running the sketch

This project is written in **Processing (Java mode)** but is set up to run from **VS Code** rather than the standard Processing IDE.

I use the following vs code extension to allow for this:

https://github.com/Luke-zhang-04/processing-vscode

Alternatively, the sketch can be copied into the Processing IDE and run normally.

## Notes
This project uses well-established graphics techniques (metaballs, marching squares, noise-driven motion) combined with original behavioural logic and visual composition.

