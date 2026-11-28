// =============================================================================
//  Thin desk power bank, DESIGN v4 (smaller layout: XIAO + cell only)
//  HARD LIMITS: 73.2 x 100 mm footprint (outer, including walls), 12.0 mm thick at most.
//  Cell: one small LiPo pouch (603450 class) with built-in protection circuit and a JST-PH 2.0 plug.
//  Antenna: 2.4 GHz with U.FL / IPEX cable (small ceramic type, or flat stick-on type if it fits).
//  Electronics: XIAO ESP32-S3 Sense ONLY. The cell plugs (JST-PH) into a pigtail soldered to the XIAO's BAT pads; the XIAO's own USB-C port charges it
//  (onboard SGM40567 linear charger, about 110 mA). No charger board, no fuel gauge, no button, no NTC. USB-C opening on the -X short end face.
//
//  Plain OpenSCAD, no libraries (tested with OpenSCAD 2021.01). Outer coordinates throughout:
//  X = length, Y = width, Z = thickness (Z = 0 is the back plug, Z = T the front face).
//
//  ===== WHICH PARAMETERS TO CHANGE WHEN YOU HAVE REAL SHOPEE PARTS =====
//   section "PARTS YOU SWAP":  CELL      cell_t  cell_w  cell_l  cell_lead_len
//                              ANTENNA   ant_type  ant_l  ant_w  ant_t  ant_cable_len
//                              (UNUSED, kept for reference: ant_place "tab_x"/"tab_y", ant_rot, ant_tab_pos, tab_budget. The outer shape must stay a clean rectangle.)
//                              PLAN B:   to grow the whole body instead, raise max_L / max_W (README, "Plan B"). part = "wifi_test" / "wifi_test_plug" = the Wi-Fi test piece.
//                              SWITCH    (unused, removed in v3) sw_l  sw_w  sw_h  sw_handle  sw_handle_h  sw_travel  sw_pin_l
//   Then run:  openscad -o out.echo powerbank70.scad   (asserts say which dimension does not fit)
//   The layout re-computes itself from these numbers. Nothing else needs to be moved by hand.
//  READ BEFORE TRUSTING A PASS: wire lanes are reserved boxes and the antenna cable is a straight-line check, not simulated cables;
//  the camera ribbon is not simulated; the USB-C port is on the -X short end face, opposite the camera (see README).
//  =======================================================================
// =============================================================================

/* [What to render] */
// assembled | exploded | section | layout | body | plug | usb_cover_A | usb_cover_B | usb_cover_C | coupon | wifi_test | wifi_test_plug | wifi_test_view | debug
part = "assembled";
// "sharp" = version 1 (square edges), "rounded" = version 2
style = "rounded";
// "removable" = crush-rib friction plug (default here), "permanent" = epoxy-bonded
plug_mode = "removable";
// DESIGN v3: "end" = the camera and the button are on the +X short end face (lens axis horizontal when the box lies flat); "front" = old layout, large front face
cam_face = "end";
// the slide switch is removed in v3 (its code is kept; true brings it back in the old front-face layout)
has_switch = false;
// NO vents or slots (sealed shell): the model has no vent code any more.
// draw the reserved wire lanes / plug zones / finger columns / antenna keep-out in assembled views
show_lanes = false;
// fail (assert) when the outer size exceeds the hard limits below
enforce_limits = true;
// true = the limits are checked at the WORST-CASE PRINTED size (nominal + JLC tolerance, +-0.2 mm below 100 mm). false = nominal size only
limits_at_worst_case = true;
// debug: -1 = union of all pair intersections; n = only pair n (see debug_pairs)
debug_pair = -1;
explode = 14;
$fn = 40;
eps = 0.01;

// ---------------- HARD LIMITS (yours) ----------------
max_L = 100;  max_W = 73.2;  max_T = 12.0;   // width limit 73.2 by your decision (v3 had raised it to 74.4 only for the rod antenna, which v4 leaves out by default)

// =============================================================================
//  PARTS YOU SWAP. Every number here is a LISTING value: mark it "verified" only after you measure the real part.
//  Defaults are representative standard sizes, NOT a Shopee listing (none was readable).
// =============================================================================
// ---- CELL: LiPo pouch with built-in protection circuit and JST-PH 2.0 plug (code = TT WW LL in 0.1 mm / mm / mm) ----
cell_code = "603450";    // label only
cell_t = 6.0;            // thickness [mm]. If the listing gives a maximum or a tolerance, enter the MAX
cell_w = 34.0;           // width [mm] (listing max)
cell_l = 50.0;           // length [mm] (listing max). Several 503450 / 603450 listings say 52-53 mm
cell_tol_pct = 0.05;     // pouch size tolerance (+-5 %). The swelling rule is checked at thickness x (1 + this)
cell_lead_len = 100;     // wire length from the pouch to the JST-PH plug, from the listing [mm] (UNVERIFIED default)
// ---- ANTENNA: 2.4 GHz, U.FL / IPEX cable ----
ant_type = "stick";       // "ceramic" (small PCB / chip type) or "stick" (flat adhesive FPC). Only the label and the holder use it
ant_l = 50;              // length [mm]. DEFAULT v3: flexible adhesive FPC 50 x 14 x 0.3. FALLBACK: -D ant_place=\"inside\" -D ant_type=\"ceramic\" -D ant_l=13 -D ant_w=5 -D ant_t=1.0
ant_w = 14;              // width [mm]
ant_t = 0.3;             // thickness [mm]  (flat FPC types are about 0.1-0.3)
ant_cable_len = 50;      // U.FL cable length from the listing [mm] (must be >= the straight line from the XIAO's U.FL socket)
// ---- ANTENNA PLACEMENT. "wall_fpc" (DEFAULT v3) = flat FPC strip on the INNER surface of the +Y wall, bent once onto the front wall. "inside" = fallback (ceramic in the board layer). The tab options are UNUSED (the outer shape must stay a clean rectangle). ----
ant_place = "wall_fpc";  // "wall_fpc" | "inside" = in the main body | "tab_x" = in a separate tab on the +X (100 mm) end | "tab_y" = tab on the +Y (70 mm) side
ant_rot = 0;             // 0 = long side along X, 90 = long side along Y
ant_tab_pos = -1;        // where the antenna sits along the tab edge (Y of its low edge for tab_x, X for tab_y). -1 = automatic best (smallest tab)
tab_budget = 10;         // most the tab may add beyond max_L / max_W [mm] (checked at the worst-case printed size)
// ---- FPC strip on the +Y wall (ant_place = "wall_fpc") ----
fpc_r  = 3.0;            // bend radius (gentle) of the single bend between the wall and the front wall
fpc_a  = 6.5;            // width of the strip on the wall (from the end of the bend down)
fpc_x0 = -1;             // strip starts here along X. -1 = automatic: the strip ends 1.5 mm before the +X end wall (the body length follows the cell, not the antenna)
// ---- SECOND ANTENNA: a rod, 4.75 mm diameter x 30 mm, resting on the lid (only ONE can be wired to the XIAO's single U.FL socket). OFF in v4: with the 50 mm FPC strip it does not fit in 100 x 73.2 (see README) ----
ant2_on = false;
ant2_d = 4.75;  ant2_l = 30;
ant2_x0 = 4.0;            // rod runs x 4..34 (clear of the rounded corner)
// ---- SLIDE SWITCH (default = SS-12D00-G3 from the Sofng drawing; replace with the Shopee switch) ----
sw_l = 8.8;  sw_w = 3.9;  sw_h = 3.5;     // body: length (along the slide), width, height above the seat
sw_handle = 1.5;                           // handle width
sw_handle_h = 3.0;                         // handle height above the body
sw_travel = 2.0;                           // handle travel
sw_pin_l = 3.5;                            // pin length below the body

// =============================================================================
//  PRINTER (JLC3DP 9000HE) AND FITS: unchanged from the first model (see README section 4)
// =============================================================================
tol_small = 0.20;   // ± on any dimension < 100 mm
tol_pct   = 0.003;  // ± 0.3 % on dimensions > 100 mm
tol_hole  = 0.30;   // ± on holes
drift     = 0.20;   // drift over 3-7 days after printing (reported in worst cases, not added to fits)
min_wall  = 0.80;   // JLC recommended minimum wall
function tol(L) = L < 100 ? tol_small : tol_pct * L;

wall   = 1.00;      // every outer wall. Worst case 1.00 - 0.20 = 0.80 = min_wall
plug_t = 1.00;      // bottom plug thickness, same reasoning

// =============================================================================
//  FITS (per side). Derived from the ±0.2 / ±0.3 tolerances, see README "Fits"
// =============================================================================
fit_slide_bought = 0.10; // printed pocket around a bought part. Pocket can print 0.2 small -> line contact at worst
fit_glue_bought  = 0.15; // same + 0.05 mm epoxy film
fit_pp_slide     = 0.20; // printed part in printed recess: (0.2 + 0.2) / 2
fit_pp_glue      = 0.25; // same + 0.05 mm epoxy film
fit_pp_hole      = 0.25; // printed pin in printed round hole: (0.3 + 0.2) / 2
fit_pin_pcb      = 0.15; // printed pin (±0.2 on Ø) in a drilled PCB hole (±0.08)
clr_z            = 0.20; // free space above the tallest part of a stack (worst case: just touching)
pad_float        = 0.20; // hold-down pads on the plug stop this far short of the part (worst case: touching)
glue_film        = 0.05;

// =============================================================================
//  CELL, remaining parameters
// =============================================================================
cell_margin_l = 1.0;     // >= 1.0 extra on length
cell_margin_w = 1.0;     // >= 1.0 extra on width
cell_swell    = 0.8;     // >= 0.8 free above the cell at +5 % thickness (your rule)
cell_corner_r = 0.5;     // pouch corner radius, ASSUMED
cell_head_zone = 5.0;    // lead end: protection board, lead bends. ASSUMED (measure your cell)
cell_rail_h   = 1.5;     // rails under the cell: air gap
cell_rail_w   = 3.0;
cell_rail_dy  = max(8, cell_w - 10);     // rail spacing

