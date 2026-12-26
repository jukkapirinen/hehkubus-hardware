# HehkuBus Enclosure — Component Dimensions & Mechanical Spec

Use this file as the single source of truth when designing or updating OpenSCAD enclosures. Verify any items marked **(verify with calipers)** once physical boards arrive before printing the final enclosure.

---

## 1. Main MCU + Cellular Module

### Target Board: LILYGO `T-Call-A7670 V1.0` (`ESP32-WROVER-E` + `A7670E`)
- **Measured / CAD Footprint:** **`74.78 × 29.01 × 7.0 mm`** *(no 18650 battery holder; `1.6 mm` PCB + `~3.3 mm` underside `ESP32-WROVER-E`/ports + `~2.3 mm` topside `A7670E`/buttons; direct-soldered wires, no pin headers — see [`reference/tcall_a7670_dimensions.png`](reference/tcall_a7670_dimensions.png) and [`reference/tcall_a7670_orthographic.jpg`](reference/tcall_a7670_orthographic.jpg))*
- **Mounting Holes:** `4 × Ø3.00 mm` — inset `2.30 mm` from SIM/USB-C short edge, `3.12 mm` from Wi-Fi short edge, `2.11 / 2.06 mm` from long edges (`69.36 × 24.84 mm` pitch; use `M2.5` screws on `≤ 4.6 mm` OD standoffs to clear adjacent USB-C and SIM shields)
- **USB-C port:** On **underside** along the **long edge** (`8.9 mm` center from SIM short edge, shell `4.4–13.3 mm`, protruding `~1.1–1.2 mm` past PCB edge; `pcb_y_gap = 1.4 mm` allows straight vertical drop-in, front-left standoff trimmed flat at `X ≤ 6.55 mm`; always unplug `5V` buck/harness before connecting USB-C)
- **Nano-SIM slot:** Push-push slot on **underside**, opening directly out the **short edge** (`17.8 mm` center from USB-C long edge, metal cage `11.8–23.9 mm`; cutout sits centered on the cage below the `4.5 mm` standoff top with back-left standoff trimmed flat at `Y ≥ 28.05 mm`)
- **Antennas:** White Full-Band LTE PCB antenna (`~102–105 × 20 mm`) drops cleanly into the **open overhang-free lid ceiling channel** between guide rails (with a `12 mm` coax exit gap) and symmetric 3-sided protective wing pocket closed by a **snap-in clippable wing cover**; in wing editions the base cable wall rises cleanly up to seal underneath the LTE strip so the lid has zero mid-air bridge overhang (coax stays completely internal; fits 100% inside with `0 mm` wing in `114 mm` editions); onboard PCB Wi-Fi antenna at opposite short end (keep clear of metal/wires); GPS patch omitted for now
- **Key pins:**
  - W-Bus (`LINTTL3`): `GPIO 21` (TX), `GPIO 19` (RX), `GPIO 18` (SLP) + `3V3` (shifter `LV`)
  - T91 Analog (`MOSFET` + `Opto`): `GPIO 22` (Pin 4 out), `GPIO 23` (Pin 3 status in)
  - Optional cabin push-button: `GPIO 32` → `GND`
  - Setup AP `BOOT` (`GPIO 0`) & `RST` buttons: topside (`X ≈ 58.5 / 51.5 mm` from SIM edge, `Y ≈ 22.5 mm` from USB-C edge — accessible via lid pinholes)

### Legacy Reference: LILYGO `T-A7670E/G R2` (used in `hehkubus_a7670e.scad`)
- **PCB:** `110.54 × 33.07 mm` (`M2` mounting holes `105.56 × 27.71 mm`)
- **Height:** `~29.9 mm` with 18650 holder (`~19.9 mm` if desoldered), USB-C on long edge

---

## 2. DC-DC Buck Converter Options (`12–14.8V` → `5.0V`)

