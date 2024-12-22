import galois 
 
def galois_multiply(a, b, bit_size): 
    """ 
    Perform Galois Field multiplication. 
     
    :param a: First operand as an integer. 
    :param b: Second operand as an integer. 
    :param bit_size: Field size in bits (4 or 128). 
    :return: Multiplication result as an integer. 
    """ 
    if bit_size == 4: 
        # Define GF(2^4) with the irreducible polynomial x^4 + x + 1 (0b10011) 
        GF = galois.GF(2**4, irreducible_poly=galois.Poly.Int(0b10011)) 
    elif bit_size == 128: 
        # Define GF(2^128) with the irreducible polynomial x^128 + x^7 + x^2 + x + 1 
        GF = galois.GF(2**128, irreducible_poly=galois.Poly.Int(0x100000000000000000000000000000087)) 
    else: 
        raise ValueError("Unsupported bit size. Use 4 or 128.") 
 
    # Convert integers to field elements 
    a_gf = GF(a) 
    b_gf = GF(b) 
     
    # Perform Galois multiplication 
    result = a_gf * b_gf 
     
    return int(result) 
 
# Test the function 
if __name__ == "__main__":
    # Example: 4-bit multiplication 
    a = 0b1010  # 10 in decimal 
    b = 0b0111  # 7 in decimal 
    print("4-bit GF multiplication result:", bin(galois_multiply(a, b, 4))) 
 
    # Example: 128-bit multiplication 
    a_128 = 0x1234567890ABCDEF1234567890ABCDEF 
    b_128 = 0xFEDCBA0987654321FEDCBA0987654321 
    # a_128 = 0x00000000000000000000000012153524
    # b_128 = 0xffffffffffffffffffffffffc0895e81
    print("128-bit GF multiplication result:", hex(galois_multiply(a_128, b_128, 128)))