// =============================================================================
//  XIAO ESP32-S3 Sense + expansion board. Measured from the Seeed STEP file
//  (reference/XIAO_ESP32S3_Sense.step, see tools/ and README).
//  Local frame (u,v,w): u along the board from the USB-C end edge of the XIAO PCB,
//  v across, w up from the BACK of the XIAO PCB. Mapping from STEP coordinates:
//      u = 12.282 - x_step ,  v = z_step + 15.001 ,  w = y_step + 0.250
//  The enclosure FLIPS the stack (rotate 180 about X) so the camera-FPC latch faces the back opening:
//      X = Xx0 + u ,  Y = Yx0 + xiao_pcb_w - v ,  Z = Zxb - w   (proper rotation, det +1)
// =============================================================================
xiao_pcb_l    = 21.14;   // Seeed dimension DXF 21.135 (STEP 20.955, wiki 21). Larger value used
xiao_pcb_w    = 17.78;   // STEP 17.780, DXF 17.780, wiki 17.8
xiao_pcb_t    = 1.25;    // STEP
xiao_usb_over = 1.527;   // USB-C shell sticks out past the PCB end (STEP 13.809 - 12.282)
xiao_exp_over = 0.60;    // expansion board past the far PCB end (STEP 0.30, DXFs 0.58). Larger used
xiao_stack_h  = 8.03;    // back of XIAO PCB -> top of microSD socket (STEP 7.780 + 0.250)
sd_card_fitted = false;  // you answered: no card. With card the STEP stack is 8.50
ribbon_t = 0.15;         // camera FPC crossing over the socket (Seeed spec 0.12 ± 0.03)
xiao_ribbon_v = 8.92;    // centre of the camera FPC connector across the board (STEP)

xiao_wall_gap = 1.4;     // gap between the XIAO back (hot face, BAT-pad joints) and the front wall. 1.4 keeps T = 11.78, so T + 0.2 print tolerance <= 12.0 (was 1.6 -> T = 11.98, which could print at 12.18)

// --- REAL JST-PH sizes (JST PH catalogue, ePH.pdf; see README section 2) ---
ph_hsg_w   = 5.8;   // PHR-2 housing width across the contacts (B = 5.8)
ph_hsg_t   = 4.5;   // PHR-2 housing thickness
ph_hsg_len = 6.35;  // PHR-2 housing length along the mating axis
ph_hdr_len = 6.0;   // S2B-PH-SM4-TB side-entry header body depth (+2.6 solder tab behind it)
ph_hdr_w   = 7.9;   // header width, 2 circuits
ph_hdr_h   = 5.5;   // header height above the PCB
ph_out     = 2.0;   // housing protrusion when mated: JST gives 8.0 mm mated height on a 6.0 mm header
ph_wire_od = 1.2;   // SPH-002T-P0.5S takes AWG 24-30, O.D. 0.8-1.5 mm: 1.2 assumed (26 AWG)
ph_bend_r  = 4 * ph_wire_od;   // minimum wire bend radius, ASSUMED 4 x O.D.
ph_straight = 2.0;  // straight wire run out of the housing before any bend (strain relief)
jst_plug_zone = ph_hsg_len + ph_straight;   // legacy name (layout_studies.scad)
// ---- XIAO ESP32-S3 battery connection: the XIAO has NO battery connector, only two BAT pads on the back (negative pad nearest the USB-C port, Seeed wiki).
// A two-wire pigtail is soldered to them and ends in a JST-PH header (pins) that the cell's PHR-2 plug mates with.
// ASSUMED (measure on your board): the pads lie within the board outline, so the pigtail leaves sideways through the 1.4 mm gap behind the XIAO.
bat_wire_d = 0.8;        // pigtail wire Ø incl. insulation (AWG 28-30; PH housings take AWG 24-30). 1.2 mm wire does NOT fit the 1.4 mm gap
usb_tip_x  = 2.0;        // XIAO USB-C shell tip, measured from the outer -X face (the cable overmold sits in a 1.5 mm well in the wall, the plug nose reaches the shell)
usb_plug_nose = 6.65;    // USB Type-C plug metal shell length (spec value; see README)
usb_engage_min = 5.0;    // minimum plug-in depth into the receptacle that the layout must give

// =============================================================================
//  CAMERA HEAD. Defaults = Seeed OV5640 AF spec (MJY5OAF-F3M-V1):
//  8.5 x 8.5 ±0.2, total height 5.5 ±0.2, FPC 6 wide, 70.5 long.
//  YOUR AFTERMARKET WIDE-ANGLE AF MODULE IS UNMEASURED. MEASURE AND SET THESE.
// =============================================================================
cam_w = 8.5;  cam_d = 8.5;  cam_tol = 0.2;
cam_block_h  = 5.0;      // back of head (incl. foam/stiffener) -> flat top of the VCM block
cam_barrel_d = 6.7;      // lens barrel Ø above the block (Seeed: Ø6.7 opening in top foam)
cam_barrel_h = 0.5;      // barrel height above the block (5.5 total - 5.0)
cam_aperture_d = 3.0;    // clear front glass of the lens, ASSUMED
cam_fov = 68;            // diagonal FOV: your lens, 68 deg (the end face takes up to 73.6 deg with the 7 mm disc). A 120 deg lens does NOT fit the end face (see README)
cam_ribbon_w = 6.0;
cam_plate_t  = 0.8;      // printed stop plate between the VCM top and the window disc
cam_cradle_depth = 3.0;  // side walls that locate the head
cam_cradle_wall  = 0.8;

// Clear window disc (buy: acrylic or glass, Ø12 x 1.0)
win_d = 7.0;   win_t = 1.0;  win_tol = 0.1;   // v3: 7 mm window disc (a 12 mm disc and its 14 mm ring do not fit a 9.78 mm cavity on the end face)
win_lip = 0.8;           // front-wall rim the disc is glued against (retaining lip)
win_recess_extra = 0.3;  // recess depth = disc + this (absorbs ±0.2 print and ±0.1 disc)
win_ring_wall = 0.8;

// =============================================================================
//  SWITCH (unused), remaining parameters
// =============================================================================
sw_tol = 0.2;            // body tolerance ASSUMED
sw_tip_proud = 0.5;      // handle tip above the front surface
sw_scoop_d   = 0.8;      // fingernail scoop around the slot
sw_cradle_wall = 0.8;

// =============================================================================
//  ANTENNA RULES
// =============================================================================
ant_keep = 5.0;          // RULE: antenna >= 5 mm from any other metal
ant_cell_clear = 10.0;   // RULE: antenna >= 10 mm from the cell foil
ant_wall_gap = 3.0;      // Seeed staff: leave 3-5 mm between the antenna and the plastic
ant_rim  = 1.5;          // adhesive rim of the carrier frame (the radiating area is over an open window)
carrier_t = 0.8;         // carrier frame thickness
finger_clr = 3.0;        // RULE: finger room each side of every mated plug, open to the back

// =============================================================================
//  WIRES, LANES AND LAYOUT CLEARANCES
// =============================================================================
wire_pwr_d = 1.2;  wire_sig_d = 0.8;  lane_spare = 1.0;
laneA_w = 0.5 + wire_sig_d + lane_spare + 0.4;   // XIAO castellation side
ribbon_bay = 6.0;
ribbon_run = 9.0;        // XIAO block -> camera block: room for the 45-degree jog of the 6 mm ribbon
lane_g  = 2.0;           // clearance / wire lane between blocks
therm_g = 4.0;           // air gap from the cell to the hot board (XIAO)
lane_t  = 3.5;           // wire lane between the cell and the band above it
strain_post_d = 2.0;     // strain-relief tie posts
strain_post_z = 3.0;     // posts end this far above the plug

// =============================================================================
//  USB-C PORT WELL AND COVER
// =============================================================================
usbc_shell_w = 13.352 - 4.412;   // XIAO USB-C shell 8.94 (Seeed STEP)
usbc_shell_h = 4.46 - 0.26;      // 4.20 (STEP envelope incl. the shell flange)
usb_well_w = 12.4;   // USB-C plug overmold envelope. ASSUMED 12.35 x 6.5 (not confirmed): MEASURE YOUR CABLE
usb_well_h = 6.6;
usb_well_d = 1.5;    // depth of the flush-cover well
usb_inner_wall = 1.0;
usb_open_w = usbc_shell_w + 2*tol_hole;   // opening around the receptacle shell
usb_open_h = usbc_shell_h + 2*tol_hole;
usbc_shell_r = 1.25;                      // shell corner radius (assumed)
usb_open_r = usbc_shell_r + tol_hole;
cover_core_fit = fit_pp_slide;            // cover body clearance per side
cover_rib_interf = [0.05, 0.10, 0.15];    // A, B, C: nominal crush-rib interference per side
cover_rib_r = 0.30;
pry_w = 2.0;         // fingernail scoop next to the well

// =============================================================================
//  STYLE
// =============================================================================
corner_r = 4.0;      // version 2 plan-corner radius (outer)
edge_r_front = 1.0;  // version 2 front-face edge radius
edge_r_back  = 0.5;  // version 2 back-face edge radius (keeps a 0.5 rim around the plug)
ledge_h = 0.6;  ledge_d = 1.0;  ledge_len = 4.0;
vent_w = 1.2;  vent_h = 5.0;  vent_pitch = 3.0;
plug_rib_interf = 0.08;  plug_rib_r = 0.35;  plug_rib_pitch = 25;

coupon_fits = [0.10, 0.15, 0.20, 0.25];

// =============================================================================
//  DERIVED: Z (thickness) budget. HARD LIMIT: T <= max_T
// =============================================================================
xiao_h = xiao_stack_h;                                   // no microSD card (your answer)
Ri   = style == "rounded" ? max(0, corner_r - wall) : 0;
corner_keep = Ri * (1 - 1/sqrt(2));
cell_t_hi = cell_t * (1 + cell_tol_pct);                 // thickness at +5 %
H_xiao = xiao_wall_gap + xiao_h + ribbon_t + clr_z;
H_cell = cell_rail_h + cell_t_hi + cell_swell + tol_small;
H_conn = 0.3 + max(ph_hdr_h, ph_hsg_t + 1.0) + clr_z;      // cell plug + PH header lying on the plug
H_cam  = cam_face == "end" ? cam_w + cam_tol + 2*fit_slide_bought : (0.8 + pad_float) + cam_block_h + cam_plate_t + win_recess_extra + win_t;
H_sw   = has_switch ? 0.3 + sw_pin_l + sw_h + sw_handle_h - sw_tip_proud - wall : 0;
usb_boss_t = usb_well_d + usb_inner_wall;
Hi = max(H_xiao, H_cell, H_conn, H_cam, H_sw);
T  = plug_t + Hi + wall;
Zi0 = plug_t;
Zw  = T - wall;
Zxb = Zw - xiao_wall_gap;       // XIAO flipped: back of the XIAO PCB faces the front wall
Zxs = Zxb - xiao_h;
Zc  = Zi0 + cell_rail_h;
Zab = (Zi0 + Zw)/2 - ant_t/2;   // antenna bottom: centred between the plug and the front wall

// camera chain (front wall -> disc -> stop plate -> head)
Zplate_top = Zw - win_t - win_recess_extra;
Zplate_bot = Zplate_top - cam_plate_t;
Zlens      = Zplate_bot + cam_barrel_h;
Zcam0      = Zplate_bot - cam_block_h;
cam_gap_disc = (Zw - win_t) - Zlens;
// switch chain
Zsw_top = T + sw_tip_proud - sw_handle_h;
Zsw_bot = Zsw_top - sw_h;
sw_boss_t = T - Zsw_top;

