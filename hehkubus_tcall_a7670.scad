// =============================================================================
// HehkuBus Ultra-Compact Enclosure for LILYGO T-Call-A7670 V1.0 (4G LTE / 2G)
// =============================================================================
use <fonts/ChakraPetch-Bold.ttf>;
//
// Design highlights:
//  - Parametric height profiles (height_mode):
//    * "standard"   (19.8 mm): Fits T91 bent IRF9Z34N (12.5 mm) & stock LINTTL3 w/ green terminals (12 mm)
//    * "slim"       (15.4 mm): Desoldered LINTTL3 + any 470 uF cap up to Ø10 mm + 2x M2.5 front screws
//    * "ultra_thin" (13.6 mm): Smallest possible! Desoldered LINTTL3 + Ø8 mm 470 uF cap + inline JST
//      pigtail + 2x M2.5 front PCB screws -> 82.0 x 63.4 x 13.6 mm (-73% volume vs original!)
//  - Outer box lengths (L x W = 64.2 mm):
//    * T91 compact (30x20 FR-4 + MP1584EN/mini)       : 82.0 x 64.2 x 19.8 mm (-60% vol)
//    * LINTTL3 desoldered + mini (ultra_thin, Ø8 cap) : 82.0 x 64.2 x 13.6 mm (-73% vol!)
//    * LINTTL3 mod / T91 full (43x20 + mini)          : 84.0 x 64.2 x 15.4 / 19.8 mm
//    * LINTTL3 mod / T91 full (43x20 + MP1584EN)      : 89.0 x 64.2 x 15.4 / 19.8 mm
//    * Universal (43x20 LINTTL3 OR T91, 0 mm wing)    : 114.0 x 64.2 x 13.6 / 19.8 mm
//    * Dual (BOTH 30x20 T91 AND 43x20 LINTTL3, 0 wing): 122.0 x 64.2 x 19.8 mm
//    * 2.0 mm outer walls (5 perimeters), 1.4-1.8 mm solid flat bottom (3M VHB)
//    * 2x M3 screws on Bay 2 edge + 2x rigid 45-deg book-hinge hooks (standard)
//      or 2x M2.5 through-PCB screws (slim/ultra_thin) on Lily edge
//  - Low-profile Bay 2 locator curbs + 100% support-free 45-deg snap-in PCB clips:
//    * Single 1.6 mm Bay 1/2 Spine Wall + low 2.8-3.8 mm locator curbs (easy soldering!)
//    * Integrated PETG flex snap-in clips with side relief slots on Buck and T91/LINTTL3
//    * Dedicated 4.6 mm +12V/GND outer-wall wire runway from cable port straight to buck IN+/IN-
//    * Two small 2.2 x 3.0-3.6 mm zip-tie holes right through the cable-exit wall
//  - Low-seated T-Call-A7670 V1.0 mount (4.5 mm standoffs in all height modes):
//    * USB-C & Nano-SIM cutouts strictly below PCB underside, trimmed corner standoffs,
//      and 1.4 mm front drop-in gap so protruding USB-C drops straight in vertically
//  - Overhang-free internal lid LTE antenna channel + symmetric slide-out wing + clip cover:
//    * Zero 20.8 mm mid-air bridge in lid! Base cable wall rises cleanly up to seal under LTE strip
//    * Drop-in ceiling channel in lid; fits 100% inside with 0 mm wing in 114 mm editions
//  - Prints 100% support-free in PETG / ABS / ASA (do NOT use PLA in a car!)
// =============================================================================

/* [Export & Variant Options] */
// Which view/part to render:
//   "both"          - Printable layout (base + face-down lid + clip-in antenna cover)
//   "base"          - Printable base shell only
//   "lid"           - Printable face-down lid only
//   "antenna_cover" - Printable clip-in antenna wing cover only
//   "assembled"     - Inspection view (lid + antenna cover snapped onto base)
//   "section_xz"    - Cutaway along X (through Bay 1 USB-C/SIM/standoffs/buttons)
//   "section_yz"    - Cutaway across Y (through Book Hook, T-Call, Spine & Bay 2)
part = "both";

// Switchable Bay 2 interface board:
//   "t91"    -> T91 analog opto+MOSFET FR-4 perfboard (30x20 compact or 43x20 full)
//   "linttl" -> LINTTL3 W-Bus transceiver (43x20 — also fits 43x20 / 30x20 T91!)
//   "dual"   -> BOTH 30x20 T91 AND 43x20 LINTTL3 side-by-side simultaneously (122 mm, 0 mm wing!)
bay2_mode = "t91";

// T91 perfboard cradle size (when bay2_mode == "t91", real 6-row 2x8 cm FR-4 width = 20.0 mm):
//   "compact" -> 30.0 x 20.0 mm (10-column cut + end margins -> 82.0 mm box!)
//   "full"    -> 43.0 x 20.0 mm (half of a 2x8 cm board / LINTTL3-matched -> 89.0 mm box!)
t91_board_size = "compact";

// 5V DC-DC buck converter option: "mp1584" (22x17 mm) or "mini" (17x12 mm)
buck_option = "mp1584";

// Enclosure height profile:
//   "standard"   -> 19.8 mm tall (fits T91 MOSFET 12.5 mm & stock LINTTL3 w/ green terminals)
//   "slim"       -> 15.4 mm tall (desoldered LINTTL3 + Ø10 mm 470 uF cap + right-angle/inline JST)
//   "ultra_thin" -> 13.6 mm tall (smallest! desoldered LINTTL3 + Ø8 mm 470 uF cap + inline JST pigtail)
height_mode = "standard";

// Lily (Y=0) front edge lid fastener:
//   "auto"   -> rigid 45-deg book-hinge hooks in "standard", 2x M2.5 through-PCB screws in "slim"/"ultra_thin"
//   "hooks"  -> rigid 45-deg book-hinge hooks (requires height_mode == "standard" to clear PCB)
//   "screws" -> 2x M2.5 lid screws straight through front T-Call PCB mounting holes (clamps lid + PCB!)
front_fastener = "auto";

// Optional manual inner length override in mm (0 = auto-size cleanly per variant)
inner_len_override = 0;

// Feature toggles
enable_antenna_wing = true;      // Internal lid LTE channel + symmetric slide-out wing + clip cover
enable_coax_notch = false;       // Optional 3 mm external RF coax notch (not needed w/ internal LTE)
enable_button_pinholes = true;   // Lid pinholes for BOOT (IO0) and RST buttons
enable_usbc_cutout = true;       // External USB-C pill cutout on Y=0 long wall
enable_sim_cutout = true;        // External Nano-SIM cutout on X=0 short wall
enable_vents = true;             // Side ventilation slots on Bay 2 outer wall (Y = outer_w)
enable_front_vents = true;       // Optional ventilation slots on Bay 1 / Lily wall (Y = 0)
enable_lid_label = true;         // Recessed "HEHKUBUS" label on Bay 1 side of lid
lid_font = "Chakra Petch:style=Bold"; // Bundled SIL OFL 1.1 automotive-tech font (fonts/ChakraPetch-Bold.ttf)
pcb_screwless_sandwich = true;   // True: gusseted base pins + solid lid clamps (0 PCB screws)

// Visual inspection only (ignored for printable "both"/"base"/"lid"/"antenna_cover" parts)
show_components = false;

/* [Shell & Printability Parameters (mm)] */
wall = 2.0;            // 5 perimeters @ 0.4 mm nozzle
is_ultra = (height_mode == "ultra_thin");
is_slim  = (height_mode == "slim");
use_front_screws = (front_fastener == "screws")
    || (front_fastener == "auto" && height_mode != "standard");

floor_t = is_ultra ? 1.4 : (is_slim ? 1.6 : 1.8);      // 100% solid flat bottom for 3M VHB
lid_t   = is_ultra ? 1.4 : (is_slim ? 1.6 : 1.8);      // Smooth unbroken lid + wing cap
base_h  = is_ultra ? 8.4 : (is_slim ? 9.0 : 12.2);     // Base wall height
lid_skirt_h = is_ultra ? 3.8 : (is_slim ? 4.8 : 5.8);  // Lid skirt (LTE slot + bridge + cable arch)
lip_overlap = is_ultra ? 0.7 : (is_slim ? 1.0 : 1.8);  // Inner alignment lip (always clears PCB top!)
lip_t = 1.4;
corner_r = 5.0;
bevel = is_ultra ? 0.5 : (is_slim ? 0.6 : 0.8);        // Subtle 45-deg top/bottom edge chamfer
fit_tol = 0.35;        // PETG FDM fit play per side

/* [Bay 1: LILYGO T-Call-A7670 V1.0 (Verified CAD + Ortho Photos)] */
pcb_len = 74.78;
pcb_w = 29.01;
pcb_t = 1.6;
pcb_hole_x_sim = 2.30;         // Corner hole inset from SIM/USB-C short edge
pcb_hole_x_wifi = 3.12;        // Corner hole inset from Wi-Fi short edge
pcb_hole_y_usbc = 2.11;        // Corner hole inset from USB-C long edge
pcb_hole_y_inner = 2.06;       // Corner hole inset from 5VIN inner long edge

pcb_x_gap = 0.4;               // Keeps Nano-SIM flush behind 2.0 mm X=0 wall
pcb_y_gap = 1.4;               // Clears ~1.2 mm USB-C overhang so PCB drops straight down vertically!
standoff_h = 4.5;              // Lifts USB-C & Nano-SIM cleanly above floor so 6.4 mm USB-C boot clears Z=0!
standoff_top_d = 4.4;          // Compact top OD clears adjacent PCB traces/shields
standoff_base_d = 5.4;         // Wider base collar for strength (trimmed flat clear of USB-C & SIM!)
standoff_collar_h = is_ultra ? 0.9 : 1.0;
pcb_pin_d = 2.6;               // Stubby alignment pin into Ø3.00 mm PCB holes
pcb_pin_h = 1.4;               // Stays 0.2 mm INSIDE 1.6 mm PCB -> lid clamping pads stay 100% SOLID!
pcb_clamp_play = 0.15;         // Gentle Z clearance above nominal 1.6 mm PCB
pcb_screw_bore_d = 2.1;        // M2.5 self-tapping bore in PETG (front lid screws & optional PCB screws)
m25_pass_d = 2.8;              // M2.5 clearance bore through front lid clamping posts
m25_head_d = 5.2;              // M2.5 socket-cap / button-head counterbore OD
m25_head_depth = 1.4;

