// 2D: a pair of 2D corners in bounds gives a shape, not a solid.
levelset(function (x,y) min(norm([x-8,y]), norm([x+8,y])),
         bounds   = [[-24,-16],[24,16]],
         isovalue = [7, 11],
         edge     = 0.25);