// derived part sizes
sw_cradle  = [sw_l + sw_tol + 2*fit_slide_bought + 2*sw_cradle_wall,
              sw_w + sw_tol + 2*fit_slide_bought + 2*sw_cradle_wall];
win_pocket_d = win_d + win_tol + 2*fit_glue_bought;
cam_ring_od  = win_pocket_d + 2*win_ring_wall;
cam_pocket   = cam_w + cam_tol + 2*fit_slide_bought;
cam_cradle_o = cam_pocket + 2*cam_cradle_wall;
cam_blk      = cam_ring_od + 0.6;
fov_t = tan(cam_fov/2);
lens_r_in  = win_pocket_d/2 - fit_glue_bought - win_tol/2 - win_lip;
lens_r_req_in  = cam_aperture_d/2 + (cam_gap_disc + win_t) * fov_t;
lens_r_out = lens_r_in + wall * fov_t;
fov_max = 2 * atan((lens_r_in - cam_aperture_d/2) / (cam_gap_disc + win_t));

// =============================================================================
//  DERIVED: plan layout (outer coordinates). Everything follows from the sizes above.
//    left column  : power block P = bq25185 (USB-C on the Y = 0 wall) + 14 mm JST-PH gap + MAX17048
//    bottom band  : cell (lead end towards P), 4 mm from P
//    band above   : XIAO, camera (ribbon straight to it), button, antenna, switch
// =============================================================================
xpost = 1.3;
function s_bend(d, r) = d >= 2*r ? 2*r : 2*sqrt(r*d - d*d/4);

//    v4 plan (X = length, Y = width):
//      -X end : USB-C opening (cable well in the wall), the XIAO's USB-C shell right behind it
//      bottom band, left : cell JST-PH plug column (mating axis along Y, finger columns each side), then the cell
//      band above the cell: XIAO (USB-C end at the -X wall), camera ribbon straight to the camera on the +X end face
//      +Y wall : FPC antenna strip (5 mm above the XIAO's edge)
x_p0 = wall + corner_keep;

// ---- cell block (bottom band)
cell_pocket_l = cell_l + cell_margin_l + tol_small;
cell_pocket_w = cell_w + cell_margin_w + tol_small;
cc_w  = ph_hdr_w + 2*finger_clr;                  // connector column: header width + a finger column each side
x_cb  = x_p0;
cc_cx = x_cb + cc_w/2;                            // centre line of the column
x_cell = x_cb + cc_w + 0.4 + cell_head_zone;
x_cbr = x_cell + cell_pocket_l;
y_cell0 = wall;
y_th = y_cell0 + cell_pocket_w;
x_cellb = x_cell + cell_margin_l/2 + tol_small/2;
y_cellb = y_cell0 + (cell_pocket_w - cell_w)/2;
cell_cy = y_cellb + cell_w/2;
// cell plug + pigtail header (mating axis along Y): the housing sits below the header; swept from mated to fully withdrawn
cz_len = ph_hdr_len + ph_hsg_len;                 // 12.35 swept
y_zb = cell_cy + ph_bend_r + ph_straight;         // the cell leads come out of the pouch, bend up (radius) and enter the housing rear straight
y_zt = y_zb + cz_len;                             // header rear; the XIAO pigtail leaves upwards

// ---- XIAO block (band above the cell)
XB_w = 0.2 + xpost + 0.1 + xiao_usb_over + xiao_pcb_l + xiao_exp_over + 0.1 + xpost + 0.2;
XB_h = laneA_w + xiao_pcb_w + 3.0;
x_x = usb_tip_x - (0.2 + xpost + 0.1);            // the USB-C shell tip (Xx0 - xiao_usb_over) sits usb_tip_x from the -X face
x_xr = x_x + XB_w;
y_tb = y_th + therm_g;
Xx0 = x_x + 0.2 + xpost + 0.1 + xiao_usb_over;
Yx0 = y_tb + laneA_w;
xiao_far = Xx0 + xiao_pcb_l + xiao_exp_over;
function xy_v(v) = Yx0 + xiao_pcb_w - v;
rib_y = xy_v(xiao_ribbon_v);
rib_half = cam_ribbon_w/2 + 0.2;                  // ribbon lane half-width
usb_y = xy_v(8.882);                              // USB-C shell centre across (STEP: v 4.412..13.352)
usb_z = Zxb - 2.36;                               // ... and in height (STEP: w 0.26..4.46, flipped stack)

// ---- camera (straight run from the XIAO connector to the +X end face), antenna
y_cam_b = y_th + lane_t;
cam_x = x_xr + ribbon_run + cam_blk/2;
cam_y = y_cam_b + cam_blk/2;
cam_end = cam_face == "end";
wall_on = ant_place == "wall_fpc";
// end-face frame: the camera module is written in the front-face frame (axis = +Z, wall at Zw..T). This maps that frame onto the
// +X end wall: X = z + (L - T), Y = y + gy, Z = x + Zax. Local -x (the ribbon side) points to the lid.
Zax = (Zi0 + Zw)/2;
cam_gy  = rib_y;                                  // the camera sits level with the XIAO's camera connector: the ribbon runs straight
cam_jog = cam_end ? abs(cam_gy - rib_y) : abs(cam_y - rib_y);
tab_on = ant_place == "tab_x" || ant_place == "tab_y";
a_ax = wall_on ? ant_l : (ant_rot == 0 ? ant_l : ant_w);              // antenna box size along X / Y after rotation
fpc_b = ant_w - fpc_a - PI*fpc_r/2;               // width of the strip lying flat on the front wall
fpc_plan_d = fpc_r + fpc_b;                       // how far the strip reaches from the +Y wall in plan
a_ay = wall_on ? fpc_plan_d : (ant_rot == 0 ? ant_w : ant_l);
v_ax = (tab_on || wall_on) ? 0 : a_ax;            // what the MAIN body has to hold (nothing, when the antenna is in a tab or on the wall)
v_ay = (tab_on || wall_on) ? 0 : a_ay;
x_a_in = x_xr + ant_keep;                         // inside the body: 5 mm from the XIAO block
y_a_in = max(cam_end ? 0 : y_cam_b + cam_blk + ant_keep, rib_y + rib_half + ant_keep, cam_end ? cam_gy + rib_half + ant_keep : 0);   // 5 mm above the camera block AND the ribbon
sw_x = x_a_in + v_ax + ant_keep + sw_cradle[0]/2;                      // slide switch: unused in v3/v4
sw_y = y_a_in + sw_cradle[1]/2;

right_extent = max(x_cbr + 0.5, x_a_in + v_ax + ant_wall_gap, cam_end ? 0 : cam_x + cam_blk/2 + 0.5, has_switch ? sw_x + sw_cradle[0]/2 + 0.5 : 0);
top_extent   = max(y_tb + XB_h, y_a_in + v_ay + ant_wall_gap, has_switch ? sw_y + sw_cradle[1]/2 + 0.5 : 0,
                   cam_end ? cam_gy + max(cam_cradle_o, cam_ring_od)/2 + 0.5 : 0);
L  = right_extent + wall;
ant2_y0 = Yx0 + xiao_pcb_w + ant_keep + 0.05;                    // rod: 5 mm above the XIAO board edge
W  = max(top_extent + wall, ant2_on ? ant2_y0 + ant2_d + 0.25 + wall : 0, wall_on ? Yx0 + xiao_pcb_w + ant_keep + fpc_plan_d + wall : 0);   // the strip must stay 5 mm above the XIAO board edge: the body width follows the XIAO
Li = L - 2*wall;
Wi = W - 2*wall;
y0 = wall;
y_hi = y0 + Wi;

// ---- antenna placement: inside the body, or in a tab on the +X / +Y end.
// Metal the antenna must stay clear of (XY boxes: x0, y0, x1, y1, clearance, name). The check is the same box-against-box test as the
// antenna_keepout / antenna_cellzone pairs below, so the automatic position is verified again by CGAL.
ant_metals = concat(
    [[x_cellb, y_cellb, x_cellb + cell_l, y_cellb + cell_w, ant_cell_clear, "cell foil"]],
    [for (z = conn_zone_list()) [z[0][0], z[0][1], z[1][0], z[1][1], ant_keep, "cell JST-PH plug"]],
    [[Xx0 - xiao_usb_over, Yx0, xiao_far, Yx0 + xiao_pcb_w, ant_keep, "XIAO"]],
    cam_end ? [[L - T + Zcam0, cam_gy - cam_w/2, L - wall, cam_gy + cam_w/2, ant_keep, "camera"]]
            : [[cam_x - cam_blk/2, cam_y - cam_blk/2, cam_x + cam_blk/2, cam_y + cam_blk/2, ant_keep, "camera"]],
    has_switch ? [[sw_x - sw_l/2, sw_y - sw_w/2, sw_x + sw_l/2, sw_y + sw_w/2, ant_keep, "slide switch"]] : [],
    [for (b = lane_boxes()) [b[0], b[1], b[3], b[4], ant_keep, "wire lane"]]);
function cands(lo, hi) = hi >= lo ? [for (p = [lo : 0.5 : hi]) p] : [];
function hit_x(m, ya) = ya - m[4] < m[3] - eps && ya + a_ay + m[4] > m[1] + eps;     // keep-out box overlaps the metal in Y
function hit_y(m, xa) = xa - m[4] < m[2] - eps && xa + a_ax + m[4] > m[0] + eps;     // ... in X
function need_x(ya) = max(concat([wall + ant_wall_gap], [for (m = ant_metals) if (hit_x(m, ya)) m[2] + m[4]]));   // smallest x_a at this Y
function need_y(xa) = max(concat([wall + ant_wall_gap], [for (m = ant_metals) if (hit_y(m, xa)) m[3] + m[4]]));   // smallest y_a at this X
function who_x(ya) = let(v = [for (m = ant_metals) hit_x(m, ya) ? m[2] + m[4] : -1e9])
                     max(v) < wall + ant_wall_gap ? "plastic wall" : ant_metals[search(max(v), v)[0]][5];
function who_y(xa) = let(v = [for (m = ant_metals) hit_y(m, xa) ? m[3] + m[4] : -1e9])
                     max(v) < wall + ant_wall_gap ? "plastic wall" : ant_metals[search(max(v), v)[0]][5];
