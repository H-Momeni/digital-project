import galois 
 
def galois_multiply(a, b, bit_size): 
   
    if bit_size == 4: 
        GF = galois.GF(2**4, irreducible_poly=galois.Poly.Int(0b10011)) 
    elif bit_size == 128: 
        GF = galois.GF(2**128, irreducible_poly=galois.Poly.Int(0x100000000000000000000000000000087)) 
    else: 
        raise ValueError("Unsupported bit size. Use 4 or 128.") 
 
    a_gf = GF(a) 
    b_gf = GF(b) 
     
    result = a_gf * b_gf 
     
    return int(result) 
 
if __name__ == "__main__":
    a = 0b0110 
    b = 0b1101
    print("4-bit GF multiplication result:", bin(galois_multiply(a, b, 4))) 
 
    a_128 = 0xfeebdaedecafdeeffeebdaedecafdeef
    b_128 = 0x87b35d08925e6aa0d535fb807335b38b
   
    # print("128-bit GF multiplication result:", hex(galois_multiply(a_128, b_128, 128)))
    

