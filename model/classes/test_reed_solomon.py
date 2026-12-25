from classes.galois_field import *
from classes.galois_poly  import *
from classes.rs_decoder   import *
from classes.rs_encoder   import *
import random

class TestReedSolomon:

    def __init__(self, gf, encoder, decoder, n = 44):
        self._n        = n
        self._gf       = gf
        self._encoder  = encoder
        self._decoder  = decoder

    def _system_testing(self, message, n_errors, seed= 0, eras_pos= [], qr_standar= False):
        # Encoder
        codeword, _, _ = self._encoder.encode(message)
        #print(codeword._coeff)
        received_word_with_errors = self._get_codeword_with_errors(codeword, n_errors, seed= seed)
        # decoder returns: r, u, ex, corrected, uncorrectable
        decoded_word, _, _, _, _ = self._decode_received_word(
            received_word_with_errors, 
            eras_pos                 ,
            qr_standar
        )
        return decoded_word, received_word_with_errors

    def _introduce_errors(self, codeword, errors):
        e = [GFE0] * self._n
        for pos, val in errors.items():
            e[pos] = self._gf._get_power(val)
        error_poly = GaloisPoly(self._gf, e[::-1])
        return codeword + error_poly

    def _random_errors(self, n_errors, seed=None):
        # seed = None: different errors on each call
        # seed = int : always the same errors for the same seed and n_errors
        rng       = random.Random(seed)
        positions = rng.sample(range(self._n), n_errors)
        return {p: rng.randint(1, 255) for p in positions}

    def _get_codeword_with_errors(self, codeword, n_errors, seed= 0):
        # Generate errors
        errors = self._random_errors(n_errors, seed= seed)
        received_word_with_errors = self._introduce_errors(codeword, errors)
        return received_word_with_errors

    def _decode_received_word(self, received_word, eras_pos= [], qr_standar= False):
        return self._decoder.decode(received_word, eras_pos, qr_standar)
    