tab_yc = cands(wall + ant_wall_gap, W - wall - ant_wall_gap - a_ay);       // positions along the +X end
tab_xc = cands(wall + ant_wall_gap, L - wall - ant_wall_gap - a_ax);       // positions along the +Y side
tab_nx = [for (y = tab_yc) need_x(y)];
tab_ny = [for (x = tab_xc) need_y(x)];
tab_ya = ant_tab_pos >= 0 ? ant_tab_pos : (len(tab_yc) > 0 ? tab_yc[search(min(tab_nx), tab_nx)[0]] : 0);
tab_xa = ant_tab_pos >= 0 ? ant_tab_pos : (len(tab_xc) > 0 ? tab_xc[search(min(tab_ny), tab_ny)[0]] : 0);
x_a = wall_on ? (fpc_x0 >= 0 ? fpc_x0 : L - wall - 1.5 - ant_l) : !tab_on ? x_a_in : ant_place == "tab_x" ? need_x(tab_ya) : tab_xa;
y_a = wall_on ? W - wall - fpc_plan_d : !tab_on ? y_a_in : ant_place == "tab_x" ? tab_ya : need_y(tab_xa);
tab_xe = x_a + a_ax + ant_wall_gap + wall;        // outer end of a +X tab
tab_ye = y_a + a_ay + ant_wall_gap + wall;        // outer end of a +Y tab
tab_x_on = ant_place == "tab_x" && tab_xe > L + eps;
tab_y_on = ant_place == "tab_y" && tab_ye > W + eps;
Lt = tab_x_on ? tab_xe : L;                       // total outer size including the tab
Wt = tab_y_on ? tab_ye : W;
// tab rectangles: outer (overlapping the body end so the union is one solid) and cavity
tab_o = tab_x_on ? [L - 3*corner_r, y_a - ant_wall_gap - wall, tab_xe, y_a + a_ay + ant_wall_gap + wall]
      : tab_y_on ? [x_a - ant_wall_gap - wall, W - 3*corner_r, x_a + a_ax + ant_wall_gap + wall, tab_ye] : [0, 0, 0, 0];
tab_c = tab_x_on ? [L - wall - 1, y_a - ant_wall_gap, tab_xe - wall, y_a + a_ay + ant_wall_gap]
      : tab_y_on ? [x_a - ant_wall_gap, W - wall - 1, x_a + a_ax + ant_wall_gap, tab_ye - wall] : [0, 0, 0, 0];

// plug fit (per side), long dimension rule
plug_fx = tol(Lt - 2*wall) + (plug_mode == "permanent" ? glue_film : 0);
plug_fy = tol(Wt - 2*wall) + (plug_mode == "permanent" ? glue_film : 0);

// cell-lead route length (pouch -> bend -> housing) and pigtail length (header rear -> XIAO BAT pads, about)
cell_lead_need = (x_cell - cc_cx) + (y_zb - cell_cy) + ph_hsg_len + 2*ph_straight + 10;
pig_need = (Yx0 - y_zt) + 2*ph_straight + 20;
cell_dist_ant = sqrt(pow(max(0, x_cellb - (x_a + a_ax), x_a - (x_cellb + cell_l)), 2)
                   + pow(max(0, y_cellb - (y_a + a_ay), y_a - (y_cellb + cell_w)), 2));

// =============================================================================
//  ASSERTS (computed from the parameters; each message names the dimension that fails)
// =============================================================================
function lim_tol(x) = limits_at_worst_case ? tol(x) : 0;   // printing tolerance added before comparing with the hard limits
// XIAO U.FL socket centre (STEP: u 17.734-20.734, v 2.613-5.713, w 1.25-2.5) and the straight line from it to the antenna box.
// This is a LOWER bound on the cable length: the real route goes around the XIAO / camera ribbon and is longer. Slack is not modelled.
ufl_pt = [Xx0 + 19.234, xy_v(4.163), Zxb - 1.875];
ant_cable_min = norm([max(x_a - ufl_pt[0], 0, ufl_pt[0] - (x_a + a_ax)),
                      max(y_a - ufl_pt[1], 0, ufl_pt[1] - (y_a + a_ay)),
                      max(Zab - ufl_pt[2], 0, ufl_pt[2] - (Zab + ant_t))]);
assert(wall_on || ant_cable_len >= ant_cable_min, str("ANTENNA CABLE: the straight line from the XIAO U.FL socket to the antenna is ", ant_cable_min, " mm, the listing cable is only ", ant_cable_len, " mm"));
assert(wall - tol_small >= min_wall, "outer wall below the 0.8 mm minimum after tolerance");
assert(plug_t - tol_small >= min_wall, "plug below the 0.8 mm minimum after tolerance");
assert(!enforce_limits || T + lim_tol(T) <= max_T + 1e-6, str("THICKNESS: T = ", T, " (worst case printed ", T + lim_tol(T), ") > ", max_T, ". Thickest item: see the Thickness drivers line"));
assert(!enforce_limits || L + lim_tol(L) <= max_L + 1e-6, str("LENGTH: outer L = ", L, " (worst case printed ", L + lim_tol(L), ") > ", max_L, ". Something in the layout is too long: cell block ", x_cbr, ", antenna row ", x_a_in + v_ax + ant_wall_gap, ", camera/button ", cam_x + cam_blk/2, ", switch ", sw_x + sw_cradle[0]/2));
assert(!enforce_limits || W + lim_tol(W) <= max_W + 1e-6, str("WIDTH: outer W = ", W, " (worst case printed ", W + lim_tol(W), ") > ", max_W));
assert(!enforce_limits || Lt + lim_tol(Lt) <= max_L + tab_budget + 1e-6, str("TAB LENGTH: total L = ", Lt, " (worst case printed ", Lt + lim_tol(Lt), ") > ", max_L, " + tab_budget ", tab_budget));
assert(!enforce_limits || Wt + lim_tol(Wt) <= max_W + tab_budget + 1e-6, str("TAB WIDTH: total W = ", Wt, " (worst case printed ", Wt + lim_tol(Wt), ") > ", max_W, " + tab_budget ", tab_budget));
assert(!tab_on || (ant_place == "tab_x" ? len(tab_yc) > 0 : len(tab_xc) > 0), "TAB: the antenna is longer than the edge it should sit on");
assert(!tab_on || ant_tab_pos < 0 || (ant_place == "tab_x" ? (ant_tab_pos >= wall + ant_wall_gap - eps && ant_tab_pos <= W - wall - ant_wall_gap - a_ay + eps)
                                                         : (ant_tab_pos >= wall + ant_wall_gap - eps && ant_tab_pos <= L - wall - ant_wall_gap - a_ax + eps)), "TAB: ant_tab_pos is outside the body edge");
assert(!tab_on || ant_tab_pos < 0 || (ant_place == "tab_x" ? ant_tab_pos >= 0 : true), "TAB: bad ant_tab_pos");
assert(Zw - (Zc + cell_t_hi) - tol_small >= cell_swell - eps, "SWELL RULE: less than 0.8 mm above the cell at +5 % thickness");
assert(H_cell <= Hi + eps, "cell too thick for the thickness budget");
assert(cell_dist_ant >= ant_cell_clear - eps, str("ANTENNA RULE: antenna is only ", cell_dist_ant, " mm from the cell foil (need ", ant_cell_clear, ")"));
assert(wall_on || Zab - Zi0 >= ant_wall_gap - eps, "antenna closer than ant_wall_gap to the plug");
assert(wall_on || Zw - (Zab + ant_t) >= ant_wall_gap - eps, "antenna closer than ant_wall_gap to the front wall (antenna too thick)");
assert(cam_jog <= 8.0 + eps, str("RIBBON: camera sideways jog ", cam_jog, " > 8 mm"));
assert(cam_jog <= 2.0 + eps || ribbon_run >= 9.0 - eps, "RIBBON: a jog needs ribbon_run >= 9 mm");
assert(lens_r_in >= lens_r_req_in, str("lens opening clips the FOV: need r ", lens_r_req_in, " have ", lens_r_in, ". Max FOV here = ", fov_max));
assert(cam_gap_disc - tol_small >= 0.2, "camera barrel can come within 0.2 mm of the window");
assert(cam_plate_t >= cam_barrel_h + 0.3 - eps, "barrel would reach the disc");
assert(sw_boss_t >= wall, "switch handle too short for this wall: lower sw_tip_proud");
assert(sw_boss_t - sw_scoop_d - tol_small >= min_wall - eps, "wall under the switch scoop too thin");
assert(Zsw_bot - sw_pin_l - Zi0 >= 0.3 - eps, "switch pins hit the plug: trim pins / lower sw_pin_l");
// ---- v3 checks: FPC strip on the wall, camera and button on the short end face
fpc_feed = [x_a, y_a + fpc_plan_d/2, Zw - ant_t];                    // feed end of the strip (the end nearest the XIAO)
fpc_route = abs(fpc_feed[0] - ufl_pt[0]) + abs(fpc_feed[1] - ufl_pt[1]) + abs(fpc_feed[2] - ufl_pt[2]);   // Manhattan route from the XIAO U.FL socket
assert(!wall_on || ant_cable_len >= fpc_route, str("FPC CABLE: the route from the XIAO U.FL socket to the strip's feed is about ", fpc_route, " mm, the cable is only ", ant_cable_len));
assert(!wall_on || fpc_b >= 0, "FPC: the strip is too narrow for this bend radius and wall width (fpc_b < 0)");
assert(!wall_on || fpc_a + fpc_r <= Zw - Zi0 + eps, "FPC: strip + bend taller than the wall");
assert(!wall_on || x_a + ant_l <= L - wall - 1, "FPC: the strip runs past the end wall");
assert(!cam_end || cam_ring_od <= Zw - Zi0 + eps, str("CAMERA ON THE END FACE: the window ring (", cam_ring_od, " mm) does not fit the ", Zw - Zi0, " mm cavity height: use a smaller window disc"));
assert(!cam_end || cam_pocket + 0.4 <= Zw - Zi0 + eps, str("CAMERA ON THE END FACE: the head pocket (", cam_pocket, " mm) leaves less than 0.2 mm each side in the cavity"));
assert(!cam_end || 2*lens_r_out + 0.8 <= T - edge_r_front - edge_r_back, str("CAMERA ON THE END FACE: the lens opening (", 2*lens_r_out, " mm) does not fit the flat part of the end face (", T - edge_r_front - edge_r_back, " mm)"));
assert(!cam_end || L - T + Zcam0 >= x_xr + ribbon_run - eps, "CAMERA ON THE END FACE: not enough room behind the XIAO for the ribbon run");
assert(usb_z - usb_well_h/2 - Zi0 >= 0.8, "web under the USB well < 0.8");
assert(y_zt + ph_straight <= Yx0 + eps, str("PIGTAIL: the PH header rear (", y_zt, ") + straight run leaves no room below the XIAO edge (", Yx0, ")"));
assert(H_conn <= Hi + eps, "cell plug + header too tall for the thickness budget");
assert(bat_wire_d + 0.4 + 0.2 <= xiao_wall_gap + eps, str("BAT PIGTAIL: wire ", bat_wire_d, " + 0.4 solder + 0.2 clearance does not fit the ", xiao_wall_gap, " mm gap behind the XIAO"));
usb_engage = usb_well_d + usb_plug_nose - usb_tip_x;
assert(usb_engage >= usb_engage_min - eps, str("USB-C: plug engagement ", usb_engage, " mm < ", usb_engage_min, ". Move the XIAO towards the -X face (usb_tip_x) or deepen usb_well_d"));
assert(usb_tip_x >= wall + 0.4 - eps && usb_tip_x < usb_boss_t, "USB-C: shell tip must sit inside the opening in the boss (between the wall and the boss thickness)");
assert(Xx0 - usb_boss_t >= 0.8 - eps, "USB-C: boss too close to the XIAO board edge");
assert(laneA_w >= bat_wire_d*2 + lane_spare - eps, "wire lane too narrow for the BAT pigtail");

