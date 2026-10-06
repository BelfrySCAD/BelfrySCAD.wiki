# Render Performance

How BelfrySCAD's renderer compares with OpenSCAD's on five real models.

Every figure below was measured on the same machine in the same sitting: **Apple M1, 16 GB, macOS 26.5.2**, with BOSL2 at `c4067293`. Timings are hardware-specific -- treat the ratios as the result, not the absolute numbers.

Four of the five models include BOSL2, and both programs evaluate it, so its version is part of the measurement rather than a detail: a change there moves every column that includes it.

**It moved between the two runs of this page.** The first run, in August 2026, was taken against BOSL2 `92d697c2` (v2.0.750); this one is 36 commits later at `c4067293`. That is not a footnote for ntest4, whose `nurbs.scad` was edited five times in between -- the model itself changed, and the exported solid proves it: CGAL wrote 1,482,909 facets then and 1,485,080 now, from the same binary and the same script.

So where a BOSL2 model's number moved, the library is one of the candidates alongside the two renderers, and the columns cannot separate them. Dalek is the control: it includes no library at all, so its row moves only when BelfrySCAD or OpenSCAD does.

| | Version | Geometry backend |
|---|---|---|
| **OpenSCAD (development)** | 2026.02.01 | CGAL or Manifold, selected with `--backend` |
| **OpenSCAD (released)** | 2022.08.22 | CGAL only |
| **BelfrySCAD** | 1.25.2 | Manifold |

---

## The models

Each script is reproduced in full below, so any of these can be pasted into a file and re-run. Images are BelfrySCAD's own PNG export (`belfryscad -o model.png --viewall --autocenter`).

### CosBox.scad

A 6 x 6 bin organiser tray. Two `linear_extrude`s over BOSL2 `stroke()` paths -- the smallest model here, and the one where process startup still shows through.

![CosBox](images/CosBox.png)

<details open><summary><b>CosBox.scad</b> &mdash; 29 lines</summary>

```openscad
include <BOSL2/std.scad>


bin_size = [18,18];
bin_cnt = [6,6];
wall = 2;
base = 1;
height = 40;

corner_r = max(bin_size)/2;
size = v_mul(bin_size+[wall,wall], bin_cnt);
path = rect(size, rounding=corner_r);

linear_extrude(height=base, convexity=2) {
    polygon(path);
}
linear_extrude(height=height, convexity=max(bin_cnt)*4) {
    if (bin_cnt.x > 1)
        xcopies(bin_size.x+wall, n=bin_cnt.x-1)
            stroke([[0,-size.y/2],[0,size.y/2]], width=wall);
    if (bin_cnt.y > 1)
        ycopies(bin_size.y+wall, n=bin_cnt.y-1)
            stroke([[-size.x/2,0],[size.x/2,0]], width=wall);
    stroke(path, width=wall, closed=true);
}

echo(fov=$vpf);

// vim: expandtab tabstop=4 shiftwidth=4 softtabstop=4 nowrap
```

</details>

### MouseTrap.scad

A bucket mouse trap: tank, lid and pivoting trap door, built from BOSL2 primitives with a Customizer parameter block.

![MouseTrap](images/MouseTrap.png)

<details open><summary><b>MouseTrap.scad</b> &mdash; 136 lines</summary>

```openscad
include <BOSL2/std.scad>

// Part to create
part = "all";  // [all, tank, tank_lid, trap_door]

// Tank Diameter
tank_diam = 150; // [100:10:300]

// Tank Height
tank_height = 200; // [200:10:500]

// Walkway Width
plank_width = 30; // [25:5:50]

// Wall Thickness
wall = 3; // [2:0.5:10]

// Axle Diameter
axle_diam = 5; // [3:0.5:10]

// Mousehole Size
mouse_hole = 30; // [20:5:75]


module __Customizer_Limit__ () {}

$fa = 2;
$fs = 2;


module tank() {
    plank_steps = ceil(tank_height / 20);
    plank_rot = tank_height * 360 / (tank_diam * PI);

    diff()
    cyl(d=tank_diam, h=tank_height, anchor=BOT) {
        position(TOP)
            bottom_half(tank_diam*1.25)
                hull()
                    zcopies(axle_diam)
                        xcyl(l=tank_diam+2*wall, d=axle_diam+4*wall, chamfer=wall);
        tag("remove") {
            position(BOT) up(wall)
                cyl(d=tank_diam-2*wall, h=tank_height+1, anchor=BOT);
            position(TOP)
                hull() {
                    up(axle_diam/2) xcyl(l=tank_diam, d=axle_diam*2, $fn=36);
                    down(axle_diam/2) xcyl(l=tank_diam, d=axle_diam, $fn=36);
                }
        }
    }
    zrot(-(180-plank_rot)) {
        linear_extrude(height=tank_height, center=false, twist=plank_rot, slices=plank_steps*4) {
            right(tank_diam/2-0.1) rect([plank_width,2*wall], anchor=LEFT);
        }
        for (i=[1:1:plank_steps-1])
            zrot(-i*plank_rot/plank_steps)
                up(i*tank_height/plank_steps+wall/2)
                    right(tank_diam/2-0.1)
                        xcyl(l=plank_width-1, d=wall*1.5, anchor=LEFT, $fn=24);
    }
}


module trap_door() {
    intersection() {
        cyl(h=axle_diam, d=tank_diam-4*wall, anchor=BOT)
            attach(TOP,BOT)
                prismoid([tank_diam,50], [tank_diam, 20], h=5*wall);
        sphere(d=tank_diam-4*wall);
    }
    up(axle_diam/2)
        zrot(90) yrot(180)
            teardrop(l=tank_diam-0.5, d=axle_diam, cap_h=axle_diam/2, $fn=24);
}


module tank_lid() {
    up(wall*4)
        difference() {
            union() {
                // onion dome top
                top_half(tank_diam+2)
                    onion(d=tank_diam, cap_h=tank_diam/2+4*wall);

                // bottom ring
                difference() {
                    // Outside ring
                    cyl(d=tank_diam+6*wall, h=wall*4, chamfer2=3*wall, anchor=TOP);

                    // Clear top inside angle of ring
                    cyl(h=5*wall, d=tank_diam+1, chamfer2=wall+1, anchor=TOP);

                    // Clear top inside diam of ring
                    cyl(h=5*wall, d=tank_diam-2*wall);

                    // Clear bottom inside angle of ring
                    down(3*wall+1) cyl(h=5*wall, d=tank_diam+4, chamfer2=2, anchor=TOP);

                }
            }

            // Remove inside of onion dome top
            onion(d=tank_diam-2*wall, cap_h=tank_diam/2+2*wall);

            // Mouse hole cutout
            hull()
                zcopies(mouse_hole)
                    teardrop(d=mouse_hole, l=tank_diam, cap_h=mouse_hole/2, anchor=FRONT, spin=90);

            // Cleaarance for far side axle pivot
            down(axle_diam+wall)
                hull()
                    zcopies(axle_diam*2)
                        teardrop(d=axle_diam+4*wall, l=tank_diam+4*wall, cap_h=axle_diam/2+2*wall, anchor=BACK, spin=90);
        }
}


if (part == "tank") {
    tank();
} else if (part == "tank_lid") {
    tank_lid();
} else if (part == "trap_door") {
    trap_door();
} else if (part == "all") {
    tank();
    up(tank_height)
        xrot(180)
            trap_door();
    up(tank_height-3*wall+0.5)
        tank_lid();
}


// vim: expandtab tabstop=4 shiftwidth=4 softtabstop=4 nowrap
```