`T-Call-A7670 V1.0` runs both the ESP32 and A7670E from a **single `5.0V` rail** (`≥ 3A` peak capability for cellular TX bursts, `≥ 24V` input rating for automotive transients).

### Option A — Compact Mini `5V` Buck
- **Measured size:** **`17.0 × 12.0 × 4.0 mm`**
- **Notes:** Smallest footprint; pair with a `470 µF` low-ESR electrolytic capacitor across `5V` and `GND` near the modem/buck output to absorb `2A` cellular TX bursts.

### Option B — Standard `MP1584EN` Buck Module
- **Measured size:** **`22.0 × 17.0 × 4.0 mm`**
- **Notes:** Slightly larger footprint with easy solder pads; also pair with a `470 µF` low-ESR capacitor on the `5V` rail for `A7670E` LTE TX bursts.

### Bulk Capacitor (`470 µF`, `10V` or `16V`, `105 °C` Low-ESR)
- **Typical radial size:** **`Ø 8.0 × 11.5–12.5 mm`** (`10V`/`16V` low-ESR, `3.5 mm` lead pitch); some `16V`/`25V` high-ripple parts are **`Ø 10.0 × 13.0 mm`**.
- **Low-profile mounting:** Can be laid flat horizontally (`8.0–10.0 mm` total height) and secured with a dab of neutral-cure silicone / hot glue or zip tie.

---

## 3. W-Bus Transceiver (For Classic `2400 baud` W-Bus Cars)

### `LINTTL3` (`SIT1021T`) + Level Shifting Options
- **Measured `LINTTL3` PCB:** **`43.0 × 20.0 × 12.0 mm`** with fixed green screw terminals (`~4.2 mm` tall with both green terminals desoldered for `"slim"` `15.4 mm` / `"ultra_thin"` `13.6 mm` enclosure modes + inline latching `JST-SM` car pigtail)
- **Stock unmodified `LINTTL3` (`5V` logic):** `LINTTL3` pulls `TX`, `RX`, and `SLP` up to `5V` internally — never wire `5V` `LINTTL3` pins directly to `3.3V` ESP32 pins (modify `LINTTL3` on-board for `3.3V` logic, or use external bi-directional MOSFET `TXI↔TXO` level shifters on all 3 channels; note that common `15 × 13 mm` 4-channel boards only provide 2 `TXI↔TXO` channels so 2 boards would be needed).
- **`3.3V`-modified `LINTTL3` (recommended):** Modifies `LINTTL3` logic pull-ups on-board for `3.3V` (with `3.3V` soldered at the logic connector and `+12V`/`GND` to the buck soldered underneath the right-hand power connector — Bay 2 opens floor-deep at both ends with `2.0 mm` border rails so under-board wires exit cleanly into the `4.6 mm` outer-wall runway).
- **Universal & Dual enclosures:** `universal` (`114 mm`) fits **either** `LINTTL3` **or** `T91` in the shared `43 × 20 mm` slot; `universal_dual` (`122 mm` Mini / `127 mm` MP1584EN, `bay2_mode = "dual"`) holds **both** the `35 × 20 mm` `T91` perfboard and `43 × 20 mm` `LINTTL3` side-by-side simultaneously (`LINTTL3` uses `GPIO 21/19/18` and `T91` uses `GPIO 22/23`).

---

## 4. T91 / T100HTM Analog Interface Daughterboard (For LIN-Bus / Telestart Cars)

See [`pcb/t91_perfboard_layout.png`](pcb/t91_perfboard_layout.png) and [`pcb/t91_perfboard.html`](pcb/t91_perfboard.html).

