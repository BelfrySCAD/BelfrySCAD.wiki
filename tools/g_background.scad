// The section's example, with a concrete part in place of my_part(): the
// ghosted plate is reference geometry only -- it neither unions with the
// part nor exports.
%cube([60, 60, 1], center=true);
translate([0,0,10]) cylinder(h=16, r=10, center=true, $fn=32);
