# JLC3DP order: thin power bank enclosure v3 (commit built from enclosure-v1)

Upload these STL files (units: millimetres, one file = one part). Process: **SLA resin, material 9000HE** (the material every fit in the README is based on; tolerance ±0.2 mm under 100 mm, minimum wall 0.8 mm).

| File | Part | Qty | Size (mm) |
|---|---|---|---|
| `1_body.stl` | Body (tray) | **1** | 95.73 x 74.17 x 11.78 |
| `2_plug_removable.stl` | Back plug, friction fit (no glue) | **1** | 93.33 x 72.33 x 4.32 |
| `3_button_cap.stl` | Button cap | **1** | 7.0 x 7.0 x 3.48 (prints head down as modelled) |
| `4_usb_cover_A.stl`, `_B`, `_C` | USB-C port cover, three fits | **1 each** | 12.0 x 6.7-6.9 x 1.5 |

Notes for the order form
- Do not send the fit coupon or the Wi-Fi test piece unless you want them (they are in `enclosure/stl/c70_v3_*`).
- No supports or finishing instructions are needed; leave the orientation to JLC. Do not ask for polishing or painting (it changes the fits).
- Post-process nothing. Keep parts at room temperature: 9000HE softens at 60 C.

You still have to buy/prepare (not printed)
- A clear window disc **7 mm diameter x 1.0 mm** for the camera (your 12 mm disc does not fit the end face). Camera lens 68 deg is OK (the end face allows up to 73.6 deg).
- A 6 x 6 mm tact switch (body 4.3 mm, total height about 5.5 mm with the plunger, assumed; the cap needs it at or under 6.0 mm).
- The 50 x 14 x 0.3 mm FPC antenna (max 52.2 x 14.5 mm) with its 5 cm IPEX gen-1 cable, and/or the 4.75 x 30 mm rod antenna. **Only one can be connected: the XIAO has a single U.FL socket.**

What to expect: body 95.73 x 74.17 x 11.78 mm (74.37 x 11.98 worst case printed). It is **0.97 mm wider than your 73.2 limit**, because the rod antenna must sit 5 mm above the MAX17048 board. Length 95.73 and thickness 11.78 are inside your limits. If you do not need the rod, tell me and the body goes back to 73.0 wide.
