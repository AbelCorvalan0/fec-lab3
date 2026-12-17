from classes.galois_field import *
from classes.galois_poly  import *

class ReedSolomonEncoder:

    def __init__(self, n, k, gf, gen_roots):
        self._gf        = gf
        self._len_gx    = len(gen_roots)
        self._gen_roots = gen_roots
        self._code_t    = self._len_gx // 2 #len(gen_roots) // 2
        self._code_lo   = gen_roots[0]
        self._code_n    = n
        self._code_k    = k

        self._gen_poly  = self._build_gen_poly()

    def _build_gen_poly(self):
        gp = GaloisPoly(self._gf, [GFE1])
        return gp.poly_from_roots(list(range(self._len_gx)))
        #return gp.poly_from_roots(self._gen_roots)

    def _shift_poly(self, n_shift):
        return GaloisPoly(self._gf, [GFE1] + [GFE0]*n_shift)

    def _shift_msg(self, msg_poly, x_shift):
        return (msg_poly * x_shift)

    def _rest_parity(self, shifted_msg):
        return (shifted_msg % self._gen_poly)

    def _build_codeword(self, shifted_msg, parity):
        return (shifted_msg + parity)
    
    def coding(self, msg_poly):
        #x_n = GaloisPoly(self._gf, [GFE1] + [GFE0]*16)
        x_shift = self._shift_poly(self._len_gx)
        shifted_msg = self._shift_msg(msg_poly, x_shift)
        parity = self._rest_parity(shifted_msg)
        codeword = self._build_codeword(shifted_msg, parity)
        return codeword, shifted_msg, parity