// =============================================================================
//  REPORT
// =============================================================================
echo(str("OUTER SIZE (", style, ", cell ", cell_code, " ", cell_t, "x", cell_w, "x", cell_l, ", antenna ", ant_type, " ", ant_l, "x", ant_w,
         "): L x W x T = ", L, " x ", W, " x ", T, " mm   (limits ", max_L, " x ", max_W, " x ", max_T, ")"));
echo(str("WORST-CASE PRINTED SIZE (nominal + tolerance): ", L + tol(L), " x ", W + tol(W), " x ", T + tol(T), " mm   limits are checked ", limits_at_worst_case ? "at this size" : "at the nominal size"));
echo(str("Thickness drivers: XIAO ", H_xiao, " cell ", H_cell, " cell plug ", H_conn, " camera ", H_cam, " switch ", H_sw, " -> interior ", Hi));
echo(str("Swell room above the cell at +5 %: ", Zw - (Zc + cell_t_hi), " mm (rule 0.8 + 0.2 print tolerance); XIAO back to front wall ", xiao_wall_gap, " mm"));
echo(str("Layout X: cell plug column ", x_cb, "..", x_cb + cc_w, "  cell ", x_cell, "..", x_cbr, "  XIAO ", x_x, "..", x_xr, "  camera (end face) from ", L - T + Zcam0,
         "  antenna ", x_a, "..", x_a + a_ax));
echo(str("Layout Y: cell ", y_cell0, "..", y_th, "  cell plug zone ", y_zb, "..", y_zt, "  XIAO ", y_tb, "..", y_tb + XB_h, "  antenna ", y_a, "..", y_a + a_ay));
echo(str("ANTENNA PLACEMENT: ", ant_place, ", rotation ", ant_rot, ", box x ", x_a, "..", x_a + a_ax, " y ", y_a, "..", y_a + a_ay,
         tab_on ? str(", binding metal: ", ant_place == "tab_x" ? who_x(y_a) : who_y(x_a)) : ""));
echo(str("TOTAL OUTER SIZE incl. tab: ", Lt, " x ", Wt, " x ", T, " mm   main body ", L, " x ", W, "   extra over ", max_L, " x ", max_W, ": length ", max(0, Lt - max_L), ", width ", max(0, Wt - max_W),
         "   tab ", tab_x_on ? "on the +X end" : tab_y_on ? "on the +Y side" : "not needed (antenna fits inside the main footprint)"));
echo(str("Antenna cable: straight line from the XIAO U.FL socket to the antenna box = ", ant_cable_min, " mm (lower bound, the real route is longer); listing cable ", ant_cable_len, " mm"));
echo(str("Antenna: ", cell_dist_ant, " mm from the cell foil (rule 10); ", ant_keep, " mm keep-out from other metal; ", Zab - Zi0, " mm to the plug, ", Zw - Zab - ant_t, " mm to the front wall"));
echo(str("Cell leads needed about ", cell_lead_need, " mm (listing ", cell_lead_len, " mm: ", cell_lead_len >= cell_lead_need ? str("OK, surplus ", cell_lead_len - cell_lead_need, " mm must be folded or shortened") : "TOO SHORT, add a JST-PH pigtail", "); XIAO BAT pigtail about ", pig_need, " mm (AWG 28-30)"));
echo(str("v4: USB-C opening on the -X short end face, centre Y ", usb_y, " Z ", usb_z, ", plug engagement ", usb_engage, " mm; camera on the +X short end face (Y ", cam_gy, "); window disc ", win_d, " mm, lens opening ", 2*lens_r_in, " -> ", 2*lens_r_out, " mm, FOV ", cam_fov, " (max here ", fov_max, "); no vents or slots"));
if (wall_on) echo(str("FPC strip on the +Y wall: x ", x_a, "..", x_a + ant_l, ", ", fpc_a, " mm on the wall + R", fpc_r, " bend + ", fpc_b, " mm on the front wall; cable route about ", fpc_route, " of ", ant_cable_len, " mm"));
echo(str("Ribbon: camera jog ", cam_jog, " mm over a run of ", ribbon_run, " mm (not simulated)"));
echo(str("Plug fit per side: X ", plug_fx, "  Y ", plug_fy));

// =============================================================================
//  2D / 3D HELPERS (copied from powerbank.scad)
// =============================================================================
function tol(L) = L < 100 ? tol_small : tol_pct * L;
module rrect(s, r) {                     // rounded rectangle, corner at origin
    if (r <= eps) square(s);
    else translate([r, r]) offset(r = r) square([s[0] - 2*r, s[1] - 2*r]);
}
module rbox(s, r) linear_extrude(s[2]) rrect([s[0], s[1]], r);
module cbox(c, s) translate([c[0] - s[0]/2, c[1] - s[1]/2, c[2]]) cube(s);
module rrect_c(w, h, r) translate([-w/2, -h/2]) rrect([w, h], r);
module stadium(w, h) {                   // centred 2D stadium, long axis along X
    hull() { translate([-(w - h)/2, 0]) circle(d = h); translate([(w - h)/2, 0]) circle(d = h); }
}
module bx(p0, p1) translate(p0) cube([p1[0] - p0[0], p1[1] - p0[1], p1[2] - p0[2]]);
module corner_profile(R, H, ef, eb) {    // (r, z) profile of one rounded corner column
    hull() {
        square([eps, H]);
        if (eb > eps) translate([R - eb, eb]) circle(r = eb); else translate([R - eps, 0]) square([eps, eps]);
        if (ef > eps) translate([R - ef, H - ef]) circle(r = ef); else translate([R - eps, H - eps]) square([eps, eps]);
    }
}

// =============================================================================
//  END-FACE FRAME (v3): the camera and button modules are written in the front-face frame; this maps them onto the +X end wall
// =============================================================================
module end_frame(gy) multmatrix([[0, 0, 1, L - T], [0, 1, 0, gy], [1, 0, 0, Zax], [0, 0, 0, 1]]) children();
module cam_frame() { if (cam_end) end_frame(cam_gy) children(); else children(); }
cam_lx = cam_end ? 0 : cam_x;   cam_ly = cam_end ? 0 : cam_y;       // local origin = the lens axis

// =============================================================================
//  FPC STRIP ON THE +Y WALL: wall part, one bend of radius fpc_r, flat part on the front wall. Antenna and the plastic fillet share the same arc points.
// =============================================================================
fpc_n = 24;
fpc_y1 = W - wall;                                                   // inner face of the +Y wall
function fpc_arc(rad, k) = [fpc_y1 - fpc_r + rad*cos(90*k/fpc_n), Zw - fpc_r + rad*sin(90*k/fpc_n)];   // (Y, Z); k = 0 on the wall, k = fpc_n on the front wall
module fpc_dummy() translate([x_a, 0, 0]) rotate([90, 0, 90]) linear_extrude(ant_l) polygon(concat(
    [[fpc_y1 - ant_t, Zw - fpc_r - fpc_a], [fpc_y1, Zw - fpc_r - fpc_a]],
    [for (k = [0 : fpc_n]) fpc_arc(fpc_r, k)],
    [[fpc_y1 - fpc_r - fpc_b, Zw], [fpc_y1 - fpc_r - fpc_b, Zw - ant_t]],
    [for (k = [fpc_n : -1 : 0]) fpc_arc(fpc_r - ant_t, k)]));
module fpc_fillet() translate([x_a, 0, 0]) rotate([90, 0, 90]) linear_extrude(ant_l) polygon(concat(
    [[fpc_y1, Zw]], [for (k = [fpc_n : -1 : 0]) fpc_arc(fpc_r, k)]));

// =============================================================================
//  SECOND ANTENNA (rod) on the lid, with two grooved saddles on the plug
// =============================================================================
module ant2_dummy() if (ant2_on) translate([ant2_x0, ant2_y0 + ant2_d/2, Zi0 + 0.05 + ant2_d/2]) rotate([0, 90, 0]) cylinder(d = ant2_d, h = ant2_l);   // 0.05 mm above the lid (never tangent)
module ant2_keepout() if (ant2_on) bx([ant2_x0 - ant_keep, ant2_y0 - ant_keep, Zi0], [ant2_x0 + ant2_l + ant_keep, ant2_y0 + ant2_d + ant_keep, Zw]);
module ant2_cellzone() if (ant2_on) bx([ant2_x0 - ant_cell_clear, ant2_y0 - ant_cell_clear, Zi0], [ant2_x0 + ant2_l + ant_cell_clear, ant2_y0 + ant2_d + ant_cell_clear, Zw]);
module ant2_saddles() if (ant2_on) for (xx = [ant2_x0 + 5, ant2_x0 + ant2_l - 8]) difference() {
    translate([xx, ant2_y0 - 1.6, Zi0 - eps]) cube([3, 1.6 + ant2_d/2, 0.7*ant2_d]);   // near-side half saddle; the +Y wall holds the far side
    translate([xx - 1, ant2_y0 + ant2_d/2, Zi0 + ant2_d/2]) rotate([0, 90, 0]) cylinder(d = ant2_d + 0.3, h = 5);
}

// =============================================================================
//  OUTER SHELL AND CAVITY
// =============================================================================
module rect_solid(x0, y0, x1, y1) {
    if (style == "rounded")
        hull() for (x = [x0 + corner_r, x1 - corner_r], y = [y0 + corner_r, y1 - corner_r])
            translate([x, y, 0]) rotate_extrude($fn = max($fn, 48)) corner_profile(corner_r, T, edge_r_front, edge_r_back);
    else translate([x0, y0, 0]) cube([x1 - x0, y1 - y0, T]);
}
module outer_solid() {
    rect_solid(0, 0, L, W);
    if (tab_x_on || tab_y_on) rect_solid(tab_o[0], tab_o[1], tab_o[2], tab_o[3]);
}
module tab_shape(x0, y0, x1, y1, r) {      // rounded at the free end only; the end next to the body is square
    translate([x0, y0]) rrect([x1 - x0, y1 - y0], r);
    if (tab_x_on) translate([x0, y0]) square([min(2*r, x1 - x0), y1 - y0]);
    if (tab_y_on) translate([x0, y0]) square([x1 - x0, min(2*r, y1 - y0)]);
}
module cavity_2d() {
    translate([wall, wall]) rrect([Li, Wi], Ri);
    if (tab_x_on || tab_y_on) tab_shape(tab_c[0], tab_c[1], tab_c[2], tab_c[3], Ri);
}
module cavity_solid(z0 = -1, z1 = Zw) translate([0, 0, z0]) linear_extrude(z1 - z0) cavity_2d();

