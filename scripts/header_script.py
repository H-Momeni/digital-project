#!pip install pycryptodome
#!pip install galois


from Crypto.Cipher import AES
import galois

def galois_multiply(a, b):
    # Define GF(2^128) with the irreducible polynomial x^128 + x^7 + x^2 + x + 1
    GF = galois.GF(2**128, irreducible_poly=galois.Poly.Int(0x100000000000000000000000000000087))

    # Convert integers to field elements
    a_gf = GF(int(f'{a:0128b}'[::-1], 2))
    b_gf = GF(int(f'{b:0128b}'[::-1], 2))

    # Perform Galois multiplication
    result = a_gf * b_gf

    return int(f'{result:0128b}'[::-1], 2)

def aes_encrypt_128bit(key, plaintext):
    cipher = AES.new(key, AES.MODE_ECB)
    return cipher.encrypt(plaintext)

def main():
    # Step 1: Encrypt 128 bits of binary 0 with a 128-bit key using AES
    key = bytes.fromhex('feffe9928665731c6d6a8f9467308308')  # Example 128-bit key
    plaintext = bytes(16)  # 128 bits of binary 0

    encrypted = aes_encrypt_128bit(key, plaintext)
    hash_value = int.from_bytes(encrypted, byteorder='big')  # Convert to integer
    print(f"Step 1: Hash value (AES output): {hex(hash_value)}")

    # Step 2: Input IV and perform Galois multiplication
    iv = int(input("Enter IV (128-bit integer in hex): "), 16)
    auth_data = galois_multiply(hash_value, iv)
    print(f"Step 2: auth_data after Galois multiplication with IV: {hex(auth_data)}")

    # Step 3: Input headerLength and XOR with auth_data, then multiply with hash
    header_length = int(input("Enter headerLength (128-bit integer in hex): "), 16)
    auth_data ^= header_length
    print(f"Step 3: auth_data after XOR with headerLength: {hex(auth_data)}")
    auth_data = galois_multiply(auth_data, hash_value)
    print(f"Step 3: auth_data after Galois multiplication with hash: {hex(auth_data)}")

    # Step 4: Process headerLength-1 entries
    num_entries = header_length - 1
    for i in range(num_entries):
        entry = int(input(f"Enter header entry {i+1} (128-bit integer in hex): "), 16)
        auth_data ^= entry
        print(f"Step 4.{i+1}: auth_data after XOR with entry {i+1}: {hex(auth_data)}")
        auth_data = galois_multiply(auth_data, hash_value)
        print(f"Step 4.{i+1}: auth_data after Galois multiplication with hash: {hex(auth_data)}")

    # Step 5: Print the final auth_data value
    print("Final auth_data value:", hex(auth_data))

if __name__ == "__main__":
    main()
 

"""
key:
              oxfeffe9928665731c6d6a8f9467308308
IV:
              0xfeedfacedeadbeeffeedfacedeadbeef
HeaderLength:
              0x3
Headers:
              0x123456789abcdef0123456789abcdef0
              0xfedcba9876543210fedcba9876543210
"""