- **Dot Perfboard Footprint (real 6-row `2 × 8 cm` green FR-4 perfboard = `20.0 mm` wide):**
  - **Active hole area (`13 × 6` holes @ `2.54 mm` pitch):** `30.48 × 15.24 mm` *(all 4× ¼W resistors laid 100% flat on `7.62 mm` 3-pitch centers, zero upright resistors, zero jumper wires, zero crossings)*
  - **Compact flat-resistor cut (`"compact"` cradle, 13 columns + end margins):** **`35.0 × 20.0 mm`** *(6 rows = `15.24 mm` + `~2.4 mm` blank PCB border each side; cradle internal pocket = `35.6 × 20.6 mm` with `+0.6 mm` total play — still fits in the exact same `82.0 × 64.2 mm` outer box!)*
  - **Full / universal cut (`"full"` cradle, half of a `2 × 8 cm` board / `LINTTL3`-matched slot):** **`43.0 × 20.0 mm`** *(also fits a `40.0 × 20.0 mm` half-cut; cradle internal pocket = `43.6 × 20.6 mm` — leaves spare room for the `470 µF` cap or optional `1N5822`/`P6KE18A` input protection if desired)*
- **Total Assembled Height & Vertical Clearance (`IRF9Z34N` TO-220 bent flat + flat ¼W resistors):**
  - **Flat-bent `IRF9Z34N` (90° LEFT over empty `H2..J4` area) + flat ¼W resistors (`≤ 4.5 mm` topside):** `1.6 mm` FR-4 PCB + `~1.4–1.6 mm` underside solder bridges/leads + `~4.5 mm` topside height = **`~7.5 mm` total assembled height**! Fits effortlessly inside **`ultra_thin` (`13.6 mm`, `8.4 mm` clear under lid LTE strip)**, **`slim` (`15.4 mm`)**, and **`standard` (`19.8 mm`)** enclosures. Insulate `Q1`'s metal Drain tab (`T91 Pin 4`) with Kapton tape or keep `≥ 1.5 mm` clearance from neighboring traces/components.
  - **Upright `IRF9Z34N`:** `~20 mm` tall above perfboard (`15.5 mm` TO-220 body + `~4–5 mm` legs) → requires `≥ 24 mm` internal enclosure height (not used in slim/ultra-thin enclosures).
- **BOM:**
  - `Q1`: `IRF9Z34N` P-channel MOSFET (`-55V / -19A`, `±20V` `V_GS`, TO-220)
  - `U1`, `U2`: `2× LTV-817-C` (or `PC817C`, DIP-4 optocouplers)
  - `R1`: `330 Ω` (¼W), `R2`: `10 kΩ` (¼W), `R3`: `2.2 kΩ` (¼W), `R4`: `2.2 kΩ` (¼W)
  - `D1` *(optional)*: `1N4745A` (`16V` 1W Zener, DO-41) across `Q1` Gate–Source
- **Mechanical Safety:** `IRF9Z34N`'s metal tab is internally connected to **Drain (`T91 Pin 4`)** — ensure `≥ 1.5 mm` air/plastic clearance from all neighboring boards, screws, and `GND`/`+12V` wires.

---

## 5. External Harness & Protection (Outside or At Cable Port)

- **Inline Fuse:** `2A–2.5A` blade or `5×20 mm` fuse holder on the `+12V` wire close to the car's Pin 1 tap.
- **Optional Input Protection:** `1N5822` (3A Schottky reverse-polarity diode) + `P6KE18A` (TVS surge diode across `+12V` to `GND`, after fuse).
- **USB-C Backfeed Safety:** Never power the `5V` buck from `+12V` car power at the same time USB-C is connected to a PC — always unplug the external `+12V` car harness / inline connector (or remove the inline `+12V` input fuse) before plugging USB-C into a PC.
- **Cable Entry:** `4.8–6.0 mm` circular cable port (`hehkubus_tcall_a7670.scad`; routed through the raised base wall tab in wing editions for zero lid overhang, or split-seam in zero-wing editions; `8.0 mm` in legacy `hehkubus_a7670e.scad`) with two small `2.2 × 3.0–3.6 mm` zip-tie strain-relief holes directly through the cable-exit wall (`100%` solid flat bottom, zero internal protrusion) and a dedicated `4.6 mm` `+12V/GND` outer-wall wire runway.