// =============================================================================
//  USB-C END (-X short end face): cable well in the wall, boss behind it, opening for the XIAO's receptacle shell
//  The wall normal is +X here, the opening runs along Y, so these modules work directly in outer coordinates.
// =============================================================================
module usb_boss() bx([wall - eps, usb_y - usb_well_w/2 - 0.8, Zi0],
                     [usb_boss_t, usb_y + usb_well_w/2 + 0.8 + pry_w, usb_z + usb_well_h/2 + 0.8]);
module usb_cuts() {
    translate([-1, usb_y, usb_z]) rotate([0, 90, 0]) rotate(90) linear_extrude(1 + usb_well_d) stadium(usb_well_w, usb_well_h);
    translate([usb_well_d - eps, usb_y, usb_z]) rotate([0, 90, 0]) rotate(90)
        linear_extrude(usb_inner_wall + 1) rrect_c(usb_open_w, usb_open_h, usb_open_r);
    translate([-1, usb_y + usb_well_w/2 - 0.6, usb_z - 1.2]) cube([1 + 0.8, pry_w + 0.6, 2.4]);   // fingernail scoop
}
// two tie posts flank the cell leads below the plug column (strain relief)
module anchors_cell() for (s = [-1, 1])
    translate([cc_cx + s*3.6, y_zb - 1.5, Zi0 + strain_post_z]) cylinder(d = strain_post_d, h = Zw - (Zi0 + strain_post_z) + eps);

// =============================================================================
//  OTHER BODY FEATURES (global frame)
// =============================================================================
module xiao_posts() {
    zb = Zxb - xiao_pcb_t - 0.3;
    for (vv = [[4.412 - fit_slide_bought - 1.6, 4.412 - fit_slide_bought],
               [13.352 + fit_slide_bought, 13.352 + fit_slide_bought + 1.6]])
        bx([Xx0 - 0.1 - xpost, xy_v(vv[1]), zb], [Xx0 - 0.1, xy_v(vv[0]), Zw + eps]);
    for (vv = [[2.0, 3.6], [14.18, 15.78]])
        bx([xiao_far + 0.1, xy_v(vv[1]), zb], [xiao_far + 0.1 + xpost, xy_v(vv[0]), Zw + eps]);
}
module camera_bezel() cam_frame() {
    cw = cam_end ? min(cam_cradle_o, Zw - Zi0) : cam_cradle_o;       // on the end face the cradle is as tall as the cavity, no more
    translate([cam_lx, cam_ly, 0]) {
        // ring that locates the disc (disc glued to the front-wall lip)
        translate([0, 0, Zplate_bot]) cylinder(d = cam_ring_od, h = Zw - Zplate_bot + eps);
        // cradle around the head
        translate([-cw/2, -cam_cradle_o/2, Zplate_bot - cam_cradle_depth])
            cube([cw, cam_cradle_o, cam_cradle_depth + eps]);
    }
}
module switch_boss() if (has_switch) {
    cbox([sw_x, sw_y, Zsw_top], [sw_cradle[0], sw_cradle[1], Zw - Zsw_top + eps]);
    cbox([sw_x, sw_y, Zsw_bot + 1.0], [sw_cradle[0], sw_cradle[1], Zsw_top - Zsw_bot - 1.0 + eps]);
}
module cell_stops() {
    for (yy = [y_cellb + 1.75, y_cellb + cell_w - 1.75])
        translate([x_cell - 1.25, yy, Zc + 1.5]) cylinder(d = 2.5, h = Zw - Zc - 1.5 + eps);
}

// antenna holder: a plastic frame at mid-height hangs from the front wall on two posts. The antenna's adhesive back sticks to
// the rim, so its radiating area is over an open window and it is >= ant_wall_gap from the walls (Seeed staff advice).
module ant_holder(xa = x_a, ya = y_a, ax = a_ax, ay = a_ay) {
    px = ant_wall_gap - 0.5; py = 1.0;                                   // plate overhang beyond the antenna: ends / sides
    win = [max(0, ax - 2*ant_rim), max(0, ay - 2*ant_rim)];
    translate([0, 0, Zab - carrier_t]) linear_extrude(carrier_t) difference() {
        translate([xa - px, ya - py]) square([ax + 2*px, ay + 2*py]);
        if (win[0] > 0 && win[1] > 0) translate([xa + ant_rim, ya + ant_rim]) square(win);
    }
    for (xx = [xa - px + 1.0, xa + ax + px - 1.0])
        translate([xx, ya + ay/2, Zab - carrier_t]) cylinder(d = strain_post_d, h = Zw - (Zab - carrier_t) + eps);
}
module ledges() {
    for (x = [x_cell + 10, x_cell + cell_pocket_l/2, x_cbr - 8])
        bx([x - ledge_len/2, wall - eps, Zi0], [x + ledge_len/2, wall + ledge_d, Zi0 + ledge_h]);
    for (y = [12, 32, 52])
        bx([wall - eps, y - ledge_len/2, Zi0], [wall + ledge_d, y + ledge_len/2, Zi0 + ledge_h]);
    for (y = [y_cell0 + 8, y_th - 8]) if (!(tab_x_on && y + ledge_len/2 > tab_c[1] - 1 && y - ledge_len/2 < tab_c[3] + 1))   // none where the tab opens the wall
        bx([L - wall - ledge_d, y - ledge_len/2, Zi0], [L - wall + eps, y + ledge_len/2, Zi0 + ledge_h]);
    for (x = [x_x + 6, x_xr - 6]) if (!wall_on) if (!(tab_y_on && x + ledge_len/2 > tab_c[0] - 1 && x - ledge_len/2 < tab_c[2] + 1))
        bx([x - ledge_len/2, W - wall - ledge_d, Zi0], [x + ledge_len/2, W - wall + eps, Zi0 + ledge_h]);
}
module internal_features() {
    usb_boss();
    xiao_posts();
    camera_bezel();
    switch_boss();
    cell_stops();
    anchors_cell();
    if (!wall_on) ant_holder();
    if (wall_on) fpc_fillet();
    ledges();
}

// =============================================================================
//  CUTS
// =============================================================================
module lens_cuts() cam_frame() translate([cam_lx, cam_ly, 0]) {
    translate([0, 0, Zw - eps]) cylinder(r1 = lens_r_in, r2 = lens_r_out, h = wall + 2*eps);
    translate([0, 0, Zplate_top]) cylinder(d = win_pocket_d, h = Zw - Zplate_top + eps);
    translate([0, 0, Zplate_bot - eps]) cylinder(d = cam_barrel_d + cam_tol + 2*fit_slide_bought, h = cam_plate_t + 2*eps);
    translate([-cam_pocket/2, -cam_pocket/2, Zplate_bot - cam_cradle_depth - 1]) cube([cam_pocket, cam_pocket, cam_cradle_depth + 1 + eps]);
    // ribbon port on the -X side, towards the XIAO
    translate([-cam_pocket/2 - cam_cradle_wall - 1 + eps, -(cam_ribbon_w + lane_spare)/2, Zplate_bot - cam_cradle_depth - 1])
        cube([cam_cradle_wall + 1, cam_ribbon_w + lane_spare, cam_cradle_depth + 1]);
}
module switch_cuts() if (has_switch) {
    slot = [sw_travel + sw_handle + 2*tol_hole, sw_handle + 2*tol_hole];
    translate([sw_x - slot[0]/2, sw_y - slot[1]/2, Zsw_top - eps]) cube([slot[0], slot[1], T]);
    translate([sw_x, sw_y, T - sw_scoop_d]) linear_extrude(1)
        offset(r = 1.2) square([slot[0] + 2*2.0 - 2.4, slot[1] + 2*1.4 - 2.4], center = true);
    cbox([sw_x, sw_y, Zsw_bot - 1], [sw_l + sw_tol + 2*fit_slide_bought, sw_w + sw_tol + 2*fit_slide_bought, Zsw_top - Zsw_bot + 1]);
}
module body_cuts() { usb_cuts(); lens_cuts(); switch_cuts(); }

module body() {
    difference() {
        union() {
            difference() { outer_solid(); cavity_solid(); }
            intersection() { cavity_solid(Zi0, Zw + eps); internal_features(); }
        }
        body_cuts();
    }
}

// =============================================================================
//  BOTTOM PLUG
// =============================================================================
module plug_2d() {
    translate([wall + plug_fx, wall + plug_fy]) rrect([Li - 2*plug_fx, Wi - 2*plug_fy], max(0, Ri - min(plug_fx, plug_fy)));
    if (tab_x_on || tab_y_on)
        tab_shape(tab_x_on ? tab_c[0] : tab_c[0] + plug_fx, tab_x_on ? tab_c[1] + plug_fy : tab_c[1],     // starts where the cavity opens: it still overlaps the body plug by 1 - fit
                  tab_c[2] - plug_fx, tab_c[3] - plug_fy, max(0, Ri - max(plug_fx, plug_fy)));
}
module plug(ribs = true) {
    difference() {
        union() {
            linear_extrude(plug_t) plug_2d();
            plug_features();
            if (plug_mode == "removable" && ribs) plug_ribs();
        }
        if (plug_mode == "removable")      // pry notch at the far end (fingernail / flat screwdriver)
            translate([L - wall - plug_fx - 1.0, W/2 - 3, -eps]) cube([1.0 + eps, 6, 0.6]);
    }
}
module plug_ribs() {
    p = plug_fy + plug_rib_interf;                       // protrusion beyond the plug edge
    for (x = [wall + 12 : plug_rib_pitch : L - wall - 12]) {
        translate([x, wall + plug_fy - p + plug_rib_r, 0]) cylinder(r = plug_rib_r, h = plug_t);
        translate([x, W - wall - plug_fy + p - plug_rib_r, 0]) cylinder(r = plug_rib_r, h = plug_t);
    }
}
module plug_features() {
    // cell rails (rounded tops, no sharp edge against the pouch)
    for (dy = [-cell_rail_dy/2, cell_rail_dy/2])
        translate([x_cell + 2, cell_cy + dy - cell_rail_w/2, Zi0 - eps])
            hull() {
                cube([cell_pocket_l - 4, cell_rail_w, eps]);
                translate([0, 0.5, cell_rail_h - eps]) cube([cell_pocket_l - 4, cell_rail_w - 1.0, eps]);
            }
    // hold-down pads (stop pad_float short of the part)
    for (vv = [2.0, 15.78]) cbox([Xx0 + 13.65, xy_v(vv), Zi0 - eps], [2.2, 2.0, (Zxb - 5.43) - pad_float - Zi0 + eps]);
    if (!cam_end) cbox([cam_x + 1.5, cam_y, Zi0 - eps], [4, 4, Zcam0 - pad_float - Zi0 + eps]);       // camera backstop (away from the ribbon side); on the end face the cradle holds the head
    if (has_switch) for (s = [-1, 1]) cbox([sw_x + s*(sw_l/2 - 0.6), sw_y, Zi0 - eps], [1.0, 2.5, Zsw_bot - pad_float - Zi0 + eps]);
    ant2_saddles();
}