</details>

### Anklet.scad

A parametric anklet, sweeping a rounded rectangular profile around an ellipse and cutting castellated hinge and clasp masks out of it. Heavy on BOSL2 path and sweep evaluation.

![Anklet](images/Anklet.png)

<details open><summary><b>Anklet.scad</b> &mdash; 159 lines</summary>

```openscad
include <BOSL2/std.scad>

//$fn = 144;
$fa = 1;
$fs = 1.5;

/* [ Global ] */
// Select the part
part = "Bracelet"; // [Anklet, Bracelet]

/* [ Sizes ] */
width = 15;   // 1

// radial thickness
thick = 7;   // 1

rounding = 1.0; // [0:0.1:3]

/* [ Clasp ] */
// clasp overlap
overlap = 7.5; // [0:0.5:15]

// clasp catch
catch = 1.5; // [0:0.1:3]

/* [ Gaps ] */
// Horizontal gap
gap_h = 0.6; // [0:0.01:1]

// Vertical gap
gap_v = 0.4; // [0:0.01:1]



id1 = part == "Anklet"? 100 // mm
    : part == "Bracelet"? 70 // mm
    : assert(in_list(part,["Anklet","Bracelet"]));

id2 = part == "Anklet"? 95 // mm
    : part == "Bracelet"? 55 // mm
    : assert(in_list(part,["Anklet","Bracelet"]));


path = ellipse(d=[id1,id2]+[thick,thick]);
profile = rect([thick,width], rounding=rounding, $fn=12);

module castle_mask() {
    extent = max(thick,width);
    render(convexity=10)
    difference() {
        union() {
            linear_extrude(center=true, height=gap_v, convexity=2)
                rect([extent,overlap]);
            yrot(90)
                linear_extrude(center=true, height=gap_h, convexity=2)
                    rect([extent,overlap]);

            yrot_copies(n=2) {
                linear_extrude(center=false, height=extent/2, convexity=4) {
                    fwd(overlap/2)
                        rect([extent/2,gap_h], anchor=FWD+LEFT);
                    back(overlap/2)
                        rect([extent/2,gap_h], anchor=BACK+RIGHT);
                }
            }

            yrot_copies(n=2) {
                up(width/4-gap_v/2) right(gap_h/2-0.01) right_half() {
                    xscale(0.5) sphere(d=overlap/3, $fn=12);
                }
            }

            yrot_copies([90,270]) {
                up(thick/2-gap_h/2) right(gap_v/2-0.01) right_half() {
                    xscale(0.5) sphere(d=overlap/3, $fn=12);
                }
            }
        }

        yrot_copies(n=2) {
            up(width/4-gap_v/2) left(gap_h/2+0.01) right_half() {
                xscale(0.5) sphere(d=overlap/3, $fn=12);
            }
        }

        yrot_copies([90,270]) {
            up(thick/2-gap_h/2) left(gap_v/2+0.01) right_half() {
                xscale(0.5) sphere(d=overlap/3, $fn=12);
            }
        }
    }
}


module clasp_mask() {
    extent = max(thick,width)+1;
    off = 1.5;
    path = [
        [-extent,  -overlap/2],
        [-catch/2, -overlap/2],
        [ catch/2, -overlap/2+catch],
        [ catch/2,  catch/10],
        [-catch/2, -catch/10],
        [-catch/2,  overlap/2-catch],
        [ catch/2,  overlap/2],
        [ extent,   overlap/2]
    ];
    linear_extrude(center=true, height=extent, convexity=5) {
        stroke(path, width=gap_h);
    }
}


module hinge_mask() {
    $fn = 36;
    d = thick + gap_h;
    h = width + gap_v;
    id = thick/2;
    render(convexity=20)
    union() {
        zflip_copy()
            up(h/3/2)
                diff("remove")
                cyl(d=d+gap_h, h=gap_v) {
                    tag("other")
                        position(BOT)
                            cyl(d1=0, d2=d, h=h/3/2, anchor=TOP);
                    tag("remove")
                        position(TOP)
                            up(0.01)
                                cyl(d1=0, d2=d, h=h/3/2, anchor=TOP);
                }
        zcopies(2*h/3)
            back_half()
                difference() {
                    tube(id=d, od=d+2*gap_h, h=h/3+gap_v);
                    cyl(d=d, h=h/2+gap_v);
                }
        front_half()
            difference() {
                tube(id=d, od=d+2*gap_h, h=h/3+gap_v);
                cyl(d=d, h=h/2+gap_v);
            }
    }
}


difference() {
    path_sweep2d(profile, path, closed=true);

    right(id1/2+thick/2)
        clasp_mask();
    left(id1/2+thick/2)
        hinge_mask();
}

*hinge_mask();
*castle_mask();
*clasp_mask();
```

