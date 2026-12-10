from classes.galois_field import *

class GaloisFieldDpic(GaloisField):

    def __init__(self):
        field_m         = 8
        primitive_poly  = 0b1000_1110_1
        super().__init__(field_m, primitive_poly)
    
# =======================================================================================
# =======================================================================================
    def get_output(self, e):
        # we choose inverse of zero as zero by design
        if e == 0:
            ans = 0
        else:
            ans = self.inv(e, id_power=False)[ID_BIN]
        print(f"From Python: get_output({e:02x}) = {ans:02x}", flush=True)
        return ans