// =============================================================================
//  USB-C COVER (copied)
// =============================================================================
module usb_cover_core() {
    linear_extrude(usb_well_d) stadium(usb_well_w - 2*cover_core_fit, usb_well_h - 2*cover_core_fit);
}
module usb_cover(k) {
    i = cover_rib_interf[k];
    p = cover_core_fit + i;                       // rib protrusion beyond the core
    hc = (usb_well_h - 2*cover_core_fit)/2;
    difference() {
        union() {
            usb_cover_core();
            for (xx = [-3.5, 0, 3.5], s = [-1, 1])
                hull() {
                    translate([xx, s*(hc + p - cover_rib_r), 0]) cylinder(r = cover_rib_r, h = usb_well_d - 0.5, $fn = 16);
                    translate([xx, s*(hc - cover_rib_r), 0]) cylinder(r = cover_rib_r, h = usb_well_d, $fn = 16);
                }
        }
        // fit letter engraved on the inner face
        translate([-3, -1.2, usb_well_d - 0.3]) linear_extrude(1) text(chr(65 + k), size = 2.4);
    }
}
module usb_cover_placed() translate([0, usb_y, usb_z]) rotate([0, 90, 0]) rotate(90) usb_cover_core();
// =============================================================================
//  COMPONENT DUMMIES
// =============================================================================
module cell_dummy() translate([x_cellb, y_cellb, Zc]) rbox([cell_l, cell_w, cell_t], cell_corner_r);
module cell_swollen() translate([x_cellb, y_cellb, Zc]) rbox([cell_l, cell_w, cell_t_hi + cell_swell], cell_corner_r);   // +5 % and 0.8 swell
module xiao_local() {   // (u, v, w) boxes measured from the STEP file
    bx([0, 0, 0], [xiao_pcb_l, xiao_pcb_w, xiao_pcb_t]);                 // XIAO PCB
    bx([-xiao_usb_over, 4.412, 0.26], [6.373, 13.352, 4.46]);           // USB-C shell
    bx([6.71, 2.59, 0.55], [17.31, 15.19, 3.25]);                       // RF shield
    bx([0.028, 2.156, 1.25], [3.118, 3.756, 1.98]);                     // BOOT button
    bx([0.046, 14.014, 1.25], [3.136, 15.614, 1.98]);                   // RESET button
    bx([17.734, 2.613, 1.25], [20.734, 5.713, 2.5]);                    // U.FL
    bx([17.314, 6.738, 1.25], [20.694, 15.338, 4.18]);                  // board-to-board connectors
    bx([6.579, 0, 4.18], [xiao_pcb_l + xiao_exp_over, xiao_pcb_w, 5.43]); // expansion PCB (envelope)
    bx([6.674, 2.916, 5.38], [12.174, 14.316, xiao_stack_h]);           // microSD socket
    bx([15.125, 0.821, 5.42], [21.125, 17.021, 7.43]);                  // camera FPC connector
    if (sd_card_fitted) bx([-3.108, 2.484, 6.85], [11.952, 13.664, 8.50]);
}
module xiao_dummy() translate([Xx0, Yx0 + xiao_pcb_w, Zxb]) rotate([180, 0, 0]) xiao_local();
// cell plug (PHR-2 housing) mated with the PH header of the XIAO pigtail, mated position: header rear at y_zt, housing protrudes ph_out below it
module conn_dummy() {
    cbox([cc_cx, y_zt - ph_hdr_len/2, Zi0 + 0.3], [ph_hdr_w, ph_hdr_len, ph_hdr_h]);                              // header
    cbox([cc_cx, y_zt - ph_hdr_len - ph_out + ph_hsg_len/2, Zi0 + 0.3], [ph_hsg_w, ph_hsg_len, ph_hsg_t]);        // housing
}
module camera_dummy() cam_frame() translate([cam_lx, cam_ly, 0]) {
    cbox([0, 0, Zcam0], [cam_w, cam_d, cam_block_h]);
    translate([0, 0, Zcam0 + cam_block_h - eps]) cylinder(d = cam_barrel_d, h = cam_barrel_h + eps);
    stub = cam_end ? Zax - cam_w/2 - Zi0 - 0.2 : 3;   // on the end face the stub only reaches down to the lid
    translate([-cam_w/2 - stub + eps, -cam_ribbon_w/2, Zcam0]) cube([stub, cam_ribbon_w, ribbon_t]);   // ribbon stub, -X side (towards the lid on the end face)
}
module window_dummy() cam_frame() translate([cam_lx, cam_ly, Zw - win_t]) cylinder(d = win_d, h = win_t);
module switch_dummy() if (has_switch) {
    cbox([sw_x, sw_y, Zsw_bot], [sw_l, sw_w, sw_h]);
    cbox([sw_x, sw_y, Zsw_top - eps], [sw_travel + sw_handle, sw_handle, sw_handle_h + eps]);
    for (dx = [-2.5, 0, 2.5]) cbox([sw_x + dx, sw_y, Zsw_bot - sw_pin_l], [0.5, 0.3, sw_pin_l + eps]);
}
module antenna_dummy() { if (wall_on) fpc_dummy(); else translate([x_a, y_a, Zab]) cube([a_ax, a_ay, ant_t]); }

// RULE: no other metal within ant_keep of the antenna (full cavity height); the cell foil needs ant_cell_clear
module antenna_keepout() bx([x_a - ant_keep, y_a - ant_keep, Zi0], [x_a + a_ax + ant_keep, y_a + a_ay + ant_keep, Zw]);
module antenna_cellzone() bx([x_a - ant_cell_clear, y_a - ant_cell_clear, Zi0], [x_a + a_ax + ant_cell_clear, y_a + a_ay + ant_cell_clear, Zw]);
// the antenna tab's inside space beyond the body wall (empty when there is no tab): nothing else may be in it
module tab_cavity() {
    if (tab_x_on) bx([L - wall, tab_c[1], Zi0], [tab_c[2], tab_c[3], Zw]);
    if (tab_y_on) bx([tab_c[0], W - wall, Zi0], [tab_c[2], tab_c[3], Zw]);
}
// hot board: the cell must stay therm_g away (the XIAO and its onboard charger; the cell plug column sits left of the cell, 3 mm of air from it)
module hot_zones() {
    bx([Xx0 - xiao_usb_over - therm_g, Yx0 - therm_g, Zi0], [xiao_far + therm_g, Yx0 + xiao_pcb_w + therm_g, Zw]);
}

// ---- cell JST-PH plug zone (housing + header swept from mated to fully withdrawn), outer coordinates
function conn_zone_list() = [[[cc_cx - ph_hdr_w/2, y_zb, Zi0 + eps], [cc_cx + ph_hdr_w/2, y_zt, Zi0 + 0.3 + ph_hdr_h + 0.2]]];
module plug_zones() for (z = conn_zone_list()) bx(z[0], z[1]);
// finger columns: from the back opening up to the plug, finger_clr wider each side across the mating axis
module access_zones() {
    for (z = conn_zone_list())
        bx([z[0][0] - finger_clr, z[0][1], Zi0 + eps], [z[1][0] + finger_clr, z[1][1], z[1][2]]);
    bx([Xx0 + 15.125, xy_v(17.021), Zi0 + eps], [Xx0 + 21.125, xy_v(0.821), Zxb - 7.43 - eps]);   // XIAO camera-FPC latch faces the back
}

// reserved wire lanes: free of printed material AND of boards/parts; none may enter the antenna keep-out.
// They are reserved volumes along the routes below, NOT a simulation of flexible cables.
function lane_boxes() = let(zt = Zw - eps, zl = Zi0 + eps) [
    // cell leads: pouch -> left to the plug column -> bend up into the housing rear
    [cc_cx - 2.5, cell_cy - 2.5, zl, x_cell - eps, cell_cy + 2.5, zt],
    [cc_cx - 2.5, cell_cy + 2.5, zl, cc_cx + 2.5, y_zb - eps, zt],
    // XIAO BAT pigtail: header rear -> up to the lane at the XIAO's castellation edge, then along it to the BAT pads (the wires climb into the 1.4 mm gap behind the XIAO)
    [cc_cx - 2.5, y_zt + eps, zl, cc_cx + 2.5, Yx0 - eps, zt],
    [cc_cx - 2.5, y_tb + eps, zl, Xx0 + 8.0, Yx0 - eps, zt],
    // camera ribbon: under the flipped XIAO stack, then the run to the camera port
    [Xx0 + 15.1, rib_y - rib_half, zl, x_xr - eps, rib_y + rib_half, Zxs - eps],
    cam_end ? [x_xr, min(rib_y, cam_gy) - rib_half, zl, L - T + Zcam0 - eps, max(rib_y, cam_gy) + rib_half, zt]
            : [x_xr, min(rib_y, cam_y) - rib_half, zl, cam_x - cam_w/2 - 3.0 - eps, max(rib_y, cam_y) + rib_half, zt]
];
module lanes() for (b = lane_boxes()) bx([b[0], b[1], b[2]], [b[3], b[4], b[5]]);