// Pixel-calibrated port & button coordinates (relative to PCB origin at SIM/USB-C corner)
usbc_x_from_sim = 8.9;         // USB-C center along PCB length from SIM short edge (shell 4.4..13.3 mm)
usbc_z_below_pcb = 1.58;       // Exact center of 3.16 mm USB-C receptacle below PCB underside
sim_y_from_usbc = 17.8;        // Nano-SIM center along PCB width from USB-C long edge (cage 11.8..23.9 mm)
sim_z_below_pcb = 0.90;        // Exact center of 1.80 mm Nano-SIM cage below PCB underside
boot_x_from_sim = 58.5;        // BOOT (IO0) button center from SIM short edge
rst_x_from_sim = 51.5;         // RST button center from SIM short edge
btn_y_from_usbc = 22.5;        // BOOT & RST button Y from USB-C long edge
btn_pinhole_d = 3.2;

/* [Book-Hinge Pivot Hooks on Lily Edge (Y = 0, 100% Support-Free 45-deg)] */
hook_w = 12.0;                 // Width of each rigid hook tab on lid
hook_slot_play = 0.4;          // Lateral clearance per side in base wall window
hook_shank_t = 1.5;            // Rigid hook vertical shank (1.25 mm clear of A7670E)
hook_nose_depth = 1.6;         // Outward nose engagement into 2.0 mm base wall
hook_xs = [30.0, 62.0];        // Clear of USB-C (11.6 mm) & right PCB pillar (74.1 mm)

/* [Bay 2: Unified Shared-Wall Grid Modules (mm)] */
// Buck dimensions (rotated: narrow side along X, solder-pad length along Y)
buck_mini_l = 17.0;
buck_mini_w = 12.0;
buck_mp1584_l = 22.0;
buck_mp1584_w = 17.0;

// 470 uF low-ESR electrolytic cap (laid flat in left Bay-2 compartment right by 5VIN!)
// "ultra_thin" targets Ø8.0 x 11.5 mm (10V low-ESR); "slim"/"standard" fit up to Ø10.0 x 13.0 mm!
cap_d = is_ultra ? 8.6 : 10.4;
cap_l = is_ultra ? 12.5 : 13.5;
cap_floor_lift = (height_mode == "standard") ? 0.8 : 0.2;

// W-Bus LINTTL3 transceiver
linttl_len = 43.0;
linttl_w = 20.0;

// T91 / T100HTM analog perfboard (real 6-row 2x8 cm green FR-4 perfboard = 20.0 mm wide!)
// 13x6 flat-resistor layout (all 4x 1/4W resistors flat 7.62 mm + bent IRF9Z34N <= 4.5 mm topside -> fits Ultra-Thin 13.6 mm!)
t91_compact_len = 35.0;        // 13-column flat-resistor cut + end margins (pocket = 35.6 x 20.6 mm -> STILL 82.0 mm box!)
t91_compact_w = 20.0;          // 6 rows (15.24 mm) + ~2.4 mm blank border each side
t91_full_len = 43.0;           // Half 2x8 cm / LINTTL3-matched slot (pocket = 43.6 x 20.6 mm)
t91_full_w = 20.0;

pocket_tol = 0.6;              // +0.3 mm per side total X/Y drop-in play
rib_t = 1.6;                   // Single shared partition rib thickness (zero double walls!)
back_rib_t = 1.4;              // Single back locator curb wall (separates PCB from +12V/GND runway)
buck_rail_h = 1.0;             // Buck underside lead relief
cradle_rail_h = (height_mode == "standard") ? 2.0 : 1.6; // Underside solder/wire relief along border rails
buck_curb_h = buck_rail_h + 1.8;      // 2.8 mm low locator curb (just above 1.6 mm Buck PCB top!)
iface_curb_h = cradle_rail_h + 1.8;   // 3.4-3.8 mm low locator curb (flush above LINTTL3 / T91 PCB top!)
snap_clip_t = 0.95;            // 2 solid perimeters @ 0.4 mm nozzle — smooth PETG elastic snap flex
snap_clip_slot = 1.4;          // Side relief slot separating each flex finger from rigid curb
border_rail_w = 2.0;           // Rests cleanly under FR-4 blank border -> 16.6 mm open center!

/* [LTE Antenna Wing, Clip Cover & Cable Ports (mm)] */
lte_antenna_len = 105.0;       // White Full-Band LTE PCB strip (~100-105 mm)
lte_antenna_w = 20.0;          // Strip width (~18-20 mm)
lte_slot_h = (height_mode == "standard") ? 1.8 : 1.6;  // Internal ceiling channel depth for white LTE PCB
lte_slot_tol = 0.8;            // Width/length slide clearance for white LTE PCB
main_cable_d = is_ultra ? 4.8 : (is_slim ? 5.0 : 6.0); // Main car harness port
cable_z_offset_nowing = is_ultra ? -0.6 : (is_slim ? -0.2 : 0.0); // Split-seam offset in 0-wing editions
cable_z_wing = is_ultra ? 6.7 : (is_slim ? 8.0 : 11.0);           // Solid raised base wall hole in wing editions
ziptie_hole_w = 2.2;           // Small 2.5 mm zip-tie wall hole width (Y)
ziptie_hole_h = is_ultra ? 3.0 : (is_slim ? 3.2 : 3.6);// Small 2.5 mm zip-tie wall hole height (Z)
ziptie_hole_dx = 4.6;          // Offset on each side of cable_y (clears cable port & M3 boss!)
ziptie_z = is_ultra ? 4.6 : (is_slim ? 4.8 : 5.4);     // Centered cleanly beside cable exit wall
coax_notch_d = 3.0;            // Optional 3 mm external RF coax exit port

/* [M3 Fastener Hardware (mm)] */
m3_hole_d = 3.3;
m3_head_d = 6.2;
m3_head_depth = is_ultra ? 1.4 : (is_slim ? 2.8 : 3.0); // Ensures 3.2-4.4 full M3 threads in captive nut!
m3_nut_af = 6.0;               // Standard M3 hex nut = 5.5 mm AF (+0.5 mm play)
m3_nut_h = (height_mode == "standard") ? 2.8 : 2.6;
bridge_layer = 0.0;
boss_d = 8.4;
boss_inset = 5.2;

$fn = 64;

// =============================================================================
// Derived Parametric Layout (Unified Shared-Wall Grid)
// =============================================================================
bay1_w = pcb_y_gap + pcb_w + 1.59;                // 32.0 mm (clean vertical USB-C drop-in!)
divider_t = rib_t;                                // 1.6 mm single shared Spine Wall!
bay2_w = 26.6;                                    // 20.6 interface + 1.4 curb + 4.6 +12V/GND runway!
inner_w = bay1_w + divider_t + bay2_w;            // 60.2 mm
outer_w = inner_w + 2 * wall;                     // 64.2 mm

lid_total_h = lid_t + lid_skirt_h;
outer_h = base_h + lid_total_h;
inner_h = outer_h - floor_t - lid_t;

pcb_x0 = wall + pcb_x_gap;                        // 2.4 mm
pcb_y0 = wall + pcb_y_gap;                        // 3.4 mm
div_y = wall + bay1_w;                            // 34.0 mm (front face of Spine Wall)
bay2_y0 = div_y + divider_t;                      // 35.6 mm (Bay 2 face of Spine Wall — ZERO double wall!)

// Active Bay 2 pocket inner dimensions (board + 0.6 mm play)
buck_x = (buck_option == "mp1584") ? buck_mp1584_w : buck_mini_w;   // 17.0 or 12.0 along X
buck_y = (buck_option == "mp1584") ? buck_mp1584_l : buck_mini_l;   // 22.0 or 17.0 along Y
buck_in_x = buck_x + pocket_tol;                                    // 17.6 or 12.6 mm
buck_in_y = buck_y + pocket_tol;                                    // 22.6 or 17.6 mm

is_dual = (bay2_mode == "dual");
dual_t91_in_x = t91_compact_len + pocket_tol;                       // 30.6 mm (30x20 T91 in dual mode)

iface_len = (bay2_mode == "linttl" || is_dual)
    ? linttl_len
    : ((t91_board_size == "full") ? t91_full_len : t91_compact_len);
iface_w = (bay2_mode == "linttl" || is_dual)
    ? linttl_w
    : ((t91_board_size == "full") ? t91_full_w : t91_compact_w);
iface_in_x = iface_len + pocket_tol;                                // 30.6 or 43.6 mm
iface_in_y = iface_w + pocket_tol;                                  // 20.6 mm

