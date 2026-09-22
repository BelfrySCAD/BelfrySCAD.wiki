// sin(r)/r as a 25x25 heightmap. No wireframe: the sampling grid is already
// legible in the faceting, and drawn as edges the skirt turns into 96
// vertical stripes.
scale([1,1,1.5]) surface("g_surface.dat", center=true);