</details>

### Dalek.scad

Exterminate. The only model here that uses no library at all -- just nested `difference()`/`union()` over primitives, with a studded skirt, neck cage, gun and plunger. The CSG stress case.

![Dalek](images/Dalek.png)

<details open><summary><b>Dalek.scad</b> &mdash; 261 lines</summary>

```openscad
// dalek.scad -- Exterminate.
// Front of the model faces -Y.

/* [Resolution] */

// Vertical facets of the skirt and belt
panels = 16; // [8:2:32]

// Curve smoothness: max angle per fragment
facet_angle = 3; // [1:12]

// Curve smoothness: max fragment size
facet_size = 0.6; // [0.2:0.1:2]

/* [Skirt] */

// Height of the skirt, floor to belt
skirt_h = 60; // [30:120]

// Skirt radius at the floor
skirt_r1 = 42; // [20:70]

// Skirt radius at the belt
skirt_r2 = 30; // [15:60]

// Radius of the skirt hemispheres
hemi_r = 5; // [2:0.5:10]

// Rows of hemispheres up the skirt
hemi_rows = 4; // [2:6]

// Height of the base fender
fender_h = 5; // [0:15]

// Radius of the base fender
fender_r = 44; // [20:80]

/* [Body] */

// Height of the belt flange
belt_h = 7; // [2:20]

// Belt radius; should overhang the shoulder drum below it
belt_r = 35; // [20:70]

// Height of the shoulder section
sh_h = 26; // [10:50]

// Shoulder radius at the belt
sh_r1 = 31; // [15:60]

// Shoulder radius at the neck
sh_r2 = 26; // [15:60]

// Height of the neck cage
neck_h = 18; // [8:40]

/* [Head] */

// Radius of the dome
dome_r = 23; // [10:40]

// Eyestalk length, measured from the dome centre, so dome_r of it is
// swallowed before any becomes visible
eye_len = 46; // [25:80]

// Tilt of the eyestalk; 90 is dead level
eye_tilt = 82; // [60:110]

// Small discs ringing the face of the eye
eye_studs = 12; // [0:24]

// Radius of the dome lamp bulbs
lamp_r = 4.2; // [2:0.2:7]

// Height of each lamp up the dome, as a fraction of its radius
lamp_height = 0.70; // [0.3:0.05:0.9]

// Angle of each lamp either side of dead ahead
lamp_splay = 35; // [10:70]

/* [Arms] */

// Where the arms leave the shoulder, as a fraction of its height
arm_height = 0.6; // [0.2:0.05:0.9]

// Splay of each arm away from straight ahead, in degrees
arm_splay = 25; // [0:45]

// Length of the gun stick barrel
gun_len = 36; // [20:60]

// Length of the plunger arm shaft
plunger_len = 30; // [15:50]

/* [Hidden] */

$fa = facet_angle;
$fs = facet_size;

neck_r = dome_r + 1.5; // collar must be wider than the dome it carries

belt_z = skirt_h;
sh_z   = belt_z + belt_h;
neck_z = sh_z + sh_h;
dome_z = neck_z + neck_h;

ring_h = 3;   // thickness of each neck ring

// Seat each lamp on the dome surface at its chosen height, rather than
// guessing a radius that may float off it or sink into it.
lamp_z = dome_r * lamp_height;
lamp_x = sqrt(dome_r * dome_r - lamp_z * lamp_z) - 1;

// ---- base fender, vented with slots on each facet ----
module fender() {
    difference() {
        cylinder(h = fender_h, r = fender_r, $fn = panels);
        for (i = [0 : panels - 1])
            rotate([0, 0, i * 360 / panels + 180 / panels])
                translate([fender_r, 0, fender_h / 2])
                    cube([4, 7, fender_h * 0.55], center = true);
    }
}

// ---- skirt ----
module skirt() {
    cylinder(h = skirt_h, r1 = skirt_r1, r2 = skirt_r2, $fn = panels);
    for (row = [0 : hemi_rows - 1]) {
        z  = skirt_h * (row + 0.7) / (hemi_rows + 0.4);
        rz = skirt_r1 + (skirt_r2 - skirt_r1) * z / skirt_h;
        rf = rz * cos(180 / panels);
        for (i = [0 : panels - 1])
            rotate([0, 0, i * 360 / panels + 180 / panels])
                translate([rf, 0, z])
                    sphere(r = hemi_r);
    }
}

// ---- belt / flange between skirt and shoulders ----
module belt() {
    translate([0, 0, belt_z])
        cylinder(h = belt_h, r = belt_r, $fn = panels);
}

// ---- shoulders: tapered drum with horizontal slats ----
module slat(z, r) {
    translate([0, 0, z])
        rotate_extrude()
            translate([r, 0])
                circle(r = 2.2);
}

module shoulders() {
    translate([0, 0, sh_z])
        cylinder(h = sh_h, r1 = sh_r1, r2 = sh_r2, $fn = panels);
    for (i = [0 : 2]) {
        z = sh_z + sh_h * (i + 0.8) / 4;
        r = sh_r1 + (sh_r2 - sh_r1) * (z - sh_z) / sh_h;
        slat(z, r + 0.5);
    }
}

// ---- neck: three rings, vertical struts, and inset cross-rails
//      so the two openings read as mesh rather than a picket fence ----
module neck() {
    ring_gap = (neck_h - ring_h) / 2;   // pitch between ring bottoms

    for (i = [0 : 2])
        translate([0, 0, neck_z + i * ring_gap])
            cylinder(h = ring_h, r = neck_r);

    for (i = [0 : 11])
        rotate([0, 0, i * 30])
            translate([neck_r - 1, 0, neck_z + neck_h / 2])
                cube([2.2, 2.2, neck_h], center = true);

    // one rail across the middle of each opening, set in from the rings
    for (i = [0 : 1])
        translate([0, 0, neck_z + i * ring_gap + (ring_gap + ring_h) / 2 - 0.6])
            difference() {
                cylinder(h = 1.2, r = neck_r - 0.8);
                translate([0, 0, -1])
                    cylinder(h = 3.2, r = neck_r - 2.6);
            }
}

// ---- dome, eyestalk, lamps ----
module eyestalk() {
    translate([0, 0, dome_z + dome_r * 0.40])
        rotate([eye_tilt, 0, 0]) {
            cylinder(h = eye_len, r = 2);
            translate([0, 0, eye_len]) cylinder(h = 6, r = 6);
            translate([0, 0, eye_len + 6]) sphere(r = 3.2);   // lens
            for (i = [0 : eye_studs - 1])
                rotate([0, 0, i * 360 / eye_studs])
                    translate([4.4, 0, eye_len + 6])
                        cylinder(h = 1.2, r = 0.9);
        }
}

module lamp() {
    cylinder(h = lamp_r * 1.8, r = lamp_r * 0.5);
    translate([0, 0, lamp_r * 1.8]) sphere(r = lamp_r);
}

module dome() {
    // Cut exactly at the equator: the cube spans -2r..0, never above it,
    // and the dome sits 0.5 into the collar so the join isn't coplanar.
    translate([0, 0, dome_z - 0.5])
        difference() {
            sphere(r = dome_r);
            translate([0, 0, -dome_r])
                cube([2 * dome_r + 2, 2 * dome_r + 2, 2 * dome_r], center = true);
        }
    eyestalk();
    for (s = [-1, 1])
        rotate([0, 0, s * lamp_splay - 90])
            translate([lamp_x, 0, dome_z + lamp_z])
                rotate([0, 30, 0]) lamp();
}

// ---- arms ----
module gun() {
    cylinder(h = gun_len, r = 1.6);
    for (i = [0 : 5])
        translate([0, 0, 8 + i * 5])
            rotate_extrude() translate([3, 0]) circle(r = 1);
}

module plunger() {
    cylinder(h = plunger_len, r = 2.2);
    translate([0, 0, plunger_len])
        difference() {
            cylinder(h = 8, r1 = 3.5, r2 = 7);
            translate([0, 0, 2]) cylinder(h = 8, r1 = 2, r2 = 6);
        }
}

// part < 0 -> plunger arm, otherwise the gun stick.
module arm(part) {
    z = sh_z + sh_h * arm_height;
    r = sh_r1 + (sh_r2 - sh_r1) * arm_height;
    translate([0, 0, z])
        rotate([0, 0, part < 0 ? -arm_splay : arm_splay])
            translate([0, -r + 2, 0])
                rotate([90, 0, 0]) {
                    cylinder(h = 6, r = 5);   // shoulder ball joint
                    if (part < 0) plunger(); else gun();
                }
}

// ---- assembly ----
fender();
skirt();
belt();
shoulders();
neck();
dome();
arm(-1);
arm(1);
```

