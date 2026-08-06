# ASIC-Snake-Game-VGA-NES-Controller
Custom Snake Game ASIC in System Verilog using a NES controller and a VGA display.

The game is a 8x8 grid based snake game where the user can control the snake (yellow head, green body) and eat apples (red) to grow in size. All of the visuals are block based. The user starts with a length of 3, and if they reach a score of 20 (the score is displayed), the snake will stop growing and the user will be able to guide the snake around and eat apples without a size increase. If the user hits a wall, the game stops and the user can press the start button to replay.

This repository contains all the primary RTL files required to run a hardware-based Snake game. The system can be simulated and tested using an FPGA, where the output pins are routed to drive an external monitor and read inputs from the NES controller. Note that additional hardware may be required depending on your setup, particularly if your FPGA cannot supply the 5V logic required by the NES controller.

A Lattice iCE40 HX FPGA was used for the initial hardware simulation. Therefore, the top.sv file is configured for that specific FPGA's architecture and pinout.

For developers looking to take this Verilog code through the RTL-to-GDSII flow to manufacture a physical chip (ASIC), the project.v wrapper is provided. It is fully configured to meet OpenLane 2 and SkyWater PDK 130nm process standards.

Modules provided:
- cell_num_gen.sv: Calculates and tracks the grid cell coordinates for the game board, effectively dividing the display resolution into the playable grid that the snake moves across.

- clock_divider.sv: Takes the high-frequency base system clock and scales it down to generate the slower, specific frequencies required by other components, such as the display refresh rate or the game tick rate.

- game_engine.sv: The core state machine of the project. It handles all fundamental game logic, including the snake's directional movement, collision detection (with walls or itself), apple consumption, tail growth, and score tracking.

- horizontal_counter.sv: A display control module that tracks the horizontal pixel position (h-count) currently being drawn on the screen.

- move_tick_gen.sv: Generates the specific timing pulse that dictates the snake's movement speed. Isolating this logic allows for adjustable game pacing or difficulty scaling independent of the main system clock.

- nes_controller_reader.sv: The input driver that reads serial data from the connected gamepad to decode directional button presses into signals the game engine can process.

- project.v: The top-level wrapper utilized specifically for the ASIC fabrication flow. It maps the internal game modules to the physical macro IO pins required by the SkyWater 130nm process.

- renderer.sv: The graphics generator. It takes the current game state from the game engine and uses the horizontal and vertical counters to determine the correct color output for every individual pixel on the screen.

- top.sv: The top-level module for FPGA implementation. It instantiates and wires together all the core modules (engine, display counters, controller reader) and maps them to the physical pins of the Lattice FPGA.

- vertical_counter.sv: Works in tandem with the horizontal counter to track the vertical pixel position (v-count) or current line number being drawn on the display.

Working Demo link: https://drive.google.com/file/d/10XvGv1Af0ZbfjOKbMD-127IZmaHTdf18/view?usp=sharing 

GDSII:


<img width="995" height="619" alt="image" src="https://github.com/user-attachments/assets/e6dbf19b-9d94-4745-8113-c44b111b6532" />