// Unified Shared-Wall X Coordinates (inner X from X = wall; single 1.6 mm rib between adjacent bays!):
//   Compartment 0: 470 uF cap  [0.0 .. cap_x1]           (left = X=0 outer wall, right = Rib 1)
cap_x1 = is_ultra ? 9.4 : 11.0;
rib1_x0 = cap_x1;                                 // 9.4 or 11.0 mm (always >= 2.0 mm clear of left M3 boss!)
//   Compartment 1: 5V Buck     [buck_x0 .. buck_x1]      (left = Rib 1, right = Rib 2)
buck_x0 = rib1_x0 + rib_t;                        // 12.6 mm
buck_x1 = buck_x0 + buck_in_x;                    // 30.2 (MP1584) or 25.2 (mini)
rib2_x0 = buck_x1;
//   Compartment 2 (dual only): [dual_t91_x0 .. dual_t91_x1] (30x20 T91 perfboard; left = Rib 2, right = Rib 2b)
dual_t91_x0 = rib2_x0 + rib_t;
dual_t91_x1 = dual_t91_x0 + dual_t91_in_x;
rib2b_x0 = dual_t91_x1;
//   Compartment 3: T91/LINTTL3 [iface_x0 .. iface_x1]    (left = Rib 2/2b, right = Rib 3)
iface_x0 = is_dual ? (rib2b_x0 + rib_t) : (rib2_x0 + rib_t);
iface_x1 = iface_x0 + iface_in_x;
rib3_x0 = iface_x1;
rib3_x1 = rib3_x0 + back_rib_t;                   // End of Bay 2 compartment grid

// Shared Y landmarks inside Bay 2 (all pockets sit flush against the Spine Wall at Y = bay2_y0!)
cap_cy = bay2_y0 + 9.8;                           // 45.4 mm (3.05 mm lead room at Spine; 2.65 mm clear of M3 boss!)
buck_back_y = bay2_y0 + buck_in_y;                // 58.2 (MP1584 -> 4.0 mm to outer wall) or 53.2 (mini)
iface_cy = bay2_y0 + iface_in_y / 2;              // 45.9 mm (pocket 35.6..56.2)
iface_back_y = bay2_y0 + iface_in_y;              // 56.2 mm (+ 1.4 curb = 57.6 -> 4.6 mm +12V/GND runway!)

// Auto-sized minimum inner length (-1e-6 guards against IEEE-754 ceil() overshoot across OSes):
min_bay1_inner_len = ceil(pcb_x_gap + pcb_len + 2.8 - 1e-6);        // 78 mm -> 82.0 mm outer!
cable_bend_min = is_ultra ? 7.8 : 8.2;                              // Desoldered inline pigtail needs <= 7.8 mm
min_bay2_inner_len = ceil(rib3_x1 + cable_bend_min - 1e-6);
auto_inner_len = max(min_bay1_inner_len, min_bay2_inner_len);
inner_len = (inner_len_override > 0) ? inner_len_override : auto_inner_len;
outer_len = inner_len + 2 * wall;

// 2x M3 corner bosses on Bay 2 edge ONLY (Lily Y=0 edge uses 2x rigid 45-deg book-hinge hooks!)
boss_pts = [
    [outer_len - boss_inset, outer_w - boss_inset],         // Right-top (Bay 2)
    [boss_inset, outer_w - boss_inset]                      // Left-top (Bay 2)
];
lid_boss_pts = [for (pt = boss_pts) [pt[0], outer_w - pt[1]]];

// T-Call-A7670 4x mounting hole coordinates (base frame & mirrored lid frame)
pcb_holes = [
    [pcb_x0 + pcb_hole_x_sim,            pcb_y0 + pcb_hole_y_usbc],
    [pcb_x0 + pcb_hole_x_sim,            pcb_y0 + pcb_w - pcb_hole_y_inner],
    [pcb_x0 + pcb_len - pcb_hole_x_wifi, pcb_y0 + pcb_hole_y_usbc],
    [pcb_x0 + pcb_len - pcb_hole_x_wifi, pcb_y0 + pcb_w - pcb_hole_y_inner]
];
lid_pcb_holes = [for (hp = pcb_holes) [hp[0], outer_w - hp[1]]];

// Cable port & optional coax notch (centered directly on T91/LINTTL3 exit pocket!)
cable_y = iface_cy;                               // 45.1 mm (5.9 mm clear of right-top M3 boss!)
coax_y = bay2_y0 + 2.2;                           // 37.0 mm (optional)

// Internal lid LTE antenna channel, symmetric slide-out wing & snap-in clip cover:
ant_x0 = wall + 2.0;                              // 4.0 mm
ant_slot_w = lte_antenna_w + lte_slot_tol;        // 20.8 mm
ant_lid_y0 = boss_inset + boss_d / 2 + 0.8;       // 10.2 mm (clears Bay-2 M3 bosses at Y<=9.4 mm!)
ant_end_x = ant_x0 + lte_antenna_len + lte_slot_tol; // 109.8 mm
wing_wall = 2.4;
wing_cov_t = (height_mode == "standard") ? 1.4 : 1.2;
wing_rim_h = lte_slot_h + wing_cov_t + 0.8;       // 4.0 (standard) or 3.6 mm (slim/ultra_thin)
wing_y0 = ant_lid_y0 - wing_wall;                 // 7.8 mm (100% symmetric around antenna channel!)
wing_w = ant_slot_w + 2 * wing_wall;              // 25.6 mm
wing_ext = (enable_antenna_wing && (ant_end_x > outer_len - wall - 0.6))
    ? (ant_end_x + wing_wall + 1.6 - outer_len)
    : 0.0;
wing_pocket_l = max(0.0, wing_ext - wing_wall - 0.6);
wing_clip_x = outer_len + wing_pocket_l / 2;
wing_clip_win_l = 5.4;
wing_clip_win_h = wing_cov_t + 0.2;

// =============================================================================
// Helper Primitives
// =============================================================================
module rounded_rect(l, w, r) {
    hull() {
        for (x = [r, l - r], y = [r, w - r]) {
            translate([x, y]) circle(r = r);
        }
    }
}

module beveled_box(l, w, h, r, bev_bottom = true, bev_top = false) {
    if (bev_bottom && !bev_top) {
        union() {
            hull() {
                translate([bevel, bevel, 0])
                    linear_extrude(height = 0.05, convexity = 10)
                        rounded_rect(l - 2 * bevel, w - 2 * bevel, max(1.0, r - bevel));
                translate([0, 0, bevel])
                    linear_extrude(height = 0.05, convexity = 10)
                        rounded_rect(l, w, r);
            }
            translate([0, 0, bevel])
                linear_extrude(height = h - bevel, convexity = 10)
                    rounded_rect(l, w, r);
        }
    } else {
        hull() {
            if (bev_bottom) {
                translate([bevel, bevel, 0])
                    linear_extrude(height = 0.1, convexity = 10)
                        rounded_rect(l - 2 * bevel, w - 2 * bevel, max(1.0, r - bevel));
                translate([0, 0, bevel])
                    linear_extrude(height = 0.1, convexity = 10)
                        rounded_rect(l, w, r);
            } else {
                linear_extrude(height = 0.1, convexity = 10)
                    rounded_rect(l, w, r);
            }
            if (bev_top) {
                translate([0, 0, h - bevel - 0.1])
                    linear_extrude(height = 0.1, convexity = 10)
                        rounded_rect(l, w, r);
                translate([bevel, bevel, h - 0.1])
                    linear_extrude(height = 0.1, convexity = 10)
                        rounded_rect(l - 2 * bevel, w - 2 * bevel, max(1.0, r - bevel));
            } else {
                translate([0, 0, h - 0.1])
                    linear_extrude(height = 0.1, convexity = 10)
                        rounded_rect(l, w, r);
            }
        }
    }
}

module hex_prism(af, h) {
    cylinder(r = af / sqrt(3), h = h, $fn = 6);
}

// Stadium/pill slot oriented along X, cutting through Y wall
module stadium_slot_y(len, h, depth) {
    r = h / 2;
    rotate([-90, 0, 0])
        linear_extrude(height = depth, convexity = 4)
            hull() {
                translate([-(len / 2 - r), 0]) circle(r = r);
                translate([ (len / 2 - r), 0]) circle(r = r);
            }
}

// Stadium/pill slot oriented along Y, cutting through X wall
module stadium_slot_x(len, h, depth) {
    r = h / 2;
    rotate([0, 90, 0])
        linear_extrude(height = depth, convexity = 4)
            hull() {
                translate([0, -(len / 2 - r)]) circle(r = r);
                translate([0,  (len / 2 - r)]) circle(r = r);
            }
}

// M3 boss pillars fused cleanly to the nearest outer corner walls (stays inside bottom bevel!)
module m3_bosses(pts, h) {
    for (pt = pts) {
        hull() {
            translate([pt[0], pt[1], 0])
                cylinder(d = boss_d, h = h);
            translate([
                pt[0] < outer_len / 2 ? (wall + 0.6) : (outer_len - wall - 2.1),
                pt[1] < outer_w / 2 ? (wall + 0.6) : (outer_w - wall - 2.1),
                bevel
            ])
                cube([1.5, 1.5, h - bevel]);
        }
    }
}

// Axis-aligned rectangular boss clearance cutouts for the lid inner alignment lip (ZERO slivers!)
module lip_boss_clearances(pts, h, clr = 1.4) {
    rad = boss_d / 2 + clr;
    for (pt = pts) {
        x0 = (pt[0] < outer_len / 2) ? -1.0 : (pt[0] - rad);
        x1 = (pt[0] < outer_len / 2) ? (pt[0] + rad) : (outer_len + 1.0);
        y0 = (pt[1] < outer_w / 2) ? -1.0 : (pt[1] - rad);
        y1 = (pt[1] < outer_w / 2) ? (pt[1] + rad) : (outer_w + 1.0);
        translate([x0, y0, 0])
            cube([x1 - x0, y1 - y0, h]);
    }
}

// Horizontal 470 uF bulk capacitor cradle (fuses 0.2 mm into outer wall & Rib 1, zero overhang into notch!)
module cap_cradle(cx, cy, axis = "y") {
    rot_z = (axis == "x") ? 0 : 90;
    cradle_w = cap_x1 + 0.4;
    cradle_h = cap_d * 0.48 + cap_floor_lift;
    translate([cx, cy, floor_t - 0.2])
        rotate([0, 0, rot_z]) {
            for (sx = [-cap_l / 2 + 2.2, cap_l / 2 - 2.2]) {
                translate([sx, 0, 0])
                    difference() {
                        translate([-1.1, -cradle_w / 2, 0])
                            cube([2.2, cradle_w, cradle_h + 0.2]);
                        translate([-1.5, 0, cap_d / 2 + cap_floor_lift + 0.2])
                            rotate([0, 90, 0])
                                cylinder(d = cap_d, h = 3.0);
                    }
            }
        }
}

