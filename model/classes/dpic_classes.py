from classes.galois_field import *
from classes.rs_decoder import *

class DecoderDpic(ReedSolomonDecoder):

    def __init__(self):
        field_m         = 8
        primitive_poly  = 0b1000_1110_1
        gf_extended     = GaloisField(field_m, primitive_poly)
        code_n          = 44
        code_k          = 28
        code_roots      = [GFE1, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]
        super().__init__(code_n, code_k, gf_extended, code_roots)

# =======================================================================================
# =======================================================================================
    def get_syndromes(self):
        # zero codeword with known errors
        # try:
        r   = GaloisPoly(self._gf, [GFE0])
        r   = r + (self.do_unpack(-1, 9) * 1)
        r   = r + (self.do_unpack(-1, 12) * 4)
        # get syndromes
        syn = self._get_syndromes(r)[::-1]
        syn = [self._gf(s)[ID_BIN] for s in syn]
        print(f"From Python: get_syndromes() = {[f'{s:02x}' for s in syn]}", flush=True)
        return syn
        # except Exception as e:
        #     import traceback
        #     print(traceback.format_exc(), flush=True)
        #     raise
    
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
