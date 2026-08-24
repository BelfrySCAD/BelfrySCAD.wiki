// cut=true keeps only what actually crosses z=0.
module part() rotate([25,15,0]) cube(15, center=true);
translate([0,0,26]) part();
linear_extrude(0.3) projection(cut=true) part();
