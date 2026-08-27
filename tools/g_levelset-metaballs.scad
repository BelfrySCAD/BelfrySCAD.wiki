// Three blobs that blend where they meet -- the classic reason to reach for
// an implicit surface. No boolean can do this: union() would leave creases.
function ball(x,y,z,cx,cy,cz,r) = let(d = norm([x-cx, y-cy, z-cz])) r*r/(d*d + 0.01);
levelset(
    function (x,y,z) ball(x,y,z, -9,0,0, 7) + ball(x,y,z, 9,0,0, 7) + ball(x,y,z, 0,9,2, 6),
    bounds   = [[-24,-18,-16],[24,24,16]],
    isovalue = [1, 1e18],
    edge     = 0.5);
