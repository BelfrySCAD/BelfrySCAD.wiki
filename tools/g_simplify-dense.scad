// The "before" of the simplify() pair. Same camera as g_simplify-coarse.scad,
// and drawn WITH edges, because the triangle count IS the subject here.
difference() {
    sphere(d=20, $fn=48);
    cylinder(h=30, d=8, center=true, $fn=32);
}