// 100% support-free 45-deg PETG flex snap-in PCB retention clip with tapered root reinforcement.
// Local origin: X = centered on clip_w, Y = inner pocket face (barb overhangs -Y, tapered beam sits +Y), Z = floor_t.
module pcb_snap_clip(clip_w, z_pcb_top, barb = 0.50, t = snap_clip_t) {
    t_root  = t + 0.65;              // 1.60 mm reinforced root (+2.8x bending strength at floor layer bond!)
    z_taper = min(z_pcb_top - 0.3, 2.2); // Smooth upward taper into 0.95 mm flex neck (0 overhang!)
    z_latch = z_pcb_top + 0.15;      // 0.15 mm play above 1.6 mm PCB top
    z_peak  = z_latch + barb;        // Exact 45-deg support-free underside overhang!
    z_nose  = z_peak + 0.30;         // Crisp vertical retention crest
    z_top   = z_nose + 0.95;         // Smooth ~42-deg push-in lead-in ramp
    y_top   = max(0.20, t - 0.55);   // >= 0.55 mm printable flat top landing
    translate([-clip_w / 2, 0, floor_t])
        rotate([90, 0, 90])
            linear_extrude(height = clip_w, convexity = 4)
                polygon([
                    [0.0,    -0.2],
                    [t_root, -0.2],
                    [t_root, 0.25],
                    [t,      z_taper],
                    [t,      z_top],
                    [y_top,  z_top],
                    [-barb,  z_nose],
                    [-barb,  z_peak],
                    [0.0,    z_latch]
                ]);
}

// 100% support-free 45-deg rigid front tuck-under ledge on the Bay 2 face of the Spine Wall.
// Local origin: X = centered on ledge_w, Y = bay2_y0 (overhangs +Y into pocket, fuses -Y across divider_t), Z = floor_t.
module pcb_tuck_ledge(ledge_w, z_pcb_top, barb = 0.50) {
    z_latch = z_pcb_top + 0.15;      // 0.15 mm play above 1.6 mm PCB top
    z_peak  = z_latch + barb;        // Exact 45-deg support-free underside overhang!
    z_top   = z_peak + 0.55;         // Solid cap over the 45-deg lip
    translate([-ledge_w / 2, 0, floor_t])
        rotate([90, 0, 90])
            linear_extrude(height = ledge_w, convexity = 4)
                polygon([
                    [-divider_t, -0.2],
                    [0.0,        -0.2],
                    [0.0,        z_latch],
                    [barb,       z_peak],
                    [barb,       z_top],
                    [-divider_t, z_top]
                ]);
}

// =============================================================================
// Low-Profile Bay 2 Shared Locator Curbs + Front Tuck Ledges + Snap-In PCB Clips
// =============================================================================
module bay2_shared_grid() {
    // 1) SINGLE Low Shared Bay 1 / Bay 2 Spine Wall (front locator curb for ALL Bay 2 bays!)
    spine_h = iface_curb_h;
    buck_mid_x = buck_x0 + buck_in_x / 2;
    buck_tuck_w = 4.0;
    difference() {
        translate([wall - 0.2, div_y, floor_t - 0.2])
            cube([rib3_x1 + 0.2, divider_t, spine_h + 0.2]);
        // Wire Notch 1a/1b: 5V / GND passages flanking the centered Buck front tuck-under post
        n1a_x0 = buck_x0 - 2.0;
        n1a_x1 = buck_mid_x - buck_tuck_w / 2;
        translate([wall + n1a_x0, div_y - 0.5, floor_t + buck_rail_h + 0.4])
            cube([n1a_x1 - n1a_x0, divider_t + 1.0, spine_h + 1.0]);
        n1b_x0 = buck_mid_x + buck_tuck_w / 2;
        n1b_x1 = buck_x1;
        translate([wall + n1b_x0, div_y - 0.5, floor_t + buck_rail_h + 0.4])
            cube([n1b_x1 - n1b_x0, divider_t + 1.0, spine_h + 1.0]);
        // Wire Notch 2: IO18-23 / 3V3 / IO32 / LTE coax into T91 / LINTTL3
        // (keeps solid front corners for 45-deg tuck-under ledges!)
        if (is_dual) {
            translate([wall + dual_t91_x0 + 4.0, div_y - 0.5, floor_t + cradle_rail_h + 0.5])
                cube([dual_t91_in_x - 8.0, divider_t + 1.0, spine_h + 1.0]);
        }
        translate([wall + iface_x0 + 4.0, div_y - 0.5, floor_t + cradle_rail_h + 0.5])
            cube([iface_in_x - 8.0, divider_t + 1.0, spine_h + 1.0]);
    }

    // 1b) Rigid 45-deg front tuck-under ledges on the Spine Wall (slide PCB front edge under, snap back edge into clip!)
    translate([wall + buck_mid_x, bay2_y0, 0])
        pcb_tuck_ledge(ledge_w = buck_tuck_w, z_pcb_top = buck_rail_h + 1.6, barb = 0.45);
    if (is_dual) {
        for (tx = [wall + dual_t91_x0 + 2.0, wall + dual_t91_x1 - 2.0]) {
            translate([tx, bay2_y0, 0])
                pcb_tuck_ledge(ledge_w = 3.6, z_pcb_top = cradle_rail_h + 1.6, barb = 0.50);
        }
    }
    for (ix = [wall + iface_x0 + 2.0, wall + iface_x1 - 2.0]) {
        translate([ix, bay2_y0, 0])
            pcb_tuck_ledge(ledge_w = 3.6, z_pcb_top = cradle_rail_h + 1.6, barb = 0.50);
    }

    // 2) Compartment 0 (Cap): two semicircular floor saddles tucked cleanly between X=0 wall & Shared Rib 1
    cap_cradle(wall + cap_x1 / 2, cap_cy, axis = "y");

    // 3) Low Shared Cross-Rib 1 (Cap <-> Buck): 2.8 mm locator curb with 5V cap-to-buck lead notch
    difference() {
        translate([wall + rib1_x0, div_y + 0.2, floor_t - 0.2])
            cube([rib_t, (buck_back_y + back_rib_t) - (div_y + 0.2), buck_curb_h + 0.2]);
        translate([wall + rib1_x0 - 0.5, div_y - 0.2, floor_t + buck_rail_h + 0.4])
            cube([rib_t + 1.0, divider_t + 4.2, buck_curb_h + 1.0]);
    }

    // 4) Compartment 1 (5V Buck): low floor rails + corner back stops + centered flex snap-in clip!
    //    Wide-open gaps on both sides of the clip leave corner IN+/IN- solder pads unobstructed!
    buck_rail_w = 1.6;
    for (rx = [buck_x0 - 0.2, buck_x1 - buck_rail_w]) {
        translate([wall + rx, bay2_y0 - 0.2, floor_t - 0.2])
            cube([buck_rail_w + 0.2, buck_in_y + 0.4, buck_rail_h + 0.2]);
    }
    buck_stop_l = 1.2;
    translate([wall + rib1_x0 + 0.2, buck_back_y, floor_t - 0.2])
        cube([rib_t - 0.2 + buck_stop_l, back_rib_t, buck_curb_h + 0.2]);
    translate([wall + buck_x1 - buck_stop_l, buck_back_y, floor_t - 0.2])
        cube([buck_stop_l + rib_t - 0.2, back_rib_t, buck_curb_h + 0.2]);
    translate([wall + buck_x0 + buck_in_x / 2, buck_back_y, 0])
        pcb_snap_clip(clip_w = 4.2, z_pcb_top = buck_rail_h + 1.6, barb = 0.45);

    // 5) Low Shared Cross-Rib 2 (Buck <-> T91/LINTTL3) with floor-deep central wire opening
    rib2_y_end = max(buck_back_y + back_rib_t, iface_back_y + back_rib_t);
    rib2_open_y1 = min(buck_back_y, iface_back_y) - 2.4;
    difference() {
        translate([wall + rib2_x0, div_y + 0.2, floor_t - 0.2])
            cube([rib_t, rib2_y_end - (div_y + 0.2), iface_curb_h + 0.2]);
        translate([wall + rib2_x0 - 0.5, bay2_y0 + 2.4, floor_t])
            cube([rib_t + 1.0, max(4.0, rib2_open_y1 - (bay2_y0 + 2.4)), iface_curb_h + 1.0]);
    }

    // 6) Dual-Mode Compartment 2 (30x20 T91 Analog Opto+MOSFET FR-4 Perfboard alongside LINTTL3!):
    if (is_dual) {
        dual_clip_w = 5.4;
        dual_clip_xs = [
            wall + dual_t91_x0 + dual_t91_in_x * 0.27,
            wall + dual_t91_x0 + dual_t91_in_x * 0.73
        ];
        translate([wall + dual_t91_x0 - 0.2, bay2_y0 - 0.2, floor_t - 0.2])
            cube([dual_t91_in_x + 0.4, border_rail_w + 0.2, cradle_rail_h + 0.2]);
        difference() {
            union() {
                translate([wall + dual_t91_x0 - 0.2, iface_back_y - border_rail_w, floor_t - 0.2])
                    cube([dual_t91_in_x + 0.4, border_rail_w + 0.2, cradle_rail_h + 0.2]);
                translate([wall + dual_t91_x0 - 0.4, iface_back_y, floor_t - 0.2])
                    cube([dual_t91_in_x + rib_t + 0.4, back_rib_t, iface_curb_h + 0.2]);
            }
            for (cx = dual_clip_xs) {
                win_w = dual_clip_w + 2 * snap_clip_slot;
                translate([cx - win_w / 2, iface_back_y - border_rail_w - 0.5, floor_t])
                    cube([win_w, border_rail_w + back_rib_t + 1.0, iface_curb_h + 1.0]);
            }
        }
        for (cx = dual_clip_xs) {
            translate([cx, iface_back_y, 0])
                pcb_snap_clip(clip_w = dual_clip_w, z_pcb_top = cradle_rail_h + 1.6, barb = 0.50);
        }
        // Low Shared Cross-Rib 2b (T91 <-> LINTTL3) with floor-deep central wire opening
        difference() {
            translate([wall + rib2b_x0, div_y + 0.2, floor_t - 0.2])
                cube([rib_t, (iface_back_y + back_rib_t) - (div_y + 0.2), iface_curb_h + 0.2]);
            translate([wall + rib2b_x0 - 0.5, bay2_y0 + 2.4, floor_t])
                cube([rib_t + 1.0, iface_in_y - 4.8, iface_curb_h + 1.0]);
        }
    }

