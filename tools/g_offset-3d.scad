// The same stepped block offset by 2 three ways: delta=, chamfer=, r=.
module block() difference() { cube([14,10,10]); translate([7,-1,5]) cube([8,12,6]); }
translate([0,0,0])  offset(delta=2) block();
translate([24,0,0]) offset(delta=2, chamfer=true) block();
translate([48,0,0]) offset(r=2, $fn=24) block();
