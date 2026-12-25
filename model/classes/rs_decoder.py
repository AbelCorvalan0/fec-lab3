from classes.galois_field import *
from classes.galois_poly import *

class ReedSolomonDecoder:
    
    def __init__(self, n, k, gf, gen_roots):
        self._gf        = gf
        self._gen_roots = gen_roots
        self._code_t    = len(gen_roots) // 2
        self._code_lo   = gen_roots[0]
        self._code_n    = n
        self._code_k    = k

    def do_unpack(self, value, degree):
        # useful: return a x**degree poly
        if value == -1:
            ak      = [GFE0]*degree + [GFE1]
        else:
            mask    = self._gf._order
            ak      = [(value >> i*self._gf._field_m) & mask for i in range(degree+1)]
            ak      = [self._gf._get_power(a) for a in ak]
        return GaloisPoly(self._gf, ak[::-1])

# =======================================================================================
# =======================================================================================
    def _get_syndromes(self, r):
        return [r(a) for a in self._gen_roots]

    def _get_discrepancy(self, mu, syn, Lx):
        disc = syn[mu]
        for i in range(1, Lx._degree+1):
            term    = self._gf.mul(Lx @ i, syn[mu - i])[ID_POWER]
            disc    = self._gf.add(disc, term)[ID_POWER]
        return disc

    def _get_locator_poly(self, syn, erasures):
        Lx  = []
        dmu = []
        l   = [0] # register length in each step

        # step0 initialization: locator == 1, rho == -1
        Lx.append(self.do_unpack(-1, 0))
        rho = -1
        for mu in range(0, 2*self._code_t - erasures):
            disc  = self._get_discrepancy(mu, syn, Lx[-1])
            poly  = Lx[-1]
            l_new = l [-1]

            # if dicrepancy zero (maybe S0 == 0), locator nor parameters change
            if disc != GFE0:
                if rho == -1:
                    d_rho = GFE1
                    L_rho = self.do_unpack(-1, 0)
                    l_rho = 0
                else:
                    d_rho = dmu[rho]
                    L_rho = Lx [rho]
                    l_rho = l  [rho]

                xm   = self.do_unpack(-1, mu - rho) * self._gf.div(disc, d_rho)[ID_POWER]
                poly  = Lx[-1] + (xm * L_rho)
                l_new = max(l[-1], mu - rho + l_rho)

                # rho changes only when raise the length (not the grade)
                if l_new > l[-1]:
                    rho = mu

            dmu.append(disc)
            Lx.append(poly)
            l.append(l_new)
            # print(mu)
            # print(poly)

        return Lx[-1]

    def _chien_search(self, poly):
        root    = []
        for i in range(self._gf._order):
            if poly(i) == GFE0:
                root.append(i)
        if len(root) != poly._degree:
            print(f"Warning: {len(root)} roots found, expected {poly._degree} (uncorrectable)")
        return root

    def _get_erasure_locator(self, eras_pos):
        Gx = self.do_unpack(-1, 0)
        # not empty list evaluates to True
        if eras_pos:
            # we need the inverse of each position as roots
            eras_roots  = self._get_inv_array(eras_pos)
            Gx          = Gx.poly_from_roots(eras_roots)
        return Gx

    def _get_inv_array(self, elements):
        return [self._gf.inv(e)[ID_POWER] for e in elements]

    def _get_error_mask(self, Zx, Fx, fx_root, qr_standar):
        Fxp = Fx.formal_derivative()

        # print("Psi deriv:")
        # print(Fxp, fx_root)

        ek = []
        for rk in fx_root:
            if (qr_standar):
                # rk = X_k -> X_k^(lo)
                exp = -self._code_lo 
            else:
                # rk = X_k^(-1) -> X_k^(lo-1)
                exp =  self._code_lo -1
            # position^(1-lo) is equal to root^(lo-1), because position == root^(-1)
            num = self._gf.mul(Zx(rk), self._gf.pow(rk, exp)[ID_POWER])[ID_POWER]
            den = Fxp(rk)
            ek.append((self._gf.div(num, den)[ID_POWER]))
        return ek

    def _get_error_poly(self, error_mask, error_pos):
        ex  = GaloisPoly(self._gf, [GFE0])
        for ek, k in zip(error_mask, error_pos):
            ex  = ex + (self.do_unpack(-1, k) * ek)
        return ex
    
    def decode(self, r, eras_pos, qr_standar=True):
        # Mapping References:
        # Sx: S(x)                  Syndrome Poly
        # Lx: sigma(x)              Error Locator
        # Gx: Γ(x)                  Erasure Locator
        # Zx: Z0(x) = Tx*sigma(x)   Modified Evaluator 
        # Fx: Ψ(x)  = sigma(x)*Γ(x) Modified Locator (Psi)
        
        # init flags as if no error received
        corrected       = False
        uncorrectable   = False

        # if all syndromes zero no correction needed, else start correction
        syn         = self._get_syndromes(r)
        syn_zero    = all(si == GFE0 for si in syn)
        if syn_zero:
            ex  = GaloisPoly(self._gf, [GFE0])
            r   = r
        else:
            # get syndromes poly and modified syndromes poly
            Sx  = GaloisPoly(self._gf, syn[::-1])
            Gx  = self._get_erasure_locator(eras_pos)
            Tx  = Gx * Sx
            Tx  = Tx.get_modulo_xm(2*self._code_t)

            # discard the first rho (= #erasures) terms and shift powers: T_rho -> x^0, T_rho+1 -> x^1, ...
            n_eras      = Gx._degree
            Tx_shift    = Tx.get_div_xm(n_eras)
            # coeff list in ascending order, zero-padded to 2t - rho (leading zeros are trimmed by GaloisPoly)
            syn_shift   = [] if Tx_shift._zero_poly else Tx_shift._coeff[::-1]
            syn_shift   = syn_shift + [GFE0] * (2*self._code_t - n_eras - len(syn_shift))

            # get error locator, roots of error locator and roots of erasure locator
            Lx = self._get_locator_poly(syn_shift, n_eras)

            # standard uses the reciprocal approach (direct error position), we use reciprocals for all poly used in forney
            if qr_standar:
                Lx  = Lx.get_reciprocal()
                Gx  = Gx.get_reciprocal()
                Sx  = Sx.get_reciprocal()

            loc_root    = self._chien_search(Lx)
            eras_root   = self._chien_search(Gx)

            # cota 2*nu + epsilon <= 2*t and number of error locator roots == locator degree must hold, else uncorrectable
            cota_ok = 2*Lx._degree + Gx._degree <= 2*self._code_t
            root_ok = len(loc_root) == Lx._degree
            if (not cota_ok) or (not root_ok):
                uncorrectable   = True
                ex              = GaloisPoly(self._gf, [GFE0])
                r               = r
            else:
                # get roots of modified locator (forney evaluation) and error positions
                fx_root = loc_root + eras_root
                if qr_standar:
                    error_pos   = fx_root
                else:
                    error_pos   = self._get_inv_array(fx_root)

                # if error or erasure position outside codeword then uncorrectable, else start forney
                if any(p >= self._code_n for p in error_pos):
                    uncorrectable   = True
                    ex              = GaloisPoly(self._gf, [GFE0])
                    r               = r
                else:
                    # get modified evaluator and modified locator poly
                    Fx  = Lx * Gx
                    Zx  = Sx * Fx
                    # if using reciprocal take the upper terms of the evaluator, else the lower terms
                    if qr_standar:
                        Zx  = Zx.get_div_xm(2*self._code_t)
                    else:
                        Zx  = Zx.get_modulo_xm(2*self._code_t)


                    # ! CONCEPT: forney will work normaly wenever we evaluate at roots of the original denominator poly (either locator or combined locator)
                    assert(all(fx == GFE0 for fx in [Fx(x) for x in fx_root]))
                    ek = self._get_error_mask(Zx, Fx, fx_root, qr_standar)

                    # get error poly, perform error correction
                    corrected       = True
                    ex              = self._get_error_poly(ek, error_pos)
                    r               = r + ex

                    # after decoding all syndromes must be zero
                    syn_zero = all(si == GFE0 for si in self._get_syndromes(r))
                    assert(syn_zero)

                    # print()
                    # print("Error Locator:")
                    # print(Lx, loc_root)
                    # print("Erasures Locator:")
                    # print(Gx, eras_root)
                    # print("Syndrome:")
                    # print(Sx)
                    # print("Modified Syndrome:")
                    # print(Tx)
                    # print("Modified Evaluator:") 
                    # print(Zx)
                    # print("Modified Locator (Psi):")
                    # print(Fx)
                    # print("Error Poly:")
                    # print(ex)
                    # print()

        # get final message
        u = r.get_div_xm(self._code_n - self._code_k)
        return r, u, ex, corrected, uncorrectable