    // 7) Compartment 3 (Switchable T91 30x20 / 43x20 FR-4 OR LINTTL3 43x20):
    //    Two 2.0 mm border rails leave 16.6 mm open center for 6-row FR-4 solder bridges;
    //    low 3.4-3.8 mm back curb + 2x independent flex snap-in clips hold PCB cleanly in place!
    //    (Back border rail is notched at the 2 clip windows so clips flex freely from floor_t!)
    iface_clip_w = 5.4;
    iface_clip_xs = [
        wall + iface_x0 + iface_in_x * 0.27,
        wall + iface_x0 + iface_in_x * 0.73
    ];
    translate([wall + iface_x0 - 0.2, bay2_y0 - 0.2, floor_t - 0.2])
        cube([iface_in_x + 0.4, border_rail_w + 0.2, cradle_rail_h + 0.2]);
    difference() {
        union() {
            translate([wall + iface_x0 - 0.2, iface_back_y - border_rail_w, floor_t - 0.2])
                cube([iface_in_x + 0.4, border_rail_w + 0.2, cradle_rail_h + 0.2]);
            translate([wall + iface_x0 - 0.4, iface_back_y, floor_t - 0.2])
                cube([iface_in_x + back_rib_t + 0.4, back_rib_t, iface_curb_h + 0.2]);
        }
        for (cx = iface_clip_xs) {
            win_w = iface_clip_w + 2 * snap_clip_slot;
            translate([cx - win_w / 2, iface_back_y - border_rail_w - 0.5, floor_t])
                cube([win_w, border_rail_w + back_rib_t + 1.0, iface_curb_h + 1.0]);
        }
    }
    for (cx = iface_clip_xs) {
        translate([cx, iface_back_y, 0])
            pcb_snap_clip(clip_w = iface_clip_w, z_pcb_top = cradle_rail_h + 1.6, barb = 0.50);
    }

    // Low Shared Cross-Rib 3 (Right stop before cable exit) with FLOOR-DEEP 15.8 mm wire tunnel!
    difference() {
        translate([wall + rib3_x0, div_y + 0.2, floor_t - 0.2])
            cube([back_rib_t, (iface_back_y + back_rib_t) - (div_y + 0.2), iface_curb_h + 0.2]);
        translate([wall + rib3_x0 - 0.5, bay2_y0 + 2.4, floor_t])
            cube([back_rib_t + 1.0, iface_in_y - 4.8, iface_curb_h + 1.0]);
    }
}

// =============================================================================
// Base Shell
// =============================================================================
module base_shell() {
    has_wing = (enable_antenna_wing && wing_ext > 0.1);
    ant_base_y0 = outer_w - (ant_lid_y0 + ant_slot_w);
    ant_base_y1 = outer_w - ant_lid_y0;
    tab_y0 = ant_base_y0 + fit_tol;
    tab_y1 = ant_base_y1 - fit_tol;
    tab_top_z = outer_h - lid_t - lte_slot_h - 0.25;

    difference() {
        union() {
            // Outer hollow shell
            difference() {
                beveled_box(outer_len, outer_w, base_h, corner_r, bev_bottom = true, bev_top = false);
                translate([wall, wall, floor_t])
                    linear_extrude(height = base_h + 1.0, convexity = 10)
                        rounded_rect(inner_len, inner_w, max(1.5, corner_r - wall));
            }
            m3_bosses(boss_pts, base_h);

            // In wing editions, raise the X=outer_len cable wall cleanly up to seal under the LTE strip
            // (eliminates the 20.8 mm mid-air bridge overhang in the lid completely!)
            if (has_wing && tab_top_z > base_h + 0.2) {
                cham = 0.6;
                translate([outer_len - wall, 0, 0])
                    rotate([90, 0, 90])
                        linear_extrude(height = wall, convexity = 4)
                            polygon([
                                [tab_y0,        base_h - 0.4],
                                [tab_y1,        base_h - 0.4],
                                [tab_y1,        tab_top_z - cham],
                                [tab_y1 - cham, tab_top_z],
                                [tab_y0 + cham, tab_top_z],
                                [tab_y0,        tab_top_z - cham]
                            ]);
            }
        }

        // Flat-seated captive M3 hex-nut traps + clearance holes (2x Bay 2 corners)
        for (pt = boss_pts) {
            translate([pt[0], pt[1], -0.1])
                hex_prism(m3_nut_af, m3_nut_h + 0.1);
            translate([pt[0], pt[1], m3_nut_h + bridge_layer])
                cylinder(d = m3_hole_d, h = base_h + 1.0);
        }

        // External USB-C pill cutout (centered on 3.16 mm receptacle!) + 1.30 mm deep 6.4 mm plug-boot recess on Y=0
        if (enable_usbc_cutout) {
            pcb_z0 = floor_t + standoff_h;
            usbc_x = pcb_x0 + usbc_x_from_sim;
            usbc_z = pcb_z0 - usbc_z_below_pcb;
            translate([usbc_x, -0.5, usbc_z])
                stadium_slot_y(9.8, 3.4, wall + 1.2);
            translate([usbc_x, -0.1, usbc_z])
                stadium_slot_y(12.6, 6.4, 1.40);
        }

        // External push-push Nano-SIM pill cutout (centered on 1.80 mm cage!) + finger recess on X=0
        if (enable_sim_cutout) {
            pcb_z0 = floor_t + standoff_h;
            sim_y = pcb_y0 + sim_y_from_usbc;
            sim_z = pcb_z0 - sim_z_below_pcb;
            translate([-0.5, sim_y, sim_z])
                stadium_slot_x(13.4, 2.2, wall + 1.2);
            translate([-0.1, sim_y, sim_z])
                stadium_slot_x(15.8, 4.6, 1.15);
        }

        // Main cable port on X=outer_len wall:
        //  - Wing editions: solid closed circular hole through the raised base wall tab (0 lid overhang!)
        //  - Zero-wing editions: split-seam port at base/lid joint (0 overhang on either part!)
        if (has_wing) {
            translate([outer_len - wall - 0.5, cable_y, cable_z_wing])
                rotate([0, 90, 0])
                    cylinder(d = main_cable_d, h = wall + 1.0);
        } else {
            cable_z_base = base_h + cable_z_offset_nowing;
            translate([outer_len - wall - 0.5, cable_y, cable_z_base])
                rotate([0, 90, 0])
                    cylinder(d = main_cable_d, h = wall + 1.0);
            if (cable_z_offset_nowing < -0.05) {
                translate([outer_len - wall - 0.5, cable_y - main_cable_d / 2, cable_z_base])
                    cube([wall + 1.0, main_cable_d, base_h - cable_z_base + 0.5]);
            }
        }

        // 2x small zip-tie strain-relief holes through X=outer_len wall beside/below the cable port
        for (zy = [cable_y - ziptie_hole_dx, cable_y + ziptie_hole_dx]) {
            translate([outer_len - wall - 0.5, zy, ziptie_z])
                rotate([0, 90, 0])
                    linear_extrude(height = wall + 1.0, convexity = 4)
                        hull() {
                            translate([-(ziptie_hole_h - ziptie_hole_w) / 2, 0]) circle(d = ziptie_hole_w);
                            translate([ (ziptie_hole_h - ziptie_hole_w) / 2, 0]) circle(d = ziptie_hole_w);
                        }
        }

        // Optional 3.0 mm external RF coax port
        if (enable_coax_notch) {
            translate([outer_len - wall - 0.5, coax_y, has_wing ? min(base_h, tab_top_z - 2.5) : base_h])
                rotate([0, 90, 0])
                    cylinder(d = coax_notch_d, h = wall + 1.0);
        }

        // 2x matched 45-deg dovetail book-hinge hook windows on Y=0 Lily outer wall (when using hooks)
        if (!use_front_screws) {
            for (hx = hook_xs) {
                sw = hook_w + 2 * hook_slot_play;
                translate([hx - sw / 2, 0, 0])
                    rotate([90, 0, 90])
                        linear_extrude(height = sw)
                            polygon([
                                [-0.4, base_h - 3.4],
                                [wall + 0.4, base_h - 3.4],
                                [wall + 0.4, base_h],
                                [wall - 0.2, base_h],
                                [0.0, base_h - 1.8],
                                [-0.4, base_h - 1.8]
                            ]);
            }
        }

        // Clean pill-shaped side ventilation slots along Bay 2 outer wall (Y = outer_w)
        if (enable_vents) {
            vent_z = is_ultra ? (base_h - 3.5) : (base_h - 3.8);
            vent_x_start = 15.0;
            vent_x_end = inner_len - 15.0;
            vent_count = floor((vent_x_end - vent_x_start) / 11.5) + 1;
            for (i = [0 : vent_count - 1]) {
                vx = vent_x_start + i * 11.5;
                translate([wall + vx, outer_w - wall - 0.5, vent_z])
                    stadium_slot_y(6.8, 2.0, wall + 1.0);
            }
        }

        // Optional pill-shaped side ventilation slots along Bay 1 / Lily front wall (Y = 0)
        // Clears USB-C recess (X <= 17.6), right PCB standoff (X ~ 74.1), and standard book-hinge hooks!
        if (enable_front_vents) {
            vent_z_front = is_ultra ? (base_h - 3.0) : (is_slim ? (base_h - 3.2) : (base_h - 5.2));
            for (vx = [25.0, 36.5, 48.0, 59.5]) {
                translate([vx, -0.5, vent_z_front])
                    stadium_slot_y(6.8, 2.0, wall + 1.0);
            }
            if (outer_len >= 100.0) {
                for (vx = [85.0, 96.5]) {
                    translate([vx, -0.5, vent_z_front])
                        stadium_slot_y(6.8, 2.0, wall + 1.0);
                }
            }
        }
    }

