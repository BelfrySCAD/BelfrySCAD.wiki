// The section's own example: the cutter stays visible as a pink overlay
// while still doing its cutting.
difference() {
    cube(20, center=true);
    #translate([0,0,5]) cylinder(h=30, r=6, $fn=32);
}