// =============================================================================
//  WI-FI TEST PIECE: the part of the real body around the XIAO and the antenna slot, cut out as a small closed box.
//  Same walls, plug, XIAO posts and hold-down pads, same antenna frame and distances as the full build, no cell, boards, camera or switch.
//  Print it once and swap the antenna in the one bay (ceramic, then stick-on) with the same XIAO, to compare RSSI. Export it with the
//  antenna you want the bay sized for:  -D ant_l=15.4 -D ant_w=6.4 -D ant_t=0.15  (Molex-class), which also takes the 13 x 5 ceramic.
// =============================================================================
wt_x0 = x_x + 0.4;  wt_y0 = y_th;                      // = 0: the XIAO's USB-C tip sits at the same distance from the left wall as in the body                                   // lower left corner of the piece (outer)
wt_ax = wall_on ? 15.4 : a_ax;  wt_ay = wall_on ? 6.4 : a_ay;      // the test bay is sized for the Molex-class stick-on (also takes the 13 x 5 ceramic)
wt_x1 = x_a_in + wt_ax + ant_wall_gap + wall;  wt_y1 = y_a_in + wt_ay + ant_wall_gap + wall;   // always the in-body slot (independent of the unused tab)
wt_fx = tol(wt_x1 - wt_x0 - 2*wall) + (plug_mode == "permanent" ? glue_film : 0);
wt_fy = tol(wt_y1 - wt_y0 - 2*wall) + (plug_mode == "permanent" ? glue_film : 0);
module wifi_cavity_2d() translate([wt_x0 + wall, wt_y0 + wall]) rrect([wt_x1 - wt_x0 - 2*wall, wt_y1 - wt_y0 - 2*wall], Ri);
module wifi_test() difference() {
    union() {
        difference() { rect_solid(wt_x0, wt_y0, wt_x1, wt_y1); translate([0, 0, -1]) linear_extrude(Zw + 1) wifi_cavity_2d(); }
        intersection() { translate([0, 0, Zi0]) linear_extrude(Zw - Zi0 + eps) wifi_cavity_2d(); union() { xiao_posts(); ant_holder(x_a_in, y_a_in, wt_ax, wt_ay); } }
    }
    // opening in the left wall for the XIAO's USB-C cable (power and flashing during the test)
    translate([wt_x0 - 1, xy_v(8.882), Zxb - 2.36]) rotate([90, 0, 90]) linear_extrude(wall + 2) stadium(usb_well_w, usb_well_h);
}
module wifi_test_plug(ribs = true) difference() {
    union() {
        linear_extrude(plug_t) translate([wt_x0 + wall + wt_fx, wt_y0 + wall + wt_fy])
            rrect([wt_x1 - wt_x0 - 2*wall - 2*wt_fx, wt_y1 - wt_y0 - 2*wall - 2*wt_fy], max(0, Ri - min(wt_fx, wt_fy)));
        for (vv = [2.0, 15.78]) cbox([Xx0 + 13.65, xy_v(vv), Zi0 - eps], [2.2, 2.0, (Zxb - 5.43) - pad_float - Zi0 + eps]);   // XIAO hold-down pads
        if (plug_mode == "removable" && ribs) {
            p = wt_fy + plug_rib_interf;
            for (x = [wt_x0 + wall + 8 : plug_rib_pitch : wt_x1 - wall - 8]) {
                translate([x, wt_y0 + wall + wt_fy - p + plug_rib_r, 0]) cylinder(r = plug_rib_r, h = plug_t);
                translate([x, wt_y1 - wall - wt_fy + p - plug_rib_r, 0]) cylinder(r = plug_rib_r, h = plug_t);
            }
        }
    }
    if (plug_mode == "removable") translate([wt_x1 - wall - wt_fx - 1.0, (wt_y0 + wt_y1)/2 - 3, -eps]) cube([1.0 + eps, 6, 0.6]);   // pry notch
}
module wifi_test_assembled(ex = 0) {
    color("white", 0.35) translate([0, 0, ex * 2.5]) wifi_test();
    color("ivory") translate([0, 0, -ex * 1.5]) wifi_test_plug();
    translate([0, 0, ex * 0.6]) { color("darkgreen") xiao_dummy(); color("gold") antenna_dummy(); }
}

// =============================================================================
//  VIEWS, CHECK PAIRS
// =============================================================================
module components() {
    color("silver") cell_dummy();
    color("darkgreen") xiao_dummy();
    color("royalblue") conn_dummy();
    color("dimgray") camera_dummy();
    color("lightcyan", 0.6) window_dummy();
    color("black") switch_dummy();
    color("gold") antenna_dummy();
    color("orange") ant2_dummy();
}
module assembled(ex = 0) {
    color("white", 0.35) translate([0, 0, ex * 2.5]) body();
    color("ivory") translate([0, 0, -ex * 1.5]) plug();
    translate([0, 0, ex * 0.6]) components();
    color("ivory") translate([-ex, 0, 0]) usb_cover_placed();
    if (show_lanes) { color("red", 0.25) lanes(); color("orange", 0.25) plug_zones(); color("green", 0.2) access_zones(); color("cyan", 0.15) antenna_keepout(); }
}

debug_pairs = [
    ["body", "cell"], ["body", "cell_swollen"], ["body", "xiao"], ["body", "conn"], ["body", "camera"],
    ["body", "window"], ["body", "switch"],
    ["body", "antenna"], ["body", "plug"], ["body", "usb_cover"], ["body", "lanes"], ["body", "plug_zones"],
    ["plug", "cell"], ["plug", "xiao"], ["plug", "conn"], ["plug", "camera"],
    ["plug", "switch"], ["plug", "lanes"], ["plug", "plug_zones"], ["plug", "antenna"],
    ["cell", "xiao"], ["cell", "conn"], ["camera", "window"],
    ["xiao", "conn"], ["xiao", "camera"], ["xiao", "switch"], ["conn", "camera"], ["camera", "switch"],
    ["usb_cover", "xiao"],
    // antenna rules: 5 mm from metal (full height), 10 mm from the cell foil
    ["antenna_keepout", "cell_swollen"], ["antenna_keepout", "xiao"], ["antenna_keepout", "conn"],
    ["antenna_keepout", "camera"], ["antenna_keepout", "switch"],
    ["antenna_keepout", "lanes"], ["antenna_keepout", "plug_zones"], ["antenna_cellzone", "cell_swollen"],
    // thermal: the hot XIAO 4 mm from the cell
    ["hot_zones", "cell_swollen"],
    // unplug rule: finger columns clear
    ["access", "body"], ["access", "cell"], ["access", "xiao"], ["access", "conn"],
    ["access", "camera"], ["access", "switch"], ["access", "antenna"],
    // wire lanes against every component
    ["lanes", "cell"], ["lanes", "xiao"], ["lanes", "conn"], ["lanes", "camera"], ["lanes", "switch"],
    // plug zones against the components
    ["plug_zones", "xiao"], ["plug_zones", "camera"], ["plug_zones", "cell"],
    // antenna tab (empty module when the antenna is inside): its inside space must hold nothing else
    ["tab_cavity", "cell_swollen"], ["tab_cavity", "xiao"], ["tab_cavity", "conn"], ["tab_cavity", "camera"],
    ["tab_cavity", "switch"], ["tab_cavity", "lanes"], ["tab_cavity", "plug_zones"], ["tab_cavity", "access"],
    // second antenna (rod, empty when ant2_on = false): 5 mm from metal and from the FPC strip, 10 mm from the cell foil
    ["ant2_keepout", "xiao"], ["ant2_keepout", "conn"], ["ant2_keepout", "camera"],
    ["ant2_keepout", "lanes"], ["ant2_keepout", "plug_zones"], ["ant2_keepout", "antenna"], ["ant2_cellzone", "cell_swollen"],
    ["ant2", "body"], ["ant2", "plug"], ["ant2", "antenna"],
    // Wi-Fi test piece: shell and lid against the XIAO and the antenna, and against each other
    ["wifi_shell", "xiao"], ["wifi_shell", "wifi_antenna"], ["wifi_plug", "xiao"], ["wifi_plug", "wifi_antenna"], ["wifi_shell", "wifi_plug"]
];
module obj(n) {
    if (n == "body") body();
    else if (n == "plug") plug(ribs = false);
    else if (n == "cell") cell_dummy();
    else if (n == "cell_swollen") cell_swollen();
    else if (n == "xiao") xiao_dummy();
    else if (n == "conn") conn_dummy();
    else if (n == "camera") camera_dummy();
    else if (n == "window") window_dummy();
    else if (n == "switch") switch_dummy();
    else if (n == "antenna") antenna_dummy();
    else if (n == "usb_cover") usb_cover_placed();
    else if (n == "lanes") lanes();
    else if (n == "plug_zones") plug_zones();
    else if (n == "antenna_keepout") antenna_keepout();
    else if (n == "antenna_cellzone") antenna_cellzone();
    else if (n == "hot_zones") hot_zones();
    else if (n == "access") access_zones();
    else if (n == "tab_cavity") tab_cavity();
    else if (n == "ant2") ant2_dummy();
    else if (n == "ant2_keepout") ant2_keepout();
    else if (n == "ant2_cellzone") ant2_cellzone();
    else if (n == "wifi_shell") { if (!tab_on) wifi_test(); }                       // the test piece belongs to the in-body slot
    else if (n == "wifi_plug") { if (!tab_on) wifi_test_plug(ribs = false); }
    else if (n == "wifi_antenna") { if (!tab_on) translate([x_a_in, y_a_in, Zab]) cube([wt_ax, wt_ay, ant_t]); }
}
module debug_view() {
    if (debug_pair >= 0) {
        pr = debug_pairs[debug_pair];
        echo(str("DEBUG pair ", debug_pair, ": ", pr[0], " & ", pr[1]));
        intersection() { obj(pr[0]); obj(pr[1]); }
    } else
        for (pr = debug_pairs) intersection() { obj(pr[0]); obj(pr[1]); }
}
// =============================================================================
//  FIT COUPON (copied)
// =============================================================================
module fit_coupon() {
    pitch = 17;  rows = 3;  rowp = 12.5;
    pw = 4 * pitch + 14;  ph = rows * rowp + 8;  pt = 4.3;
    difference() {
        cube([pw, ph, pt]);
        for (i = [0 : 3]) {
            f = coupon_fits[i];
            cx = 14 + pitch/2 + i * pitch;
            translate([cx - 2.4, ph - 5.2, pt - 0.4]) linear_extrude(1) text(str(round(f * 100)), size = 3);   // column label (fit in 1/100 mm)
            translate([cx, 8, pt - 3]) cbox([0, 0, 0], [cam_w + cam_tol + 2*f, cam_d + cam_tol + 2*f, 4]);       // row 1: camera head pocket
            translate([cx, 8 + rowp, 0]) {                                                                          // row 2: window disc recess (+ smaller through hole)
                translate([0, 0, pt - win_t - win_recess_extra]) cylinder(d = win_d + win_tol + 2*f, h = 4);
                translate([0, 0, -1]) cylinder(d = win_d - 2*win_lip, h = pt + 2);
            }
            translate([cx, 8 + 2*rowp, pt - usb_well_d])                                                           // row 3: USB-C cover well
                linear_extrude(3) stadium(usb_well_w - 2*cover_core_fit + 2*f, usb_well_h - 2*cover_core_fit + 2*f);
        }
        for (r = [0 : rows - 1]) translate([1.5, 6.5 + r*rowp, pt - 0.4]) linear_extrude(1) text(["CAM", "WIN", "USB"][r], size = 2.2);
    }
    translate([pw + 9, 10, 0]) usb_cover_core();       // plain cover core to test the wells
}

if (part == "assembled") assembled(0);
else if (part == "exploded") assembled(explode);
else if (part == "section") intersection() { assembled(0); translate([-1, -1, -1]) cube([Lt + 2, (cam_end ? cam_gy : cam_y) + 1, T + 2]); }
else if (part == "layout") { components(); color("ivory") plug(); color("orange", 0.5) plug_zones(); color("green", 0.25) access_zones(); color("cyan", 0.25) antenna_keepout(); color("red", 0.25) lanes(); }
else if (part == "body") body();
else if (part == "plug") plug();
else if (part == "usb_cover_A") usb_cover(0);
else if (part == "usb_cover_B") usb_cover(1);
else if (part == "usb_cover_C") usb_cover(2);
else if (part == "coupon") fit_coupon();
else if (part == "wifi_test") wifi_test();
else if (part == "wifi_test_plug") wifi_test_plug();
else if (part == "wifi_test_view") wifi_test_assembled(0);
else if (part == "wifi_test_exploded") wifi_test_assembled(explode);
else if (part == "debug") debug_view();