    // 4x Low-seated gusseted standoffs for LILYGO T-Call-A7670 V1.0 (4.5 mm in ALL modes!)
    // Trimmed flat against USB-C (X <= 6.55) & Nano-SIM (Y >= 28.05) keepouts so connectors drop straight in!
    difference() {
        union() {
            for (idx = [0 : 3]) {
                hp = pcb_holes[idx];
                is_front = (idx == 0 || idx == 2);
                is_screw_standoff = (!pcb_screwless_sandwich) || (use_front_screws && is_front);
                r_base = (idx == 0) ? 2.4 : (standoff_base_d / 2);
                r_top  = (idx == 0) ? 2.0 : ((idx == 1) ? 2.1 : ((use_front_screws && is_front) ? 2.3 : (standoff_top_d / 2)));
                h_col  = standoff_collar_h + 0.2;
                h_shd  = standoff_h + 0.2;

                translate([hp[0], hp[1], floor_t - 0.2]) {
                    if (!is_screw_standoff) {
                        r_pin  = pcb_pin_d / 2;
                        r_tip  = (pcb_pin_d - 0.7) / 2;
                        h_pin1 = h_shd + pcb_pin_h - 0.35;
                        h_pin2 = h_shd + pcb_pin_h;
                        rotate_extrude(convexity = 4)
                            polygon([
                                [0, 0],
                                [r_base, 0],
                                [r_base, h_col],
                                [r_top,  h_col],
                                [r_top,  h_shd],
                                [r_pin,  h_shd],
                                [r_pin,  h_pin1],
                                [r_tip,  h_pin2],
                                [0,      h_pin2]
                            ]);
                    } else {
                        r_bore = pcb_screw_bore_d / 2;
                        // Blind self-tapping bore starting at Z = floor_t + 0.05 (solid flat bottom stays unbroken!)
                        rotate_extrude(convexity = 4)
                            polygon([
                                [0,      0],
                                [r_base, 0],
                                [r_base, h_col],
                                [r_top,  h_col],
                                [r_top,  h_shd],
                                [r_bore, h_shd],
                                [r_bore, 0.25],
                                [0,      0.25]
                            ]);
                    }
                }

                // Gusset tie-ribs fusing each base standoff into adjacent walls (100% clear of USB-C & SIM!)
                if (is_front) {
                    rib_h_front = (idx == 0) ? (standoff_h - 0.2) : (standoff_collar_h + 0.2);
                    translate([hp[0] - 1.1, wall - 0.2, floor_t - 0.2])
                        cube([2.2, hp[1] - (wall - 0.2), rib_h_front + 0.2]);
                    if (idx == 0) {
                        // Also fuse front-left USB-C corner standoff into X=0 wall for extra screw rigidity
                        translate([wall - 0.2, hp[1] - 1.1, floor_t - 0.2])
                            cube([hp[0] - (wall - 0.2), 2.2, rib_h_front + 0.2]);
                    }
                } else if (hp[0] <= wall + rib3_x1) {
                    // Tie cleanly into the lowered Bay 1/2 Spine Wall (capped flush with spine_h!)
                    tie_h = min(standoff_h, iface_curb_h);
                    translate([hp[0] - 1.1, hp[1], floor_t - 0.2])
                        cube([2.2, div_y + 0.2 - hp[1], tie_h + 0.2]);
                }
            }
        }
        // Strict USB-C metal shell keepout (X >= 6.55, Y <= 11.5)
        translate([6.55, wall - 0.5, floor_t])
            cube([11.0, 10.0, standoff_h + pcb_pin_h + 1.0]);
        // Strict Nano-SIM cage + slot keepout (X <= 19.0, Y = 14.3..28.05)
        translate([wall - 0.5, 14.30, floor_t])
            cube([17.5, 28.05 - 14.30, standoff_h + pcb_pin_h + 1.0]);
    }

    // Low-Profile Bay 2 Shared Locator Curbs + Support-Free Snap-In PCB Clips
    bay2_shared_grid();
}

// =============================================================================
// Skirted Clamshell Lid + Overhang-Free LTE Channel + Book-Hinge Hooks (face-down!)
// =============================================================================
module flat_lid() {
    has_wing = (enable_antenna_wing && wing_ext > 0.1);
    lid_cable_y = outer_w - cable_y;
    lid_coax_y = outer_w - coax_y;
    lid_btn_y = outer_w - (pcb_y0 + btn_y_from_usbc);