</details>

### ntest4.scad

A grid of roughly forty NURBS surface patches at `splinesteps=32`, from BOSL2's `nurbs.scad`. Almost all of the cost is language evaluation producing very large VNFs, not boolean work.

![ntest4](images/ntest4.png)

<details open><summary><b>ntest4.scad</b> &mdash; 208 lines</summary>

```openscad
include<BOSL2/std.scad>
include<BOSL2/nurbs.scad>


skip=false;
//skip=true;

method="centripetal";   // [length,centripetal,dynamic,foley]
//method="length";
//method="centripetal";
//method="dynamic";
//method="foley";

blob1 = [ repeat([0,0,-15],9),
           for(i=[0:4]) path3d(regular_ngon(n=9, side=i==2?25:15),i*15),
           repeat([0,0,5*15],9)
        ];


blob1a = [ repeat([0,0,-15],9),
           for(i=[0:6]) path3d(regular_ngon(n=9, side=i==3?20:15),i*15),
           repeat([0,0,7*15],9)
        ];



blob2 = [ repeat([0,0,-15],14),
           for(i=[0:4]) zrot(i*15,path3d(star(or=15,ir=13, n=7),i*15)),
           repeat([0,0,5*15],14)
        ];


blob3 = [ repeat([0,0,-15],18),
           for(i=[0:4]) zrot(i*15,path3d(star(or=20,ir=15, n=9),i*15)),
           repeat([0,0,5*15],18)
        ];

blob4 = scale([.4,.4,1],[[[0, 0, -15], [0, 0, -15], [0, 0, -15], [0, 0, -15], [0, 0, -15], [0, 0, -15], [0, 0, -15], [0, 0, -15], [0, 0, -15]], [[79.6339, -4.38058, 0], [40.896, -31.7754, 0], [15.797, -62.5962, 0], [-33.6384, -43.2018, 0], [-59.6584, -13.8224, 0], [-50.4599, 29.7375, 0], [-25.4314, 48.862, 0], [30.9752, 64.4936, 0], [61.4977, 30.8309, 0]], [[52.8004, -0.215007, 15], [33.2748, -43.4591, 15], [4.54383, -61.5553, 15], [-37.5722, -46.7047, 15], [-55.1692, -13.8082, 15], [-65.9607, 40.1661, 15], [-26.1015, 63.9485, 15], [25.579, 54.7833, 15], [55.922, 36.9268, 15]], [[76.687, -12.4395, 30], [44.5794, -47.1241, 30], [6.85852, -50.7097, 30], [-36.0026, -61.2561, 30], [-46.8263, -18.7813, 30], [-50.9768, 12.0165, 30], [-34.5604, 63.8321, 30], [40.8688, 36.6627, 30], [51.9276, 4.57487, 30]], [[49.6378, -13.5445, 45], [33.2348, -45.9035, 45], [2.69676, -54.1991, 45], [-36.675, -50.0375, 45], [-55.6874, -16.5721, 45], [-60.7847, 24.5447, 45], [-39.795, 62.9274, 45], [53.9148, 44.8839, 45], [72.0441, 4.13844, 45]], [[50.1046, -2.34138, 60], [35.5251, -52.9736, 60], [1.57538, -59.2046, 60], [-44.7697, -57.723, 60], [-51.1546, -12.1482, 60], [-65.8805, 44.5606, 60], [-21.5393, 76.6086, 60], [33.8055, 63.7604, 60], [70.9946, 31.7213, 60]], [[79.5069, -7.07851, 75], [40.5506, -37.8521, 75], [19.0471, -74.1246, 75], [-24.0265, -68.1022, 75], [-66.1804, -29.306, 75], [-61.4549, 13.4936, 75], [-23.8468, 49.0886, 75], [38.5531, 36.8168, 75], [76.9179, 15.2508, 75]], [[76.1543, -22.4224, 90], [37.3296, -47.2055, 90], [2.53902, -58.3146, 90], [-37.636, -62.6748, 90], [-48.4727, 24.2751, 90], [-27.9386, 46.5475, 90], [3.89982, 53.5218, 90], [32.0275, 40.4924, 90], [73.0278, 7.00976, 90]], [[0, 0, 105], [0, 0, 105], [0, 0, 105], [0, 0, 105], [0, 0, 105], [0, 0, 105], [0, 0, 105], [0, 0, 105], [0, 0, 105]]]);

blob5 = scale([.4,.4,1],[[[0, 0, -15], [0, 0, -15], [0, 0, -15], [0, 0, -15], [0, 0, -15], [0, 0, -15], [0, 0, -15], [0, 0, -15], [0, 0, -15]], [[78.5811, -6.96624, 0], [58.1848, -43.8984, 0], [-3.11381, -70.2702, 0], [-41.4628, -59.5639, 0], [-74.6919, -21.0816, 0], [-71.0895, 22.6627, 0], [-22.4439, 69.1978, 0], [24.508, 69.5189, 0], [74.2094, 14.3117, 0]], [[75.6417, -4.62407, 15], [46.867, -60.0078, 15], [-0.768462, -75.1649, 15], [-41.9902, -64.8045, 15], [-64.892, -27.3729, 15], [-68.1894, 26.8653, 15], [-29.0793, 65.9117, 15], [20.3631, 68.3557, 15], [70.5551, 3.04468, 15]], [[74.9649, -13.6835, 30], [53.2483, -56.0514, 30], [14.6974, -69.6416, 30], [-46.914, -58.4944, 30], [-76.4286, -6.94986, 30], [-62.6945, 35.6752, 30], [-32.3297, 63.2722, 30], [7.64532, 69.9655, 30], [62.4899, 38.4406, 30]], [[72.5989, -4.05326, 45], [37.0145, -63.7526, 45], [-11.8341, -69.0013, 45], [-68.9762, -23.4711, 45], [-68.4843, 30.8839, 45], [-35.3875, 68.7556, 45], [5.601, 70.4858, 45], [54.4401, 55.5909, 45], [79.7934, 5.64894, 45]], [[71.5764, -7.62347, 60], [43.8823, -62.183, 60], [-28.735, -70.3047, 60], [-68.5625, -38.9015, 60], [-70.0322, 12.7163, 60], [-38.5166, 67.4788, 60], [4.98143, 76.4446, 60], [44.863, 54.9316, 60], [70.5147, 21.9597, 60]], [[69.2022, -29.3228, 75], [37.3591, -61.6206, 75], [-3.03082, -74.1046, 75], [-41.9116, -57.6762, 75], [-76.7563, -17.6577, 75], [-60.0274, 36.5017, 75], [-21.2919, 67.3926, 75], [41.6384, 58.0172, 75], [71.2437, 0.758665, 75]], [[76.4427, -22.3674, 90], [31.9983, -66.6294, 90], [-10.2953, -71.2025, 90], [-49.7363, -51.042, 90], [-70.7478, 7.64915, 90], [-46.0866, 58.0935, 90], [-5.33875, 71.6092, 90], [42.7719, 65.4892, 90], [71.4377, 27.1609, 90]], [[0, 0, 105], [0, 0, 105], [0, 0, 105], [0, 0, 105], [0, 0, 105], [0, 0, 105], [0, 0, 105], [0, 0, 105], [0, 0, 105]]]);

if (!skip){
ydistribute(85){

  
xdistribute(75){
  nurbs_interp_surface(blob1, 3, splinesteps=32, method=method, col_wrap=true,data_size=0);
  nurbs_interp_surface(blob1, 3, splinesteps=32, method=method, col_wrap=true,data_size=0,
      normal1=3*DOWN, normal2=2*UP);  
  nurbs_interp_surface(blob1, 3, splinesteps=32, method=method, col_wrap=true,data_size=0,
      normal1=5*DOWN, normal2=7*UP);
  nurbs_interp_surface(blob1, 3, splinesteps=32, method=method, col_wrap=true,data_size=0,
      normal2=4*UP+RIGHT,row_edges=[2],normal1=DOWN+LEFT/4);  
  nurbs_interp_surface(blob1, 3, splinesteps=32, method=method, col_wrap=true,data_size=0,
      normal2=4*UP+RIGHT,row_edges=3,normal1=DOWN+LEFT/4);  
  nurbs_interp_surface(blob1, 3, splinesteps=32, method=method, col_wrap=true,data_size=0,
      normal2=(4*UP+RIGHT)/4,row_edges=4,normal1=DOWN+LEFT/4);  
  nurbs_interp_surface(blob1, 3, splinesteps=32, method=method, col_wrap=true,data_size=0,
      normal2=(4*UP+RIGHT),extra_pts=3,row_edges=4,normal1=DOWN+LEFT/4);  
  nurbs_interp_surface(blob1, 3, splinesteps=32, method=method, col_wrap=true,data_size=0,
      normal2=UP+RIGHT/4,row_edges=[2,4],normal1=DOWN+LEFT/4);  
  nurbs_interp_surface(blob1, 3, splinesteps=32, method=method, col_wrap=true,data_size=0,
      normal2=UP,row_edges=[2,3],normal1=DOWN);  

}


xdistribute(75){
  nurbs_interp_surface(blob2, 3, splinesteps=32, method=method, col_wrap=true,data_size=0);
  nurbs_interp_surface(blob2, 3, splinesteps=32, method=method, col_wrap=true,data_size=0,
         normal1=DOWN,normal2=2*UP);  
  nurbs_interp_surface(blob2, 3, splinesteps=32, method=method, col_wrap=true,data_size=0,
         normal1=DOWN,normal2=4*UP);  
}


xdistribute(75){
  nurbs_interp_surface(blob3, 3, splinesteps=[32,9], method=method, col_wrap=true,data_size=0);
  nurbs_interp_surface(blob3, 3, splinesteps=[32,9], method=method, col_wrap=true,data_size=0,
         normal1=DOWN,normal2=2*UP);  
//  nurbs_interp_surface(blob3, 2, splinesteps=[32,9], method=method, col_wrap=true,data_size=0,
//         normal1=7*DOWN,normal2=5*UP);
  union(){       
    nurbs = nurbs_interp_surface((select(blob3,1,-2)), [4,3], col_wrap=true);
    nurbs_vnf(nurbs,caps=true);}
}



xdistribute(75){
  nurbs_interp_surface(blob4, 2, splinesteps=[32,9], method=method, col_wrap=true,data_size=0);
  nurbs_interp_surface(blob4, 2, splinesteps=[32,9], method=method, col_wrap=true,data_size=0,
         normal1=DOWN,normal2=2*UP);  
}


xdistribute(75){
  nurbs_interp_surface(blob5, 2, splinesteps=[32,9], method=method, col_wrap=true,data_size=0);
  nurbs_interp_surface(blob5, 2, splinesteps=[32,9], method=method, col_wrap=true,data_size=0,
         normal1=DOWN,normal2=UP);  
}



}
}


/*  // Random shape maker
oooordata = [repeat([0,0,-15], 9),
         for(i=[0:6]) path3d(scale(1,random_polygon(n=9,angle_sep=.7,size=[50,80])),i*15),
         repeat([0,0,15*7],9)
        ];
*/

/*
d=[for(e=blob4[1]) unit(e)];

nurbs_interp_surface(select(blob4,1,-2), 3, splinesteps=[32,9], method=method, col_wrap=true,data_size=0,
                           u_edge1_deriv=3*d
        );
*/


/*
  union(){       
    nurbs = nurbs_interp_surface((select(blob3,1,-2)), [4,3], type=(["clamped","closed"]));
    nurbs_vnf(nurbs,caps=true);}
  */       

//  a=nurbs_interp_surface(blob3, 3, method=method, col_wrap=true);
//nurbs_vnf(a);


  //nurbs_interp_surface(select(blob3,1,-2), 3, col_wrap=true,normal2=2*UP,data_size=0);

/*
dd = [for(pt=select(blob3,-2)) -[pt.x,pt.y,0]];
  nurbs_interp_surface(select(blob3,1,-2), 3, col_wrap=true,
                             data_size=0,
    u_edge2_deriv=-dd/10);
*/






//nurbs_interp_surface(select(blob3,1,-2), 3, col_wrap=true,flat_end1=2.5,flat_end2=1.5,splinesteps=[32,8],data_size=0);
//a=nurbs_interp_surface([for(b=select(blob3,1,-2)) reverse(b)], 3, col_wrap=true,flat_end1=-2.5,flat_end2=-1.5);
// nurbs_vnf(a,splinesteps=[32,8],caps=true);


//a=nurbs_interp_surface(select(blob3,1,-2),3, type=["clamped","clamped"],flat_end1=-2.5,flat_end2=-1.5,extra_pts=2);
//a=nurbs_interp_surface(select(blob3,1,-2),3, type=["clamped","clamped"],extra_pts=2);
//nurbs_vnf(a,splinesteps=[32,8],caps=true);

//nurbs_interp_surface(blob3, 3, type=["clamped", "closed"], normal1=2*DOWN, normal2=2*UP, data_size=0,extra_pts=4,smooth=3);

/*
a=nurbs_interp_surface(blob3, 3, type=["clamped", "closed"], normal1=2*DOWN, normal2=2*UP,extra_pts=4,smooth=2);
b=nurbs_vnf(a,splinesteps=16);
down(30)vnf_polyhedron(b);*/
//c=projection(down(30,b), cut=true);
//stroke(c,width=.15);



/*

arc1 = arc(angle=[-120,120], r=30, n=9);
arc2 = left(0,arc(points=[arc1[0], [20,0], last(arc1)],n=9));
p=(concat(select(arc1,1,-2),select(reverse(arc2),3,-4)));
allp = [for(z=[0:6]) yscale(1+z^2/70,path3d(p,10*z))];
a=nurbs_interp_surface(allp, 3, col_wrap=true,flat_end2=[1,1,1,1,1,1,1,1,1,1],flat_end1=-2);//,data_size=0,splinesteps=[32,16]);
nurbs_vnf(a,splinesteps=[32,16],caps=true);
*/


//debug_nurbs_interp(p,3,type="closed");

//move_copies(flatten(allp)) sphere(r=1);

//!debug_polygon(p);

/*
blob8 = [ repeat([0,0,-15],18),
    //       for(i=[0:4]) scale(point3d((i*(4-i)/4+1)*[1,1],1),zrot(i*15,path3d(star(or=20,ir=15, n=9),i*15))),
           for(i=[0:4]) scale(i==2 ? [1.4,1.4,1] : 1,zrot(i*15,path3d(star(or=20,ir=15, n=9),i*15))),                          
           repeat([0,0,5*15],18)
        ];
blob9 = select(blob8,1,-2);
nurbs_interp_surface(blob9, 3, col_edges=[3,9], row_edges=2,row_wrap=true,col_wrap=true,extra_pts=[2,0],smooth=3,data_size=0,splinesteps=[3,16]);
a=nurbs_interp_surface(blob9, 3, col_edges=[3,9], row_edges=2,row_wrap=true,col_wrap=true,extra_pts=[2,2]);




echo(nurbs_patch_points(a, u=a[6][0][4], v=a[6][1][3]));
echo(actual=blob9[4][3]);
*/





//! nurbs_interp_surface(blob2, 3, splinesteps=32, method=method, extra_pts=0,col_wrap=true,data_size=0
//  ,normal2=4*(UP*2+RIGHT));
```

