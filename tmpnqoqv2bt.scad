// 80/20-style T-slot aluminum extrusion. Default 30 series.
// ponytail: outer profile only (T-slots + center bore). The internal
// diagonal webs/voids are omitted -- add them if you need a true
// cross-section; they change nothing about how the part mounts.

length = 100;  // [10:500]
size = 40;  // [20:10:60]

module extrusion_profile(size = 30) {
    k = size / 30;  // real 30-series dims, scaled
    rad = 1.5 * k;  // outer corner radius
    open = 8.0 * k;  // slot opening
    lip = 2.0 * k;  // face to channel
    chan = 15.0 * k;  // channel width
    deep = 9.0 * k;  // face to channel bottom
    bore = 6.8 * k;  // center bore
    web = 2.5 * k;  // diagonal web
    tslot = [
        [-open / 2, -1], [open / 2, -1],
        [open / 2, lip], [chan / 2, lip],
        [chan / 2, deep], [-chan / 2, deep],
        [-chan / 2, lip], [-open / 2, lip],
    ];
    difference() {
        union() {
            difference() {
                offset(r = rad, $fn = 24)
                    square(size - 2 * rad, center = true);
                for (a = [0:90:270])
                    rotate(a) 
                        translate([0, -size / 2])
                            polygon(tslot);
            }
            // webs: without these the corner blocks float free
            for (a = [45, 135])
                rotate(a)
                    square([size, web], center = true);
        }
        circle(d = bore, $fn = 32);
    }
}

module extrusion(length = 100, size = 30)
    linear_extrude(length)
        !extrusion_profile(size);

extrusion(length, size);
