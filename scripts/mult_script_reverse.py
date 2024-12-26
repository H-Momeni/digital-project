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
    a = 0b1011 
    b = 0b0110 
    
    reversed_a = int(f'{a:04b}'[::-1], 2)
    reversed_b = int(f'{b:04b}'[::-1], 2)
    
    result_4bit = galois_multiply(reversed_a, reversed_b, 4)
    print("4-bit GF multiplication result:", bin(int(f'{result_4bit:04b}'[::-1], 2)))  # Output the result in binary

    a_128 = 0xfeedfacedeadbeeffeedfacedeadbeef
    b_128 = 0xb83b533708bf535d0aa6e52980d53b78 
    
    reversed_a_128 = int(f'{a_128:0128b}'[::-1], 2)
    reversed_b_128 = int(f'{b_128:0128b}'[::-1], 2)
    
    result_128bit = galois_multiply(reversed_a_128, reversed_b_128, 128)
    print("128-bit GF multiplication result:", hex(int(f'{result_128bit:0128b}'[::-1], 2)))  # Output the result in hexadecimal