</details>

---

## Timings

Preview is OpenSCAD's F5 path: it draws the CSG tree with OpenCSG on the GPU, mostly without building a solid at all. Render is the F6 path, which evaluates the model into real geometry. **BelfrySCAD has no preview mode** -- there is one code path, and it always produces the same geometry you export.

All four columns come from the same 2026.02.01 binary and the same BelfrySCAD version, so the backend is the only thing that varies on the OpenSCAD side. Preview is quoted with the Manifold backend selected; see [below](#method) for why that qualifier is not redundant.

| Model | OpenSCAD preview | OpenSCAD render (CGAL) | OpenSCAD render (Manifold) | BelfrySCAD render |
|---|---:|---:|---:|---:|
| **CosBox** | 0.20 s | 0.80 s | 0.21 s | 0.13 s |
| **MouseTrap** | 0.56 s | 39.8 s | 0.66 s | 0.43 s |
| **Anklet** | 1.82 s | 3.97 s | 1.77 s | 0.74 s |
| **Dalek** | 0.14 s | 310 s | 1.14 s | 0.73 s |
| **ntest4** | 33.3 s | 2,156 s &dagger; | 39.7 s | 17.9 s |

&dagger; CGAL does not produce the same solid here -- it loses about 165,000 facets and a third of the model. See [Do the three agree?](#method) below.

### BelfrySCAD against OpenSCAD's Manifold backend

The like-for-like comparison: both use Manifold, so this is the cost of everything around it -- parsing, evaluating the language, and handing geometry to the kernel.

| Model | OpenSCAD (Manifold) | BelfrySCAD | |
|---|---:|---:|---|
| **CosBox** | 0.21 s | 0.13 s | BelfrySCAD 1.6x faster |
| **MouseTrap** | 0.66 s | 0.43 s | BelfrySCAD 1.5x faster |
| **Anklet** | 1.77 s | 0.74 s | BelfrySCAD 2.4x faster |
| **Dalek** | 1.14 s | 0.73 s | BelfrySCAD 1.6x faster |
| **ntest4** | 39.7 s | 17.9 s | BelfrySCAD 2.2x faster |

**Dalek and ntest4 moved in BelfrySCAD 1.25.2**, which picked up an evaluator
whose export path no longer does work proportional to the square of the body
count, and whose mesh check no longer allocates per vertex. Dalek is the model
with many bodies (119) and ntest4 the one with many facets (1.65M), so they are
the two that had anything to gain. The other three re-measured unchanged.

Worth knowing what this table therefore does *not* show: every figure here
exports **STL**, which is a single mesh and never takes the multi-object path
that the larger of those two fixes touched. The same Dalek exported to 3MF went
from 5.96s to 1.93s -- a third of the time, against the 9% the STL column
records. If you export coloured multi-part models, the column below understates
what changed.

### The released OpenSCAD, for reference

2022.08.22 is the version most people have installed. It has no Manifold backend, so CGAL is the only option.

| Model | Preview | Render (CGAL) |
|---|---:|---:|
| **CosBox** | 0.19 s | 0.61 s |
| **MouseTrap** | 1.16 s | 36.0 s |
| **Anklet** | 2.32 s | 3.51 s |
| **Dalek** | 0.07 s | 272 s |
| **ntest4** | 29.1 s | 1,469 s |

---

## Method

Each model was exported to STL from the command line, with no GUI and no warm cache, and timed with a wall clock around the whole process. The fastest of three runs is reported; renders slower than 20 s were run once, since a 26-minute CGAL render does not need a second opinion. Every preview figure was re-measured in a single later pass on an idle machine, three runs each including the slow one -- an earlier preview number taken straight after half an hour of pegged CGAL work came out 30% high, which is worth knowing if you try to reproduce any of this on a warm laptop.

**Startup is subtracted.** Each tool was first timed on `cube(1);`, and that figure -- process launch, GL context, export plumbing -- was taken off every measurement, so what remains is the work the model itself caused:

| | Startup |
|---|---:|
| OpenSCAD 2026, preview | 0.12 s |
| OpenSCAD 2026, render | 0.04 s |
| OpenSCAD 2022, preview | 0.10 s |
| OpenSCAD 2022, render | 0.04 s |
| BelfrySCAD, render | 0.10 s |

**Why not use each tool's own `--summary time`?** Because the two programs do not time the same thing. OpenSCAD's timer excludes parsing and evaluating its includes, which on a BOSL2 model is most of the run: ntest4's preview reports 2.5 s against 29.1 s of actual wall time, and the 26.6 s difference is BOSL2 evaluation the timer never sees. Dalek, which includes no library at all, shows a gap of 0.03 s. Comparing self-reported figures would have credited OpenSCAD with work it did.

**Preview is mostly, but not entirely, backend-independent.** Preview draws the CSG tree with OpenCSG on the GPU, so as a rule it never touches CGAL or Manifold -- which is why there is one preview column here rather than one per backend. The exceptions are the operations that cannot be expressed as a GPU CSG operation and are evaluated for real even during preview: `render()`, `hull()`, `minkowski()`, `offset()` and `projection()`.

Running every model's preview against both backends shows exactly that split, and it lines up with which operations each model uses:

| Model | Backend-invoking operations | Preview, Manifold | Preview, CGAL | Difference |
|---|---|---:|---:|---:|
| **CosBox** | none | 0.33 s | 0.33 s | 1% |
| **MouseTrap** | 4 x `hull()` | 0.68 s | 1.11 s | 62% |
| **Anklet** | 2 x `render()` | 1.94 s | 2.95 s | 52% |
| **Dalek** | none | 0.27 s | 0.27 s | 0% |
| **ntest4** | 1 x `projection()` | 33.4 s | 33.2 s | -0.5% |

The models that use none of those operations -- CosBox and Dalek -- render their preview in the same time either way, to within 1%. MouseTrap and Anklet, which do, pay 62% and 52% for CGAL.

**ntest4 is the exception, and it did not used to be.** An earlier run of this page measured its preview 8% slower under CGAL; interleaved on an idle machine it now comes out level (-0.5%, which is noise). Its one `projection()` is evidently no longer a large enough share of a 33-second preview to show up -- the rest is BOSL2 evaluation, which neither backend touches.

The preview column in the tables above is the Manifold figure, matching the render columns beside it.

(These preview numbers are raw wall clock, including startup, since they exist to be compared with each other rather than with the render columns. The two backends were run alternately rather than one after the other, so that a machine warming up across the pass could not flatter whichever went last.)

**Do the three agree?** A timing comparison is only worth anything if all three produced the same object. Bounding boxes of the exported solids:

| Model | OpenSCAD (CGAL) | OpenSCAD (Manifold) | BelfrySCAD |
|---|---|---|---|
| **CosBox** | 122 x 122 x 40 | 122 x 122 x 40 | 122 x 122 x 40 |
| **MouseTrap** | 199.56 x 188.94 x 290.5 | 199.56 x 188.94 x 290.5 | 199.56 x 188.92 x 290.5 |
| **Anklet** | 84 x 68.99 x 15 | 84 x 68.99 x 15 | 84 x 68.99 x 15 |
| **Dalek** | 88 x 104.96 x 137.85 | 88 x 104.96 x 137.85 | 88 x 104.96 x 137.85 |
| **ntest4** | 673.07 x 268.41 x 106.58 | 673.07 x 452.79 x 122.36 | 673.07 x 452.79 x 122.36 |

Four of the five match. MouseTrap differs by 0.02 mm in Y, which is tessellation of a `hull()` over curved surfaces and nothing more.

**ntest4 does not match, and that matters for reading its row.** CGAL exports 1,485,080 facets; both Manifold implementations export 1,650,320 -- an exact facet-for-facet match with each other. CGAL is losing roughly 165,000 facets and a third of the model's Y extent -- some of the NURBS patches do not survive it. Both CGAL builds drop the same geometry -- 2022 exports 1,485,066 facets to 2026's 1,485,080, in an identical bounding box -- so it is the backend and not a regression.

CGAL says why itself, if you let it print to the console. The NURBS patches have nonplanar quad faces, which its Nef polyhedron conversion cannot take:

```
PolySet has nonplanar faces. Attempting alternate construction
CGAL error: assertion violation!
Expression : ss_circle.has_on(sp)
File       : CGAL/Nef_3/polygon_mesh_to_nef_3.h
CGAL error: assertion violation!
Expression : itl != it->second.end()
File       : CGAL/Nef_3/SNC_external_structure.h
ERROR: CGAL error in CGALUtils::applyUnion3D: CGAL ERROR: assertion violation!
```

Five assertion violations, two of which take a whole `union()` down with them -- and the operands of a failed union are simply gone from the result. Manifold triangulates the same patches and unions them without complaint.

So ntest4's CGAL time is not the cost of producing the same model as the other two columns; it is the cost of producing a smaller, partly broken one. The Manifold and BelfrySCAD columns for that row are directly comparable with each other, and the CGAL column should be read as "CGAL spent 26 minutes and still lost geometry".

---

## Reproducing this

Time the whole process rather than reading each tool's own timer, for the reason given above:

```bash
time belfryscad -o out.stl Dalek.scad
time openscad  -o out.stl --backend Manifold Dalek.scad
time openscad  -o out.stl --backend CGAL     Dalek.scad

# and to check the three produced the same solid:
belfryscad -o out.stl --summary all --summary-file bs.json   Dalek.scad
openscad   -o out.stl --summary all --summary-file os.json   Dalek.scad
```

See **[Command Line](Command-Line)** for the full set of headless options, and **[Rendering](Rendering)** for what triggers a render in the GUI.

To find where your own model's time goes, rather than how long it takes in total, use **Design ▸ Render with Profiling** (see [Rendering ▸ Profiling](Rendering#profiling)), or wrap a suspect block in [`profile_time()`](Language-Extensions#profile_time), which prints its script and geometry time to the console.