    difference() {
        union() {
            // 1) Main outer lid cap + skirt wall (with FULL-HEIGHT open LTE channel in wing editions -> ZERO bridge overhang!)
            difference() {
                beveled_box(outer_len, outer_w, lid_total_h, corner_r, bev_bottom = true, bev_top = false);
                translate([wall, wall, lid_t])
                    linear_extrude(height = lid_skirt_h + 1.0, convexity = 10) {
                        rounded_rect(inner_len, inner_w, max(1.5, corner_r - wall));
                        if (has_wing) {
                            translate([inner_len - 1.0, ant_lid_y0 - wall])
                                square([wall + 2.0, ant_slot_w]);
                        }
                    }
            }

            // 2) Support-free overhanging LTE antenna wing (100% seamless floor + symmetric 3-sided U-rim!)
            if (has_wing) {
                wing_x_start = outer_len - corner_r - 1.0;
                wing_total_l = (outer_len + wing_ext) - wing_x_start;
                intersection() {
                    translate([wing_x_start, wing_y0, 0])
                        beveled_box(wing_total_l, wing_w, lid_t, corner_r, bev_bottom = true, bev_top = false);
                    translate([outer_len - wall, wing_y0 - 0.5, -0.5])
                        cube([wing_ext + wall + 1.0, wing_w + 1.0, lid_t + 1.0]);
                }

                // Protective 3-sided U-rim extruded from 2D profile (ZERO coplanar floor seams!)
                translate([0, 0, lid_t - 0.2])
                    linear_extrude(height = wing_rim_h + 0.2, convexity = 8)
                        difference() {
                            intersection() {
                                translate([wing_x_start, wing_y0])
                                    rounded_rect(wing_total_l, wing_w, corner_r);
                                translate([outer_len - 0.2, wing_y0 - 0.5])
                                    square([wing_ext + 1.0, wing_w + 1.0]);
                            }
                            translate([outer_len - 0.5, ant_lid_y0])
                                square([wing_pocket_l + 0.5, ant_slot_w]);
                        }

                // Two symmetric 45-deg self-supporting stiffening gussets seated squarely atop BOTH rim walls!
                gusset_z0 = lid_t + wing_rim_h - 0.2;
                gusset_h = lid_total_h - gusset_z0;
                gusset_run = min(wing_ext - corner_r + 1.0, gusset_h - 0.2);
                gusset_t = 1.8;
                if (gusset_run >= 1.4 && gusset_h >= 1.4) {
                    for (gy = [wing_y0 + 0.4, wing_y0 + wing_w - gusset_t - 0.4]) {
                        translate([outer_len - 0.4, gy, gusset_z0])
                            rotate([90, 0, 0])
                                translate([0, 0, -gusset_t])
                                    linear_extrude(height = gusset_t)
                                        polygon([
                                            [0, 0],
                                            [gusset_run + 0.4, 0],
                                            [0, gusset_h]
                                        ]);
                    }
                }
            }

            // 2b) Internal lid ceiling guide rails for the white LTE antenna strip (w/ 12 mm coax exit gap!)
            if (enable_antenna_wing) {
                rail_h = 1.5;
                rail_t = 1.4;
                translate([ant_x0 - rail_t, ant_lid_y0 + ant_slot_w, lid_t - 0.2])
                    cube([34.0 - (ant_x0 - rail_t), rail_t, rail_h + 0.2]);
                translate([46.0, ant_lid_y0 + ant_slot_w, lid_t - 0.2])
                    cube([outer_len - wall + 0.3 - 46.0, rail_t, rail_h + 0.2]);
                outer_rail_x0 = boss_inset + boss_d / 2 + 1.4;
                outer_rail_x1 = outer_len - boss_inset - boss_d / 2 - 1.4;
                if (outer_rail_x1 > outer_rail_x0 + 4.0) {
                    translate([outer_rail_x0, ant_lid_y0 - rail_t, lid_t - 0.2])
                        cube([outer_rail_x1 - outer_rail_x0, rail_t, rail_h + 0.2]);
                }
                translate([ant_x0 - rail_t, ant_lid_y0 + 1.5, lid_t - 0.2])
                    cube([rail_t, ant_slot_w - 3.0, rail_h + 0.2]);
            }

            // 2c) 4x SOLID, Gusseted T-Call-A7670 Clamping Posts!
            //     When use_front_screws=true, front 2 posts widen to Ø6.8 mm at root and receive M2.5
            //     counterbores + clearance bores (drilled in flat_lid difference below) to bolt lid + PCB!
            if (pcb_screwless_sandwich || use_front_screws) {
                clamp_z_tip = outer_h - (floor_t + standoff_h + pcb_t + pcb_clamp_play);
                clamp_h = clamp_z_tip - (lid_t - 0.35);
                for (idx = [0 : 3]) {
                    lhp = lid_pcb_holes[idx];
                    is_front = (idx == 0 || idx == 2);
                    is_screw_post = (use_front_screws && is_front);
                    r_root = is_screw_post ? 3.4 : 2.8;
                    r_mid  = is_screw_post ? 2.3 : 2.4;
                    r_pad  = is_screw_post ? 2.3 : (standoff_top_d / 2);
                    post_z0 = is_screw_post ? 0.2 : (lid_t - 0.35);
                    post_h  = clamp_z_tip - post_z0;
                    h_seat = is_screw_post ? max(1.0, (m25_head_depth + 0.8) - post_z0) : 0.0;
                    h_taper_top = is_screw_post ? min(post_h - 1.0, h_seat + 1.2) : min(2.0, post_h * 0.4);
                    h_taper_bot = max(h_taper_top + 0.4, post_h - 1.8);
                    h_pad_start = max(h_taper_bot + 0.3, post_h - 1.2);
                    translate([lhp[0], lhp[1], post_z0])
                        rotate_extrude(convexity = 4)
                            polygon(is_screw_post ? [
                                [0,     0],
                                [r_root, 0],
                                [r_root, h_seat],
                                [r_mid,  h_taper_top],
                                [r_pad,  post_h],
                                [0,      post_h]
                            ] : [
                                [0,     0],
                                [r_root, 0],
                                [r_mid,  h_taper_top],
                                [r_mid,  h_taper_bot],
                                [r_pad,  h_pad_start],
                                [r_pad,  post_h],
                                [0,      post_h]
                            ]);
                    if (is_front) {
                        translate([lhp[0] - 1.0, lhp[1], lid_t - 0.2])
                            cube([2.0, (outer_w - wall + 0.2) - lhp[1], lid_skirt_h + 0.2]);
                    } else if (enable_antenna_wing) {
                        rail_y = ant_lid_y0 + ant_slot_w + 0.2; // Inside guide rail, 0.2 mm clear of LTE strip!
                        rib_len = lhp[1] - rail_y;
                        rib_h_post = max(2.0, clamp_h - 1.8);
                        translate([lhp[0] - 1.0, rail_y, lid_t - 0.2])
                            rotate([90, 0, 90])
                                linear_extrude(height = 2.0)
                                    polygon([
                                        [0,       0],
                                        [rib_len, 0],
                                        [rib_len, rib_h_post],
                                        [0,       1.7]
                                    ]);
                    }
                }
            }

            // 2d) 2x Rigid 45-deg book-hinge hook tabs along Y_lid = outer_w (only when !use_front_screws)
            if (!use_front_screws) {
                for (hx = hook_xs) {
                    y_inner = outer_w - wall - fit_tol + 0.05;
                    y_back  = y_inner - hook_shank_t;
                    y_tip   = y_inner + hook_nose_depth;
                    z_ramp0 = lid_total_h + 0.4;
                    z_ramp1 = z_ramp0 + hook_nose_depth;
                    z_top   = lid_total_h + 3.0;
                    translate([hx - hook_w / 2, 0, 0])
                        rotate([90, 0, 90])
                            linear_extrude(height = hook_w)
                                polygon([
                                    [y_back,  lid_t - 0.2],
                                    [y_inner, lid_t - 0.2],
                                    [y_inner, z_ramp0],
                                    [y_tip,   z_ramp1],
                                    [y_tip,   z_top],
                                    [y_back,  z_top]
                                ]);
                }
            }

            // 3) 2x mirrored M3 bosses on Bay 2 edge flush with lid skirt rim
            m3_bosses(lid_boss_pts, lid_total_h);

            // 4) Inner alignment lip: fused backing rib + inset alignment tongue
            translate([wall - 0.2, wall - 0.2, lid_t - 0.2]) {
                difference() {
                    linear_extrude(height = lid_skirt_h + 0.2, convexity = 10)
                        rounded_rect(inner_len + 0.4, inner_w + 0.4, max(1.2, corner_r - wall + 0.2));
                    translate([0.2 + fit_tol + lip_t, 0.2 + fit_tol + lip_t, -0.1])
                        linear_extrude(height = lid_skirt_h + 0.4, convexity = 10)
                            rounded_rect(
                                inner_len - 2 * (fit_tol + lip_t),
                                inner_w - 2 * (fit_tol + lip_t),
                                max(1.0, corner_r - wall - lip_t)
                            );
                    translate([-(wall - 0.2), -(wall - 0.2), -0.1])
                        lip_boss_clearances(lid_boss_pts, lid_skirt_h + 0.5);
                    translate([inner_len + 0.4 - (0.2 + fit_tol + lip_t) - 0.5, -0.5, -0.1])
                        cube([fit_tol + lip_t + 1.2,
                              max(lid_cable_y + main_cable_d / 2, ant_lid_y0 + ant_slot_w) - (wall - 0.2) + 2.0,
                              lid_skirt_h + 0.5]);
                }
            }
            translate([wall + fit_tol, wall + fit_tol, lid_total_h - 0.2]) {
                difference() {
                    linear_extrude(height = lip_overlap + 0.2, convexity = 10)
                        rounded_rect(inner_len - 2 * fit_tol, inner_w - 2 * fit_tol, max(1.2, corner_r - wall));
                    translate([lip_t, lip_t, -0.1])
                        linear_extrude(height = lip_overlap + 0.4, convexity = 10)
                            rounded_rect(
                                inner_len - 2 * (fit_tol + lip_t),
                                inner_w - 2 * (fit_tol + lip_t),
                                max(1.0, corner_r - wall - lip_t)
                            );
                    translate([-(wall + fit_tol), -(wall + fit_tol), -0.1])
                        lip_boss_clearances(lid_boss_pts, lip_overlap + 0.5);
                    translate([inner_len - 2 * fit_tol - lip_t - 0.5, -0.5, -0.1])
                        cube([lip_t + 1.2,
                              max(lid_cable_y + main_cable_d / 2, ant_lid_y0 + ant_slot_w) - (wall + fit_tol) + 2.0,
                              lip_overlap + 0.5]);
                }
            }
        }

        // 2x wing side rim snap-clip windows (LTE channel through X=outer_len is already 100% open above!)
        if (has_wing && wing_pocket_l >= 10.0) {
            for (wy = [wing_y0 - 0.5, wing_y0 + wing_w - wing_wall - 0.5]) {
                translate([wing_clip_x - wing_clip_win_l / 2, wy, lid_t + lte_slot_h])
                    cube([wing_clip_win_l, wing_wall + 1.0, wing_clip_win_h]);
            }
        }

        // Upper half / arch of split-seam cable port on X=outer_len rim (zero-wing editions only;
        // wing editions route the cable cleanly through the raised base wall tab!)
        if (!has_wing) {
            translate([outer_len - wall - 0.5, lid_cable_y, lid_total_h - cable_z_offset_nowing])
                rotate([0, 90, 0])
                    cylinder(d = main_cable_d, h = wall + 1.5);
        }

        // Optional upper half-circle of 3.0 mm split-seam external RF coax exit notch (zero-wing editions)
        if (enable_coax_notch && !has_wing) {
            translate([outer_len - wall - 0.5, lid_coax_y, lid_total_h])
                rotate([0, 90, 0])
                    cylinder(d = coax_notch_d, h = wall + 1.5);
        }

        // Flat-seated M3 socket-cap counterbores + straight clearance holes (2x Bay 2 edge)
        for (pt = lid_boss_pts) {
            translate([pt[0], pt[1], -0.1])
                cylinder(d = m3_head_d, h = m3_head_depth + 0.1);
            translate([pt[0], pt[1], m3_head_depth + bridge_layer])
                cylinder(d = m3_hole_d, h = lid_total_h + 1.0);
        }

        // Front 2x M2.5 lid-through-PCB counterbores + clearance bores (when use_front_screws=true!)
        if (use_front_screws) {
            for (idx = [0, 2]) {
                lhp = lid_pcb_holes[idx];
                translate([lhp[0], lhp[1], -0.1])
                    cylinder(d = m25_head_d, h = m25_head_depth + 0.1);
                translate([lhp[0], lhp[1], m25_head_depth + bridge_layer])
                    cylinder(d = m25_pass_d, h = outer_h);
            }
        }

        // BOOT (IO0) & RST chamfered pinholes + subtle "B" / "R" markings
        if (enable_button_pinholes) {
            for (btn = [[pcb_x0 + boot_x_from_sim, "B"], [pcb_x0 + rst_x_from_sim, "R"]]) {
                bx = btn[0];
                lbl = btn[1];
                translate([bx, lid_btn_y, -0.1])
                    cylinder(d = btn_pinhole_d, h = lid_t + 0.3);
                translate([bx, lid_btn_y, -0.05])
                    cylinder(d1 = btn_pinhole_d + 1.2, d2 = btn_pinhole_d, h = 0.7);
                translate([bx, lid_btn_y - 4.0, -0.05])
                    mirror([0, 1, 0])
                        linear_extrude(height = 0.4)
                            text(lbl, size = 3.1, font = lid_font,
                                 halign = "center", valign = "center");
            }
        }

        // Smooth solid outer lid top! Recessed HEHKUBUS brand text on Bay 1 side of lid
        if (enable_lid_label) {
            translate([outer_len * 0.44, outer_w - 11.5, -0.05])
                mirror([0, 1, 0])
                    linear_extrude(height = 0.4)
                        text("HEHKUBUS", size = 5.6, font = lid_font, spacing = 1.18,
                             halign = "center", valign = "center");
        }
    }
}

