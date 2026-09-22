minkowski_difference() {
    union() {
        cube([30,16,16]);
        cube([16,30,16]);
    }
    sphere(5, $fn=32);
}
