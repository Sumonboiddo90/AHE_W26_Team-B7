# Display and game

vga_controller.v advances on a clock enable every fourth 100 MHz cycle. The nominal pixel rate is 25 MHz. Horizontal counts are 640 active, 16 front porch, 96 negative sync and 48 back porch. Vertical counts are 480, 10, 2 and 33. At 800 × 525 total pixels the raster is 31.25 kHz by 59.52 Hz. The controller blanks RGB outside active video. A monitor requiring the exact 25.175 MHz standard may reject this signal.

Buttons are synchronized through two registers. button_debounce.v waits for 500,000 stable clocks, or 5 ms. button_controller.v changes height by four units per frame, saturates at 0 and 255 and holds if both buttons are pressed. controls_test.v maps up, down, center and SW0 to LED0 through LED3. Verify these inputs independently if the game does not respond.

The paper glider fills a 24 × 16 collision rectangle from x=108 to 131. Bright pixels occupy a smaller triangle. Height h maps to the top edge y=464−round(464h/255). A table precomputes all coordinates. game_logic.v uses the next position for collision checks and registers that same position for display. A gate is 44 pixels wide and travels left four pixels per frame. Its 144-pixel opening starts at row 168, 64 or 272. Each complete crossing earns one point. Scoring saturates at 255.

game_renderer.v shows eight binary lamps at the top left, increasing from right to left. A red border freezes play after a collision. BTNC restarts the game without disturbing VGA sync. flappy_bird_top.v is the independent button design. team_top.v adds SW0, the audio path and the processor.

Use [Digilent's XDC](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-A7-100T-Master.xdc). The clock is E3, center N17, up M18, down P18, HSYNC B11 and VSYNC B12. hdl/display.xdc contains the RGB and other display assignments. The SW0 pin J15 is enabled only on the controls and combined targets.

Board acceptance requires stable bars and correct colors, individual and simultaneous button presses, an upper and lower collision, a clean score increment, a frozen score after failure and a fresh start. Record measured results in [hardware.csv](hardware.csv).