// =============================================================================
// Snap-In Clippable Antenna Wing Cover (prints 100% flat on bed, zero supports!)
// =============================================================================
module antenna_cover() {
    if (enable_antenna_wing && wing_pocket_l >= 10.0) {
        cov_t = wing_cov_t;
        cov_play = 0.25;
        cov_l = wing_pocket_l - 0.6;
        cov_w = ant_slot_w - 2 * cov_play;
        arm_t = 1.4;
        slot_gap = 1.1;
        arm_l = min(11.0, cov_l - 4.4);
        barb_l = 4.6;
        barb_out = 0.65;
        cx = cov_l / 2;

        linear_extrude(height = cov_t, convexity = 6) {
            difference() {
                union() {
                    hull() {
                        translate([0, 0]) square([max(2.0, cov_l - 3.0), cov_w]);
                        translate([cov_l - 2.6, 2.6]) circle(r = 2.6);
                        translate([cov_l - 2.6, cov_w - 2.6]) circle(r = 2.6);
                    }
                    for (side = [0, 1]) {
                        sy = (side == 0) ? 0 : cov_w;
                        dir = (side == 0) ? -1 : 1;
                        polygon([
                            [cx - barb_l / 2 - 0.8, sy - dir * 0.4],
                            [cx - barb_l / 2,       sy + dir * barb_out],
                            [cx + barb_l / 2,       sy + dir * barb_out],
                            [cx + barb_l / 2 + 0.8, sy - dir * 0.4]
                        ]);
                    }
                }
                for (side = [0, 1]) {
                    sy = (side == 0) ? arm_t : (cov_w - arm_t - slot_gap);
                    hull() {
                        translate([cx - arm_l / 2 + slot_gap / 2, sy + slot_gap / 2]) circle(d = slot_gap);
                        translate([cx + arm_l / 2 - slot_gap / 2, sy + slot_gap / 2]) circle(d = slot_gap);
                    }
                }
            }
        }
    }
}

// =============================================================================
// Visual Verification Ghost Components (used ONLY in assembled/section views)
// =============================================================================
module ghost_components() {
    // 1) T-Call-A7670 V1.0 PCB + underside ESP32/USB-C/SIM + topside A7670E/BOOT/RST
    pcb_z0 = floor_t + standoff_h;
    color([0.12, 0.15, 0.18, 0.85])
        translate([pcb_x0, pcb_y0, pcb_z0])
            cube([pcb_len, pcb_w, pcb_t]);
    color([0.75, 0.77, 0.80, 0.85])
        translate([pcb_x0 + 38.0, pcb_y0 + 5.5, pcb_z0 - 3.3])
            cube([31.4, 18.0, 3.3]);
    color([0.82, 0.84, 0.86, 0.95])
        translate([pcb_x0 + usbc_x_from_sim - 4.47, pcb_y0 - 1.15, pcb_z0 - 3.16])
            cube([8.94, 7.5, 3.16]);
    color([0.82, 0.84, 0.86, 0.95])
        translate([pcb_x0, pcb_y0 + sim_y_from_usbc - 6.05, pcb_z0 - 1.8])
            cube([14.5, 12.1, 1.8]);
    color([0.78, 0.80, 0.82, 0.85])
        translate([pcb_x0 + 12.0, pcb_y0 + 2.5, pcb_z0 + pcb_t])
            cube([24.0, 24.0, 2.3]);
    color([0.95, 0.35, 0.20, 0.95]) {
        translate([pcb_x0 + boot_x_from_sim, pcb_y0 + btn_y_from_usbc, pcb_z0 + pcb_t])
            cylinder(d = 3.0, h = 2.0);
        translate([pcb_x0 + rst_x_from_sim, pcb_y0 + btn_y_from_usbc, pcb_z0 + pcb_t])
            cylinder(d = 3.0, h = 2.0);
    }

    // 2) 470 uF Cap
    color([0.15, 0.15, 0.20, 0.9])
        translate([wall + cap_x1 / 2, cap_cy - (cap_l - 0.8) / 2, floor_t + cap_floor_lift + cap_d / 2])
            rotate([-90, 0, 0])
                cylinder(d = cap_d - 0.6, h = cap_l - 0.8);

    // 3) 5V Buck Converter
    color([0.10, 0.45, 0.25, 0.85])
        translate([wall + buck_x0 + pocket_tol / 2, bay2_y0 + pocket_tol / 2, floor_t + buck_rail_h])
            cube([buck_x, buck_y, 4.0]);

    // 4) Dual-Mode 35x20 T91 Analog Perfboard (alongside LINTTL3, flat resistors + bent IRF9Z34N = 4.5 mm topside)
    if (is_dual) {
        color([0.12, 0.52, 0.22, 0.90])
            translate([wall + dual_t91_x0 + pocket_tol / 2, bay2_y0 + pocket_tol / 2, floor_t + cradle_rail_h])
                cube([t91_compact_len, t91_compact_w, 1.6]);
        color([0.82, 0.55, 0.18, 0.85])
            translate([wall + dual_t91_x0 + pocket_tol / 2 + 2.0, iface_cy - 15.2 / 2, floor_t + cradle_rail_h + 1.6])
                cube([t91_compact_len - 4.0, 15.2, 4.5]);
    }

    // 5) Switchable Interface Board (LINTTL3 or real 6-row 20 mm T91 FR-4 Perfboard + flat resistors & bent IRF9Z34N)
    if (bay2_mode == "linttl" || is_dual) {
        linttl_ghost_h = (height_mode == "standard") ? 12.0 : 4.2;
        color([0.10, 0.50, 0.70, 0.85])
            translate([wall + iface_x0 + pocket_tol / 2, bay2_y0 + pocket_tol / 2, floor_t + cradle_rail_h])
                cube([iface_len, iface_w, linttl_ghost_h]);
    } else {
        color([0.12, 0.52, 0.22, 0.90])
            translate([wall + iface_x0 + pocket_tol / 2, bay2_y0 + pocket_tol / 2, floor_t + cradle_rail_h])
                cube([iface_len, iface_w, 1.6]);
        color([0.72, 0.74, 0.78, 0.85])
            translate([wall + iface_x0 + pocket_tol / 2 + 2.5, iface_cy - 15.2 / 2, floor_t + cradle_rail_h - 1.6])
                cube([iface_len - 5.0, 15.2, 1.6]);
        color([0.82, 0.55, 0.18, 0.85])
            translate([wall + iface_x0 + pocket_tol / 2 + 2.0, iface_cy - 15.2 / 2, floor_t + cradle_rail_h + 1.6])
                cube([iface_len - 4.0, 15.2, 4.5]);
    }

    // 6) White LTE PCB Antenna mounted INSIDE lid ceiling
    if (enable_antenna_wing) {
        ant_base_y = outer_w - (ant_lid_y0 + ant_slot_w / 2 + lte_antenna_w / 2);
        ant_base_z = outer_h - lid_t - 1.2;
        color([0.96, 0.96, 0.98, 0.95])
            translate([ant_x0 + 0.4, ant_base_y, ant_base_z])
                cube([lte_antenna_len, lte_antenna_w, 1.2]);
    }
}

// =============================================================================
// Render Dispatch
// =============================================================================
if (part == "base") {
    base_shell();
} else if (part == "lid") {
    flat_lid();
} else if (part == "antenna_cover") {
    antenna_cover();
} else if (part == "assembled") {
    color([0.22, 0.25, 0.30]) base_shell();
    color([0.32, 0.36, 0.42, 0.72])
        translate([0, outer_w, outer_h])
            rotate([180, 0, 0])
                flat_lid();
    if (enable_antenna_wing && wing_pocket_l >= 10.0) {
        color([0.45, 0.50, 0.58, 0.90])
            translate([0, outer_w, outer_h])
                rotate([180, 0, 0])
                    translate([outer_len + 0.3, ant_lid_y0 + 0.25, lid_t + lte_slot_h + 0.1])
                        antenna_cover();
    }
    if (show_components) ghost_components();
} else if (part == "section_xz") {
    difference() {
        union() {
            color([0.22, 0.25, 0.30]) base_shell();
            color([0.32, 0.36, 0.42])
                translate([0, outer_w, outer_h])
                    rotate([180, 0, 0])
                        flat_lid();
        }
        translate([-10, -10, -5])
            cube([outer_len + wing_ext + 30, pcb_y0 + 18.0 + 10, outer_h + 20]);
    }
    if (show_components) ghost_components();
} else if (part == "section_yz") {
    difference() {
        union() {
            color([0.22, 0.25, 0.30]) base_shell();
            color([0.32, 0.36, 0.42])
                translate([0, outer_w, outer_h])
                    rotate([180, 0, 0])
                        flat_lid();
        }
        translate([-10, -10, -5])
            cube([48.0 + 10, outer_w + 20, outer_h + 20]);
    }
    if (show_components) ghost_components();
} else {
    // Printable layout: base + face-down lid + clip-in antenna wing cover (all 100% flat on bed!)
    base_shell();
    translate([0, outer_w + 14.0, 0])
        flat_lid();
    if (enable_antenna_wing && wing_pocket_l >= 10.0) {
        translate([outer_len + 8.0, 12.0, 0])
            antenna_cover();
    }
}

echo(str("Variant: height_mode=", height_mode,
         ", bay2_mode=", bay2_mode,
         ", t91_board_size=", t91_board_size,
         ", buck=", buck_option,
         ", front_fastener=", use_front_screws ? "2x M2.5 screws" : "2x 45-deg hooks",
         ", wing=", wing_ext > 0));
echo(str("Outer box: ", outer_len, " x ", outer_w, " x ", outer_h,
         " mm (total lid len w/ wing: ", outer_len + wing_ext, " mm)"));
echo(str("Recommended fasteners: 2x M3 x ", is_ultra ? 12 : (is_slim ? 12 : 16),
         " mm (Bay 2) + 2x M3 nuts",
         use_front_screws ? str(" + 2x M2.5 x ", is_ultra ? 10 : 12, " mm (front T-Call holes)") : " + 2x built-in book hooks"));
